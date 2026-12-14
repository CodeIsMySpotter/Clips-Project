; Reguły punktowania.

; Kandydaci bazowi.
(defrule base-candidates
   (declare (salience 700))
   (phase (name start))
   (movie (id ?id) (order ?o))
   (not (candidate (id ?id)))
   =>
   (assert (candidate (id ?id) (score 0) (order ?o))))

; Dopasowanie cechy: age-group=over-16.
(defrule score-age-group-over-16
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect age-group) (value over-16))
   (movie-feature (id ?id) (aspect age-group) (value over-16))
   (not (score-applied (id ?id) (aspect age-group)))
   =>
   (assert (score-applied (id ?id) (aspect age-group)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: age-group=under-16.
(defrule score-age-group-under-16
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect age-group) (value under-16))
   (movie-feature (id ?id) (aspect age-group) (value under-16))
   (not (score-applied (id ?id) (aspect age-group)))
   =>
   (assert (score-applied (id ?id) (aspect age-group)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: alien-attitude=friends.
(defrule score-alien-attitude-friends
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect alien-attitude) (value friends))
   (movie-feature (id ?id) (aspect alien-attitude) (value friends))
   (not (score-applied (id ?id) (aspect alien-attitude)))
   =>
   (assert (score-applied (id ?id) (aspect alien-attitude)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: alien-attitude=invaders.
(defrule score-alien-attitude-invaders
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect alien-attitude) (value invaders))
   (movie-feature (id ?id) (aspect alien-attitude) (value invaders))
   (not (score-applied (id ?id) (aspect alien-attitude)))
   =>
   (assert (score-applied (id ?id) (aspect alien-attitude)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: anthology-style=gory.
(defrule score-anthology-style-gory
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect anthology-style) (value gory))
   (movie-feature (id ?id) (aspect anthology-style) (value gory))
   (not (score-applied (id ?id) (aspect anthology-style)))
   =>
   (assert (score-applied (id ?id) (aspect anthology-style)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: anthology-style=psycho.
(defrule score-anthology-style-psycho
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect anthology-style) (value psycho))
   (movie-feature (id ?id) (aspect anthology-style) (value psycho))
   (not (score-applied (id ?id) (aspect anthology-style)))
   =>
   (assert (score-applied (id ?id) (aspect anthology-style)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: character-preference=dudes.
(defrule score-character-preference-dudes
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect character-preference) (value dudes))
   (movie-feature (id ?id) (aspect character-preference) (value dudes))
   (not (score-applied (id ?id) (aspect character-preference)))
   =>
   (assert (score-applied (id ?id) (aspect character-preference)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: character-preference=ladies.
(defrule score-character-preference-ladies
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect character-preference) (value ladies))
   (movie-feature (id ?id) (aspect character-preference) (value ladies))
   (not (score-applied (id ?id) (aspect character-preference)))
   =>
   (assert (score-applied (id ?id) (aspect character-preference)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: content-rating=nsfw.
(defrule score-content-rating-nsfw
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect content-rating) (value nsfw))
   (movie-feature (id ?id) (aspect content-rating) (value nsfw))
   (not (score-applied (id ?id) (aspect content-rating)))
   =>
   (assert (score-applied (id ?id) (aspect content-rating)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: content-rating=sfw.
(defrule score-content-rating-sfw
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect content-rating) (value sfw))
   (movie-feature (id ?id) (aspect content-rating) (value sfw))
   (not (score-applied (id ?id) (aspect content-rating)))
   =>
   (assert (score-applied (id ?id) (aspect content-rating)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: creator-preference=cameron.
(defrule score-creator-preference-cameron
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect creator-preference) (value cameron))
   (movie-feature (id ?id) (aspect creator-preference) (value cameron))
   (not (score-applied (id ?id) (aspect creator-preference)))
   =>
   (assert (score-applied (id ?id) (aspect creator-preference)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: creator-preference=whedon.
(defrule score-creator-preference-whedon
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect creator-preference) (value whedon))
   (movie-feature (id ?id) (aspect creator-preference) (value whedon))
   (not (score-applied (id ?id) (aspect creator-preference)))
   =>
   (assert (score-applied (id ?id) (aspect creator-preference)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: era=classic.
(defrule score-era-classic
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect era) (value classic))
   (movie-feature (id ?id) (aspect era) (value classic))
   (not (score-applied (id ?id) (aspect era)))
   =>
   (assert (score-applied (id ?id) (aspect era)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: era=modern.
(defrule score-era-modern
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect era) (value modern))
   (movie-feature (id ?id) (aspect era) (value modern))
   (not (score-applied (id ?id) (aspect era)))
   =>
   (assert (score-applied (id ?id) (aspect era)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: fantasy-setting=period.
(defrule score-fantasy-setting-period
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect fantasy-setting) (value period))
   (movie-feature (id ?id) (aspect fantasy-setting) (value period))
   (not (score-applied (id ?id) (aspect fantasy-setting)))
   =>
   (assert (score-applied (id ?id) (aspect fantasy-setting)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: fantasy-setting=urban.
(defrule score-fantasy-setting-urban
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect fantasy-setting) (value urban))
   (movie-feature (id ?id) (aspect fantasy-setting) (value urban))
   (not (score-applied (id ?id) (aspect fantasy-setting)))
   =>
   (assert (score-applied (id ?id) (aspect fantasy-setting)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: format=live.
(defrule score-format-live
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect format) (value live))
   (movie-feature (id ?id) (aspect format) (value live))
   (not (score-applied (id ?id) (aspect format)))
   =>
   (assert (score-applied (id ?id) (aspect format)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: format=toons.
(defrule score-format-toons
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect format) (value toons))
   (movie-feature (id ?id) (aspect format) (value toons))
   (not (score-applied (id ?id) (aspect format)))
   =>
   (assert (score-applied (id ?id) (aspect format)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: has-gameboy=nope.
(defrule score-has-gameboy-nope
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect has-gameboy) (value nope))
   (movie-feature (id ?id) (aspect has-gameboy) (value nope))
   (not (score-applied (id ?id) (aspect has-gameboy)))
   =>
   (assert (score-applied (id ?id) (aspect has-gameboy)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: has-gameboy=yep.
(defrule score-has-gameboy-yep
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect has-gameboy) (value yep))
   (movie-feature (id ?id) (aspect has-gameboy) (value yep))
   (not (score-applied (id ?id) (aspect has-gameboy)))
   =>
   (assert (score-applied (id ?id) (aspect has-gameboy)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: horror-theme=neither.
(defrule score-horror-theme-neither
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect horror-theme) (value neither))
   (movie-feature (id ?id) (aspect horror-theme) (value neither))
   (not (score-applied (id ?id) (aspect horror-theme)))
   =>
   (assert (score-applied (id ?id) (aspect horror-theme)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: horror-theme=vampires.
(defrule score-horror-theme-vampires
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect horror-theme) (value vampires))
   (movie-feature (id ?id) (aspect horror-theme) (value vampires))
   (not (score-applied (id ?id) (aspect horror-theme)))
   =>
   (assert (score-applied (id ?id) (aspect horror-theme)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: horror-theme=zombies.
(defrule score-horror-theme-zombies
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect horror-theme) (value zombies))
   (movie-feature (id ?id) (aspect horror-theme) (value zombies))
   (not (score-applied (id ?id) (aspect horror-theme)))
   =>
   (assert (score-applied (id ?id) (aspect horror-theme)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: is-comedy=nope.
(defrule score-is-comedy-nope
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect is-comedy) (value nope))
   (movie-feature (id ?id) (aspect is-comedy) (value nope))
   (not (score-applied (id ?id) (aspect is-comedy)))
   =>
   (assert (score-applied (id ?id) (aspect is-comedy)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: is-comedy=yep.
(defrule score-is-comedy-yep
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect is-comedy) (value yep))
   (movie-feature (id ?id) (aspect is-comedy) (value yep))
   (not (score-applied (id ?id) (aspect is-comedy)))
   =>
   (assert (score-applied (id ?id) (aspect is-comedy)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: is-trekkie=nope.
(defrule score-is-trekkie-nope
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect is-trekkie) (value nope))
   (movie-feature (id ?id) (aspect is-trekkie) (value nope))
   (not (score-applied (id ?id) (aspect is-trekkie)))
   =>
   (assert (score-applied (id ?id) (aspect is-trekkie)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: is-trekkie=seen-all.
(defrule score-is-trekkie-seen-all
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect is-trekkie) (value seen-all))
   (movie-feature (id ?id) (aspect is-trekkie) (value seen-all))
   (not (score-applied (id ?id) (aspect is-trekkie)))
   =>
   (assert (score-applied (id ?id) (aspect is-trekkie)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: is-trekkie=yep.
(defrule score-is-trekkie-yep
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect is-trekkie) (value yep))
   (movie-feature (id ?id) (aspect is-trekkie) (value yep))
   (not (score-applied (id ?id) (aspect is-trekkie)))
   =>
   (assert (score-applied (id ?id) (aspect is-trekkie)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: likes-anthologies=nope.
(defrule score-likes-anthologies-nope
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect likes-anthologies) (value nope))
   (movie-feature (id ?id) (aspect likes-anthologies) (value nope))
   (not (score-applied (id ?id) (aspect likes-anthologies)))
   =>
   (assert (score-applied (id ?id) (aspect likes-anthologies)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: likes-anthologies=yep.
(defrule score-likes-anthologies-yep
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect likes-anthologies) (value yep))
   (movie-feature (id ?id) (aspect likes-anthologies) (value yep))
   (not (score-applied (id ?id) (aspect likes-anthologies)))
   =>
   (assert (score-applied (id ?id) (aspect likes-anthologies)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: likes-gateways=nope.
(defrule score-likes-gateways-nope
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect likes-gateways) (value nope))
   (movie-feature (id ?id) (aspect likes-gateways) (value nope))
   (not (score-applied (id ?id) (aspect likes-gateways)))
   =>
   (assert (score-applied (id ?id) (aspect likes-gateways)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: likes-gateways=yep.
(defrule score-likes-gateways-yep
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect likes-gateways) (value yep))
   (movie-feature (id ?id) (aspect likes-gateways) (value yep))
   (not (score-applied (id ?id) (aspect likes-gateways)))
   =>
   (assert (score-applied (id ?id) (aspect likes-gateways)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: likes-mythology=nope.
(defrule score-likes-mythology-nope
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect likes-mythology) (value nope))
   (movie-feature (id ?id) (aspect likes-mythology) (value nope))
   (not (score-applied (id ?id) (aspect likes-mythology)))
   =>
   (assert (score-applied (id ?id) (aspect likes-mythology)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: likes-mythology=yep.
(defrule score-likes-mythology-yep
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect likes-mythology) (value yep))
   (movie-feature (id ?id) (aspect likes-mythology) (value yep))
   (not (score-applied (id ?id) (aspect likes-mythology)))
   =>
   (assert (score-applied (id ?id) (aspect likes-mythology)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: likes-nudity=nope.
(defrule score-likes-nudity-nope
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect likes-nudity) (value nope))
   (movie-feature (id ?id) (aspect likes-nudity) (value nope))
   (not (score-applied (id ?id) (aspect likes-nudity)))
   =>
   (assert (score-applied (id ?id) (aspect likes-nudity)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: likes-nudity=yep.
(defrule score-likes-nudity-yep
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect likes-nudity) (value yep))
   (movie-feature (id ?id) (aspect likes-nudity) (value yep))
   (not (score-applied (id ?id) (aspect likes-nudity)))
   =>
   (assert (score-applied (id ?id) (aspect likes-nudity)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: likes-superheroes=nope.
(defrule score-likes-superheroes-nope
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect likes-superheroes) (value nope))
   (movie-feature (id ?id) (aspect likes-superheroes) (value nope))
   (not (score-applied (id ?id) (aspect likes-superheroes)))
   =>
   (assert (score-applied (id ?id) (aspect likes-superheroes)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: likes-superheroes=yep.
(defrule score-likes-superheroes-yep
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect likes-superheroes) (value yep))
   (movie-feature (id ?id) (aspect likes-superheroes) (value yep))
   (not (score-applied (id ?id) (aspect likes-superheroes)))
   =>
   (assert (score-applied (id ?id) (aspect likes-superheroes)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: likes-westerns=nope.
(defrule score-likes-westerns-nope
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect likes-westerns) (value nope))
   (movie-feature (id ?id) (aspect likes-westerns) (value nope))
   (not (score-applied (id ?id) (aspect likes-westerns)))
   =>
   (assert (score-applied (id ?id) (aspect likes-westerns)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: likes-westerns=yep.
(defrule score-likes-westerns-yep
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect likes-westerns) (value yep))
   (movie-feature (id ?id) (aspect likes-westerns) (value yep))
   (not (score-applied (id ?id) (aspect likes-westerns)))
   =>
   (assert (score-applied (id ?id) (aspect likes-westerns)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: ok-with-letdown=nope.
(defrule score-ok-with-letdown-nope
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect ok-with-letdown) (value nope))
   (movie-feature (id ?id) (aspect ok-with-letdown) (value nope))
   (not (score-applied (id ?id) (aspect ok-with-letdown)))
   =>
   (assert (score-applied (id ?id) (aspect ok-with-letdown)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: ok-with-letdown=yep.
(defrule score-ok-with-letdown-yep
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect ok-with-letdown) (value yep))
   (movie-feature (id ?id) (aspect ok-with-letdown) (value yep))
   (not (score-applied (id ?id) (aspect ok-with-letdown)))
   =>
   (assert (score-applied (id ?id) (aspect ok-with-letdown)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: origin=uk.
(defrule score-origin-uk
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect origin) (value uk))
   (movie-feature (id ?id) (aspect origin) (value uk))
   (not (score-applied (id ?id) (aspect origin)))
   =>
   (assert (score-applied (id ?id) (aspect origin)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: origin=usa.
(defrule score-origin-usa
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect origin) (value usa))
   (movie-feature (id ?id) (aspect origin) (value usa))
   (not (score-applied (id ?id) (aspect origin)))
   =>
   (assert (score-applied (id ?id) (aspect origin)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: period-theme=legends.
(defrule score-period-theme-legends
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect period-theme) (value legends))
   (movie-feature (id ?id) (aspect period-theme) (value legends))
   (not (score-applied (id ?id) (aspect period-theme)))
   =>
   (assert (score-applied (id ?id) (aspect period-theme)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: period-theme=myths.
(defrule score-period-theme-myths
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect period-theme) (value myths))
   (movie-feature (id ?id) (aspect period-theme) (value myths))
   (not (score-applied (id ?id) (aspect period-theme)))
   =>
   (assert (score-applied (id ?id) (aspect period-theme)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: punk-subgenre=biopunk.
(defrule score-punk-subgenre-biopunk
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect punk-subgenre) (value biopunk))
   (movie-feature (id ?id) (aspect punk-subgenre) (value biopunk))
   (not (score-applied (id ?id) (aspect punk-subgenre)))
   =>
   (assert (score-applied (id ?id) (aspect punk-subgenre)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: punk-subgenre=steampunk.
(defrule score-punk-subgenre-steampunk
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect punk-subgenre) (value steampunk))
   (movie-feature (id ?id) (aspect punk-subgenre) (value steampunk))
   (not (score-applied (id ?id) (aspect punk-subgenre)))
   =>
   (assert (score-applied (id ?id) (aspect punk-subgenre)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: scifi-setting=home.
(defrule score-scifi-setting-home
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect scifi-setting) (value home))
   (movie-feature (id ?id) (aspect scifi-setting) (value home))
   (not (score-applied (id ?id) (aspect scifi-setting)))
   =>
   (assert (score-applied (id ?id) (aspect scifi-setting)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: scifi-setting=stars.
(defrule score-scifi-setting-stars
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect scifi-setting) (value stars))
   (movie-feature (id ?id) (aspect scifi-setting) (value stars))
   (not (score-applied (id ?id) (aspect scifi-setting)))
   =>
   (assert (score-applied (id ?id) (aspect scifi-setting)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: scott-bakula-opinion=im-a-fan.
(defrule score-scott-bakula-opinion-im-a-fan
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect scott-bakula-opinion) (value im-a-fan))
   (movie-feature (id ?id) (aspect scott-bakula-opinion) (value im-a-fan))
   (not (score-applied (id ?id) (aspect scott-bakula-opinion)))
   =>
   (assert (score-applied (id ?id) (aspect scott-bakula-opinion)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: scott-bakula-opinion=who.
(defrule score-scott-bakula-opinion-who
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect scott-bakula-opinion) (value who))
   (movie-feature (id ?id) (aspect scott-bakula-opinion) (value who))
   (not (score-applied (id ?id) (aspect scott-bakula-opinion)))
   =>
   (assert (score-applied (id ?id) (aspect scott-bakula-opinion)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: seen-buffy=nope.
(defrule score-seen-buffy-nope
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect seen-buffy) (value nope))
   (movie-feature (id ?id) (aspect seen-buffy) (value nope))
   (not (score-applied (id ?id) (aspect seen-buffy)))
   =>
   (assert (score-applied (id ?id) (aspect seen-buffy)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: seen-buffy=yep.
(defrule score-seen-buffy-yep
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect seen-buffy) (value yep))
   (movie-feature (id ?id) (aspect seen-buffy) (value yep))
   (not (score-applied (id ?id) (aspect seen-buffy)))
   =>
   (assert (score-applied (id ?id) (aspect seen-buffy)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: seen-x-files=hated-it.
(defrule score-seen-x-files-hated-it
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect seen-x-files) (value hated-it))
   (movie-feature (id ?id) (aspect seen-x-files) (value hated-it))
   (not (score-applied (id ?id) (aspect seen-x-files)))
   =>
   (assert (score-applied (id ?id) (aspect seen-x-files)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: seen-x-files=nope.
(defrule score-seen-x-files-nope
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect seen-x-files) (value nope))
   (movie-feature (id ?id) (aspect seen-x-files) (value nope))
   (not (score-applied (id ?id) (aspect seen-x-files)))
   =>
   (assert (score-applied (id ?id) (aspect seen-x-files)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: seen-x-files=yep.
(defrule score-seen-x-files-yep
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect seen-x-files) (value yep))
   (movie-feature (id ?id) (aspect seen-x-files) (value yep))
   (not (score-applied (id ?id) (aspect seen-x-files)))
   =>
   (assert (score-applied (id ?id) (aspect seen-x-files)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: slipstream-style=action.
(defrule score-slipstream-style-action
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect slipstream-style) (value action))
   (movie-feature (id ?id) (aspect slipstream-style) (value action))
   (not (score-applied (id ?id) (aspect slipstream-style)))
   =>
   (assert (score-applied (id ?id) (aspect slipstream-style)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: slipstream-style=drama.
(defrule score-slipstream-style-drama
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect slipstream-style) (value drama))
   (movie-feature (id ?id) (aspect slipstream-style) (value drama))
   (not (score-applied (id ?id) (aspect slipstream-style)))
   =>
   (assert (score-applied (id ?id) (aspect slipstream-style)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: study-field=history.
(defrule score-study-field-history
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect study-field) (value history))
   (movie-feature (id ?id) (aspect study-field) (value history))
   (not (score-applied (id ?id) (aspect study-field)))
   =>
   (assert (score-applied (id ?id) (aspect study-field)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: study-field=poli-sci.
(defrule score-study-field-poli-sci
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect study-field) (value poli-sci))
   (movie-feature (id ?id) (aspect study-field) (value poli-sci))
   (not (score-applied (id ?id) (aspect study-field)))
   =>
   (assert (score-applied (id ?id) (aspect study-field)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: study-field=sociology.
(defrule score-study-field-sociology
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect study-field) (value sociology))
   (movie-feature (id ?id) (aspect study-field) (value sociology))
   (not (score-applied (id ?id) (aspect study-field)))
   =>
   (assert (score-applied (id ?id) (aspect study-field)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: study-field=womens-lib.
(defrule score-study-field-womens-lib
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect study-field) (value womens-lib))
   (movie-feature (id ?id) (aspect study-field) (value womens-lib))
   (not (score-applied (id ?id) (aspect study-field)))
   =>
   (assert (score-applied (id ?id) (aspect study-field)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: wil-wheaton=noooo.
(defrule score-wil-wheaton-noooo
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect wil-wheaton) (value noooo))
   (movie-feature (id ?id) (aspect wil-wheaton) (value noooo))
   (not (score-applied (id ?id) (aspect wil-wheaton)))
   =>
   (assert (score-applied (id ?id) (aspect wil-wheaton)))
   (modify ?c (score (+ ?s 10))))

; Dopasowanie cechy: wil-wheaton=woot.
(defrule score-wil-wheaton-woot
   (declare (salience 800))
   ?c <- (candidate (id ?id) (score ?s))
   (preference (aspect wil-wheaton) (value woot))
   (movie-feature (id ?id) (aspect wil-wheaton) (value woot))
   (not (score-applied (id ?id) (aspect wil-wheaton)))
   =>
   (assert (score-applied (id ?id) (aspect wil-wheaton)))
   (modify ?c (score (+ ?s 10))))

; Kara za niezgodność cechy.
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
