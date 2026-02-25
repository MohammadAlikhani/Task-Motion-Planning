;; Unified domain for recycling and cleaning on the bar counters.
;;
;; This domain combines simple pick–place manipulation for recycling
;; with wiping operations to clean table surfaces.  It models a mobile
;; robot (TIAGO) that can move between named regions, pick up objects
;; resting on a counter and deposit them into the correct recycling bin
;; based on their material.  After the tables are cleared, the robot may
;; pick up a dedicated napkin to wipe the surface clean.  The wipe
;; operator is restricted to the napkin and includes a universal
;; precondition that all other objects have been removed from the table
;; before cleaning.  Because the wipe action uses a universal
;; quantification over objects, this domain declares the `:adl`
;; requirement【5956977138652†L112-L114】.

(define (domain manipulation_recycle_clean_sequential)
  (:requirements :strips :typing :adl)

  (:types
    robot location object material surface
  )

  (:predicates
    ;; pose and possession
    (at ?r - robot ?l - location)
    (in ?o - object ?l - location)
    (handEmpty ?r - robot)
    (holding ?r - robot ?o - object)

    ;; material typing
    (material ?o - object ?m - material)
    (canRecycleAt ?l - location ?m - material)

    ;; cleaning state
    (needsCleaning ?s - surface)
    (clean ?s - surface)
    (surfaceAt ?s - surface ?l - location)
  )

  ;; Move the base between regions.  This has no preconditions beyond the
  ;; robot being at the source.  Moving to the same region is permitted.
  (:action move
    :parameters (?r - robot ?from - location ?to - location)
    :precondition (at ?r ?from)
    :effect (and (not (at ?r ?from)) (at ?r ?to))
  )

  ;; Pick an object from its current location.  The robot must be at
  ;; the same location, the object must reside there and the hand must
  ;; be empty.  After picking, the robot holds the object and it is no
  ;; longer recorded at the location.
  (:action pick
    :parameters (?r - robot ?o - object ?l - location)
    :precondition (and (at ?r ?l) (in ?o ?l) (handEmpty ?r))
    :effect (and (holding ?r ?o)
                 (not (handEmpty ?r))
                 (not (in ?o ?l)))
  )

  ;; Place an object into a recycling bin.  The robot must be at the
  ;; location, holding the object.  A disjunction in the precondition
  ;; matches the object's material with the material accepted at the
  ;; location.  After placing, the object resides in the bin and the
  ;; robot’s hand becomes empty.
  (:action place
    :parameters (?r - robot ?o - object ?l - location)
    :precondition (and
      (holding ?r ?o)
      (at ?r ?l)
      (or
        (and (material ?o paper)  (canRecycleAt ?l paper))
        (and (material ?o plastic) (canRecycleAt ?l plastic))
        (and (material ?o glass)   (canRecycleAt ?l glass))
        (and (material ?o metal)   (canRecycleAt ?l metal))
        (and (= ?o napkin) (= ?l BEHINDCOUNTER))
      )
    )
    :effect (and
      (in ?o ?l)
      (handEmpty ?r)
      (not (holding ?r ?o))
    )
  )

  ;; Wipe a surface once all objects have been cleared.  The robot must
  ;; be holding the special napkin, located at the counter associated
  ;; with the surface, and the surface must require cleaning.  A
  ;; universal precondition ensures no other objects remain on the table.
  (:action wipe
    :parameters (?r - robot ?s - surface ?l - location)
    :precondition (and
      (holding ?r napkin)
      (surfaceAt ?s ?l)
      (at ?r ?l)
      (needsCleaning ?s)
      (forall (?o - object)
        (or (= ?o napkin) (not (in ?o ?l)))
      )
    )
    :effect (and
      (clean ?s)
      (not (needsCleaning ?s))
    )
  )
)
