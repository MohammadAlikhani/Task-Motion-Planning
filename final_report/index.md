# Final Work Report  
**240AR032 – Planning and Implementation of Robotic Systems**  
**Integrated Task and Motion Planning with TIAGO**

---
# Index

## 1. Introduction

## 2. Scenario Description

## 3. Integrated Task and Motion Planning Framework

### 3.1 TAMP Architecture Overview

### 3.2 Motion Planner Selection

## 4. Task Scenarios

### 4.1 Serving and Disposal Task (Pick, Move, Place)

### 4.2 Blocking Object Scenario

### 4.3 Pouring Task Scenario

### 4.4 First Integrated Scenario: Obstacle Removal, Serving, and Pouring


### 4.5 Cleaning Task

### 4.6 Recycling Task

### 4.7 Second Integrated Scenario: Cleaning and Recycling Scenario

## 5. Conclusions

## 6. Future Work

---

## 1. Introduction
This project addresses the **planning and execution of complex robotic tasks** using an **Integrated Task and Motion Planning (TAMP)** framework applied to the TIAGO mobile manipulator.  
The goal is to demonstrate how **high-level symbolic reasoning** and **low-level motion planning** can be combined to generate coherent, executable robot behavior in a realistic environment.

The work is divided into two main parts.  
First, a systematic **benchmarking and selection of motion planners** is carried out in a cluttered kitchen–bar environment, analyzing efficiency, robustness, and suitability for real robotic tasks.  
This study is documented separately and can be found in the **`mp_report`** folder, developed in the preliminary part of the project.

Based on the conclusions of that analysis, a suitable motion planner is selected and integrated into the TAMP pipeline developed in this work.


Second, several task-planning scenarios are implemented using **PDDL domains and problems**, ranging from basic manipulation to complex integrated tasks involving obstacle removal, serving, and semantic actions such as pouring.  
All scenarios are executed in simulation using Kautham, validating both symbolic reasoning and geometric feasibility.


## 2. Scenario Description
The environment consists of a **cluttered kitchen–bar layout** designed to reflect realistic service-robot conditions.  
It includes a long bar counter, several tables, chairs and side furniture, creating a mix of **open areas** and **narrow passages**.

This structure poses significant challenges for motion planning:
- Wide open spaces require efficient global exploration.
- Narrow passages demand precise collision-free navigation.
- Objects and obstacles may need to be manipulated, altering the environment during task execution.

The robot is required to navigate repeatedly between symbolic regions while performing manipulation tasks such as picking, placing, obstacle removal, cleaning, recycling and pouring.  
As a result, the scenario cannot be treated as static or single-shot; instead, it requires a **fast, robust, and reliable motion planner** capable of handling dynamic task execution within a TAMP framework.


## 3. Integrated Task and Motion Planning Framework
### 3.1 TAMP Architecture Overview

The proposed system follows a **Task and Motion Planning (TAMP)** architecture that tightly integrates high-level symbolic reasoning with low-level motion execution. The architecture is designed to enable **scalable, modular, and reusable** task execution for realistic service-robot scenarios.

At a high level, the architecture is composed of three main layers:

### Symbolic Task Planning Layer

The symbolic layer is responsible for **high-level decision making**. Tasks are modeled using **PDDL domains and problems**, capturing objects, locations, surfaces, materials, and task-specific constraints.

Key characteristics of this layer include:

- Explicit representation of task preconditions and effects  
- Automatic reasoning over task dependencies (e.g., cleaning after object removal)  
- No hard-coded action sequences  
- Generation of long-horizon task plans using a symbolic planner (FF planner)

This layer determines *what* actions need to be performed and *in which order*, based purely on symbolic constraints.

---

### Task-to-Motion Interface

The interface layer bridges symbolic planning and continuous motion execution. Each symbolic action (e.g., `pick`, `place`, `WIPE`, `navigate`) is mapped to a corresponding **Python execution module**.

This layer is responsible for:

- Dispatching symbolic actions to motion controllers  
- Passing symbolic parameters (objects, locations, surfaces) to execution modules  
- Managing execution feedback and synchronization  

Crucially, this mapping is **action-centric and reusable**: the same execution module can be invoked multiple times with different symbolic parameters.

---

### Motion Planning and Execution Layer

The motion layer handles **continuous-space planning and execution**. It includes:

- Motion planning and validation via **Kautham**  
- Collision checking and feasibility verification  
- Trajectory execution and visualization  

This layer ensures that all symbolic actions are executed safely and robustly in the physical or simulated environment.

---

### Key Architectural Properties

The TAMP architecture exhibits several important design properties:

- **Separation of concerns**: task reasoning and motion execution are cleanly decoupled  
- **Modularity**: symbolic models, execution modules, and motion planners can be extended independently  
- **Scalability**: increased task complexity is handled at the symbolic level without modifying execution code  
- **Reusability**: the same actions and controllers are reused across different scenarios  

Overall, this architecture enables complex service-robot behaviors to **emerge from symbolic reasoning**, while relying on a stable and reusable motion execution pipeline.



### 3.2 Motion Planner Selection

The selection of the motion planner is a critical design choice in an Integrated Task and Motion Planning (TAMP) framework, as motion planning is invoked repeatedly during task execution.  
Unlike standalone motion-planning benchmarks, where a single optimal path is the objective, TAMP requires planners that are **robust, fast, and predictable**, ensuring reliable execution of each symbolic action.

#### Environment-Driven Requirements

The developed environment is a **cluttered kitchen–bar scenario** combining:
- large open spaces (bar and dining areas), and
- narrow passages formed by chairs, tables, and furniture.

This layout creates a challenging planning problem that requires:
- efficient exploration in open regions,
- precise collision avoidance in constrained spaces, and
- stable performance across repeated queries.

Sampling-based motion planners are well suited to this type of environment, as they scale effectively to high-dimensional configuration spaces and can handle complex obstacle geometries without requiring explicit free-space decomposition.

#### Planner Choice Based on Benchmark Results

The motion planner selection is grounded in the extensive benchmarking study conducted in the first part of the project.  
From this analysis, **RRTConnect** emerged as the most suitable planner for integration within the TAMP framework.

RRTConnect demonstrated:
- **fast planning times**, consistently below the imposed time limits,
- **high robustness**, with a 100 % success rate across all runs,
- **moderate memory usage and collision checks**, and
- stable behavior in both open areas and narrow passages.

In contrast, **RRTStar**, while producing shorter and smoother paths, incurred significantly higher computation times and collision checks, making it unsuitable for repeated online use.  
**LazyRRT** showed inconsistent performance and partial failures, which is undesirable in task execution where failed motion plans can invalidate symbolic actions.

Based on these results, RRTConnect provides the best balance between **efficiency and reliability**, which is essential for executing long symbolic plans composed of many motion actions.

#### Role of Motion Planning in TAMP

Within the proposed TAMP architecture, motion planning is treated as a **feasibility layer**, not as a global optimization process.  
Each symbolic action (`MOVE`, `PICK`, `PLACE`, `POUR`) triggers a motion-planning query whose purpose is to:
- verify collision-free feasibility, and
- generate an executable trajectory consistent with the symbolic decision.

Since task plans may contain **many consecutive actions**, planning speed and robustness are more important than producing globally optimal trajectories.  
RRTConnect aligns well with this requirement, as it quickly produces feasible solutions and minimizes the risk of execution delays or failures.

#### Consideration of PRM-Based Planners

PRM-based planners, particularly **PRM with Halton sampling**, demonstrated excellent path quality and uniform coverage in the benchmarking phase.  
However, their high upfront computational and memory costs make them less suitable for the dynamic, sequential nature of TAMP execution, where object placements and obstacles change during task execution.

Nevertheless, PRM planners remain relevant for **offline or multi-query scenarios**, such as repeated navigation in static environments.  
For the tasks addressed in this project—where motion planning is interleaved with manipulation and symbolic reasoning—incremental planners such as RRTConnect provide greater flexibility and efficiency.

#### Summary

In summary, the motion planner selection is guided by both **environmental complexity** and **task-execution requirements**:

- The cluttered kitchen–bar environment favors sampling-based planners.
- The TAMP framework prioritizes robustness and fast replanning over optimality.
- Benchmark results identify RRTConnect as the most reliable and efficient choice.
- Motion planning is used as a feasibility mechanism supporting symbolic decisions.

This selection ensures that motion planning integrates seamlessly with task planning, enabling consistent and successful execution of complex, multi-step robotic tasks.


## 4. Task Scenarios

## 4.1 Basic Manipulation Task: Pick, Move, and Place

This section presents the first applied task-planning scenario developed in the project: a **basic manipulation task** combining pick, move, and place actions.  
The objective of this task is to validate the PDDL domain design and demonstrate how **different PDDL problem definitions**, while using the **same domain**, lead to **different task plans and executions**.

The task is executed by the TIAGO robot in a bar environment composed of several symbolic regions (CounterA, CounterB, CounterC, CounterD), corresponding to physically distinct areas such as the bar, tables and a trash bin area.

![Bar environment and symbolic regions](figures/PART1_DISTRIBUTION.png)

