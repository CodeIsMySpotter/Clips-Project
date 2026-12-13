# Projekt systemu eksperckiego „What SF series should I watch?”

Dokument projektowy pod wymagania z `CLIPS.pdf` (Część 3, str. 46–51).

## 1. Cel i założenia

Cel: zbudować regułowy system ekspercki, który na podstawie kontekstowego dialogu z użytkownikiem rekomenduje serial/film z czterech gałęzi:

- Fantasy
- SciFi
- Horror
- Slipstream

Założenia:

- System jest samodzielną aplikacją desktopową z okienkowym GUI. Rekomendowany stack: **Python 3.11 + clipspy + Tkinter** (opcjonalnie PySide6 dla ładniejszego interfejsu).
- Warstwa wnioskowania działa w CLIPS i jest osadzona w aplikacji przez **clipspy**. Wariant Java + CLIPSJNI 0.2 pozostaje możliwy, ale nie jest wymagany — prowadzący dopuścił dowolny język.
- Baza wiedzy ma **102 reguły produkcji**.
- Drzewo z plików JSON jest źródłem **profili cech filmów** oraz testów, ale **nie jest algorytmem przejścia**.
- Rekomendacje nie są statycznymi faktami wybieranymi z tabeli. Kandydaci i wynik powstają w regułach.
- Dialog jest kontekstowy: kolejne pytanie jest wybierane na podstawie tego, które cechy najlepiej różnicują aktualnych kandydatów.
- Fakty sterujące są ograniczone do obsługi dialogu (`ask`, `asked`, `stop`), a nie do wymuszania jednej ścieżki przez wskaźnik `current`.
- Dane przedmiotowe (teksty pytań, etykiety opcji, tytuły, profile cech) są w plikach zasobowych współdzielonych przez GUI i CLIPS.

Potwierdzone:

- temat „rekomendacja filmu/serialu” został zatwierdzony przez prowadzącego,
- język implementacji jest dowolny; wybrano Python 3.11 + `clipspy` + Tkinter.

## 2. Architektura

```text
+--------------------------------------------------+
|         GUI desktopowe (Python/Tkinter)          |
|  - ekran startowy                                |
|  - panel pytania (radio / checkbox)              |
|  - panel wyniku i wyjaśnienia                    |
|  - opcjonalny panel stanu systemu                |
+-------------------------+------------------------+
                          | clipspy
+-------------------------v------------------------+
|              CLIPS - silnik wnioskowania         |
|  - templates.clp        szablony faktów          |
|  - core.clp             preferencje, czyszczenie, ranking|
|  - knowledge.clp        pytania, filmy, cechy    |
|  - scoring.clp          kandydaci + punktacja    |
|  - questions.clp        reguły wyboru pytań      |
+-------------------------+------------------------+
                          |
+-------------------------v------------------------+
|              dane i zasoby                       |
|  - questions.json       pytania, opcje, etykiety |
|  - question_catalog.json kanoniczne ID pytań      |
|  - movies.json          tytuły i profile cech    |
|  - paths.json           ścieżki do testów        |
+--------------------------------------------------+
```

Zasady:

- GUI nie zawiera tekstów pytań ani logiki rekomendacji.
- CLIPS nie zawiera statycznej tabeli rekomendacji.
- JSON jest wspólnym źródłem danych dla GUI i generatora reguł CLIPS.
- GUI czyta etykiety opcji i tytuły; CLIPS operuje na tych samych symbolicznych identyfikatorach i wartościach, wygenerowanych z tego samego JSON-a.

## 3. Model faktów

```clips
(deftemplate answer
   (slot qid)
   (slot attribute)
   (slot value))

(deftemplate preference
   (slot aspect)
   (slot value))

(deftemplate hypothesis
   (slot genre)
   (slot confidence))

(deftemplate question
   (slot qid)
   (slot attribute)
   (slot genre)
   (slot priority))

(deftemplate movie
   (slot id)
   (slot genre)
   (slot order))

(deftemplate movie-feature
   (slot id)
   (slot aspect)
   (slot value))

(deftemplate candidate
   (slot id)
   (slot score)
   (slot order))

(deftemplate score-applied
   (slot id)
   (slot aspect))

(deftemplate ask
   (slot qid)
   (slot priority))

(deftemplate asked
   (slot qid))

(deftemplate skip
   (slot qid)
   (slot attribute))

(deftemplate result
   (slot id)
   (slot genre)
   (slot score)
   (slot explanation))

(deftemplate stop
   (slot reason))

(deftemplate phase
   (slot name))
```

