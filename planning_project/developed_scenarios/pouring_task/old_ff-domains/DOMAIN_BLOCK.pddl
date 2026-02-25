(define (domain block-domain)

  (:requirements :strips :typing)

  (:types
    robot
    object
    region
  )

  (:predicates
    ;; robot state
    (at ?r - robot ?reg - region)
    (handempty ?r - robot)
    (holding ?r - robot ?o - object)

    ;; object state
    (object-at ?o - object ?reg - region)
    (clear ?o - object)

    ;; blocking semantics
    ;; A blocks B
    (iscritical ?blocker - object ?target - object)

    ;; only objects with this predicate actually block
    (blocking-object ?o - object)

    ;; navigation blocking (topological)
    (blocked ?from - region ?to - region)

    ;; placement constraints
    (allowed-place ?o - object ?reg - region)
  )

  ;; 
  ;; MOVE
  (:action move
    :parameters (?r - robot ?from - region ?to - region)
    :precondition (and
      (at ?r ?from)
      (not (blocked ?from ?to))
    )
    :effect (and
      (not (at ?r ?from))
      (at ?r ?to)
    )
  )

  ;; PICK
  (:action pick
    :parameters (?r - robot ?o - object ?reg - region)
    :precondition (and
      (at ?r ?reg)
      (object-at ?o ?reg)
      (handempty ?r)

      (or
        (not (exists (?b - object)
              (and
                (blocking-object ?b)
                (iscritical ?b ?o)
              )))
        (clear ?o)
      )
    )
    :effect (and
      (holding ?r ?o)
      (not (object-at ?o ?reg))
      (not (handempty ?r))
    )
  )

  ;; PLACE
  ;; 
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

      ;; placing a blocking object clears its targets
      (forall (?x - object)
        (when (and
                (blocking-object ?o)
                (iscritical ?o ?x))
          (clear ?x)
        )
      )
    )
  )
)