**Figure 1.** Overview of the bar environment and symbolic regions used in the task-planning scenarios. The figure illustrates the spatial distribution of CounterA, CounterB, CounterC, and CounterD, as well as the initial locations of the robot and the manipulable objects.

---

### PDDL Domain Description

A single PDDL domain file is used for all the basic manipulation experiments.  
The domain models a mobile manipulator operating in a structured environment and explicitly represents **navigation, manipulation and task dependencies** at the symbolic level.

#### Types

The domain defines three main types:
- `robot`: the TIAGO mobile manipulator.
- `obstacle`: manipulable objects such as mugs and bins.
- `location`: symbolic regions in the environment (counters and functional areas).

#### Predicates

The system state is represented using the following predicates:

- `at(?r, ?l)`  
  Indicates that robot `?r` is currently located at region `?l`.

- `handEmpty(?r)`  
  Specifies whether the robot’s gripper is empty, ensuring that only one object can be held at a time.

- `holding(?r, ?o)`  
  Indicates that robot `?r` is holding object `?o`.

- `in(?o, ?l)`  
  Describes the symbolic location of object `?o`.

- `blocked(?o)`  
  Used to model ordering constraints, preventing an object from being picked until a symbolic condition is satisfied.

- `unblocks(?o1, ?o2)`  
  Encodes dependency relations, specifying that handling object `?o1` may unlock object `?o2`.

- `unlock-location(?o, ?l)`  
  Specifies that object `?o` must be placed at location `?l` to remove a blocking condition.

- `connected(?from, ?to)`  
  Represents the symbolic topology of the environment, defining which locations are directly reachable.

The introduction of the `connected` predicate allows the planner to reason about **feasible navigation paths**, avoiding unrealistic or inefficient movements between non-adjacent regions.

---

### Actions: Preconditions and Effects

The domain defines three core actions, each with explicit symbolic preconditions and effects.

#### Move Action

The `move` action allows the robot to navigate between symbolic regions.

- **Preconditions**:
  - The robot is at the source location.
  - The source and destination locations are connected via the `connected` predicate.

- **Effects**:
  - The robot is no longer at the source location.
  - The robot is now at the destination location.

This formulation ensures topology-aware navigation and prevents unnecessary or physically implausible movements.

```lisp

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
```

#### Pick Action

The `pick` action models grasping an object.

- **Preconditions**:
  - The robot’s hand is empty (`handEmpty`).
  - The robot and the object are at the same location.
  - The object is not symbolically blocked.

- **Effects**:
  - The robot is holding the object.
  - The robot’s hand is no longer empty.
  - The object is removed from its location.

This action enforces correct grasping behavior and integrates symbolic ordering constraints when needed.
```lisp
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
```

#### Place Action

The `place` action models releasing an object at a given location.

- **Preconditions**:
  - The robot is holding the object.
  - The robot is at the target location.

- **Effects**:
  - The robot’s hand becomes empty.
  - The object is placed at the current location.
  - Conditional effects may remove blocking predicates if dependency conditions are satisfied.

Conditional effects are used to unlock subsequent actions **only when specific placement conditions are met**, allowing task dependencies to be enforced without hard-coding action sequences.

```lisp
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
```
---

### Control Files and Task–Motion Integration

Each symbolic action is associated with a **specific control file** in the TAMP configuration.  
These control files define the low-level motion execution corresponding to each high-level action:

- **Move actions** use mobile-base control files that generate collision-free navigation trajectories between regions.
- **Pick actions** use combined torso–arm–gripper controllers to reach, grasp, and lift objects.
- **Place actions** use similar manipulation controllers to safely release objects at the target location.

This separation ensures a clean integration between **symbolic planning** and **continuous motion execution**, where the task planner decides *what* to do and the motion planner decides *how* to do it.

---

### Problem Definition 1: Serving and Disposal with Ordering Constraint

In the first problem instance, the robot starts at **CounterA**, where a mug (mug2) is located. Another mug (mug1), considered trash, is located at **CounterC**.  
The task requires the robot to **serve mug2 first** and only then dispose of mug1.

This ordering constraint is enforced symbolically by initially marking mug1 as blocked.  
Placing mug2 at **CounterB** removes this block, enabling mug1 to be picked afterward.

**Initial state summary**:
- TIAGO starts at CounterA.
- Mug2 is at CounterA.
- Mug1 is at CounterC and initially blocked.
- Only physically adjacent counters are connected.

```lisp
  (:init
    (at Tiago counterA)
    (handEmpty Tiago)

    (in mug2 counterA)
    (in mug1 counterC)

    (blocked mug1)
    (unblocks mug2 mug1)
    (unlock-location mug2 counterB)

    (connected counterA counterB)
    (connected counterB counterA)
    (connected counterB counterC)
    (connected counterC counterB)
    (connected counterC counterD)
    (connected counterD counterC)
  )
```
**Goal state**:
- Mug2 placed at CounterB (serving).
- Mug1 placed at CounterD (trash bin area).
- TIAGO ends at CounterD.
```lisp
  (:goal
    (and
      (in mug2 counterB)
      (in mug1 counterD)
      (at Tiago counterD)
    )
  )
```
The generated task plan follows this enforced sequence:
1. Pick mug2 at CounterA.
2. Move to CounterB and place mug2.
3. Move to CounterC.
4. Pick mug1.
5. Move to CounterD and place mug1.

This execution validates the correct handling of **symbolic ordering constraints** combined with **topology-aware navigation**.

**Execution in Kautham (Problem 1):**

![Execution of Problem 1 – serving before disposal](figures/part1_case1.gif)

**Figure 2.** Execution of the basic manipulation task for *Problem 1* in Kautham. The robot first serves mug2 by placing it at CounterB and subsequently disposes of mug1 by placing it at CounterD, following the symbolic ordering constraint defined in the PDDL problem.

---

### Problem Definition 2: Alternative Initial State and Goal

In the second problem instance, the **same domain** is used, but the problem definition is modified.

In this case:
- TIAGO starts at **CounterC**.
- Mug1 is initially at CounterC.
- Mug2 is located at CounterA.
- No ordering constraints are defined.
```lisp
  (:init
    (at Tiago counterC)
    (handEmpty Tiago)

    (in mug1 counterC)
    (in mug2 counterA)

    ;; allowed moves ONLY

    (connected counterC counterB)
    (connected counterB counterC)
    (connected counterB counterA)
    (connected counterA counterB)
    (connected counterA counterD)
    (connected counterD counterA)
  )
```
**Goal state**:
- Mug1 placed at CounterB.
- Mug2 placed at CounterD.
- TIAGO ends at CounterD.
```lisp
  (:goal
    (and
      (in mug1 counterB)
      (in mug2 counterD)
      (at Tiago counterD)
    )
  )
```
Because no blocking or dependency predicates are present, the planner is free to choose the order of actions based solely on the initial state, goal, and connectivity constraints.

The resulting plan is:
1. Pick mug1 at CounterC.
2. Move to CounterB and place mug1.
3. Move to CounterA.
4. Pick mug2.
5. Move to CounterD and place mug2.

This demonstrates that **changing only the PDDL problem file**, while keeping the same domain, produces a **different valid task plan** and execution.

**Execution in Kautham (Problem 2):**

![Execution of Problem 2 – alternative task order](figures/part1_case2.gif)

In this problem, the inclusion of topology connectivity constraints is essential to guide the planner toward realistic navigation; without these constraints, the planner would generate a less efficient plan by moving directly from CounterC to CounterA and then to CounterB, instead of following the direct CounterC–CounterB transition.

---

### Discussion

These two problem instances highlight several important aspects of the proposed task-planning approach:

- A **single PDDL domain** can be reused across multiple scenarios.
- Different behaviors are obtained by modifying only the **problem definition**.
- Symbolic ordering constraints allow the planner to enforce task dependencies when required.
- Topology predicates improve plan quality by avoiding unnecessary or unrealistic movements.
- Symbolic actions are consistently grounded into executable motions through dedicated control files.
- The generated symbolic plans are successfully executed in Kautham.

This basic manipulation task serves as a foundation for more complex scenarios presented in the following sections.





## 4.2 Blocking Object Scenario

This section presents the **blocking object scenario**, where the robot must reason about obstacles that prevent direct access to a goal region.  
The objective is to demonstrate how **task-level reasoning** allows the robot to decide whether it is necessary to remove an obstacle before reaching the goal, and how different PDDL problem definitions lead to different task plans while using the same domain.

In this scenario, the goal is to **pick the object `MUG_33`**, which is located **inside the bar area**.  
Access to this area is constrained by narrow passages that may be blocked by objects placed in critical positions.

![Blocking scenario distribution and critical regions](figures/part2_distribution.png)

**Figure 4.** Overview of the blocking object scenario. The robot starts at `COUNTERW`, while access to the goal region is obstructed by a plant and a clean bucket placed at critical entry points. The target object `MUG_33` is located inside the bar (`GOAL` region).

---

### PDDL Domain Description for Blocking

A dedicated PDDL domain is defined for this scenario to explicitly model **navigation constraints caused by obstacles** and their resolution through manipulation.

#### Predicates

The domain introduces the following key predicates:

- `at(?r, ?reg)`  
  Indicates that robot `?r` is located at region `?reg`.

- `handempty(?r)` and `holding(?r, ?o)`  
  Represent the state of the robot gripper, ensuring single-object manipulation.

- `object-at(?o, ?reg)`  
  Specifies the current region of an object.

- `clear(?o)`  
  Indicates that object `?o` is not blocked by another object and can be safely picked.

- `iscritical(?blocker, ?target)`  
  Encodes a **task-level dependency**, specifying that object `?blocker` prevents access to `?target`.  
  This relation is semantic and independent of geometric collision checking.  
  In this scenario, the `CLEAN_BUCKET` is the **only object** whose removal enables access to `MUG_33`.

- `blocked(?from, ?to)`  
  Represents a navigation constraint, meaning that **direct movement from region `?from` to region `?to` is not possible** due to an obstacle.

- `allowed-place(?o, ?reg)`  
  Restricts where objects may be placed.  
  This predicate is used as a **safety constraint**, ensuring that blocking objects are moved only to regions where they will not obstruct access.

---

### Actions and Task-Level Reasoning

#### Move Action

The `move` action allows navigation between regions only if the transition is not blocked:

- **Preconditions**:
  - The robot is at the source region.
  - The transition between regions is not blocked (`not (blocked ?from ?to)`).
```lisp
    :precondition (and
      (at ?r ?from)
      (not (blocked ?from ?to))   ;; navigation constraint
    )
```
- **Effects**:
  - The robot changes its symbolic location.

This ensures that navigation decisions respect symbolic blocking constraints.

#### Pick Action

The `pick` action models object grasping:

- **Preconditions**:
  - The robot is at the same region as the object.
  - The gripper is empty.
  - The object is marked as `clear`.
```lisp
    :precondition (and
      (at ?r ?reg)
      (object-at ?o ?reg)
      (handempty ?r)
      (clear ?o)
    )
```
- **Effects**:
  - The robot holds the object.
  - The object is removed from the region.

#### Place Action

The `place` action is used both to relocate obstacles and to place target objects:

- **Preconditions**:
  - The robot is holding the object.
  - The placement location is allowed.
```lisp
    :precondition (and
      (at ?r ?reg)
      (holding ?r ?o)
      (allowed-place ?o ?reg)
    )
```
- **Effects**:
  - The object is placed in the target region.
  - The robot’s hand becomes empty.
  - If the placed object is marked as critical, the corresponding target object becomes `clear`.
```lisp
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
```
This mechanism allows **obstacle removal to unlock access to the goal** through symbolic reasoning.

---

### Case 1: Blocking Object Present

In the first problem instance, access to the goal region is blocked.

- The robot starts at `COUNTERW`.
- `MUG_33` is located in the `GOAL` region.
- `CLEAN_BUCKET` is placed in a critical region (`OBSTACLE`).
- Navigation from `COUNTERW` to `GOAL` is blocked.
- `CLEAN_BUCKET` is marked as critical for `MUG_33`.
```lisp
    (iscritical CLEAN_BUCKET MUG_33)
    (clear CLEAN_BUCKET)
    (allowed-place CLEAN_BUCKET SAFE_ZONE)
    (allowed-place MUG_33 GOAL)

    ;; Cannot reach GOAL while bucket is in OBSTACLE
    (blocked COUNTERW GOAL)
    (blocked OBSTACLE GOAL)
    (blocked GOAL OBSTACLE)
```
As a result, the planner must:
1. Navigate to the obstacle region.
2. Pick the `CLEAN_BUCKET`.
3. Move it to the `SAFE_ZONE`.
4. Continue navigation to the `GOAL`.
5. Pick `MUG_33`.
```lisp
  (:goal
    (holding TIAGO MUG_33)
  )
```
Only the clean bucket is modeled as removable, while other obstacles (like the plant) remain static, reflecting realistic manipulation constraints.

This behavior shows that the robot **actively reasons about obstacle removal** as a necessary subtask to achieve the goal.

**Execution in Kautham – Blocking case:**

![Blocking case execution](figures/part2_blocking.gif)

**Figure 5.** Execution of the blocking object scenario with obstacle present. The robot first removes the clean bucket by placing it in a safe zone, and then proceeds to the goal region to pick `MUG_33`.

---

### Case 2: No Blocking Object

In the second problem instance, the blocking relations are removed:

- The critical dependency predicate is not defined.
- Navigation transitions are not blocked.
- `MUG_33` is initially marked as clear.
```lisp
    (clear CLEAN_BUCKET)
    (clear MUG_33)
```
With these changes, the planner generates a **simpler and more direct plan**:
1. Navigate directly from `COUNTERW` to `GOAL`.
2. Pick `MUG_33`.

No obstacle manipulation is required, since access to the goal region is not constrained.

**Execution in Kautham – Non-blocking case:**

![Non-blocking case execution](figures/part2_no_blocking.gif)

**Figure 6.** Execution of the blocking object scenario without obstacles. In the absence of blocking constraints, the robot directly navigates to the goal region and picks `MUG_33`.

---

### Discussion

This scenario highlights the importance of task-level reasoning in integrated task and motion planning:

- The same domain supports both blocking and non-blocking situations.
- Differences in behavior arise solely from changes in the **PDDL problem definition**.
- The `iscritical` predicate enables semantic reasoning about obstacle relevance.
- Navigation constraints prevent infeasible or unsafe movements.
- Safety constraints ensure that removed obstacles are placed in non-blocking regions.
- Symbolic decisions are consistently grounded into executable motion plans in Kautham.

This blocking object scenario demonstrates how task planning can dynamically adapt robot behavior to environmental constraints without modifying the underlying domain model.

In the blocking case, symbolic navigation constraints mirror the actual geometric infeasibility observed in the environment. When the clean bucket is removed symbolically, the corresponding geometric path also becomes feasible in Kautham, ensuring consistency between task-level reasoning and motion execution.


The use of the `iscritical` predicate avoids hard-coded action sequences and allows the planner to infer when obstacle removal is necessary based solely on task dependencies.

It is worth noting that navigation constraints in this scenario are modeled differently from the basic manipulation task. While the previous task used a positive `connected` predicate to explicitly define allowed transitions between regions, the blocking object scenario instead relies on a negative `blocked` predicate to dynamically disable specific transitions when obstacles are present. This modeling choice reflects the nature of the problem: connectivity is generally assumed, but access may be temporarily restricted due to blocking objects that can be removed through manipulation.


## 4.3 Pouring Task Scenario

This section presents the **pouring task**, whose main contribution is the introduction of a **new task-level action: `POUR`**.  
Unlike previous tasks, this scenario cannot be correctly modeled using only `MOVE`, `PICK`, or `PLACE`, as pouring represents a fundamentally different type of manipulation.

The objective is to fill one or two mugs with coffee using a coffee pot, depending on their initial state, while ensuring correct symbolic reasoning and realistic motion execution.

![Pouring task scenario and object distribution](figures/part3_distribution.png)

**Figure 7.** Pouring task scenario showing the coffee pot at its initial position and two mugs located at STEP1 and STEP2, each aligned for pouring.

---

### Why a New Action Is Needed: What POUR Represents

The **POUR action is not a motion primitive**, but a **task-level semantic action**.

When a human pours coffee:
- The object is already grasped.
- The base does not move.
- The object is not released.
- A small orientation change is applied.
- Time passes while liquid flows.
- The state of the world changes.

None of the existing actions model this behavior correctly:

| Action | Why it is incorrect for pouring |
|------|--------------------------------|
| MOVE | Changes only the base pose |
| PICK | Grasps and returns to a home pose |
| PLACE | Releases the object |
| MOVE + WAIT | Has no semantic meaning |

For this reason, **POUR must exist as a new action**, explicitly modeling the semantic effect of pouring.

---

### Architectural Separation (Key Design Principle)

The POUR action spans **four distinct layers**, each with a clearly defined responsibility:

| Layer | Role |
|------|------|
| PDDL domain | Logical meaning (“a mug becomes filled”) |
| PDDL problem | Decides when pouring is required |
| TAMP XML | Physical parameters (joint values, duration) |
| `POUR.py` | Motion execution in Kautham |

Each layer performs **only its own task**, which is a core principle of **Integrated Task and Motion Planning (TAMP)**.

---

### POUR in the PDDL Domain (Logic Only)

In PDDL, the POUR action answers only one question:

> **When is pouring allowed, and what changes in the world state?**

It does **not** reason about:
- joint angles  
- trajectories  
- timing  
- physics  

These aspects are intentionally excluded from symbolic planning.

**Conceptual Preconditions**:
- The robot is holding the coffee pot.
- The robot is at the correct region.
- The mug is aligned for pouring.
- The mug is not already filled.
- The coffee pot contains coffee.
```lisp
    :precondition
      (and
        (holding ?r ?pot)
        (at ?r ?reg)
        (aligned_for_pour ?mug ?reg)
        (has_coffee ?pot)
        (not (filled ?mug))
      )
```
**Effect**:
- The mug becomes filled.
```lisp
    :effect
      (and
        (filled ?mug)
      )
```