Znaczenie:

- `answer` — surowa odpowiedź użytkownika, powiązana z konkretnym pytaniem (`qid`).
- `preference` — znormalizowana preferencja, np. `(preference (aspect format) (value toons))`.
- `hypothesis` — hipoteza gatunku.
- `question` — dostępne pytania i ich atrybuty; `qid` jest kanoniczny i równy atrybutowi (`format`, `origin`, `era`), a nie ścieżce w drzewie.
- `movie` — film i jego gatunek.
- `movie-feature` — pojedyncza cecha profilu filmu; reguły punktują każdą cechę osobno.
- `candidate` — film-kandydat z aktualnym score.
- `score-applied` — znacznik, że dana cecha kandydata została już uwzględniona w punktacji.
- `ask` — pytanie przygotowane do wyświetlenia przez GUI.
- `asked` — znacznik, że o dane pytanie już pytano.
- `skip` — użytkownik wybrał „Nic / nieistotne”; brak preferencji, bez punktów i kar.
- `result` — wynik skonstruowany w trakcie wnioskowania.
- `stop` — użytkownik zakończył dialog wcześniej; blokuje kolejne pytania i pozwala rankingowi wybrać wynik.
- `phase` — fakt startowy `(phase (name start))`, który uruchamia tworzenie kandydatów bazowych.

Brak faktu `current` i brak statycznych faktów `recommendation`.

## 4. Warstwy reguł

Liczba reguł: **102**. Brak `deffunction`, pętli i instrukcji `if`.

| Warstwa | Plik | Liczba | Rola |
|---|---|---:|---|
| Kandydaci bazowi | `clips/generated/scoring.clp` | 1 | start -> wszyscy kandydaci z score 0 |
| Dopasowanie cech | `clips/generated/scoring.clp` | 65 | preferencja + cecha filmu -> +10 |
| Kara za niezgodność | `clips/generated/scoring.clp` | 1 | preferencja + inna cecha -> -20 |
| Interpretacja odpowiedzi | `clips/core.clp` | 1 | `answer` -> `preference` |
| Pytania deklaratywne | `clips/generated/questions.clp` | 30 | różnicowanie kandydatów -> `ask` |
| Czyszczenie pytania | `clips/core.clp` | 1 | odpowiedź -> retract `ask` |
| Czyszczenie po „Nic” | `clips/core.clp` | 1 | skip -> retract `ask` |
| Ranking | `clips/core.clp` | 1 | najlepszy score -> `result` |
| Wniosek o gatunku | `clips/core.clp` | 1 | wynik -> `hypothesis` |
| **Razem** | | **102** | |

Reguły dopasowania cech są generowane po jednej na unikalną parę
`(atrybut, wartość)`, a nie na ścieżkę drzewa. Dzięki temu ta sama reguła
punktuje wiele filmów naraz, a kandydaci konkurują ze sobą.

### 4.1. Interpretacja odpowiedzi

```clips
(defrule preference-from-answer
   (declare (salience 1000))
   (answer (attribute ?a) (value ?v))
   =>
   (assert (preference (aspect ?a) (value ?v))))
```

Jedna reguła obsługuje wszystkie odpowiedzi. `qid` służy tylko do dialogu;
do wnioskowania liczy się atrybut i wartość.

### 4.2. Kandydaci bazowi

Każdy film startuje jako kandydat z score 0. Nie ma pytania o gatunek.

```clips
(defrule base-candidates
   (declare (salience 700))
   (phase (name start))
   (movie (id ?id) (order ?o))
   (not (candidate (id ?id)))
   =>
   (assert (candidate (id ?id) (score 0) (order ?o))))
```

