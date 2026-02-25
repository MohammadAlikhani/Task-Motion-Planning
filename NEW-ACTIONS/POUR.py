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
