(define (domain merged_tamp)

  (:requirements :strips :typing :conditional-effects :equality)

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

    ;; relations
    (iscritical ?blocker - object ?target - object)

    ;; navigation
    (connected ?from - region ?to - region)
    (blocked ?from - region ?to - region)

    ;; placement
    (allowed-place ?o - object ?reg - region)

    ;; coffee
    (filled ?m - object)
    (aligned_for_pour ?m - object ?reg - region)
    (has_coffee ?pot - object)

    ;; task progress
    (goal-cleared)
  )

  ;; MOVE (no teleporting)
  (:action move
    :parameters (?r - robot ?from - region ?to - region)
    :precondition
      (and
        (at ?r ?from)
        (connected ?from ?to)
        (not (blocked ?from ?to))
      )
    :effect
      (and
        (not (at ?r ?from))
        (at ?r ?to)
      )
  )

  ;; PICK (generic, excludes coffee pot)
  (:action pick
    :parameters (?r - robot ?o - object ?reg - region)
    :precondition
      (and
        (at ?r ?reg)
        (object-at ?o ?reg)
        (handempty ?r)
        (clear ?o)
      )
    :effect
      (and
        (holding ?r ?o)
        (not (object-at ?o ?reg))
        (not (handempty ?r))
      )
  )



  ;; PLACE
  (:action place
    :parameters (?r - robot ?o - object ?reg - region)
    :precondition
      (and
        (at ?r ?reg)
        (holding ?r ?o)
        (allowed-place ?o ?reg)
      )
    :effect
      (and
        (object-at ?o ?reg)
        (handempty ?r)
        (not (holding ?r ?o))
        (clear ?o)

        ;; unblock blocked objects
        (forall (?x - object)
          (when (iscritical ?o ?x)
            (clear ?x)
          )
        )

        ;; placing CLEAN_BUCKET unlocks navigation + task
        (when (= ?o CLEAN_BUCKET)
          (and
            ;; unlock GOAL
            (not (blocked STEP1 GOAL))
            (not (blocked GOAL STEP1))

            ;; unlock coffee area
            (not (blocked SAFE_ZONE COFFEEPOT_POSITION))
            (not (blocked COFFEEPOT_POSITION SAFE_ZONE))

            (goal-cleared)
          )
        )
      )
  )

  ;; POUR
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
      (filled ?mug)
  )
)
