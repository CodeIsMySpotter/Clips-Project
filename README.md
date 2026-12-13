# System ekspercki „What SF series should I watch?”

Regułowy system ekspercki w CLIPS z okienkowym GUI w Pythonie.
Na podstawie odpowiedzi użytkownika rekomenduje serial/film z gałęzi
Fantasy, SciFi, Horror lub Slipstream.

Temat został zatwierdzony przez prowadzącego. Język implementacji jest dowolny,
więc zamiast Javy używamy Pythona i `clipspy`.

## Szybki start

Wymagania: Python 3.11+ oraz `pip`.

```bat
instaluj.cmd
uruchom.cmd
```

Ręcznie:

```bat
python -m pip install -r requirements.txt
python src\main.py
```

## Jak działa wnioskowanie

To nie jest już przejście po drzewie 1:1. System działa na **profilach cech**:

```text
answer -> preference -> candidates -> scoring -> dynamic question -> result
```

1. Nie ma pytania o gatunek. Wszystkie 44 filmy startują jako kandydaci z score 0.
2. Każda odpowiedź tworzy preferencję, np. `(preference (aspect format) (value toons))`.
3. Reguły punktujące dodają punkty wszystkim kandydatom, którzy mają dopasowaną cechę.
4. Reguła `score-mismatch` odejmuje punkty, jeśli kandydat ma cechę, której nie wybrano.
5. System wybiera pytanie, które różnicuje aktualnych kandydatów; o kolejności
   decyduje priorytet zależny od liczby filmów mających dany atrybut.
6. Gatunek nie jest wybierany — wynika z tego, które filmy zbierają najwięcej punktów.
7. Gdy pytania przestają różnicować kandydatów — albo użytkownik kliknie
   „Zakończ i pokaż rekomendację” — ranking wybiera kandydata z najwyższym score.
   Wynik zawiera też wywnioskowany gatunek.

Można wybierać **wiele odpowiedzi** w jednym pytaniu. Wybrane wartości traktujemy
jako akceptowalne alternatywy: kandydat pasujący do którejkolwiek z nich dostaje
punkty, a kara za niezgodność nie działa, jeśli jego wartość jest jedną z wybranych.

Przycisk **„Nic / nieistotne”** pomija pytanie: nie tworzy preferencji, nie daje
punktów i nie nalicza kar. Pytanie nie będzie ponownie zadane.

Dzięki temu:

- wiele filmów może być kandydatami jednocześnie,
- kolejność pytań zależy od aktualnego stanu kandydatów, a nie od sztywnej ścieżki,
- można zakończyć wcześniej i dostać najlepsze częściowe dopasowanie,
- pełne odpowiedzi z wykresu nadal prowadzą do tytułów z wykresu (testy 44/44).

GUI ma przełącznik podglądu:

- **Pamięć robocza** — surowe fakty CLIPS,
- **Scoring** — kandydaci posortowani malejąco po score, z tytułem i gatunkiem.

Interfejs ma motyw **Catppuccin Latte** — pastelowe fiolety, róż, błękity
i koci akcent w nagłówku.

## Struktura

```text
clips/
├── main.clp                 # skrypt wsadowy do ręcznego ładowania w CLIPS
├── templates.clp            # szablony faktów
├── core.clp                 # preferencje, czyszczenie ask, ranking, gatunek
└── generated/
    ├── knowledge.clp        # pytania, filmy, cechy filmów
    ├── scoring.clp          # kandydaci + reguły punktowania cech
    └── questions.clp        # deklaratywne reguły pytań

data/
├── questions.json           # źródłowe pytania i ścieżki (testy)
├── question_catalog.json    # kanoniczne ID pytań dla GUI/CLIPS
├── movies.json              # filmy + profile cech
└── paths.json               # wszystkie 44 ścieżki (do testów)

src/
├── main.py
├── app/
│   ├── clips_service.py     # integracja Python <-> CLIPS
│   └── json_loader.py
└── ui/
    └── main_window.py       # GUI Tkinter

tools/
└── generate_clips.py        # generator JSON -> CLIPS + data/*.json

tests/
└── test_all_paths.py        # test 44 ścieżek i częściowych odpowiedzi
```

Ręczne ładowanie w konsoli CLIPS (z katalogu głównego):

```clips
(batch* "clips/main.clp")
```

## Generowanie bazy wiedzy

Po zmianie plików `fantasy.json`, `scifi.json`, `horror.json` lub
`slipstream.json`:

```bat
generuj.cmd
```

Generator tworzy:

- 30 faktów `question`,
- 44 fakty `movie`,
- 170 faktów `movie-feature`,
- 1 reguła kandydatów bazowych,
- 65 reguł dopasowania cech,
- 1 reguła kary za niezgodność,
- 30 deklaratywnych reguł pytań,
- `data/questions.json`, `data/question_catalog.json`, `data/movies.json`, `data/paths.json`.

Razem z regułami ogólnymi w `clips/core.clp` baza ma **102 reguły produkcji**.

## Testy

```bat
testuj.cmd
```

Testy sprawdzają:

- liczbę reguł ≥ 100,
- wszystkie 44 pełne ścieżki z `data/paths.json`,
- częściową odpowiedź i wcześniejsze zakończenie,
- wielokrotny wybór odpowiedzi,
- pominięcie pytania przez „Nic / nieistotne”,
- restart sesji.

## Zgodność z wymaganiami

- 102 reguły produkcji,
- separacja GUI, wnioskowania i danych,
- brak statycznej tabeli rekomendacji,
- wynik powstaje w regule rankingu,
- wiele konkurujących kandydatów,
- dynamiczny wybór pytań,
- ograniczone fakty sterujące (`ask`, `asked`, `stop`; brak `current`),
- samodzielna aplikacja z GUI,
- dane przedmiotowe w plikach zasobowych.

## Uwagi

- Wykres jest źródłem profili i testów, a nie algorytmem przejścia.
- Pełny zestaw odpowiedzi z danej ścieżki wykresu daje tytuł z wykresu.
- Dynamiczny dialog może pytać o cechy w innej kolejności niż na wykresie.
- W CLIPS identyfikatory pytań są kanoniczne, oparte na atrybucie
  (`format`, `origin`, `era`), a nie na ścieżce drzewa. Nazwy reguł to
  `ask-format`, `ask-origin`, `ask-era` itd.
- W warstwie CLIPS nie ma `deffunction`, pętli ani instrukcji `if` — wnioskowanie
  jest w całości deklaratywne.
- Możliwe rozszerzenia: opcja „nie wiem”, wagi cech i progowa pewność rekomendacji.
