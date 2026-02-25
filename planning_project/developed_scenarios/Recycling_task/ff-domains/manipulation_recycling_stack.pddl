;; Domain file for recycling task with TIAGO robot including stacking logic.
;;
;; This domain extends the basic recycling domain to handle situations where
;; one object may be stacked on top of another.  An additional predicate
;; (onTopOf ?top ?bottom) represents a simple stacking relationship and
;; (clear ?o) indicates that nothing is stacked on top of object ?o.
;;
;; A modified pick action requires the object to be clear before it can be
;; lifted.  When a stacked object is picked up, the object below becomes
;; clear.  A new drop action is not needed because we allow objects to be
;; placed anywhere via the standard place action, provided the location
;; accepts the object's material.  To permit putting a stacked object into
;; a non‑bin safe zone, ensure the safe zone location accepts the object’s
;; material (e.g. paper) in the problem file.

(define (domain manipulation_recycling_stack)
  ;; We continue to use ADL for conditional effects.  Equality is not
  ;; required here.
  (:requirements :strips :typing :adl :equality)

  ;; Types remain unchanged from the basic recycling domain.  Robots, locations,
  ;; objects (the mugs and other items), and materials.
  (:types robot location object material)

  ;; Predicates capturing the world state.  Two new predicates (onTopOf and
  ;; clear) model stacking.  See the pick action below for their usage.
  (:predicates
    (at ?r - robot ?l - location)
    (in ?o - object ?l - location)
    (handEmpty ?r - robot)
    (holding ?r - robot ?o - object)
    (material ?o - object ?m - material)
    (canRecycleAt ?l - location ?m - material)
    ;; Stacking relationships: ?top is on top of ?bottom.
    (onTopOf ?top - object ?bottom - object)
    ;; An object is clear if nothing is stacked on top of it.  This must
    ;; hold before the object can be picked.
    (clear ?o - object)
  )

  ;; Move the robot from one location to another.  Unchanged from the basic
  ;; domain; there are no interactions with stacking.
  (:action move
    :parameters (?r - robot ?from - location ?to - location)
    :precondition (and
      (at ?r ?from)
      ;; Only allow returning to counterA if the hand is empty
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

  ;; Pick up an object at a location.  In addition to requiring the robot at
  ;; the same location and an empty hand, the object must be clear (no
  ;; stacked object above it).  When the object is picked up, it is removed
  ;; from the location and the robot begins holding it.  Any object that
  ;; previously had this object on top becomes clear, and the onTopOf
  ;; relation is removed.  Conditional effects handle the update of the
  ;; stacking relation.
  (:action pick
    :parameters (?r - robot ?o - object ?l - location)
    :precondition (and
      (at ?r ?l)
      (in ?o ?l)
      (handEmpty ?r)
      (clear ?o)
    )
    :effect (and
      (holding ?r ?o)
      (not (handEmpty ?r))
      (not (in ?o ?l))
      ;; For any object ?b under ?o, when ?o is picked the object below
      ;; becomes clear and the onTopOf relation is removed.
      (forall (?b - object)
        (when (onTopOf ?o ?b)
          (and
            (clear ?b)
            (not (onTopOf ?o ?b))
          )
        )
      )
    )
  )

  ;; Place an object into a location.  The robot must be at the location
  ;; holding the object.  The location must accept the object's material
  ;; (recycling bin) for the place action to be valid.  After placing, the
  ;; robot’s hand becomes empty, the object is located at the new location,
  ;; and the object is clear (no one on top).  This domain does not
  ;; explicitly stack objects, so no onTopOf relations are added here.
  (:action place
    :parameters (?r - robot ?o - object ?l - location)
    :precondition (and
      (holding ?r ?o)
      (at ?r ?l)
      ;; Enforce that an object may only be placed into a location if the
      ;; location accepts the object's material for recycling.  This avoids
      ;; accidental placement into an incorrect bin.
      (or (and (material ?o paper)  (canRecycleAt ?l paper))
          (and (material ?o plastic) (canRecycleAt ?l plastic))
          (and (material ?o glass)   (canRecycleAt ?l glass))
          (and (material ?o metal)   (canRecycleAt ?l metal)))
    )
    :effect (and
      (in ?o ?l)
      (handEmpty ?r)
      (clear ?o)
      (not (holding ?r ?o))
    )
  )
)