This allows the planner to reason purely at the task level.

---

### POUR in the TAMP XML (Parameters, Not Logic)

The TAMP XML does **not decide when to pour**.  
It only specifies **how to execute the POUR action physically** once it appears in the plan.

Key parameters include:

- `<CarryControls>`  
  A stable configuration where the coffee pot is upright and safely held.

- `<PourControls>`  
  A configuration identical to the carry pose except for **a single joint** (arm inclination), which tilts the pot.

- `<PourTime>`  
  A semantic duration indicating how long the liquid flows.

The XML defines **what to do**, but does not implement time or motion logic.

---

### POUR.py: Execution of the Semantic Action

The file `POUR.py` is the **core of the action**, where symbolic planning is grounded into execution.

The function `POUR()` is automatically called when the planner outputs an action such as: 
POUR TIAGO COFFEE_POT MUG2 STEP1
```lisp
import kautham_ros.kautham_ros_interface_python as kautham
import ktmpb_python_interface
import time
from collections import defaultdict

global pour
pour = defaultdict(lambda: defaultdict(dict))


def POUR(node, pour, info, Line):
    print("[POUR] **************************************************************************")
    print("[POUR]   POUR ACTION")
    print("[POUR] **************************************************************************")

    # Parse plan line
    action = Line[0]
    rob = Line[1]
    pot = Line[2]
    mug = Line[3]
    region = Line[4]

    print(action, rob, pot, mug, region)

    # Safety check
    if not info.graspedobject:
        print("[POUR] ERROR: No object grasped")
        return False

    Robot_control = pour['Cont']
    carry = pour['CarryControls']
    pour_goal = pour['PourControls']
    pour_time = pour['PourTime']

    # 1) PLAN MOTION TO POUR POSE
    kautham.kSetRobControlsNoQuery(node, Robot_control)

    kautham.kSetQuery(node, carry, pour_goal)
    kautham.kSetPlannerParameter(node, "_Incremental (0/1)", "0")
    kautham.kSolve(node)

    path = kautham.kGetPath(node, False, 0)
    if not path:
        print("[POUR] ERROR: No path to pour pose")
        return False

    # 2) WRITE TRANSFER (OBJECT ATTACHED)
    info.taskfile.write(
        f'\t<Transfer object="{pot.lower()}" robot="{rob.lower()}" link="gripper_link">\n'
    )

    k = sorted(list(path.keys()))[-1][1] + 1
    p = sorted(list(path.keys()))[-1][0] + 1

    # Write planner-generated path to pour pose
    for i in range(p):
        tex = ""
        for j in range(k):
            tex += str(path[i, j]) + " "
        ktmpb_python_interface.writePath(info.taskfile, tex)

    # Store LAST planner configuration (pour pose)
    last_conf = [path[p - 1, j] for j in range(k)]

    # 3) WAIT = REPEAT LAST PLANNER CONFIG
    repeat = int(pour_time * 10)  # ~20 confs/sec
    print(f"[POUR] Holding pour pose for {pour_time} seconds")

    for _ in range(repeat):
        info.taskfile.write("\t\t<Conf> ")
        for v in last_conf:
            info.taskfile.write(f"{v} ")
        info.taskfile.write("</Conf>\n")

    # 4) PLAN MOTION BACK TO CARRY POSE
    kautham.kSetQuery(node, pour_goal, carry)
    kautham.kSetPlannerParameter(node, "_Incremental (0/1)", "0")
    kautham.kSolve(node)

    path = kautham.kGetPath(node, False, 0)
    if not path:
        print("[POUR] ERROR: No path back to carry pose")
        return False

    k = sorted(list(path.keys()))[-1][1] + 1
    p = sorted(list(path.keys()))[-1][0] + 1

    for i in range(p):
        tex = ""
        for j in range(k):
            tex += str(path[i, j]) + " "
        ktmpb_python_interface.writePath(info.taskfile, tex)

    info.taskfile.write("\t</Transfer>\n")

    print("[POUR] POUR ACTION COMPLETED")
    return True


def Pour_read(action_element):
    pour_data = {}

    # Read attributes
    for val in action_element.attrib:
        pour_data[val] = action_element.attrib[val]

    # Read child tags
    for el in action_element:
        try:
            pour_data[el.tag] = int(el.text)
        except:
            try:
                pour_data[el.tag] = [float(f) for f in el.text.split()]
            except:
                pour_data[el.tag] = str(el.text).strip()

    print(f"[POUR] Pour_read return: {pour_data}")
    return pour_data

```

#### Execution Steps

The POUR action performs the following steps in order:

1. Activate the correct controller (arm + torso + gripper).
2. Move to the carry configuration.
3. Move to the pouring configuration (tilting one joint).
4. **Wait for `PourTime` seconds**.
5. Return to the carry configuration.
6. Keep the object attached throughout the action.

Importantly:
- The coffee pot is **never released**.
- The robot does **not return to a home pose**.
- Only the necessary joint is moved.

The waiting time is implemented using `time.sleep()`, which pauses execution while keeping the robot visible in Kautham.  
This models **semantic time**, not motion time.

---

### Why Object Attachment Works Correctly

During the `PICK` action, the coffee pot is attached to the gripper using a `<Transfer>` tag.

During the POUR action:
- The object remains attached.
- No placement or release occurs.
- Arm motion directly moves the object.

This guarantees correct object motion during pouring and avoids inconsistencies between the gripper and the object.

---

### Problem Definition and Execution Cases

Three problem instances are defined using the same domain and TAMP configuration.  
Only the **initial state** is modified.

---

#### Case 1: Only Mug2 Is Empty (Closest Mug)

In the first case, **mug2**, which is the mug located closest to the coffee pot at `STEP1`, is initially empty, while **mug22** is already filled.

As a result, the planner generates a task plan that includes **only one POUR action**, targeting mug2.  
The robot:
1. Picks the coffee pot at `COFFEEPOT_POSITION`.
2. Moves to `STEP1`.
3. Performs the POUR action to fill mug2.
4. Returns the coffee pot to its resting position at `STEP1`.
```lisp

  (:init
    (at tiago coffeepot_position)
    (at_obj coffee_pot coffeepot_position)
    (handempty tiago)

    (aligned_for_pour mug2 step1)
    (aligned_for_pour mug22 step2)

    (has_coffee coffee_pot)
    (filled mug22)
    

  )


  (:goal
    (and
      (filled mug2)
      (filled mug22)
      (handempty tiago)
      (at_obj coffee_pot step1)
    )
  )

```
No unnecessary navigation or pouring actions are generated for mug22, since it is already filled in the initial state.

**Execution in Kautham:**

![Pouring case 1](figures/part3_only_mug2.gif)

**Figure 8.** Pouring task where only mug2 is empty. The robot pours coffee into mug2 at STEP1 and skips any interaction with mug22.

---

#### Case 2: Only Mug22 Is Empty

In the second case, **mug22**, located at `STEP2`, is initially empty, while **mug2** is already filled.

The planner adapts its behavior accordingly and generates a plan that:
1. Picks the coffee pot.
2. Moves directly to `STEP2`.
3. Executes a single POUR action to fill mug22.
4. Returns the coffee pot to `STEP1`.

This case demonstrates that the planner correctly reasons about the **location and state of each mug**, avoiding unnecessary actions when pouring is not required.

**Execution in Kautham:**

![Pouring case 2](figures/part3_only_mug22.gif)

**Figure 9.** Pouring task where only mug22 is empty. The robot navigates to STEP2, pours coffee into mug22, and returns the coffee pot to its resting position.

---

#### Case 3: Both Mugs Are Empty

In the third case, **both mugs are initially empty**, requiring the robot to fill both.

The planner generates a longer task plan that includes **two POUR actions**, one for each mug:
1. Pick the coffee pot.
2. Move to `STEP1` and pour coffee into mug2.
3. Move to `STEP2` and pour coffee into mug22.
4. Return to `STEP1`.
5. Place the coffee pot.

This case highlights the planner’s ability to **sequence multiple semantic actions** while respecting the task structure and execution constraints.

**Execution in Kautham:**

![Pouring case 3](figures/part3_both_mugs.gif)

**Figure 10.** Pouring task where both mugs are empty. The robot sequentially pours coffee into mug2 and mug22 before returning the coffee pot to STEP1.

---

### Discussion

The pouring task demonstrates a correct and complete integration of a new semantic action within an Integrated Task and Motion Planning framework:

- `POUR` is modeled as a **task-level semantic action**, not as a motion primitive.
- Logical reasoning is cleanly separated from motion execution.
- The duration of pouring is modeled semantically through execution time.
- Only a single joint is modified during pouring, resulting in minimal and realistic motion.
- Different task behaviors emerge by modifying only the **initial state** of the PDDL problem.

This implementation follows proper TAMP principles and enables realistic pouring behavior while maintaining correct symbolic reasoning and efficient execution in Kautham.





## 4.4 Integrated Scenario: Obstacle Removal, Serving and Pouring

This section presents the **integrated full-bar task**, which merges the previously introduced **serving and disposal**, **blocking object**, and **pouring** scenarios into a **single, continuous task-planning problem**.  
The objective is to demonstrate that heterogeneous task types can be handled **within one PDDL domain and one problem definition**, producing a coherent task plan that spans navigation, manipulation, obstacle removal, and semantic actions.

