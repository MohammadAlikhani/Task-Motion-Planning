(define (domain manipulation_coffee)
  (:requirements :strips :typing)

  (:types
    robot
    object
    region
  )

  (:predicates
    (at ?r - robot ?reg - region)
    (at_obj ?o - object ?reg - region)
    (holding ?r - robot ?o - object)
    (handempty ?r - robot)
  )

  ;; ------------------------
  ;; PICK
  ;; ------------------------
  (:action pick
    :parameters (?r - robot ?o - object ?reg - region)
    :precondition (and
      (at ?r ?reg)
      (at_obj ?o ?reg)
      (handempty ?r)
    )
    :effect (and
      (not (at_obj ?o ?reg))
      (not (handempty ?r))
      (holding ?r ?o)
    )
  )

  ;; ------------------------
  ;; MOVE
  ;; ------------------------
  (:action move
    :parameters (?r - robot ?from - region ?to - region)
    :precondition (at ?r ?from)
    :effect (and
      (not (at ?r ?from))
      (at ?r ?to)
    )
  )
)
