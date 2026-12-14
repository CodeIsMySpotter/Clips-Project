"""Warstwa integracji Python <-> CLIPS (clipspy)."""

from __future__ import annotations

import re
from pathlib import Path
from typing import Any

import clips


SYMBOL_RE = re.compile(r"^[A-Za-z0-9_-]+$")


class ClipsService:
    """Ładuje bazę wiedzy i prowadzi pojedynczą sesję wnioskowania."""

    CLIPS_FILES = (
        "clips/data/templates.clp",
        "clips/data/knowledge.clp",
        "clips/execute/core.clp",
        "clips/execute/scoring.clp",
        "clips/execute/questions.clp",
    )

    def __init__(self, base_dir: Path | str | None = None) -> None:
        self.base_dir = Path(base_dir or Path(__file__).resolve().parents[2])
        self.env = clips.Environment()
        for relative_path in self.CLIPS_FILES:
            self.env.load(str(self.base_dir / relative_path))

    # ------------------------------------------------------------------
    # Sterowanie sesją
    # ------------------------------------------------------------------
    def start(self) -> None:
        self.env.reset()
        self.env.run()

    def reset(self) -> None:
        self.env.reset()

    def run(self) -> None:
        self.env.run()

    def answer(
        self,
        qid: str,
        attribute: str,
        value: str | list[str],
    ) -> None:
        """Zapisuje odpowiedź (jedną lub wiele) i uruchamia wnioskowanie."""
        self._validate_symbol(qid, "qid")
        self._validate_symbol(attribute, "attribute")

        values = [value] if isinstance(value, str) else list(value)
        if not values:
            raise ValueError("Trzeba wybrać co najmniej jedną odpowiedź")

        for item in values:
            self._validate_symbol(item, "value")

        self.retract_asks()
        for item in values:
            self.env.assert_string(
                f"(answer (qid {qid}) (attribute {attribute}) (value {item}))"
            )
        self.env.run()

    def finish_early(self) -> None:
        """Kończy dialog i pozwala rankingowi wybrać najlepszego kandydata."""
        self.retract_asks()
        if not self._facts("stop"):
            self.env.assert_string("(stop (reason user))")
        self.env.run()

    def skip(self, qid: str, attribute: str) -> None:
        """Pomija pytanie: brak preferencji, bez kar i bez punktów."""
        self._validate_symbol(qid, "qid")
        self._validate_symbol(attribute, "attribute")

        self.retract_asks()
        self.env.assert_string(
            f"(skip (qid {qid}) (attribute {attribute}))"
        )
        self.env.run()

    def has_any_answer(self) -> bool:
        return bool(self._facts("answer"))

    # ------------------------------------------------------------------
    # Odczyt stanu
    # ------------------------------------------------------------------
    def current_question(self) -> dict[str, Any] | None:
        asks = self._facts("ask")
        if not asks:
            return None
        ask = max(asks, key=lambda fact: int(fact["priority"]))
        return {
            "qid": str(ask["qid"]),
            "priority": int(ask["priority"]),
        }

    def result(self) -> dict[str, str] | None:
        results = self._facts("result")
        if not results:
            return None
        result = results[0]
        return {
            "id": str(result["id"]),
            "genre": str(result["genre"]),
            "score": int(result["score"]),
            "explanation": str(result["explanation"]),
        }

    def facts_snapshot(self) -> list[str]:
        return [str(fact) for fact in self.env.facts()]

    def candidates_snapshot(self) -> list[dict[str, int | str]]:
        """Kandydaci posortowani malejąco po score (do podglądu w GUI)."""
        rows: list[dict[str, int | str]] = []
        for fact in self._facts("candidate"):
            rows.append(
                {
                    "id": str(fact["id"]),
                    "score": int(fact["score"]),
                    "order": int(fact["order"]),
                }
            )
        rows.sort(key=lambda row: (-int(row["score"]), int(row["order"])))
        return rows

    def rule_count(self) -> int:
        return len(list(self.env.rules()))

    def retract_asks(self) -> None:
        for fact in self._facts("ask"):
            fact.retract()

    # ------------------------------------------------------------------
    # Pomocnicze
    # ------------------------------------------------------------------
    def _facts(self, template_name: str) -> list[Any]:
        return list(self.env.find_template(template_name).facts())

    @staticmethod
    def _validate_symbol(value: str, name: str) -> None:
        if not SYMBOL_RE.fullmatch(value):
            raise ValueError(
                f"{name}={value!r} nie jest poprawnym symbolem CLIPS "
                "w tej aplikacji"
            )
