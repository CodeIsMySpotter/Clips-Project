"""Okienkowy interfejs Tkinter dla systemu eksperckiego."""

from __future__ import annotations

import tkinter as tk
from pathlib import Path
from tkinter import messagebox, ttk
from tkinter.scrolledtext import ScrolledText

from app.clips_service import ClipsService
from app.json_loader import load_movies, load_question_catalog


BASE_DIR = Path(__file__).resolve().parents[2]

# Catppuccin Latte palette
BG = "#dce0e8"          # Crust
CARD = "#eff1f5"        # Base
PRIMARY = "#8839ef"     # Mauve
PRIMARY_HOVER = "#7287fd"  # Lavender
PRIMARY_DARK = "#1e66f5"   # Blue
ACCENT = "#ea76cb"      # Pink
TEXT = "#4c4f69"        # Text
MUTED = "#6c6f85"       # Subtext0
BORDER = "#bcc0cc"      # Surface1
SELECT = "#e6e9ef"      # Mantle
SURFACE = "#ccd0da"     # Surface0
CREAM_TEXT = "#eff1f5"  # Base


class MainWindow(tk.Tk):
    def __init__(self) -> None:
        super().__init__()

        self.title("System ekspercki — co obejrzeć?")
        self.geometry("760x620")
        self.minsize(680, 560)

        self.questions = load_question_catalog(BASE_DIR)
        self.movies = load_movies(BASE_DIR)
        self.service = ClipsService(BASE_DIR)

        self.current_qid: str | None = None
        self.current_attribute: str | None = None
        self.option_vars: dict[str, tk.BooleanVar] = {}
        self.status_mode = tk.StringVar(value="facts")

        self._build_style()
        self._build_ui()
        self._start_session()

    # ------------------------------------------------------------------
    # Budowa interfejsu
    # ------------------------------------------------------------------
    def _build_style(self) -> None:
        style = ttk.Style(self)
        try:
            style.theme_use("clam")
        except tk.TclError:
            pass

        style.configure(
            ".",
            background=BG,
            foreground=TEXT,
            font=("Segoe UI", 10),
        )
        style.configure("TFrame", background=BG)
        style.configure("Header.TFrame", background=BG)
        style.configure("Card.TFrame", background=CARD)
        style.configure("TLabel", background=BG, foreground=TEXT)
        style.configure(
            "Title.TLabel",
            background=BG,
            foreground=PRIMARY,
            font=("Segoe UI", 18, "bold"),
        )
        style.configure(
            "Subtitle.TLabel",
            background=BG,
            foreground=MUTED,
            font=("Segoe UI", 10),
        )
        style.configure(
            "CardMuted.TLabel",
            background=CARD,
            foreground=MUTED,
            font=("Segoe UI", 9),
        )
        style.configure(
            "Question.TLabel",
            background=CARD,
            foreground=TEXT,
            font=("Segoe UI", 13, "bold"),
        )
        style.configure(
            "Result.TLabel",
            background=CARD,
            foreground=PRIMARY,
            font=("Segoe UI", 16, "bold"),
        )
        style.configure(
            "Status.TLabel",
            background=CARD,
            foreground=MUTED,
            font=("Segoe UI", 9),
        )
        style.configure(
            "Option.TCheckbutton",
            background=CARD,
            foreground=TEXT,
            font=("Segoe UI", 11),
            padding=(4, 5),
        )
        style.map(
            "Option.TCheckbutton",
            background=[("active", SELECT)],
            foreground=[("active", PRIMARY)],
        )
        style.configure(
            "Card.TRadiobutton",
            background=CARD,
            foreground=TEXT,
            font=("Segoe UI", 10),
            padding=(2, 3),
        )
        style.map(
            "Card.TRadiobutton",
            background=[("active", SELECT)],
            foreground=[("active", PRIMARY)],
        )
        style.configure(
            "Primary.TButton",
            background=PRIMARY,
            foreground=CREAM_TEXT,
            padding=(14, 7),
            font=("Segoe UI", 10, "bold"),
            borderwidth=0,
            relief="flat",
        )
        style.map(
            "Primary.TButton",
            background=[
                ("active", PRIMARY_HOVER),
                ("pressed", PRIMARY),
                ("disabled", SURFACE),
            ],
            foreground=[("disabled", "#8c8fa1")],
        )
        style.configure(
            "Secondary.TButton",
            background=SELECT,
            foreground=TEXT,
            padding=(12, 6),
            font=("Segoe UI", 10),
            borderwidth=0,
            relief="flat",
        )
        style.map(
            "Secondary.TButton",
            background=[
                ("active", BG),
                ("pressed", SURFACE),
            ],
            foreground=[
                ("active", PRIMARY),
                ("disabled", "#9ca0b0"),
            ],
        )
        style.configure("TSeparator", background=BORDER)
        style.configure(
            "Vertical.TScrollbar",
            background=SELECT,
            troughcolor=BG,
            bordercolor=BG,
            arrowcolor=PRIMARY,
        )

    def _build_ui(self) -> None:
        self.configure(bg=BG)

        accent = tk.Frame(self, bg=ACCENT, height=8)
        accent.pack(fill="x")

        outer = tk.Frame(self, bg=BG)
        outer.pack(fill="both", expand=True, padx=22, pady=(16, 18))

        header = ttk.Frame(outer, style="Header.TFrame")
        header.pack(fill="x")

        ttk.Label(
            header,
            text="🐱 What SF series should I watch?",
            style="Title.TLabel",
        ).pack(side="left")

        badge = tk.Label(
            header,
            text=f"reguł: {self.service.rule_count()}",
            bg=PRIMARY,
            fg=CREAM_TEXT,
            padx=10,
            pady=4,
            font=("Segoe UI", 9, "bold"),
        )
        badge.pack(side="right")

        ttk.Label(
            outer,
            text="Catppuccin Latte • system ekspercki CLIPS + Python",
            style="Subtitle.TLabel",
        ).pack(fill="x", pady=(2, 12))

        card = tk.Frame(
            outer,
            bg=CARD,
            highlightbackground=BORDER,
            highlightthickness=1,
        )
        card.pack(fill="both", expand=True)

        container = ttk.Frame(card, style="Card.TFrame", padding=20)
        container.pack(fill="both", expand=True)

        self.question_label = ttk.Label(
            container,
            text="",
            style="Question.TLabel",
            wraplength=640,
            justify="left",
        )
        self.question_label.pack(fill="x", pady=(0, 6))

        self.hint_label = ttk.Label(
            container,
            text="",
            style="CardMuted.TLabel",
        )
        self.hint_label.pack(fill="x", pady=(0, 12))

        self.options_frame = ttk.Frame(container, style="Card.TFrame")
        self.options_frame.pack(fill="x", pady=(0, 14))

        self.button_row = ttk.Frame(container, style="Card.TFrame")
        self.button_row.pack(fill="x", pady=(0, 14))

        self.finish_button = ttk.Button(
            self.button_row,
            text="Zakończ i pokaż rekomendację",
            command=self._finish_early,
            state="disabled",
            style="Secondary.TButton",
        )
        self.finish_button.pack(side="left")

        self.skip_button = ttk.Button(
            self.button_row,
            text="Nic / nieistotne",
            command=self._skip_question,
            style="Secondary.TButton",
        )
        self.skip_button.pack(side="left", padx=(8, 0))

        self.next_button = ttk.Button(
            self.button_row,
            text="Dalej",
            command=self._submit_answer,
            style="Primary.TButton",
        )
        self.next_button.pack(side="right")

        self.status_label = ttk.Label(
            container,
            text="",
            style="Status.TLabel",
        )
        self.status_label.pack(fill="x")

        view_bar = ttk.Frame(container, style="Card.TFrame")
        view_bar.pack(fill="x", pady=(12, 4))

        ttk.Label(
            view_bar,
            text="Podgląd:",
            style="CardMuted.TLabel",
        ).pack(side="left", padx=(0, 10))
        ttk.Radiobutton(
            view_bar,
            text="Pamięć robocza",
            value="facts",
            variable=self.status_mode,
            command=self._update_status,
            style="Card.TRadiobutton",
        ).pack(side="left")
        ttk.Radiobutton(
            view_bar,
            text="Scoring",
            value="scoring",
            variable=self.status_mode,
            command=self._update_status,
            style="Card.TRadiobutton",
        ).pack(side="left", padx=(12, 0))

        self.status_text = ScrolledText(
            container,
            height=9,
            wrap="word",
            state="disabled",
            font=("Consolas", 9),
            bg=CARD,
            fg=TEXT,
            insertbackground=PRIMARY,
            selectbackground=ACCENT,
            selectforeground=CREAM_TEXT,
            relief="flat",
            borderwidth=0,
            highlightthickness=1,
            highlightbackground=BORDER,
            padx=10,
            pady=8,
        )
        self.status_text.pack(fill="both", expand=True)

    # ------------------------------------------------------------------
    # Sterowanie sesją
    # ------------------------------------------------------------------
    def _start_session(self) -> None:
        self.service.start()
        self._show_next()

    def _show_next(self) -> None:
        result = self.service.result()
        if result:
            self._show_result(result)
            return

        question = self.service.current_question()
        if not question:
            self._show_error(
                "Brak pytania i brak wyniku. Sprawdź bazę wiedzy CLIPS."
            )
            return

        qid = question["qid"]
        data = self.questions.get(qid)
        if not data:
            self._show_error(f"Brak metadanych pytania dla qid={qid}.")
            return

        self.current_qid = qid
        self.current_attribute = data["attribute"]
        self._render_question(data)
        self._update_status()

    def _render_question(self, data: dict) -> None:
        self._clear_options()
        self.question_label.configure(text=data["text"])
        self.hint_label.configure(
            text="Możesz wybrać jedną lub kilka odpowiedzi."
        )
        self.hint_label.pack(fill="x", pady=(0, 12), before=self.options_frame)

        for option in data["options"]:
            var = tk.BooleanVar(value=False)
            self.option_vars[option["value"]] = var
            check = ttk.Checkbutton(
                self.options_frame,
                text=option["label"],
                variable=var,
                style="Option.TCheckbutton",
            )
            check.pack(anchor="w", pady=3)

        self.next_button.pack(side="right")
        self.button_row.pack(fill="x", pady=(0, 14))
        self.next_button.configure(state="normal")
        self.skip_button.configure(state="normal")
        self.finish_button.configure(
            state="normal" if self.service.has_any_answer() else "disabled"
        )

    def _skip_question(self) -> None:
        if not self.current_qid or not self.current_attribute:
            return

        self.service.skip(self.current_qid, self.current_attribute)
        self._show_next()

    def _submit_answer(self) -> None:
        if not self.current_qid or not self.current_attribute:
            return

        values = [
            value
            for value, var in self.option_vars.items()
            if var.get()
        ]
        if not values:
            messagebox.showwarning(
                "Brak odpowiedzi",
                "Wybierz co najmniej jedną odpowiedź.",
            )
            return

        self.service.answer(
            self.current_qid,
            self.current_attribute,
            values,
        )
        self._show_next()

    def _finish_early(self) -> None:
        self.service.finish_early()
        result = self.service.result()
        if result:
            self._show_result(result)
        else:
            self._show_error(
                "Za mało danych, żeby wybrać rekomendację. "
                "Odpowiedz przynajmniej na jedno pytanie."
            )

    def _show_result(self, result: dict) -> None:
        self._clear_options()
        self.current_qid = None
        self.current_attribute = None
        self.hint_label.pack_forget()

        movie = self.movies.get(result["id"], {})
        title = movie.get("title", result["id"])
        genre = result.get("genre", movie.get("genre", "?"))

        self.question_label.configure(
            text=f"Rekomendacja: {title} ({genre})",
            style="Result.TLabel",
        )
        self.status_label.configure(
            text=(
                f"Gatunek: {genre} — ID: {result['id']} — "
                f"dopasowanie: {result['score']} — {result['explanation']}"
            )
        )
        self.button_row.pack_forget()

        restart = ttk.Button(
            self.options_frame,
            text="Zacznij od nowa",
            command=self._restart,
            style="Primary.TButton",
        )
        restart.pack(anchor="w", pady=(8, 0))

        self._update_status()

    def _restart(self) -> None:
        self.question_label.configure(style="Question.TLabel")
        self._start_session()

    def _show_error(self, message: str) -> None:
        self._clear_options()
        self.current_qid = None
        self.current_attribute = None
        self.hint_label.pack_forget()
        self.question_label.configure(text="Błąd")
        self.status_label.configure(text=message)
        self.button_row.pack_forget()
        restart = ttk.Button(
            self.options_frame,
            text="Zacznij od nowa",
            command=self._restart,
            style="Primary.TButton",
        )
        restart.pack(anchor="w", pady=(8, 0))
        self._update_status()

    # ------------------------------------------------------------------
    # Pomocnicze
    # ------------------------------------------------------------------
    def _clear_options(self) -> None:
        for child in self.options_frame.winfo_children():
            child.destroy()
        self.option_vars = {}

    def _update_status(self) -> None:
        if self.status_mode.get() == "scoring":
            lines = self._scoring_lines()
        else:
            lines = self.service.facts_snapshot()

        self.status_text.configure(state="normal")
        self.status_text.delete("1.0", tk.END)
        self.status_text.insert(tk.END, "\n".join(lines))
        self.status_text.configure(state="disabled")

    def _scoring_lines(self) -> list[str]:
        candidates = self.service.candidates_snapshot()
        if not candidates:
            return ["Brak kandydatów."]

        lines = ["Scoring kandydatów (malejąco):"]
        for index, candidate in enumerate(candidates, start=1):
            movie = self.movies.get(candidate["id"], {})
            title = movie.get("title", candidate["id"])
            genre = movie.get("genre", "?")
            score = int(candidate["score"])
            lines.append(
                f"{index:>2}. {score:+4d}  {title} ({genre})"
            )
        return lines


def run() -> None:
    app = MainWindow()
    app.mainloop()


if __name__ == "__main__":
    run()