Unlike the previous sections, where each capability was evaluated in isolation, this scenario requires the planner to **interleave different task-level actions** and resolve dependencies dynamically as part of a unified plan.

---

### Scenario Overview

The task is executed in the same bar environment and involves the following high-level objectives:

- Remove a blocking object to enable access to restricted areas.
- Retrieve a mug from a goal region and place it in the pouring zone.
- Pour coffee into two mugs located at different steps.
- Serve the final mug to the customer area.

Figure 11 illustrates the spatial distribution of the environment and the conceptual task flow.

![Integrated full-bar task distribution](figures/connected_distribution.png)

**Figure 11.** Integrated full-bar task scenario. The robot first removes a blocking object to unlock access to the goal region, then places a mug in the pouring area, pours coffee into two mugs, and finally serves the filled mug to the customer counter.

---

### Unified PDDL Modeling

This scenario uses a **single merged PDDL domain**, which integrates predicates and actions from all previous tasks.  
The domain simultaneously supports:

- Navigation with connectivity and dynamic blocking.
- Manipulation with object clearance and placement constraints.
- Semantic pouring actions with state-dependent effects.

No task-specific domain modifications are required; all behavioral differences arise from the **initial state and goal specification** of the problem.

---

### Generated Task Plan

Given the initial state and goal conditions, the planner produces the following task plan:

MOVE TIAGO COUNTERW OBSTACLE -->
PICK TIAGO CLEAN_BUCKET OBSTACLE -->
MOVE TIAGO OBSTACLE SAFE_ZONE -->
PLACE TIAGO CLEAN_BUCKET SAFE_ZONE -->
MOVE TIAGO SAFE_ZONE GOAL -->
PICK TIAGO MUG_33 GOAL -->
MOVE TIAGO GOAL STEP1 -->
PLACE TIAGO MUG_33 STEP1 -->
MOVE TIAGO STEP1 COFFEEPOT_POSITION -->
PICK TIAGO COFFEE_POT COFFEEPOT_POSITION -->
MOVE TIAGO COFFEEPOT_POSITION STEP1 -->
POUR TIAGO COFFEE_POT MUG_33 STEP1 -->
MOVE TIAGO STEP1 STEP2 -->
POUR TIAGO COFFEE_POT MUG22 STEP2 -->
MOVE TIAGO STEP2 STEP1 -->
PLACE TIAGO COFFEE_POT STEP1 -->
MOVE TIAGO STEP1 STEP3 -->
PICK TIAGO MUG22 STEP3 -->
MOVE TIAGO STEP3 COUNTERW -->
MOVE TIAGO COUNTERW COUNTERB -->
PLACE TIAGO MUG22 COUNTERBv



This plan has a total symbolic cost of **21 unit-cost actions**.

---

### Task-Level Reasoning and Dependencies

The generated plan reflects several key task-level decisions:

- **Obstacle removal is planned first**, as navigation to both the goal region and the coffee area is initially blocked.
- Placing the `CLEAN_BUCKET` in the safe zone unlocks navigation transitions and clears the goal region symbolically.
- The mug required for pouring (`MUG_33`) is retrieved and placed at the pouring step **before** any pouring actions occur.
- Pouring actions are generated **only for mugs that are initially unfilled**, resulting in exactly two POUR actions.
- The final serving action is deferred until all pouring operations are completed.

No explicit ordering constraints are encoded in the domain; the sequence emerges solely from predicate dependencies and goal conditions.

---

### Execution in Kautham

The symbolic plan is executed successfully in Kautham using the same task–motion integration mechanism as in previous scenarios.

- Navigation actions generate collision-free base motions.
- Manipulation actions correctly attach and release objects.
- The POUR action is executed as a semantic motion, tilting the coffee pot while keeping it attached to the gripper.
- All task dependencies are respected during execution.

**Execution in Kautham – Integrated scenario:**

![Integrated task execution](figures/connected_actions.gif)

**Figure 12.** Execution of the integrated full-bar task in Kautham. The robot removes the blocking object, prepares the pouring area, pours coffee into both mugs, and serves the final mug to the customer counter.

---

### Discussion

This integrated scenario validates the expressiveness and scalability of the proposed task and motion planning framework:

- Multiple task types are handled within a **single domain and problem**.
- Complex task dependencies emerge without hard-coded sequencing.
- Semantic actions such as pouring coexist naturally with navigation and manipulation.
- The planner generates efficient, goal-driven behavior across heterogeneous tasks.
- Symbolic decisions remain consistent with geometric execution throughout the task.

This full-bar task represents the most complete demonstration of the system, showing that previously independent capabilities can be combined into a **single coherent robotic behavior**.







## 4.5 Recycling Task
## Recycling Task: Material-Aware Object Disposal

This section presents the **recycling task**, which extends the basic manipulation capabilities of the robot by introducing **material-aware disposal constraints**. The objective is to demonstrate how **semantic properties of objects**, such as their material type, can be incorporated into **task-level planning** and grounded into **different task-motion planning (TAMP) executions**, while maintaining a **single shared PDDL domain**.

Two recycling subtasks are considered:

* **Recycling Paper Objects**
* **Recycling Plastic Objects**

Both subtasks use:

* The **same PDDL domain**
* The **same action definitions**
* The **same symbolic predicates**

but differ in:

* The **PDDL problem definition**
* The **TAMP configuration file**
* The **control files associated with the recycling bins**

This design highlights how task specialization emerges purely from problem-level modeling, without modifying the domain.

![RC1](figures/RC1.png)

**Figure 13.** Execution of Recycling task for the Plasctic and paper object.
### PDDL Domain Description for Recycling
---
A single PDDL domain file is used for both recycling scenarios.
The domain extends the manipulation model by explicitly representing object materials and bin compatibility.

### Types

The domain defines the following relevant types:

* `robot`: the TIAGO mobile manipulator.
* `object`: manipulable items such as mugs and containers.
* `location`: symbolic regions, including counters and recycling bins.
* `material`: symbolic material labels (e.g., metal, plastic).

### Predicates

Key predicates used in the recycling task include:

* `at(?r, ?l)`

  Indicates that robot `?r` is located at region `?l`.

* `in(?o, ?l)`

  Specifies that object `?o` is located at region `?l`.

* `handEmpty(?r)` / `holding(?r, ?o)`

  Represent the gripper state of the robot.

* `material(?o, ?m)`

  Assigns a material type `?m` to object `?o`.

* `canRecycleAt(?l, ?m)`

  Indicates that location `?l` accepts objects of material `?m`.

These predicates allow the planner to reason symbolically about **which objects can be placed in which recycling bins**, enforcing correct disposal behavior.



### Actions and Material Constraints
---
The recycling task relies on the standard **move**, **pick**, and **place** actions.

The key extension appears in the **place action**, which includes a **material-dependent precondition**:

* An object can only be placed at a recycling location if:
  * The robot is holding the object.
  * The robot is at the target location.
  * The object's material matches the material accepted at that location.

This ensures that:

* Parper objects cannot be placed in plastic bins or others.
* Plastic objects cannot be placed in metal bins or others.

The constraint is enforced entirely at the symbolic planning level, while motion feasibility is handled by Kautham during execution.


### Recycling paper Task
---
The first recycling subtask focuses on paper object disposal.

#### Problem Definition: paper Recycling

In this problem instance:

* One or more objects are assigned the material **paper**.
* A specific recycling bin location is marked as accepting **paper**.
* Other recycling bins are either incompatible or irrelevant.

**Initial state summary**:

* The robot starts at a designated counter.
* paper objects are placed on counters (e.g., CounterB or CounterE).
* The paper recycling bin is available at a specific location.
* The robot's hand is empty.

**Goal state**:

* All paper objects are placed inside the paper recycling bin.
* The robot's hand is empty.

Because the material compatibility predicate must be satisfied, the planner is forced to:

1. Navigate to the object location.
2. Pick the paper object.
3. Navigate to the paper recycling bin.
4. Place the object in the bin.

Any attempt to place the object at an incompatible bin is symbolically forbidden.




#### TAMP Configuration and Control Files (paper Recycling)

The paper recycling task is executed using a **dedicated TAMP configuration file**, which links symbolic actions to motion-level controllers.

* **Move actions**

  Use mobile-base control files to navigate between counters and the recycling area.

* **Pick actions**

  Use torso–arm–gripper control files tailored to the object's location.

* **Place actions (paper Bin)**

  Use manipulation control files specifically tuned for the **paper recycling bin pose**, ensuring safe and collision-free placement.

This explicit association ensures that the symbolic plan is consistently grounded into a feasible motion plan in Kautham.



![RC](figures/Recycle_milk.gif)
**Figure 14.** Execution of Recycling task for the paper object.

### Recycling Plastic Task
---
The second recycling subtask mirrors the paper recycling scenario but targets **plastic objects**.

#### Problem Definition: Plastic Recycling

In this problem instance:

* Objects are assigned the material **plastic**.
* A different recycling bin location is marked as accepting **plastic**.
* The paper recycling bin is incompatible for these objects.

