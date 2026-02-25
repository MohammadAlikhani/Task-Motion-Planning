(define (domain manipulation)
 
(:types obstacle robot location)

(:predicates
    (at ?rob ?loc)
    (handEmpty)
    (holding ?rob ?obs)
    (in ?obs ?loc)

    ;; ordering constraint
    (mustPlaceMug2)
)

(:action move
    :parameters (?rob - robot ?from - location ?to - location)
    :precondition (at ?rob ?from)
    :effect (and
                (at ?rob ?to)
                (not (at ?rob ?from))
    )
)

(:action pick
    :parameters (?rob - robot ?obs - obstacle ?loc - location)
    :precondition (and  
                     (handEmpty)
                     (in ?obs ?loc)
                     (at ?rob ?loc)

                     ;; NEW: cannot pick mug1 until mug2 is placed
                     (or (not (mustPlaceMug2))
                         (not (= ?obs mug1)))
    )
    :effect (and
                (holding ?rob ?obs)
                (not (handEmpty))
    )
)

(:action place
    :parameters (?rob - robot ?obs - obstacle ?loc - location)
    :precondition (and
                     (holding ?rob ?obs)
                     (at ?rob ?loc)
    )
    :effect (and
                (handEmpty)
                (in ?obs ?loc)
                (not (holding ?rob ?obs))

                ;; NEW: only when placing mug2 at counterB do we unlock mug1
                (when (and (= ?obs mug2)
                           (= ?loc counterB))
                      (not (mustPlaceMug2)))
    )
)

)
