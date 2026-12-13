"""Wczytywanie danych zasobowych JSON."""

from __future__ import annotations

import json
from pathlib import Path
from typing import Any


def load_json(path: Path) -> Any:
    return json.loads(path.read_text(encoding="utf-8"))


def load_questions(base_dir: Path) -> dict[str, dict[str, Any]]:
    return load_json(base_dir / "data" / "questions.json")


def load_question_catalog(base_dir: Path) -> dict[str, dict[str, Any]]:
    return load_json(base_dir / "data" / "question_catalog.json")


def load_movies(base_dir: Path) -> dict[str, dict[str, Any]]:
    return load_json(base_dir / "data" / "movies.json")


def load_paths(base_dir: Path) -> list[dict[str, Any]]:
    return load_json(base_dir / "data" / "paths.json")
