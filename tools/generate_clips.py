"""Generator bazy wiedzy CLIPS z plików JSON — wersja profilowa.

Wejście:
    fantasy.json, horror.json, scifi.json, slipstream.json

Wyjście:
    clips/generated/knowledge.clp   # pytania, filmy, cechy filmów
    clips/generated/scoring.clp     # kandydaci + reguły punktowania cech
    data/questions.json
    data/movies.json
    data/paths.json

Uruchomienie:
    python tools/generate_clips.py
"""

from __future__ import annotations

import json
import sys
from collections import Counter
from pathlib import Path
from typing import Any


if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8")

ROOT = Path(__file__).resolve().parents[1]
GENRES = {
    "fantasy": ROOT / "fantasy.json",
    "scifi": ROOT / "scifi.json",
    "horror": ROOT / "horror.json",
    "slipstream": ROOT / "slipstream.json",
}

DATA_DIR = ROOT / "data"
GENERATED_DIR = ROOT / "clips" / "generated"


def question_id(genre: str, path_keys: list[str]) -> str:
    if not path_keys:
        return f"{genre}-root"
    return f"{genre}-{'-'.join(path_keys)}"


class Generator:
    def __init__(self) -> None:
        self.questions: dict[str, dict[str, Any]] = {}
        self.question_facts: dict[str, dict[str, Any]] = {}
        self.movies: dict[str, dict[str, Any]] = {}
        self.movie_features: list[tuple[str, str, str]] = []
        self.paths: list[dict[str, Any]] = []
        self.answer_pairs: Counter[tuple[str, str]] = Counter()

    def build(self) -> None:
        trees: dict[str, dict[str, Any]] = {}

        for genre, path in GENRES.items():
            data = json.loads(path.read_text(encoding="utf-8"))
            trees[genre] = data[genre]

        for genre, tree in trees.items():
            self.walk_question(
                node=tree,
                qid=question_id(genre, []),
                genre=genre,
                path_keys=[],
                path_answers=[],
                path_features=[],
            )

        # Priorytet pytania = liczba filmów, których dotyczy dany atrybut.
        # Dzięki temu najpierw pytamy o cechy wspólne dla wielu kandydatów.
        attribute_counts = Counter(
            aspect for _movie_id, aspect, _value in self.movie_features
        )
        for question in self.question_facts.values():
            question["priority"] = attribute_counts.get(
                question["attribute"], 0
            )

    def walk_question(
        self,
        node: dict[str, Any],
        qid: str,
        genre: str,
        path_keys: list[str],
        path_answers: list[tuple[str, str]],
        path_features: list[tuple[str, str]],
    ) -> None:
        next_node = node["next"]
        attribute = next_node["attribute"]
        text = next_node["question"]
        options = next_node["options"]

        self.questions[qid] = {
            "id": qid,
            "text": text,
            "attribute": attribute,
            "genre": genre,
            "options": [
                {"value": value, "label": option["label"]}
                for value, option in options.items()
            ],
        }

        # Do wyboru pytań wystarczy jedna reprezentacja danego atrybutu.
        # ID w CLIPS jest oparte na atrybucie, a nie na ścieżce w drzewie.
        self.question_facts.setdefault(
            attribute,
            {
                "qid": attribute,
                "attribute": attribute,
                "genre": genre,
                "priority": 50,
                "source_qid": qid,
                "text": text,
                "options": [
                    {"value": value, "label": option["label"]}
                    for value, option in options.items()
                ],
            },
        )

        for value, option in options.items():
            child_features = path_features + [(attribute, value)]
            child_answers = path_answers + [(qid, value)]

            if "next" in option:
                child_qid = question_id(genre, path_keys + [value])
                self.walk_question(
                    node=option,
                    qid=child_qid,
                    genre=genre,
                    path_keys=path_keys + [value],
                    path_answers=child_answers,
                    path_features=child_features,
                )
            elif "recommendation" in option:
                self.add_movie(
                    recommendation=option["recommendation"],
                    genre=genre,
                    path_features=child_features,
                    path_answers=child_answers,
                )
            else:
                raise ValueError(f"Opcja {qid}/{value} nie ma next ani recommendation")

    def add_movie(
        self,
        recommendation: dict[str, str],
        genre: str,
        path_features: list[tuple[str, str]],
        path_answers: list[tuple[str, str]],
    ) -> None:
        rec_id = recommendation["id"]
        if rec_id in self.movies:
            return

        features = dict(path_features)
        order = len(self.movies) + 1
        self.movies[rec_id] = {
            "id": rec_id,
            "title": recommendation["title"],
            "genre": genre,
            "order": order,
            "features": features,
        }
        for aspect, value in path_features:
            self.movie_features.append((rec_id, aspect, value))
            self.answer_pairs[(aspect, value)] += 1

        self.paths.append(
            {
                "genre": genre,
                "steps": [
                    {"qid": qid, "value": value} for qid, value in path_answers
                ],
                "result": rec_id,
            }
        )

    # ------------------------------------------------------------------
    # Generowanie CLIPS
    # ------------------------------------------------------------------
    def knowledge_clp(self) -> str:
        lines = [
            "; Plik wygenerowany automatycznie przez tools/generate_clips.py",
            "; Nie edytuj ręcznie — zmień JSON-y lub generator.",
            "",
            "(deffacts knowledge",
            "   (phase (name start))",
        ]

        for q in self.question_facts.values():
            lines.append(
                f"   (question (qid {q['qid']}) (attribute {q['attribute']}) "
                f"(genre {q['genre']}) (priority {q['priority']}))"
            )

        for movie in self.movies.values():
            lines.append(
                f"   (movie (id {movie['id']}) (genre {movie['genre']}) "
                f"(order {movie['order']}))"
            )

        for movie_id, aspect, value in self.movie_features:
            lines.append(
                f"   (movie-feature (id {movie_id}) (aspect {aspect}) (value {value}))"
            )

        lines.append(")")
        lines.append("")
        return "\n".join(lines)

    def scoring_clp(self) -> str:
        lines = [
            "; Plik wygenerowany automatycznie przez tools/generate_clips.py",
            "; Reguły tworzenia kandydatów i punktowania pojedynczych cech.",
            "; Każda reguła dopasowuje JEDNĄ cechę, a nie całą ścieżkę drzewa.",
            "",
        ]

        # 1. Kandydaci bazowi: wszystkie filmy startują z score 0.
        lines.append(
            "(defrule base-candidates\n"
            "   (declare (salience 700))\n"
            "   (phase (name start))\n"
            "   (movie (id ?id) (order ?o))\n"
            "   (not (candidate (id ?id)))\n"
            "   =>\n"
            "   (assert (candidate (id ?id) (score 0) (order ?o))))\n"
        )

        # 2. Punkt dodatni za dopasowanie cechy.
        for (aspect, value), _count in sorted(self.answer_pairs.items()):
            lines.append(
                f"(defrule score-{aspect}-{value}\n"
                f"   (declare (salience 800))\n"
                f"   ?c <- (candidate (id ?id) (score ?s))\n"
                f"   (preference (aspect {aspect}) (value {value}))\n"
                f"   (movie-feature (id ?id) (aspect {aspect}) (value {value}))\n"
                f"   (not (score-applied (id ?id) (aspect {aspect})))\n"
                f"   =>\n"
                f"   (assert (score-applied (id ?id) (aspect {aspect})))\n"
                f"   (modify ?c (score (+ ?s 10))))\n"
            )

        # 3. Kara za niezgodność cechy. Kara nie działa, jeśli wartość
        # kandydata jest jedną z wybranych (obsługa wielokrotnego wyboru).
        lines.append(
            "(defrule score-mismatch\n"
            "   (declare (salience 790))\n"
            "   ?c <- (candidate (id ?id) (score ?s))\n"
            "   (preference (aspect ?a) (value ?v))\n"
            "   (movie-feature (id ?id) (aspect ?a) (value ?w))\n"
            "   (test (neq ?v ?w))\n"
            "   (not (preference (aspect ?a) (value ?w)))\n"
            "   (not (score-applied (id ?id) (aspect ?a)))\n"
            "   =>\n"
            "   (assert (score-applied (id ?id) (aspect ?a)))\n"
            "   (modify ?c (score (- ?s 20))))\n"
        )

        return "\n".join(lines)

    def questions_clp(self) -> str:
        """Generuje po jednej deklaratywnej regule pytającej na atrybut."""
        lines = [
            "; Plik wygenerowany automatycznie przez tools/generate_clips.py",
            "; Reguły wyboru pytań — bez deffunction, bez pętli, bez if.",
            "",
        ]

        for q in self.question_facts.values():
            qid = q["qid"]
            attribute = q["attribute"]
            priority = q["priority"]

            lines.append(
                f"(defrule ask-{qid}\n"
                f"   (declare (salience {priority}))\n"
                f"   (question (qid {qid}) (attribute {attribute}))\n"
                f"   (not (answer (attribute {attribute})))\n"
                f"   (not (skip (attribute {attribute})))\n"
                f"   (not (asked (qid {qid})))\n"
                f"   (not (ask))\n"
                f"   (not (result))\n"
                f"   (not (stop))\n"
                f"   (candidate (id ?a) (score ?sa))\n"
                f"   (candidate (id ?b) (score ?sb))\n"
                f"   (test (neq ?a ?b))\n"
                f"   (test (>= ?sa 0))\n"
                f"   (test (>= ?sb 0))\n"
                f"   (movie-feature (id ?a) (aspect {attribute}) (value ?va))\n"
                f"   (movie-feature (id ?b) (aspect {attribute}) (value ?vb))\n"
                f"   (test (neq ?va ?vb))\n"
                f"   =>\n"
                f"   (assert (asked (qid {qid})))\n"
                f"   (assert (ask (qid {qid}) (priority {priority}))))\n"
            )

        return "\n".join(lines)

    def write(self) -> None:
        DATA_DIR.mkdir(parents=True, exist_ok=True)
        GENERATED_DIR.mkdir(parents=True, exist_ok=True)

        (DATA_DIR / "questions.json").write_text(
            json.dumps(self.questions, ensure_ascii=False, indent=2),
            encoding="utf-8",
        )
        (DATA_DIR / "movies.json").write_text(
            json.dumps(self.movies, ensure_ascii=False, indent=2),
            encoding="utf-8",
        )
        (DATA_DIR / "paths.json").write_text(
            json.dumps(self.paths, ensure_ascii=False, indent=2),
            encoding="utf-8",
        )
        catalog = {
            question["qid"]: {
                "id": question["qid"],
                "attribute": question["attribute"],
                "text": question["text"],
                "options": question["options"],
                "source_qid": question["source_qid"],
                "priority": question["priority"],
            }
            for question in self.question_facts.values()
        }
        (DATA_DIR / "question_catalog.json").write_text(
            json.dumps(catalog, ensure_ascii=False, indent=2),
            encoding="utf-8",
        )

        (GENERATED_DIR / "knowledge.clp").write_text(
            self.knowledge_clp(), encoding="utf-8"
        )
        (GENERATED_DIR / "scoring.clp").write_text(
            self.scoring_clp(), encoding="utf-8"
        )
        (GENERATED_DIR / "questions.clp").write_text(
            self.questions_clp(), encoding="utf-8"
        )

        # Usuń pliki z poprzedniej wersji (drzewo 1:1).
        for legacy in ("preferences.clp", "candidates.clp"):
            (GENERATED_DIR / legacy).unlink(missing_ok=True)


def main() -> None:
    generator = Generator()
    generator.build()
    generator.write()

    print(f"Pytania:              {len(generator.questions)}")
    print(f"Fakty question:       {len(generator.question_facts)}")
    print(f"Filmy:                {len(generator.movies)}")
    print(f"Cechy filmów:         {len(generator.movie_features)}")
    print(f"Unikalne pary cech:   {len(generator.answer_pairs)}")
    print(f"Reguły kandydatów:    1")
    print(f"Reguły punktowania:   {len(generator.answer_pairs) + 1}")
    print(f"Reguły pytań:         {len(generator.question_facts)}")
    print(f"Ścieżki:              {len(generator.paths)}")
    print(
        "Reguły łącznie:      ",
        1 + len(generator.answer_pairs) + 1 + len(generator.question_facts) + 5,
    )
    print("Pliki: data/*.json, clips/generated/*.clp")


if __name__ == "__main__":
    main()