Gatunek nie jest wybierany na wejściu — wynika z tego, które filmy zbiorą
najwięcej punktów.

### 4.3. Punktowanie cech

Punkt dodatni za dopasowaną cechę:

```clips
(defrule score-format-toons
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect format) (value toons))
   (movie-feature (id ?id) (aspect format) (value toons))
   (not (score-applied (id ?id) (aspect format)))
   =>
   (assert (score-applied (id ?id) (aspect format)))
   (modify ?c (score (+ ?s 10))))
```

Punkt ujemny za niezgodność. Kara nie działa, jeśli wartość kandydata jest
jedną z wybranych — to obsługa wielokrotnego wyboru.

```clips
(defrule score-mismatch
   (declare (salience 790))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect ?a) (value ?v))
   (movie-feature (id ?id) (aspect ?a) (value ?w))
   (test (neq ?v ?w))
   (not (preference (aspect ?a) (value ?w)))
   (not (score-applied (id ?id) (aspect ?a)))
   =>
   (assert (score-applied (id ?id) (aspect ?a)))
   (modify ?c (score (- ?s 20))))
```

Reguła `score-format-toons` pasuje do **wszystkich** filmów mających cechę
`format=toons`, a nie tylko do jednej ścieżki. To właśnie daje wielu kandydatom
konkurować jednocześnie.

### 4.4. Deklaratywny wybór pytania

Zamiast funkcji `best-question` generator tworzy po jednej regule na pytanie.
Reguła sprawdza, czy istnieje dwóch kandydatów z różnymi wartościami danego
atrybutu. Priorytet (salience) wynika z liczby filmów mających ten atrybut.

```clips
(defrule ask-likes-anthologies
   (declare (salience 20))
   (question (qid likes-anthologies) (attribute likes-anthologies))
   (not (answer (attribute likes-anthologies)))
   (not (skip (attribute likes-anthologies)))
   (not (asked (qid likes-anthologies)))
   (not (ask))
   (not (result))
   (not (stop))
   (candidate (id ?a) (score ?sa))
   (candidate (id ?b) (score ?sb))
   (test (neq ?a ?b))
   (test (>= ?sa 0))
   (test (>= ?sb 0))
   (movie-feature (id ?a) (aspect likes-anthologies) (value ?va))
   (movie-feature (id ?b) (aspect likes-anthologies) (value ?vb))
   (test (neq ?va ?vb))
   =>
   (assert (asked (qid likes-anthologies)))
   (assert (ask (qid likes-anthologies) (priority 20))))
```

Jeśli kilka reguł pasuje, CLIPS wybiera tę z najwyższym salience. Wszystkie
reguły mają `(not (ask))`, więc powstaje tylko jedno pytanie naraz. Nie ma
pętli ani `if` — decyduje dopasowanie wzorców i agenda.

### 4.5. Ranking deklaratywny

Ranking nie używa funkcji `best-candidate`. Reguła wybiera kandydata, dla
którego **nie istnieje** lepszy kandydat. Przy remisie wygrywa niższy numer
porządkowy.

```clips
(defrule select-best-candidate
   (declare (salience -100))
   (not (result))
   (not (ask))
   (candidate (id ?id) (score ?s) (order ?o))
   (test (> ?s 0))
   (not (candidate (id ?other) (score ?higher&:(> ?higher ?s))))
   (not (candidate (id ?tie) (score ?s) (order ?to&:(< ?to ?o))))
   (movie (id ?id) (genre ?g))
   =>
   (assert (result (id ?id)
                   (genre ?g)
                   (score ?s)
                   (explanation "Najlepsze dopasowanie profilu cech"))))
```

Warunki `not` są w pełni deklaratywne: „nie ma kandydata z wyższym score”
oraz „nie ma kandydata z tym samym score i niższym numerem”. Ranking czeka,
aż nie ma aktywnego pytania — albo aż użytkownik ustawi `(stop ...)`.

### 4.6. Polityka priorytetów (salience)