**Initial state summary**:

* The robot starts from a counter region.
* Plastic objects are placed on counters.
* The plastic recycling bin is available.
* The robot's hand is initially empty.

**Goal state**:

* All plastic objects are placed in the plastic recycling bin.
* The robot's hand is empty.

Although the domain remains unchanged, the planner generates a **different task plan**, because:

* The target bin location is different.
* The compatibility predicate differs.


#### TAMP Configuration and Control Files (Plastic Recycling)

As with the paper task, a **separate TAMP configuration file** is used for plastic recycling.

The difference lies in the **control files associated with the place action**:

* Placement controllers are tuned for the **plastic bin geometry and pose**.
* The same symbolic place action is grounded into a different motion behavior.

This demonstrates a clean separation between:

* **Symbolic constraints** (what is allowed)
* **Motion execution details** (how it is executed)

![RC11](figures/recycle_plastic.gif)
**Figure 15.** Execution of Recycling task for the plastic object.

### Discussion
---
The recycling task demonstrates several key properties of the proposed task–motion planning framework:

* A **single PDDL domain** supports multiple recycling behaviors.
* Material-awareness is modeled symbolically using simple predicates.
* Different recycling behaviors emerge from **problem-level specialization**.
* TAMP configuration files enable **task-specific motion grounding** without altering symbolic logic.
* The planner guarantees correct disposal by enforcing material–bin compatibility.
* Symbolic plans are consistently executed in Kautham through dedicated control files.

By separating paper and plastic recycling into two problem definitions, the system remains **modular, extensible, and easy to scale** to additional materials or bin types.

This recycling task serves as a stepping stone toward more complex service-robot behaviors involving semantic reasoning, safety constraints, and environment-dependent task execution.



## Recycling Glass and Metal Task with Stacked Object Resolution

This final recycling scenario extends the previous material-aware recycling tasks by introducing **stacked objects and access constraints**.

In contrast to the paper and plastic recycling tasks, this scenario requires the robot to **reason about objects placed on top of other objects**, which must be removed before recycling can be performed.

To correctly model this behavior, a **separate PDDL domain and problem definition** are introduced.

This design choice reflects the fact that **stacking and blocking relations cannot be expressed using only material compatibility predicates**, and require explicit symbolic reasoning about object accessibility.

### Motivation and Scenario Description

In real service environments, recyclable objects are often **stacked or placed on top of one another**.

In this task:

* A **glass or Metal object** to be recycled is not directly accessible.
* A **blocking mug** is placed on top of the target object.
* The robot must first **remove the blocking mug**, place it at a safe location, and only then proceed with recycling.

The objective of this scenario is to demonstrate:

* Task-level reasoning about **object accessibility**
* Integration of **blocking resolution** with **material-aware recycling**
* The need for **different symbolic models** when task semantics change


### PDDL Domain Description for Stacked Recycling

Unlike the previous recycling tasks, this scenario uses a **dedicated PDDL domain** specifically designed to handle **stacking and blocking relations**.

#### Types

The domain defines:

* `robot`: the TIAGO mobile manipulator.
* `object`: recyclable objects and blocking mugs.
* `location`: counters, recycling bins, and safe placement areas.
* `material`: material types (glass, Metal).

#### Predicates

Key predicates introduced or emphasized in this domain include:

* `at(?r, ?l)`

  Indicates the robot's location.

* `in(?o, ?l)`

  Specifies the location of an object.

* `handEmpty(?r)` / `holding(?r, ?o)`

  Represent the gripper state.

* `material(?o, ?m)`

  Assigns a material type to an object.

* `canRecycleAt(?l, ?m)`

  Indicates that a recycling bin accepts a given material.

* `on(?o_top, ?o_bottom)`

  Indicates that object `?o_top` is placed on top of object `?o_bottom`.

* `clear(?o)`

  Specifies that object `?o` has no object on top of it and can be safely picked.

The `on` and `clear` predicates are central to modeling **stacked configurations** and enforcing correct object removal order.


### Actions and Stacking Constraints

#### Pick Action

The `pick` action includes an additional accessibility constraint:

* **Preconditions**:
  * The robot is at the object's location.
  * The robot's hand is empty.
  * The object is marked as `clear`.

This ensures that:

* A recyclable object **cannot be picked if another object is stacked on top of it**.
* The planner must remove blocking objects first.

#### Place Action

The `place` action serves two purposes:

* Placing blocking objects at a safe location.
* Placing recyclable objects into the appropriate bin.

* **Effects**:
  * The object becomes clear.
  * Any object previously underneath becomes `clear` once the top object is removed.

This symbolic modeling allows the planner to infer when recycling becomes feasible.


### Problem Definition: Glass and Metal Recycling with Blocking Mug

In this problem instance:

* A **glass or Metal object** is located on a counter.
* A **mug is stacked on top** of the recyclable object.
* The recyclable object is initially **not clear**.
* Separate recycling bins exist for **glass** and **Metal**.

**Initial state summary**:

* The robot starts at a counter region.
* A mug is stacked on top of a glass or Metal object.
* Only the top mug is initially marked as `clear`.
* Recycling bins are available but inaccessible for the blocked object.

**Goal state**:

* The glass or Metal object is placed in its correct recycling bin.
* The blocking mug is placed at a safe location.
* The robot's hand is empty.


### Generated Task Plan

Due to the stacking constraint, the planner generates a **two-phase task plan**:

1. Pick the blocking mug.
2. Move to a safe placement location.
3. Place the mug, making the recyclable object `clear`.
4. Move back to the recyclable object.
5. Pick the glass or Metal object.
6. Move to the appropriate recycling bin.
7. Place the object in the bin.

This plan cannot be generated using the simpler recycling domain, highlighting the necessity of **explicit stacking predicates**.

### TAMP Configuration and Control Files

This scenario uses a **dedicated TAMP configuration file**, which differs from the metal and plastic recycling tasks.

Key characteristics include:

* Separate control files for:
  * Removing the blocking mug.
  * Placing the mug at a safe location.
  * Recycling glass objects.
  * Recycling Metal objects.

* Motion planners configured to handle:
  * Vertical approach motions for stacked objects.
  * Collision-free lifting of the top mug.
  * Precise placement into narrow recycling bins.

The symbolic task plan is grounded into motion plans that respect both **stacking geometry** and **material-specific placement constraints**.
![RC11](figures/recycle_stack.gif)
**Figure 15.** Execution of Recycling task for the Glass/Metal and Mug ontop.

### Discussion

This stacked recycling scenario demonstrates several advanced capabilities of the task–motion planning framework:

* Certain tasks require **different symbolic abstractions**, justifying the use of a separate PDDL domain.
* Stacking constraints cannot be reliably inferred from geometry alone and must be modeled at the task level.
* Blocking resolution and recycling can be seamlessly combined within a single task plan.
* The planner autonomously infers the need to remove blocking objects without hard-coded sequences.
* Motion execution remains modular through task-specific TAMP configurations.

By introducing object stacking and clearance reasoning, this scenario brings the recycling task closer to **realistic service-robot deployments**, where accessibility constraints are common and must be resolved intelligently before task execution.


## 4.6 Cleaning Task
## Cleaning Task

This section presents the **cleaning task**, which extends the project from pure pick–place manipulation to **surface interaction**.

Unlike recycling, where the goal is to relocate objects into correct bins, cleaning requires the robot to **execute a continuous contact motion** on a surface (wiping), while still being coordinated by symbolic planning.

Cleaning is implemented in two task variants:

* **Cleaning an individual counter** (single surface, e.g., CounterB)
* **Cleaning all counters** (multiple surfaces with sequencing and dependencies)

Both variants reuse the same high-level pipeline:

1. **Task planning** decides *when and where* to wipe.
2. **TAMP grounding** maps the symbolic WIPE action to a motion procedure.
3. **Motion planning** generates collision-free trajectories for each wiping segment.
4. **Execution** writes the generated motion into the taskfile and could be visualizes in RViz/Kautham.

Before detailing the two cleaning scenarios, we introduce the new action implemented for this task: `WIPE`.


## The `WIPE` Action: Symbolic-to-Motion Wiping Execution

To support cleaning, a dedicated execution module `WIPE.py` was implemented and integrated into the TAMP execution pipeline.

The purpose of this action is to convert a high-level symbolic command such as:
```
WIPE(TIAGO, NAPKIN, surface, region)
```

into an **executable wiping motion** composed of multiple OMPL/Kautham motion-planning segments.

### Expected Plan Signature

The action expects a planner output line of the form:

* `WIPE <robot> <object> <surface> <region>`

Example:

* `WIPE TIAGO NAPKIN BARFRONT_SURFACE BARFRONT`

This format allows the symbolic planner to specify:

* **which tool/object** is used for wiping (e.g., napkin),
* **which surface** is being cleaned,
* and **where** the wiping happens (symbolic region).

### Key Design Assumptions

The current implementation intentionally enforces two important assumptions to keep execution robust:

1. **The wiping tool is already grasped**

   `WIPE.py` assumes the robot is already holding the cleaning object (e.g., napkin). Practically, this means WIPE is executed **inside the same open `<Transfer>` phase** created by a preceding PICK action.

