(define (domain manipulation_coffee)

  (:requirements :strips :typing)

  (:types
    robot
    object
    region
  )

  (:predicates
    (filled ?m - object)
    (holding ?r - robot ?o - object)
    (handempty ?r - robot)
    (at ?r - robot ?reg - region)
    (at_obj ?o - object ?reg - region)
    (aligned_for_pour ?r - robot ?m - object)
    (has_coffee ?o - object)
  )


  ;; -------------------------
  ;; MOVE
  ;; -------------------------
  (:action move
    :parameters (?r - robot ?from - region ?to - region)
    :precondition
      (at ?r ?from)
    :effect
      (and
        (not (at ?r ?from))
        (at ?r ?to)
      )
  )

  ;; -------------------------
  ;; PICK
  ;; -------------------------
  (:action pick
    :parameters (?r - robot ?o - object ?reg - region)
    :precondition
      (and
        (at ?r ?reg)
        (at_obj ?o ?reg)
        (handempty ?r)
      )
    :effect
      (and
        (not (at_obj ?o ?reg))
        (not (handempty ?r))
        (holding ?r ?o)
      )
  )

  ;; -------------------------
  ;; POUR (NEW ACTION)
  (:action pour
    :parameters (?r - robot ?pot - object ?mug - object ?reg - region)
    :precondition
      (and
        (holding ?r ?pot)
        (at ?r ?reg)
        (aligned_for_pour ?mug ?reg)
        (has_coffee ?pot)
        (not (filled ?mug))
      )
    :effect
      (and
        (filled ?mug)
      )
  )





  (:action place
    :parameters (?r - robot ?o - object ?reg - region)
    :precondition
      (and
        (holding ?r ?o)
        (at ?r ?reg)
      )
    :effect
      (and
        (not (holding ?r ?o))
        (handempty ?r)
        (at_obj ?o ?reg)
      )
  )


)
