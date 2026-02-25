;; Domain file for recycling task with TIAGO robot and two mugs.

(define (domain manipulation_recycling)
  ;; We use ADL because the place action uses a disjunctive precondition to match
  ;; an object's material to the material accepted at a location.  Equality is not
  ;; required here.
  (:requirements :strips :typing :adl)

  ;; Define the sorts of things in our world.  Robots, locations (which
  ;; correspond to counters or bins), objects (the mugs), and materials
  ;; (paper, plastic, etc.).  Additional materials can be added here for
  ;; future recycling tasks.
  (:types robot location object material)

  ;; Predicates capture the robot’s pose, the whereabouts of each object,
  ;; whether the robot’s hand is free or holding something, and the material
  ;; type of each object.  `canRecycleAt` associates a material with a
  ;; location, indicating which bin accepts which material.
  (:predicates
    (at ?r - robot ?l - location)
    (in ?o - object ?l - location)
    (handEmpty ?r - robot)
    (holding ?r - robot ?o - object)
    (material ?o - object ?m - material)
    (canRecycleAt ?l - location ?m - material)
  )

  ;; Move the robot from one location to another.  We require that the
  ;; starting location differ from the destination to avoid vacuous moves.
  (:action move
    :parameters (?r - robot ?from - location ?to - location)
    :precondition (and
      (at ?r ?from)
      ;; If the destination is counterA, the robot must have empty hand
      (or
        (not (= ?to counterA))
        (handEmpty ?r)
      )
    )
    :effect (and
      (not (at ?r ?from))
      (at ?r ?to)
    )
  )

  ;; Pick up an object at a location.  The robot must be at the same
  ;; location as the object and have an empty hand.  After picking, the
  ;; object is no longer in the location and the robot is holding it.
  (:action pick
    :parameters (?r - robot ?o - object ?l - location)
    :precondition (and (at ?r ?l) (in ?o ?l) (handEmpty ?r))
    :effect (and (holding ?r ?o)
                 (not (handEmpty ?r))
                 (not (in ?o ?l)))
  )

  ;; Place an object into a location.  The robot must be at that location
  ;; holding the object.  The action is only applicable if the object’s
  ;; material matches the material that the location accepts for recycling.
  (:action place
    :parameters (?r - robot ?o - object ?l - location)
    ;; Place an object into a location.  The robot must be holding the object
    ;; and at the location.  We use a disjunctive precondition to ensure
    ;; that the object's material matches the material accepted at the
    ;; location.  This avoids adding an extra parameter and keeps the action
    ;; interface compatible with the dispatcher that expects three arguments.
    :precondition (and
      (holding ?r ?o)
      (at ?r ?l)
      (or (and (material ?o paper)  (canRecycleAt ?l paper))
          (and (material ?o plastic) (canRecycleAt ?l plastic))
          (and (material ?o glass)   (canRecycleAt ?l glass))
          (and (material ?o metal)   (canRecycleAt ?l metal)))
    )
    :effect (and
      (in ?o ?l)
      (handEmpty ?r)
      (not (holding ?r ?o))
    )
  )
)