Salience to priorytet aktywacji reguły na agendzie CLIPS. Warunki LHS decydują,
czy reguła jest w ogóle aktywna; salience decyduje, która z aktywnych reguł
odpali się pierwsza. Domyślna wartość to 0, większa liczba oznacza wyższy
priorytet.

| Salience | Reguły | Uzasadnienie |
|---:|---|---|
| 1000 | `preference-from-answer` | najpierw powstają preferencje, bo scoring czyta właśnie je |
| 900 | `clear-ask`, `clear-skip-ask` | po odpowiedzi lub „Nic” usuwamy wiszące pytanie |
| 800 | `score-*` | dopasowania cech po preferencjach |
| 790 | `score-mismatch` | kary po dopasowaniach; nie mogą wyprzedzić `score-*` |
| 700 | `base-candidates` | start sesji: utwórz 44 kandydatów przed pytaniami |
| 1–20 | `ask-*` | pytania po aktualizacji scoringu; salience = liczba filmów z atrybutem |
| −100 | `select-best-candidate` | ranking dopiero, gdy nie ma aktywnego `ask` |
| −110 | `infer-result-genre` | wniosek o gatunku po powstaniu `result` |

Zasady:

- Salience nie zastępuje warunków. Reguła z salience 1000 i tak nie odpali,
  jeśli nie pasuje do faktów.
- Kolejność warstw wynika z zależności danych, a nie z sekwencji „krok 1,
  krok 2” wpisanej w kod.
- Priorytet pytań (`1–20`) jest stały i wynika z liczby filmów mających dany
  atrybut. To świadomy kompromis: nie liczymy entropii w funkcji, tylko
  używamy deklaratywnego priorytetu.
- Przy równym salience CLIPS stosuje własną strategię rozstrzygania konfliktów.
  Nie opieramy poprawności na kolejności reguł; wszystkie reguły pytające mają
  `(not (ask))`, więc powstaje tylko jedno pytanie naraz.
- Salience jest deklaratywne, ale można nim łatwo udawać imperacyjny algorytm.
  Dlatego używamy go tylko do rozdzielenia warstw, a nie do wymuszania konkretnej
  ścieżki odpowiedzi.

`CLIPS.pdf` opisuje agendę i aktywację reguł (str. 10–12), a w spisie treści
wymienia „Priorytety reguł” (str. 22), ale nie podaje konkretnych wartości ani
polityki priorytetów. Powyższa tabela jest więc **naszą decyzją projektową**,
dopasowaną do wymagań z PDF.

### 4.7. Wcześniejsze zakończenie

GUI może zakończyć dialog przed przejściem wszystkich pytań:

1. usuwa fakt `ask`,
2. dodaje `(stop (reason user))`,
3. uruchamia `(run)`.

Reguły `ask-*` są zablokowane przez `(not (stop))`, więc ranking wybiera
najlepszego kandydata na podstawie dotychczasowych odpowiedzi.

## 5. Przebieg dialogu

1. Start: `(reset)` i `(run)`.
2. Reguła kandydatów bazowych tworzy 44 filmy z score 0.
3. GUI pobiera `ask`, wyświetla pytanie i opcje z `question_catalog.json`.
4. Każda odpowiedź (jedna lub wiele) tworzy preferencje; reguły dopasowania i niezgodności zmieniają score kandydatów.
5. Reguły `ask-*` wybierają pytanie, które różnicuje aktualnych kandydatów.
6. GUI dodaje `(answer ...)`, usuwa `ask` i uruchamia `(run)`.
7. Gdy pytania przestają różnicować kandydatów albo użytkownik kliknie „Zakończ”, ranking tworzy `result`.
8. `infer-result-genre` wnioskuje gatunek na podstawie wybranego filmu.
9. GUI wyświetla rekomendację, gatunek, score i wyjaśnienie.
10. „Zacznij od nowa” wykonuje `(reset)`.

Ważne: GUI nie zna kolejności pytań. Pyta CLIPS „co teraz?” przez fakt `ask`.
Kolejność wynika z aktualnych kandydatów i ich cech, a nie ze ścieżki w JSON-ie.
Nie ma pytania o gatunek — system sam dochodzi do gatunku przez scoring.