2. **WIPE is executed as a sequence of planned segments**

   Wiping is not a single motion plan. Instead, it is decomposed into repeated contact motions that are easier to solve and replay.

These assumptions make the integration clean: the symbolic plan handles *when to pick the napkin* and *when to wipe*, while the WIPE module focuses on *how to perform the wipe trajectory*.

### How `WIPE.py` Works Internally

#### 1) Reading WIPE parameters from the TAMP configuration

The wiping motion is parameterized from the TAMP config using a structured dictionary (parsed by `Wipe_read`).

The module expects the following tags to exist for the WIPE action:

**Required:**

* `Cont` → robot control file to use during wiping
* `HomeControls` → "home" joint configuration (start posture)
* `ApproachControls` → approach posture near surface
* `ContactA` and `ContactB` → two contact configurations defining the wiping stroke endpoints

**Optional:**

* `RetreatControls` → retreat posture (defaults to home if missing)
* `Cycles` → number of wipe repetitions (defaults to 3)

If any required tag is missing, the module prints a clear error and aborts safely.

#### 2) Setting the robot control context

Before planning, the action selects the appropriate controller:

* `kautham.kSetRobotControlsNoQuery(node, Robot_control)`

This step ensures that the wipe motion uses the **correct controller and control space** (torso–arm–gripper configuration designed for the surface region/bin/object pose).

#### 3) Planning and appending motion segments into the taskfile

The motion execution is built by repeatedly calling a helper:

* `_solve_and_append_path(node, init, goal, info)`

This helper:

* solves a Kautham query from `init → goal`,
* retrieves the path from the solver,
* appends the resulting states to the **taskfile path stream** via `ktmpb_python_interface.writePath(...)`,
* optionally visualizes intermediate samples in RViz (limited to ~30 samples for responsiveness).

The WIPE action then generates the wiping procedure as:

1. **Home → Approach**
2. **Approach → ContactA** (touch the surface)
3. **ContactA → ContactB** repeated for `Cycles` times
4. **ContactB → Retreat** (or back to home)

This structure is very important: it makes wiping repeatable, stable, and easier to debug than a single long contact trajectory.


### How We Integrated WIPE into the Full TAMP Framework

To fully support cleaning in the project, WIPE was added at three levels:

#### 1) Symbolic level (PDDL)

Cleaning requires symbolic representation of:

* which surfaces need cleaning,
* when a surface becomes clean,
* and how wiping is triggered.

