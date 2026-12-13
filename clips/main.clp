; Główny plik bazy wiedzy — skrypt wsadowy dla konsoli CLIPS.
; W konsoli CLIPS uruchomić z katalogu głównego projektu:
;   (batch* "clips/main.clp")
;
; Aplikacja Python ładuje poszczególne pliki bezpośrednio przez clipspy.

(load "clips/templates.clp")
(load "clips/core.clp")
(load "clips/generated/knowledge.clp")
(load "clips/generated/scoring.clp")
(load "clips/generated/questions.clp")
