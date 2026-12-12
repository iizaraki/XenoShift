"""Bake Heatblast's 60 Hz ready stance and running cycles on the project armature.
Run build_locomotion(rig) with Heatblast_Punch01 present. No save or export.
"""
from math import cos, sin, tau, radians, sqrt

import bpy
from mathutils import Matrix, Quaternion, Vector


INTERVALS = {"Ready": 144, "Run": 28, "Sprint": 22}
SIDES = ((".L", 1), (".R", -1))


def _turn(x=0, y=0, z=0):
    return (Quaternion((0, 0, 1), radians(z)) @ Quaternion((0, 1, 0), radians(y))
            @ Quaternion((1, 0, 0), radians(x)))


# Time, ankle travel along +Y, sole clearance, foot pitch. Feet travel backward
# under the body in stance, roll off the toe, then fold up on recovery.
_GAIT = (
    (0.00, -.455, .000, -7),
    (0.08, -.205, .000, 0),
    (0.19,  .128, .000, 0),
    (0.28,  .395, .000, 13),
    (0.36,  .602, .000, 34),
    (0.48,  .825, .198, 58),
    (0.59,  .825, .358, 67),
    (0.70,  .418, .419, 52),
    (0.82, -.244, .315, 18),
    (0.93, -.570, .120, -9),
    (1.00, -.455, .000, -7),
)


def _foot_phase(u):
    # Periodic cubic Hermite. The duplicate endpoints share a velocity.
    n = len(_GAIT) - 1

    def tangent(i, channel):
        before, at, after = _GAIT[(i-1) % n], _GAIT[i % n], _GAIT[(i+1) % n]
        rise = at[channel] - before[channel]
        fall = after[channel] - at[channel]
        if rise * fall <= 0:
            return 0
        return (rise + fall) / ((after[0] - before[0]) % 1)

    i = next(i for i in range(n) if u <= _GAIT[i+1][0])
    a, b = _GAIT[i:i+2]
    span = b[0] - a[0]
    t = (u-a[0])/span
    w = t*t*(3-2*t)
    return tuple((1-w)*a[j] + w*b[j] + span*t*(1-t) *
                 ((1-t)*tangent(i,j)-t*tangent(i+1,j)) for j in (1, 2, 3))