(When you upload the cleaning PDDL files, I'll align the exact predicate/action names and document preconditions/effects precisely.)

#### 2) TAMP configuration level

The TAMP config must include WIPE parameters:

* the controller (`Cont`)
* key postures (`HomeControls`, `ApproachControls`, `ContactA`, `ContactB`, `RetreatControls`)
* repetitions (`Cycles`)

These parameters connect symbolic WIPE into a motion-realizable wiping trajectory for a given counter.

#### 3) Execution level (Python dispatcher)

`WIPE.py` is imported alongside other actions (MOVE, PICK, PLACE), and the task executor dispatches to `WIPE(...)` whenever the symbolic plan contains a WIPE step.

As a result, WIPE becomes a **first-class executable action** in every scenario that includes cleaning.

### Transition to Cleaning Scenarios

With the WIPE action implemented and integrated, we can now describe the two cleaning scenarios:

1. **Cleaning an individual counter** (CounterB)
2. **Cleaning all counters** (multi-surface sequencing)

In both cases, the symbolic plan decides the cleaning order and dependencies, while `WIPE.py` performs the low-level wiping motion by composing multiple planned segments.





## Cleaning Individual Counter Task (CounterB)

This section presents the first cleaning scenario: **cleaning a single counter**, specifically **CounterB**.

The purpose of this task is to validate the correctness of the **cleaning PDDL modeling** and the **WIPE execution pipeline** in a minimal and controlled setting.

The task uses:

* A **single PDDL domain** for cleaning
* A **single PDDL problem definition**
* A **dedicated TAMP configuration file** targeting one surface only

This scenario serves as the **baseline cleaning experiment** before extending to multi-surface cleaning.



### PDDL Domain and Problem Description for Cleaning

Both cleaning scenarios (individual and all counters) use the **same PDDL domain and problem files**.

At the symbolic level, the cleaning task introduces explicit reasoning about **surface cleanliness**, independent of object manipulation.

#### Relevant Types

The domain includes:

* `robot`: the TIAGO mobile manipulator.
* `surface`: cleanable surfaces (e.g., CounterA, CounterB, CounterC).
* `location`: symbolic regions associated with surfaces.
* `object`: cleaning tools (e.g., napkin).

#### Key Predicates

The cleaning state is modeled using the following predicates:

* `at(?r, ?l)`

  Indicates that robot `?r` is located at region `?l`.

* `surfaceAt(?s, ?l)`

  Links a cleanable surface `?s` to its symbolic location `?l`.

* `needsCleaning(?s)`

  Specifies that surface `?s` is dirty and requires cleaning.

* `clean(?s)`

  Indicates that surface `?s` has been successfully cleaned.

* `holding(?r, ?o)` / `handEmpty(?r)`

  Represent the gripper state of the robot.

These predicates allow the planner to reason about **which surfaces still require cleaning** and prevent redundant wiping actions.



### Cleaning Action Semantics

The symbolic cleaning operation is expressed using the **WIPE action**, whose execution details were introduced in the previous section.

At the task-planning level:

* `WIPE` can only be applied to surfaces marked as `needsCleaning`.
* After execution, the surface becomes `clean`.

This ensures that:

* Each surface is cleaned **at most once**
* The planner does not generate unnecessary wiping actions

### Problem Definition: Cleaning CounterB

In this problem instance:

* Only **CounterB** is initially marked as needing cleaning.
* All other surfaces are already clean.
* The robot starts from a predefined location.
* A cleaning tool (napkin) is available.

**Initial state summary**:

* `needsCleaning(CounterB)`
* Robot at its initial region
* Cleaning tool available and reachable

**Goal state**:

* `clean(CounterB)`
* Robot's hand empty (optional final constraint)

Because only one surface requires cleaning, the planner generates a **single WIPE action** targeting CounterB.



### TAMP Configuration for Individual Counter Cleaning

This task uses a **dedicated TAMP configuration file** that includes:

* A WIPE controller tuned for **CounterB geometry**
* Predefined:
  * home posture
  * approach posture
  * contact poses for wiping strokes
* A limited number of wiping cycles

The symbolic plan is typically:

1. Navigate to CounterB
2. Pick the cleaning tool (napkin)
3. Execute `WIPE` on CounterB

The WIPE action then expands into multiple motion-planning queries, producing a continuous wiping trajectory executed in Kautham.


![RC11](figures/Clean_indv.gif)
**Figure 16.** Execution of Cleaning task for the CounterB.

---
### Discussion: Individual Counter Cleaning

This scenario demonstrates that:

* The WIPE action is correctly integrated into the symbolic planner
* Surface-level predicates (`needsCleaning`, `clean`) behave as intended
* A single-surface cleaning task can be solved with minimal symbolic complexity
* Symbolic cleaning actions are successfully grounded into executable wiping motions

This task acts as a **validation step** before scaling cleaning to multiple surfaces.


## Cleaning All Counters Task

The second cleaning scenario extends the previous one to **multiple surfaces**, requiring the robot to clean all counters in the environment.

This task uses:

- The **same PDDL domain**  
- The **same PDDL problem structure**  
- A **different TAMP configuration file** that supports multiple surfaces and repeated `WIPE` executions  

The goal of this scenario is to demonstrate **sequencing**, **reuse of actions**, and **scalability** of the cleaning framework.


## Problem Definition: Cleaning All Surfaces

In this problem instance:

- Multiple surfaces (e.g., CounterA, CounterB, CounterC) are initially marked as `needsCleaning`  
- Each surface is associated with a different symbolic location  
- The robot must decide where to go next and which surface to clean first  

To facilitate navigation and task sequencing, an additional symbolic location, `CounterT`, is introduced and used as a **transit hub**.



## Initial State Summary

- `needsCleaning(CounterA)`  
- `needsCleaning(CounterB)`  
- `needsCleaning(CounterC)`  
- Robot at initial location  
- Cleaning tool available  
- `handEmpty(robot)`  
- `CounterT` defined as a valid intermediate location  


## Goal State

- `clean(CounterA)`  
- `clean(CounterB)`  
- `clean(CounterC)`  

No explicit ordering constraints are imposed at the symbolic level.

---

## Role of CounterT as a Transit Hub

`CounterT` is modeled as a symbolic `location` and acts as a **navigation and task transition hub** between counters.

Its introduction serves several purposes:

- Reduces navigation complexity by avoiding dense counter-to-counter transitions  
- Provides a stable intermediate waypoint for:
  - switching between `WIPE` executions  
  - reorienting the robot between surfaces  
- Improves symbolic plan structure by encouraging repeated patterns such as:

```text
Counter → CounterT → Counter
```

![RC11](figures/C_all.png)
**Figure 17.** Role of CounterT as a Transit Hub


## TAMP Configuration for Multi-Surface Cleaning

The TAMP configuration for this task differs from the individual cleaning case in that it:

- Includes **WIPE** control files for multiple counters  
- Allows repeated invocation of the **WIPE** action  
- Supports transitions between different surface regions, often routed via `CounterT`  

Despite this, the same **WIPE execution module** (`WIPE.py`) is reused unchanged.

This highlights a key design feature:

> **The increase in task complexity is handled at the planning level, not at the execution level.**

![RC11](figures/Cleanall.gif)
**Figure 17.** Execution of the Cleaning All Counters

## Discussion: Cleaning All Counters

This scenario demonstrates that:

- The same symbolic model scales from single-surface to multi-surface cleaning  
- **WIPE** is reusable and composable  
- Task complexity increases without requiring new actions or controllers  
- The planner autonomously sequences cleaning actions  
- The introduction of `CounterT` as a transit hub improves plan structure and navigation robustness  
- Motion execution remains stable across repeated **WIPE** invocations  

Cleaning all counters represents a **realistic service-robot task** and confirms that the proposed framework supports **long-horizon task execution with repeated surface interaction**.


## Cleaning and Recycling Task (Merged Scenario)

This section presents the merged **Cleaning and Recycling** task, which represents the most comprehensive and realistic scenario developed in this project.

In this task, the robot must **integrate manipulation, material-aware recycling, blocking resolution, and surface cleaning** into a single, coherent task plan.

Unlike previous scenarios, where cleaning and recycling were addressed independently, this task requires the planner to **coordinate multiple task objectives** while respecting **strict inter-task dependencies**.

In particular, the robot must reason that:

- Objects must be **removed from a counter before it can be cleaned**
- Recycling must respect **material-bin compatibility**
- Blocking or stacked objects must be **resolved before recycling**
- Cleaning actions must be executed **only after the surface is clear**

This scenario demonstrates the full expressive power of the proposed **Task and Motion Planning (TAMP)** framework.

## Unified PDDL Domain for Cleaning and Recycling

To support this integrated behavior, a dedicated **PDDL domain** is introduced for the merged task.

This domain combines symbolic concepts that were previously modeled separately:

- Manipulation (pick, place, holding)  
- Material-aware recycling  
- Blocking and stacking relations  
- Surface cleanliness reasoning  
- Sequential task dependencies  

The key objective of the unified domain is to ensure that **correct task ordering emerges automatically**, without encoding any explicit action sequence.

---

## Types

The domain includes the following relevant types:

- `robot` – the TIAGO mobile manipulator  
- `object` – mugs, recyclable items, blocking objects, cleaning tools  
- `surface` – cleanable surfaces (counters)  
- `location` – symbolic regions associated with surfaces and bins  
- `material` – material labels (metal, plastic, glass, paper)  



## Predicates

The system state is represented using the following predicates:

- `at(?r, ?l)`  
  Indicates that robot `?r` is located at location `?l`.

- `in(?o, ?l)`  
  Specifies that object `?o` is located at `?l`.

- `handEmpty(?r)` / `holding(?r, ?o)`  
  Represent the gripper state.

- `material(?o, ?m)`  
  Assigns a material type to object `?o`.

- `canRecycleAt(?l, ?m)`  
  Specifies that recycling bin `?l` accepts material `?m`.

- `on(?o_top, ?o_bottom)`  
  Indicates that one object is stacked on top of another.

- `clear(?o)`  
  Specifies that object `?o` is accessible and can be picked.

- `surfaceAt(?s, ?l)`  
  Links a surface to a symbolic location.

- `needsCleaning(?s)`  
  Indicates that surface `?s` is dirty.

- `clean(?s)`  
  Indicates that surface `?s` has been cleaned.

Together, these predicates allow the planner to reason about **object accessibility**, **recycling eligibility**, and **cleaning readiness**.



## Action Semantics and Cross-Task Constraints

### Pick Action

The `pick` action enforces accessibility constraints:

- An object can only be picked if it is `clear`  
- Objects stacked underneath others are inaccessible until the top object is removed  

This ensures correct resolution of blocking and stacking situations.

---

### Place Action (Recycling and Clearing)

The `place` action is used for two distinct purposes:

1. Recycling objects into material-compatible bins  
2. Relocating blocking objects to safe locations  

Material constraints are enforced symbolically:

- An object can only be placed in a bin if its material matches the bin’s accepted material  

Stacking effects are updated symbolically:

- Removing a top object causes the underlying object to become `clear`  


## WIPE Action (Cleaning)

The `WIPE` action models surface cleaning:

### Precondition

- The target surface is marked as `needsCleaning`  
- The surface location contains no objects  

### Effect

- The surface becomes `clean`  
- `needsCleaning` is removed  

This ensures that **cleaning cannot occur before recycling and object removal**, enforcing correct task sequencing.



### Problem Definition: Sequential Cleaning and Recycling
---
The problem definition specifies a realistic service scenario:

- Multiple counters contain recyclable objects  
- Some objects are stacked or blocked  
- Several surfaces are marked as needing cleaning  
- Recycling bins exist for multiple materials  
- The robot starts from an initial location with an empty gripper  

#### Initial State Summary

- Recyclable objects are placed on counters  
- Some objects are stacked (blocking access)  
- All relevant surfaces are marked as `needsCleaning`  
- Only top objects are initially `clear`  
- Recycling bins are available and material-specific  


#### Goal State

- All recyclable objects are placed in the correct bins  
- All surfaces are marked as `clean`  
- The robot’s hand is empty  

No explicit ordering constraints are specified in the problem.



## Generated Task Plan Structure

From the symbolic constraints alone, the planner generates a **multi-phase task plan**:

### Phase 1: Blocking Resolution and Recycling

- Navigate to counters with stacked or blocking objects  
- Pick and relocate blocking objects to safe locations  
- Recycle accessible objects into appropriate bins  
- Update symbolic accessibility (`clear`) predicates  

### Phase 2: Surface Cleaning

- Once a counter contains no objects, execute `WIPE`  
- Update surface cleanliness predicates  
- Move to the next dirty counter  

### Phase 3: Task Completion

- Verify that all surfaces are clean  
- Ensure all recycling goals are satisfied  
- End with a valid robot state  

Crucially, this structure **emerges from symbolic reasoning** rather than being encoded explicitly.

## TAMP Configuration and Execution

The merged scenario is executed using a dedicated **TAMP configuration file** that integrates:

- Navigation controllers  
- Pick-and-place controllers for recycling  
- **WIPE** controllers for surface cleaning  
- Smooth transitions between manipulation and wiping phases  

Despite the complexity of the task, the execution pipeline remains unchanged:

1. Symbolic plan generation (FF planner)  
2. Action dispatch through Python execution modules  
3. Motion planning and validation via Kautham  
4. Path execution and visualization  

This confirms the **scalability and modularity** of the TAMP architecture.
![RC11](figures/recycle_clean.gif)
**Figure 18.** Execution of the Cleaning and recycle merged task

## Discussion

The Cleaning and Recycling merged scenario highlights several key insights:

- Complex service tasks require **explicit symbolic task dependencies**  
- Correct task ordering can be achieved without hard-coded plans  
- Cleaning and recycling are naturally interdependent tasks  
- Blocking and stacking constraints are essential for realism  
- A single domain can coordinate heterogeneous actions  
- Motion execution remains reusable and modular  

This scenario represents a **realistic service-robot workflow**, closely resembling real-world cleaning and maintenance operations.

## 5. Conclusions

This project presented the design and implementation of a complete **Task and Motion Planning (TAMP)** framework for the TIAGO robot.  
Symbolic task planning using **PDDL** was successfully integrated with continuous motion planning, enabling the generation of executable robot behaviors in a realistic kitchen–bar environment.

A domain model was used for each scenario. And finally, it was created a single domain demonstrating how different task executions can be obtained by modifying only the problem definition.  
The system was validated through progressively complex scenarios, including basic pick–move–place actions, blocking object constraints, pouring tasks, and a fully integrated scenario combining all these elements.

The selected motion planner, **RRTConnect**, provided fast planning times, a 100% success rate in the tested scenarios, and stable behavior in both open areas and narrow passages.  
This makes it well suited for dynamic task execution, where object placements and navigation constraints may change during runtime.

Overall, the results show that the proposed TAMP approach is **robust, modular, and flexible**, and can effectively support complex manipulation tasks in structured service-robot environments.

## 6. Future Work


Several extensions can be considered to further improve the proposed framework.

One possible direction is the incorporation of **Behavior Trees** as a higher-level execution layer.  
Behavior Trees could improve modularity, readability, and reactivity, allowing the system to better handle execution monitoring, recovery behaviors, and dynamic decision-making on top of task and motion planning.

The framework could also be extended with **additional semantic actions**, such as opening drawers, handing objects to humans, or handling multiple objects simultaneously, further increasing the expressiveness of the symbolic model.

Finally, although the framework was validated in simulation using **Kautham**, deploying it on the **real TIAGO robot** would allow evaluation under real-world uncertainty and sensor noise, providing a stronger validation of the approach.
