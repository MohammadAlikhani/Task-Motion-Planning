import kautham_ros.kautham_ros_interface_python as kautham
import ktmpb_python_interface

from collections import defaultdict
import time

global wipe
wipe = defaultdict(lambda: defaultdict(dict))


def _solve_and_append_path(node, init, goal, info, label="[WIPE]"):
    """
    Solve a Kautham query from init->goal and append the resulting path to the taskfile.
    Assumes we're currently inside the correct taskfile section:
      - If graspedobject=True, we should already be inside <Transfer ...> opened by PICK.
      - If graspedobject=False, caller should decide whether to open <Transit> (we don't here).
    """
    print(f"{label} Setting query init->goal")
    kautham.kSetQuery(node, init, goal)

    # Visualize init:
    ktmpb_python_interface.ktmpbMoveRobot(node=node, controls=init, sample_type="init")

    print(f"{label} Solving query")
    kautham.kSetPlannerParameter(node, "_Incremental (0/1)", "0")
    kautham.kSolve(node)
    path = kautham.kGetPath(node, False, 0)

    if not path:
        print(f"{label} **************************************************************************")
        print(f"{label} GetPath Failed! Infeasible motion segment.")
        print(f"{label} **************************************************************************")
        return False

    # Write confs:
    k = sorted(list(path.keys()))[-1][1] + 1  # joints
    p = sorted(list(path.keys()))[-1][0] + 1  # points

    max_vis_steps = min(p, 30)
    visualize_indices = set(int(i * p / max_vis_steps) for i in range(max_vis_steps))

    for i in range(p):
        tex = ""
        for j in range(k):
            tex += str(path[i, j]) + " "
        ktmpb_python_interface.writePath(info.taskfile, tex)

        if i in visualize_indices and getattr(node, "show_rviz", False):
            ktmpb_python_interface.ktmpbMoveRobot(node=node, sample_type="path", sample_index=i)
            time.sleep(0.05)

    # Visualize goal:
    ktmpb_python_interface.ktmpbMoveRobot(node=node, controls=goal, sample_type="goal")
    return True

def WIPE(node, wipe, info, Line):
    """
    Execute the WIPE action. It expects a plan line of the form:
        WIPE <robot> <object> <surface> <region>
    e.g.:
        WIPE TIAGO NAPKIN BARFRONT_SURFACE BARFRONT

    This implementation assumes the object (napkin) is already grasped
    (info.graspedobject == True) and that we are writing into the open
    <Transfer> section of the taskfile.
    """
    print("[WIPE] **************************************************************************")
    print("[WIPE]   WIPE ACTION")
    print("[WIPE] **************************************************************************")

    # Parse plan tokens: action, robot, object, surface, region
    action = Line[0]
    rob    = Line[1]
    obj    = Line[2] if len(Line) > 2 else ""
    surface= Line[3] if len(Line) > 3 else ""
    region = Line[4] if len(Line) > 4 else ""
    print(f"[WIPE] {action} {rob} obj={obj} surface={surface} region={region}")
    print(f"[WIPE] wipe[]: {wipe}")

    # Safety check: ensure the napkin is grasped
    if not info.graspedobject:
        print("[WIPE] ERROR: WIPE called but no object is grasped. Pick the napkin first so <Transfer> is open.")
        return False

    # Required tags from the tampconfig
    try:
        Robot_control = wipe["Cont"]
        home      = wipe["HomeControls"]
        approach  = wipe["ApproachControls"]
        contact_a = wipe["ContactA"]
        contact_b = wipe["ContactB"]
        retreat   = wipe.get("RetreatControls", home)
        cycles    = int(wipe.get("Cycles", 3))
    except Exception as e:
        print(f"[WIPE] ERROR: Missing required WIPE tags in tampconfig: {e}")
        print("[WIPE] Required: Cont, HomeControls, ApproachControls, ContactA, ContactB (RetreatControls optional), Cycles optional")
        return False

    # Set the robot to use the specified control set
    print(f"[WIPE] Setting robot controls: {Robot_control}")
    kautham.kSetRobControlsNoQuery(node, Robot_control)

    if "Obj" in wipe:
        print(f"[WIPE] Using cleaning tool/object (for info): {wipe['Obj']}")

    # 1) Move from current configuration to the home posture
    print("[WIPE] Segment: home -> approach")
    if not _solve_and_append_path(node, home, approach, info, label="[WIPE]"):
        return False

    # 2) Move from approach to first contact
    print("[WIPE] Segment: approach -> contactA (touch)")
    if not _solve_and_append_path(node, approach, contact_a, info, label="[WIPE]"):
        return False

    # 3) Perform the wiping cycles between ContactA and ContactB
    current = contact_a
    for c in range(cycles):
        print(f"[WIPE] Wipe cycle {c+1}/{cycles}: contactA -> contactB")
        if not _solve_and_append_path(node, current, contact_b, info, label="[WIPE]"):
            return False
        current = contact_b

        print(f"[WIPE] Wipe cycle {c+1}/{cycles}: contactB -> contactA")
        if not _solve_and_append_path(node, current, contact_a, info, label="[WIPE]"):
            return False
        current = contact_a

    # 4) Retreat to the safe pose
    print("[WIPE] Segment: contactA -> retreat")
    if not _solve_and_append_path(node, contact_a, retreat, info, label="[WIPE]"):
        return False

    print("[WIPE] Completed successfully.")
    return True

def Wipe_read(action_element):
    """
    Parse a WIPE action from the tampconfig XML and return a dictionary with the values.
    Supported tags:
      - Rob (string)
      - Obj (string)
      - Cont (string)
      - HomeControls (list[float])
      - ApproachControls (list[float])
      - ContactA (list[float])
      - ContactB (list[float])
      - RetreatControls (list[float], optional)
      - Cycles (int, optional)
    """
    wipe_data = {}

    for el in action_element:
        tag = el.tag
        txt = (el.text or "").strip()
        # Parse integers, floats, or strings appropriately
        try:
            wipe_data[tag] = int(txt)
        except ValueError:
            try:
                wipe_data[tag] = [float(x) for x in txt.split()]
            except ValueError:
                wipe_data[tag] = txt

    print(f"[WIPE] Wipe_read return: {wipe_data}")
    return wipe_data

