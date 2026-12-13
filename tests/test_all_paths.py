"""Testy end-to-end: profile cech, scoring i wszystkie ścieżki z JSON-ów."""

from __future__ import annotations

import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / "src"
if str(SRC) not in sys.path:
    sys.path.insert(0, str(SRC))

from app.clips_service import ClipsService  # noqa: E402
from app.json_loader import (  # noqa: E402
    load_paths,
    load_question_catalog,
    load_questions,
)


class AllPathsTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        cls.questions = load_questions(ROOT)
        cls.catalog = load_question_catalog(ROOT)
        cls.paths = load_paths(ROOT)

    def test_rule_count(self) -> None:
        service = ClipsService(ROOT)
        self.assertGreaterEqual(service.rule_count(), 100)

    def test_all_paths(self) -> None:
        service = ClipsService(ROOT)
        self.assertEqual(len(self.paths), 44)

        for index, path in enumerate(self.paths, start=1):
            with self.subTest(path_index=index, result=path["result"]):
                service.start()

                for step in path["steps"]:
                    data = self.questions[step["qid"]]
                    service.answer(
                        step["qid"],
                        data["attribute"],
                        step["value"],
                    )

                service.finish_early()
                result = service.result()
                self.assertIsNotNone(result)
                self.assertEqual(result["id"], path["result"])
                self.assertGreater(result["score"], 0)

    def test_partial_answer(self) -> None:
        service = ClipsService(ROOT)
        service.start()

        question = service.current_question()
        self.assertIsNotNone(question)
        data = self.catalog[question["qid"]]
        service.answer(
            question["qid"],
            data["attribute"],
            data["options"][0]["value"],
        )

        service.finish_early()
        result = service.result()
        self.assertIsNotNone(result)
        self.assertGreater(result["score"], 0)

    def test_multi_select(self) -> None:
        service = ClipsService(ROOT)
        service.start()

        question = service.current_question()
        self.assertIsNotNone(question)
        data = self.catalog[question["qid"]]
        values = [option["value"] for option in data["options"]]
        self.assertGreaterEqual(len(values), 2)

        service.answer(question["qid"], data["attribute"], values)
        service.finish_early()

        result = service.result()
        self.assertIsNotNone(result)
        self.assertGreater(result["score"], 0)

    def test_skip_question(self) -> None:
        service = ClipsService(ROOT)
        service.start()

        skipped = service.current_question()
        self.assertIsNotNone(skipped)
        skipped_data = self.catalog[skipped["qid"]]
        service.skip(skipped["qid"], skipped_data["attribute"])

        next_question = service.current_question()
        self.assertIsNotNone(next_question)
        self.assertNotEqual(next_question["qid"], skipped["qid"])

        data = self.catalog[next_question["qid"]]
        service.answer(
            next_question["qid"],
            data["attribute"],
            data["options"][0]["value"],
        )
        service.finish_early()

        result = service.result()
        self.assertIsNotNone(result)
        self.assertGreater(result["score"], 0)

    def test_candidates_snapshot(self) -> None:
        service = ClipsService(ROOT)
        service.start()

        candidates = service.candidates_snapshot()
        self.assertEqual(len(candidates), 44)
        self.assertTrue(all(candidate["score"] == 0 for candidate in candidates))

        question = service.current_question()
        data = self.catalog[question["qid"]]
        service.answer(
            question["qid"],
            data["attribute"],
            data["options"][0]["value"],
        )

        candidates = service.candidates_snapshot()
        scores = [candidate["score"] for candidate in candidates]
        self.assertEqual(scores, sorted(scores, reverse=True))
        self.assertGreater(scores[0], 0)

    def test_restart(self) -> None:
        service = ClipsService(ROOT)
        service.start()
        first = service.current_question()
        self.assertIsNotNone(first)

        service.start()
        second = service.current_question()
        self.assertIsNotNone(second)
        self.assertEqual(first["qid"], second["qid"])

    def test_canonical_question_ids(self) -> None:
        service = ClipsService(ROOT)
        service.start()
        question = service.current_question()
        self.assertIsNotNone(question)
        data = self.catalog[question["qid"]]
        self.assertEqual(question["qid"], data["attribute"])
        self.assertNotIn("nope", question["qid"])


if __name__ == "__main__":
    unittest.main(verbosity=2)
