(define (domain block-domain)

  (:requirements :strips :typing)

  (:types
    robot
    object
    region
  )

  (:predicates
    ;; robot
    (at ?r - robot ?reg - region)
    (handempty ?r - robot)
    (holding ?r - robot ?o - object)

    ;; objects
    (object-at ?o - object ?reg - region)
    (clear ?o - object)

    ;; blocking relations
    (iscritical ?blocker - object ?target - object)

    ;; navigation constraints
    (blocked ?from - region ?to - region)

    ;; placement constraints
    (allowed-place ?o - object ?reg - region)
  )

  ;; MOVE 
  (:action move
    :parameters (?r - robot ?from - region ?to - region)
    :precondition (and
      (at ?r ?from)
      (not (blocked ?from ?to))   ;; navigation constraint
    )
    :effect (and
      (not (at ?r ?from))
      (at ?r ?to)
    )
  )

  ;; 
  ;; PICK
  (:action pick
    :parameters (?r - robot ?o - object ?reg - region)
    :precondition (and
      (at ?r ?reg)
      (object-at ?o ?reg)
      (handempty ?r)
      (clear ?o)
    )
    :effect (and
      (holding ?r ?o)
      (not (object-at ?o ?reg))
      (not (handempty ?r))
    )
  )

  ;; PLACE
  (:action place
    :parameters (?r - robot ?o - object ?reg - region)
    :precondition (and
      (at ?r ?reg)
      (holding ?r ?o)
      (allowed-place ?o ?reg)
    )
    :effect (and
      (object-at ?o ?reg)
      (handempty ?r)
      (not (holding ?r ?o))

      ;; unblock objects
      (forall (?x - object)
        (when (iscritical ?o ?x)
          (clear ?x)
        )
      )
    )
  )
)
