(define (domain manipulation_clean)

  (:requirements :strips :typing :adl :equality)
  (:types
    robot location object surface
  )

  (:predicates
    ;; Robot / object state
    (at ?r - robot ?l - location)
    (in ?o - object ?l - location)
    (handEmpty ?r - robot)
    (holding ?r - robot ?o - object)

    ;; “behind counter” locations (to require return)
    (behindCounter ?l - location)

    ;; Ordering constraint for your mug scenario
    (mustPlaceMug2)

    ;; Cleaning task predicates
    (needsCleaning ?s - surface)
    (clean ?s - surface)

    ;; Link a surface to a location (table or barfront desk has a base pose location)
    (surfaceAt ?s - surface ?l - location)
  )

  ;; ----------------------------
  ;; MOVE
  ;; ----------------------------
  (:action move
    :parameters (?r - robot ?from - location ?to - location)
    :precondition (and
      (at ?r ?from)

      ;; still forbid going to counterA while holding something
      (or (not (= ?to counterA)) (handEmpty ?r))
      (or (not (= ?to counterA)) (handEmpty ?r))
      ;; NEW: restrict going behind the counter
      (or
        (not (BEHINDCOUNTER ?to))               ; normal locations OK
        (and (handEmpty ?r) (in napkin ?to))    ; go behind only to pick napkin
        (holding ?r napkin)                     ; or to return/place napkin
      )
    )
    :effect (and
      (not (at ?r ?from))
      (at ?r ?to)
    )
  )

  ;; ----------------------------
  ;; PICK
  ;; ----------------------------
  (:action pick
    :parameters (?r - robot ?o - object ?l - location)
    :precondition (and
      (at ?r ?l)
      (in ?o ?l)
      (handEmpty ?r)
    )
    :effect (and
      (holding ?r ?o)
      (not (handEmpty ?r))
    )
  )

  ;; ----------------------------
  ;; PLACE
  ;; ----------------------------
  (:action place
    :parameters (?r - robot ?o - object ?l - location)
    :precondition (and
      (holding ?r ?o)
      (at ?r ?l)
      ;; forbid placing anything at counterE/B/C
      (not (= ?l counterE))
      (not (= ?l counterC))
      (not (= ?l counterB))
      (not (= ?l counterT))
      (not (= ?l counterA))
    )
    :effect (and
      (not (holding ?r ?o))
      (handEmpty ?r)
      (in ?o ?l)

      ;; Unlock mug1 only when placing mug2 at counterB
      (when (and (= ?o mug2)
                (= ?l counterB))
            (not (mustPlaceMug2)))
    )
  )

  

  ;; ----------------------------
  ;; WIPE / CLEAN 
  ;; ----------------------------
  (:action wipe
    :parameters (?r - robot ?nap - object ?s - surface ?l - location)
    :precondition (and
      (holding ?r ?nap)
      (surfaceAt ?s ?l)
      (at ?r ?l)
      (needsCleaning ?s)
    )
    :effect (and
      (clean ?s)
      (not (needsCleaning ?s))
    )
  )

)