## 6. Zamiana JSON na profile i reguły

Generator `tools/generate_clips.py`:

1. wczytuje cztery JSON-y,
2. nadaje pytaniom unikalne identyfikatory oparte na ścieżce,
3. dla każdego liścia tworzy profil filmu: zbiór par `(atrybut, wartość)`,
4. generuje `clips/generated/knowledge.clp` z 30 faktami `question`, 44 faktami `movie` i 170 faktami `movie-feature`,
5. generuje `clips/generated/scoring.clp`:
   - 1 regułę kandydatów bazowych,
   - 65 reguł dopasowania unikalnych par cech,
   - 1 regułę kary za niezgodność,
6. generuje `clips/generated/questions.clp` z 30 deklaratywnymi regułami pytań,
7. generuje `data/questions.json`, `data/question_catalog.json`, `data/movies.json` (z profilami) i `data/paths.json`.

Przykładowe mapowanie:

```text
JSON: liść "The Tick"
Profil: fantasy-setting=urban, likes-superheroes=yep, format=toons
```

```text
CLIPS: (movie (id the-tick) (genre fantasy))
       (movie-feature (id the-tick) (aspect format) (value toons))
```

Reguła `score-format-toons` pasuje do wszystkich filmów z cechą `format=toons`,
nie tylko do The Tick. To jest kluczowa różnica względem wersji 1:1.

## 7. GUI w Pythonie

Rekomendowany podział:

```text
src/
├── main.py
├── app/
│   ├── clips_service.py
│   ├── json_loader.py
│   └── models.py
└── ui/
    ├── main_window.py
    ├── question_view.py
    └── result_view.py
```

`ClipsService`:

- tworzy `clipspy.Environment()`,
- ładuje `clips/templates.clp`, `clips/core.clp`, `clips/generated/knowledge.clp`, `clips/generated/scoring.clp`, `clips/generated/questions.clp`,
- wykonuje `reset` i `run`,
- odnajduje fakt `ask` i odczytuje jego sloty,
- dodaje `answer`, usuwa `ask`,
- ponownie uruchamia `run`,
- odczytuje `result` (id, score, explanation),
- `finish_early()` dodaje `(stop (reason user))`, usuwa `ask` i uruchamia ranking.

GUI w Tkinterze:

- `ttk.Label` z pytaniem,
- `ttk.Radiobutton` w `StringVar` dla 2–4 opcji,
- `ttk.Checkbutton` dla każdej opcji — można wybrać wiele odpowiedzi,
- `ttk.Button` „Dalej”, „Nic / nieistotne”, „Zakończ i pokaż rekomendację”, „Zacznij od nowa”,
- przełącznik podglądu: „Pamięć robocza” / „Scoring”,
- motyw Catppuccin Latte: pastelowe tło, fioletowe akcenty, różowy pasek i koci motyw,
- `ResultView` — tytuł, wywnioskowany gatunek, score, wyjaśnienie, restart,
- `StatusView` — fakty CLIPS albo kandydaci posortowani po score.

Alternatywnie PySide6, jeśli zależy nam na ładniejszym interfejsie. Teksty pytań i etykiety opcji pochodzą z `question_catalog.json`, nie z kodu GUI.

## 8. Struktura katalogów

```text
Clips-Project/
├── CLIPS.pdf
├── fantasy.json
├── horror.json
├── scifi.json
├── slipstream.json
├── PROJECT_DESIGN.md
├── README.md
├── requirements.txt
├── instaluj.cmd
├── uruchom.cmd
├── generuj.cmd
├── testuj.cmd
├── clips/
│   ├── main.clp
│   ├── templates.clp
│   ├── core.clp
│   └── generated/
│       ├── knowledge.clp
│       ├── scoring.clp
│       └── questions.clp
├── data/
│   ├── questions.json
│   ├── question_catalog.json
│   ├── movies.json
│   └── paths.json
├── src/
│   ├── main.py
│   ├── app/
│   └── ui/
├── tools/
│   └── generate_clips.py
└── tests/
```

