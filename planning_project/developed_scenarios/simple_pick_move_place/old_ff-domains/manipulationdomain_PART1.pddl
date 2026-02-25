(define (domain manipulation)

  (:requirements
    :typing
    :conditional-effects
  )

  (:types
    robot
    obstacle
    location
  )

  (:predicates
    ;; robot
    (at ?r - robot ?l - location)
    (handEmpty ?r - robot)
    (holding ?r - robot ?o - obstacle)

    ;; objects
    (in ?o - obstacle ?l - location)

    ;; ordering / dependency
    (blocked ?o - obstacle)
    (unblocks ?o1 - obstacle ?o2 - obstacle)
    (unlock-location ?o - obstacle ?l - location)

    ;; TOPOLOGY (NEW)
    (connected ?from - location ?to - location)
  )

  ;; MOVE  (NOW TOPOLOGY-AWARE)
  (:action move
    :parameters (?r - robot ?from - location ?to - location)
    :precondition
      (and
        (at ?r ?from)
        (connected ?from ?to)
      )
    :effect
      (and
        (not (at ?r ?from))
        (at ?r ?to)
      )
  )

  ;; PICK
  (:action pick
    :parameters (?r - robot ?o - obstacle ?l - location)
    :precondition
      (and
        (handEmpty ?r)
        (at ?r ?l)
        (in ?o ?l)
        (not (blocked ?o))
      )
    :effect
      (and
        (holding ?r ?o)
        (not (handEmpty ?r))
        (not (in ?o ?l))
      )
  )

  ;; --------------------------------------------------
  ;; PLACE
  ;; --------------------------------------------------
  (:action place
    :parameters (?r - robot ?o - obstacle ?l - location ?other - obstacle)
    :precondition
      (and
        (holding ?r ?o)
        (at ?r ?l)
        (not (= ?o ?other))
      )
    :effect
      (and
        (handEmpty ?r)
        (in ?o ?l)
        (not (holding ?r ?o))

        (when
          (and
            (unblocks ?o ?other)
            (unlock-location ?o ?l)
          )
          (not (blocked ?other))
        )
      )
  )

)