def build_locomotion(rig):
    """Return actions by short name. Keep the six original actions intact."""
    scene = bpy.context.scene
    animation = rig.animation_data_create()
    prior = animation.action.name if animation.action else None
    old_frame, sub = scene.frame_current, scene.frame_subframe
    saved = {p.name: p.matrix_basis.copy() for p in rig.pose.bones}
    bones = rig.data.bones
    bind = {b.name: b.matrix_local.to_quaternion() for b in bones}
    identity = Quaternion((1, 0, 0, 0))
    mesh = bpy.data.objects["Heatblast"]
    to_rig = rig.matrix_world.inverted() @ mesh.matrix_world
    soles = {}
    for side, _ in SIDES:
        name = "Foot" + side
        group = mesh.vertex_groups[name].index
        points = [to_rig @ v.co - bones[name].head_local for v in mesh.data.vertices
                  if any(g.group == group and g.weight > .5 for g in v.groups)]
        soles[side] = [(p.y, p.z) for p in points]

    animation.action = None
    for p in rig.pose.bones:
        p.matrix_basis = Matrix.Identity(4)
    animation.action = bpy.data.actions["Heatblast_Punch01"]
    scene.frame_set(1)
    ready = {p.name: p.rotation_quaternion.copy() for p in rig.pose.bones}
    animation.action = None

    def pose(label, u):
        running = label != "Ready"
        fast = label == "Sprint"
        phase = tau*u
        wave = cos(phase)
        breath = .5 - .5*wave
        compression = cos(2*tau*(u-.12))
        pitch = (17 if fast else 11) + 1.6*compression
        yaw = (15 if fast else 11)*wave
        roll = (4.2 if fast else 3.3)*sin(phase+.52)
        if running:
            drop = (.175 if fast else .145) + (.078 if fast else .067)*compression
            shift = Vector((.034*sin(phase+.54), -.027, -drop))
        else:
            shift = Vector((.012*breath, -.015, -.067 + .018*breath))
        world, local, positions = {}, {}, {}

        def origin(name):
            bone = bones[name]
            if not bone.parent:
                return bone.head_local.copy()
            parent = bone.parent.name
            return positions[parent] + world[parent] @ (bone.head_local - bone.parent.head_local)

        def orient(name, delta):
            parent = bones[name].parent
            inherited = world[parent.name] if parent else identity
            positions[name] = origin(name)
            world[name] = delta
            rest = bind[name]
            local[name] = (rest.inverted() @ inherited.inverted() @ delta @ rest).normalized()

        def aim(name, axis):
            bone = bones[name]
            parent = world[bone.parent.name]
            before = parent @ (bone.tail_local - bone.head_local)
            orient(name, before.rotation_difference(axis) @ parent)

        orient("Root", identity)
        orient("Pelvis", _turn(pitch*.27, roll*.45, -.5*yaw) if running else identity)
        positions["Pelvis"] += shift
        if running:
            orient("Spine", _turn(pitch*.68, roll*.7, .38*yaw))
            orient("Chest", _turn(pitch, roll, yaw))
            orient("Neck", _turn(pitch*.62, roll*.52, .48*yaw))
            orient("Head", _turn(pitch*.18, roll*.2, .09*yaw))

        for side, s in SIDES:
            upper, lower, foot = (part+side for part in ("Thigh", "Shin", "Foot"))
            hip = origin(upper)
            if running:
                v = (u + (0 if s == 1 else .5)) % 1
                y, clearance, angle = _foot_phase(v)
                x = (.166 + .052*clearance)*s
                if fast:
                    y *= 1.14
                    clearance *= 1.19
                    angle *= 1.09
            else:
                x, y, clearance, angle = .267*s, .018 - .105*s, 0, 0
            # Rest soles are 0.034 above Root. Solve the ankle from the
            # lowest point on the pitched shoe before placing the knee.
            sine, cosine = sin(radians(angle)), cos(radians(angle))
            height = .034 + clearance - min(a*sine+b*cosine for a,b in soles[side])
            ankle = Vector((x, y, height))
            a, b = bones[upper].length, bones[lower].length
            axis = ankle - hip
            reach = a + b - .004
            if axis.length > reach:
                axis.y = (1 if axis.y > 0 else -1) * sqrt(max(0, reach**2-axis.x**2-axis.z**2))
                ankle = hip + axis
            length = axis.length
            axis.normalize()
            pole = Vector((s*(.10 if running else .24), -1, 0))
            normal = (pole - axis*pole.dot(axis)).normalized()
            along = (length**2+a*a-b*b)/(2*length)
            knee = hip + axis*along + normal*sqrt(max(0, a*a-along*along))
            aim(upper, knee-hip)
            aim(lower, ankle-knee)
            orient(foot, _turn(angle))

            if running:
                # The arm behind the planted foot drives forward as that foot
                # pushes off. Clavicle and chest share the shoulder swing.
                pump = s*cos(phase+.12)
                orient("Clavicle"+side, _turn(pitch, roll, yaw*1.17))
                arm = (58 if fast else 48)*pump + 5
                elbow = arm - (98 if fast else 91) + 13*pump
                def direction(degrees, spread):
                    a = radians(degrees)
                    return Vector((s*spread, sin(a), -cos(a)))
                aim("UpperArm"+side, direction(arm, .18 + .09*pump))
                aim("Forearm"+side, direction(elbow, -.14 + .12*pump))
                aim("Hand"+side, direction(elbow-6, -.12))

        # Preserve the authored combat fists. The ready loop starts and ends
        # on the exact local upper-body pose from the first jab.
        for name, q in ready.items():
            if name in local or name.startswith("FX_"):
                continue
            if not running and name in ("Spine", "Chest", "Neck", "Head"):
                delta = {"Spine": -.7, "Chest": -1.1, "Neck": .7, "Head": .76}[name]
                q = bind[name].inverted() @ _turn(delta*breath) @ bind[name] @ q
            local[name] = q.normalized()
        del local["Root"]
        return local, bind["Pelvis"].inverted() @ shift

    result = {}
    try:
        for label, period in INTERVALS.items():
            name = "Heatblast_" + label
            old = bpy.data.actions.get(name)
            if old:
                if not old.get("xenoshift_locomotion"):
                    raise ValueError("Unrelated action named " + name)
                bpy.data.actions.remove(old)
            action = bpy.data.actions.new(name)
            action["xenoshift_locomotion"] = True
            action["fps"] = 60
            action.use_fake_user = True
            animation.action = action
            previous = {}
            for t in range(period+1):
                rotations, translation = pose(label, (t % period)/period)
                pelvis = rig.pose.bones["Pelvis"]
                pelvis.location = translation
                pelvis.keyframe_insert(data_path="location", frame=t+1, group="Pelvis")
                for part, q in rotations.items():
                    if part in previous and q.dot(previous[part]) < 0:
                        q.negate()
                    p = rig.pose.bones[part]
                    p.rotation_mode = "QUATERNION"
                    p.rotation_quaternion = q
                    p.keyframe_insert(data_path="rotation_quaternion", frame=t+1, group=part)
                    previous[part] = q.copy()
            for layer in action.layers:
                for strip in layer.strips:
                    for bag in strip.channelbags:
                        for curve in bag.fcurves:
                            for key in curve.keyframe_points:
                                key.interpolation = "LINEAR"
                            curve.modifiers.new("CYCLES")
            if label != "Ready":
                action.pose_markers.new("LeftContact").frame = 1
                action.pose_markers.new("RightContact").frame = 1 + period//2
            result[label] = action
            animation.action = None
    finally:
        animation.action = None
        for p in rig.pose.bones:
            p.matrix_basis = saved[p.name]
        animation.action = bpy.data.actions.get(prior) if prior else None
        scene.frame_set(old_frame, subframe=sub)
    return result
