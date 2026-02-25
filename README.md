# Project Structure and Guide

This repository contains the full implementation and documentation of a project on  
**Integrated Task and Motion Planning (TAMP)** using the **TIAGO mobile manipulator**.

The repository is structured to clearly separate:
- documentation and reports,
- motion-planning benchmarks,
- geometric models,
- symbolic task-planning scenarios,
- and executable TAMP configurations.

This guide explains **where to find each component** and **how the project is organized**.

---

## 1. Documentation and Reports

### `final_report/`
This folder contains the **final project report**, written in **Markdown format**.  
It documents:
- the TAMP framework,
- the symbolic domains and problems,
- the developed task scenarios,
- and the execution results.


---

### `mp_report/`
This folder contains the **motion planning benchmarking study**.
It includes the evaluation and comparison of different OMPL planners and parameters in a cluttered kitchen–bar environment.

> **Note:**  
> The motion-planning analysis is **not reproduced in the final report**.  
> It can be consulted separately in this folder if further details on planner selection are required.

---

## 2. Planning Project (The Main Implementation)

All task and motion planning material is located inside the **`planning_project/`** folder.  
This is the main folder to explore when running or inspecting the implemented scenarios.

---

### 2.1 `planning_project/models/`

This folder contains all **geometric and kinematic models** used in the project:
- the **TIAGO robot model**,
- environment elements,
- obstacles and objects.


---

### 2.2 `planning_project/developed_scenarios/`

This folder contains the **implemented task-planning scenarios**.  
Each scenario is placed in its **own subfolder**, for example:

- `simple_pick_move_place`
- `blocking_task`
- `pouring_task`
- `cleaning_task`
- `recycling_task`
- `preliminary_motion_project`

Each scenario folder is designed to be **self-contained** and typically includes:

#### Core files (most important)
- **PDDL domain and problem files**, defining the symbolic task model.
- **Task files**, which can be executed directly in **Kautham**.
- A **TAMP configuration file**, which:
  - links the domain and problem,
  - selects the motion planner (RRTConnect),
  - and connects symbolic actions to motion controllers.
- A scenario configured to run using **RRTConnect** as the motion planner.

#### Execution resources
- **Control files**, defining how MOVE, PICK, PLACE, and other actions are executed at the motion level.
- Additional configuration files required by Kautham.

---

### 2.3 Shared and Auxiliary Folders Inside Scenarios

Some scenario folders contain additional directories such as:
- **`ALL_PDDL/`**
- **`ALL_TASK_FILES/`**

These folders group **PDDL domains, problems, or task files reused from other scenarios**.
They are provided to:
- simplify reuse across scenarios,
- and allow easy comparison between different tasks.

In some cases, you may also find:
- older domain versions,
- previous TAMP or task configurations.

These files are **optional** and are kept only to document the **development process** of the project.

---

## 3. New Semantic Actions

### `NEW-ACTIONS/`

This folder contains the Python implementations of **new semantic actions** developed specifically for this project.

In particular:
- `POUR` action
- `CLEAN` action

These actions extend the standard **MOVE–PICK–PLACE** set and are integrated into the TAMP pipeline through dedicated control files.  
They are used in the **pouring**, **cleaning**, and **integrated task scenarios**.


---

## 4. Notes
- To build the taskfiles for the cleaning, recycling and recyclingcleaning tasks please folder models2.
- All final scenarios use **RRTConnect** as the motion planner.
- The repository is organized to clearly distinguish **symbolic planning**, **motion planning** and **execution**.
- Optional folders are included for completeness but are not required to run the final experiments.