`requirements.txt` zawiera co najmniej `clipspy` (np. `clipspy==1.0.6`) oraz opcjonalnie `PySide6`, jeśli wybierzemy tę bibliotekę GUI.

## 9. Skrypty uruchomieniowe

`instaluj.cmd`:

```bat
@echo off
python -m pip install -r requirements.txt
```

`uruchom.cmd`:

```bat
@echo off
python src\main.py
```

Wariant Java + CLIPSJNI pozostaje możliwy, ale nie jest potrzebny. Przy Pythonie nie ma etapu kompilacji; wystarczy instalacja zależności i uruchomienie.

## 10. Zgodność z wymaganiami PDF

| Wymaganie | Jak spełniamy |
|---|---|
| Modularność i separacja | GUI Python, CLIPS, dane JSON i generator są osobnymi warstwami. |
| Ok. 100 reguł | 102 reguły produkcji. |
| Ograniczone fakty sterujące | Tylko `ask`, `asked`, `stop`; brak `current` wymuszającego jedną ścieżkę. |
| Kontekst w dialogu | Pytania wybierane dynamicznie na podstawie kandydatów i brakujących cech. |
| Spójność danych | Wspólne `questions.json`/`question_catalog.json`/`movies.json`/`paths.json`, wartości symboliczne, kanoniczne ID pytań. |
| Konkluzje nie są statyczne | Kandydaci i wynik powstają w regułach; brak tabeli `recommendation`. |
| GUI + osadzony CLIPS | Aplikacja desktopowa (Tkinter lub PySide6) + `clipspy`; wariant Java + CLIPSJNI opcjonalny. |
| Forma wyboru odpowiedzi | Radio buttons / checkboxy, bez dropdownów dla 2–4 opcji. |
| Konsola stanu (opcjonalnie) | `StatusView` lub `(watch facts)` / `(watch rules)`. |
| Skrypty i biblioteki | `instaluj.cmd`, `uruchom.cmd`, `generuj.cmd`, `testuj.cmd`, `requirements.txt`. |
| Lista tematów | Potwierdzona przez prowadzącego — temat filmowy jest dopuszczony. |

## 11. Plan testów

Testy automatyczne:

1. Wszystkie 44 profile filmów z `paths.json` — pełne odpowiedzi dają właściwy tytuł.
2. Częściowa odpowiedź — wcześniejsze zakończenie daje kandydata z score > 0.
3. Restart sesji.
4. Liczba reguł ≥ 100.

Kontrole:

- brak faktów `recommendation` w bazie wiedzy,
- brak pętli wnioskowania,
- pytania nie powtarzają się,
- `result` powstaje tylko przez regułę,
- GUI nie zawiera tekstów pytań,
- dynamiczny dialog nie musi pytać w kolejności ze wykresu.

## 12. Ryzyka i decyzje do podjęcia

1. **Wagi punktacji** — obecnie dopasowanie +10, niezgodność −20. Można je dostroić, jeśli wyniki mają lepiej odwzorowywać wykres; testy 44/44 przechodzą.
2. **`clipspy` i wersja Pythona** — sprawdzone na Pythonie 3.11; wheels są dostępne.
3. **Zakres GUI** — Tkinter (minimalny, wbudowany) czy PySide6 (ładniejszy, dodatkowa zależność).
4. **Język** — identyfikatory CLIPS po angielsku, komunikaty GUI po polsku.
5. **Synchronizacja danych** — `question_catalog.json`/`movies.json` muszą być generowane z tych samych JSON-ów co reguły CLIPS.

## 13. Kolejne kroki

1. Potwierdzić temat i wymagania prowadzącego — zrobione, temat i język zatwierdzone.
2. Baza wiedzy CLIPS — zrobiona, deklaratywna (bez `deffunction`).
3. Generator JSON -> CLIPS — zrobiony (`tools/generate_clips.py`).
4. Baza wiedzy 102 reguły — zrobiona, deklaratywna.
5. GUI Python + `clipspy` — zrobione.
6. Testy i skrypty — zrobione.
7. Możliwe rozszerzenia: opcja „nie wiem”, wagi cech, próg pewności, ranking top-3.
