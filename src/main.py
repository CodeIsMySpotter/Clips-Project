"""Punkt wejścia aplikacji."""

from __future__ import annotations

import sys
from pathlib import Path

# Uruchamiamy jako `python src/main.py`, więc dodajemy katalog src
# do ścieżki importów, aby działały pakiety app/ oraz ui/.
SRC_DIR = Path(__file__).resolve().parent
if str(SRC_DIR) not in sys.path:
    sys.path.insert(0, str(SRC_DIR))

from ui.main_window import run  # noqa: E402


if __name__ == "__main__":
    run()
