; Deklaratywne reguły wnioskowania. Bez deffunction, bez pętli, bez if.

; ------------------------------------------------------------------
; 1. Interpretacja odpowiedzi i obsługa dialogu
; ------------------------------------------------------------------

(defrule preference-from-answer
   (declare (salience 1000))
   (answer (attribute ?a) (value ?v))
   =>
   (assert (preference (aspect ?a) (value ?v))))

(defrule clear-ask
   (declare (salience 900))
   ?a <- (ask (qid ?q))
   (answer (qid ?q))
   =>
   (retract ?a))

(defrule clear-skip-ask
   (declare (salience 900))
   ?a <- (ask (qid ?q))
   (skip (qid ?q))
   =>
   (retract ?a))

; ------------------------------------------------------------------
; 2. Ranking: wybierz kandydata, dla którego nie istnieje lepszy.
;    Przy remisie decyduje niższy numer porządkowy filmu.
; ------------------------------------------------------------------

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

; ------------------------------------------------------------------
; 3. Wniosek pośredni: gatunek wynika z wybranego filmu.
; ------------------------------------------------------------------

(defrule infer-result-genre
   (declare (salience -110))
   (result (id ?id))
   (movie (id ?id) (genre ?g))
   (not (hypothesis (genre ?g)))
   =>
   (assert (hypothesis (genre ?g) (confidence 1.0))))
