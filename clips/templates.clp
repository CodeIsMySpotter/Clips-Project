; Szablony faktów używane przez całą bazę wiedzy.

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

(deftemplate phase
   (slot name))
