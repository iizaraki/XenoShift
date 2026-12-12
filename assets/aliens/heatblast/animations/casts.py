"""Author six non-looping 60 Hz cast actions on the supplied Heatblast armature.

Run build_casts(rig) after loading Heatblast.blend. This does not save the file.
Markers are in Blender frames, with time zero on frame one.
"""
import math

import bpy
from mathutils import Matrix, Quaternion, Vector


# Beats are in elapsed samples. The shoulders lead each arm, and angles for
# the elbow and hand describe their directions in armature space. Each arm
# has upper pitch/spread, forearm pitch/spread, wrist extension and hand open.
# Torso controls: hip drop, weight shift, pitch, roll, twist, neck pitch.
_JAB = (-13, 25, 94, -20, 31, 0)
_REST = (0, 0, 3, 0, 0, 1)
_PUSH = (84, 3, 97, -9, 62, 1)
_LOAD = (-35, 36, 61, -3, 16, .8)

# The two arm columns below are anatomical right, then anatomical left.
_BEATS = {
    'Fireball': (
        (0, _REST, _JAB, _JAB),
        (5, (.12, -.085, -6, -5, -29, 3), _LOAD, (30, 21, 100, -24, 4, .4)),
        (8, (.11, .01, 9, 4, 9, 1), (40, 31, 102, -23, 18, 1), (-10, 32, 77, -18, 5, .45)),
        (10, (.08, .045, 16, 7, 31, -1), (87, -14, 94, -9, 65, 1), (-39, 26, 46, -13, 13, .5)),
        (13, (.105, .058, 13, 6, 35, 0), (79, -18, 89, -15, 45, 1), (-43, 29, 29, 3, 6, .55)),
        (18, (.07, .02, 6, 3, 12, 2), (16, 34, 90, -22, 12, .66), (-17, 30, 66, -9, 11, .28)),
        (24, _REST, _JAB, _JAB),
    ),
    'FlameBurst': (
        (0, _REST, _JAB, _JAB),
        (7, (.135, .01, -4, -2, -5, 2), (-20, 56, 78, -26, 15, .6), (-15, 52, 77, -23, 15, .6)),
        (12, (.245, .013, 7, -1, -2, 1), _LOAD, _LOAD),
        (16, (.12, 0, 18, 0, 0, -3), _PUSH, _PUSH),
        (19, (.105, 0, 14, 0, 0, -4), (91, 14, 100, 12, 49, 1), (91, 14, 100, 12, 49, 1)),
        (24, (.16, -.02, 3, 0, 1, 2), (75, 39, 83, 25, 14, 1), (73, 42, 84, 30, 13, 1)),
        (31, (.1, -.02, 1, 2, 5, 4), (15, 43, 74, -12, 7, .49), (8, 41, 81, -12, 9, .44)),
        (39, _REST, _JAB, _JAB),
    ),
    'JetDash': (
        (0, _REST, _JAB, _JAB),
        (4, (.24, .065, 27, 5, 15, 6), (22, 22, 118, -29, 3, .2), (-47, 32, 34, -3, 3, .43)),
        (7, (.155, .02, 57, 4, -6, 4), (-41, 31, -14, 15, -4, .82), (-62, 23, -48, 16, -7, .92)),
        (11, (.125, -.01, 63, -3, -10, 7), (-80, 19, -69, 9, -6, 1), (-73, 29, -58, 25, -11, 1)),
        (20, (.14, -.045, 58, -5, 7, 4), (-71, 32, -51, 21, -6, 1), (-83, 19, -70, 11, -5, 1)),
        (24, (.25, -.053, 35, -4, 12, 3), (-42, 44, -27, 20, -10, .95), (-58, 38, -28, 27, -6, .98)),
        (28, (.15, .02, 10, 3, -3, 6), (2, 37, 70, -15, 8, .53), (13, 32, 78, -18, 10, .5)),
        (33, _REST, _JAB, _JAB),
    ),
    'FlamePillar': (
        (0, _REST, _JAB, _JAB),
        (8, (.145, .013, 14, 3, -7, 14), (-4, 45, 53, 18, 6, .76), (-10, 53, 32, 24, 5, .92)),
        (17, (.44, -.035, 39, -4, -8, 23), (8, 25, 26, -26, 23, 1), (15, 23, 37, -28, 26, 1)),
        (21, (.36, -.04, 30, -3, -4, 6), (22, 17, 66, -26, 17, 1), (28, 14, 72, -25, 19, 1)),
        (25, (.11, .02, 0, 0, 4, -11), (93, 12, 138, -8, -26, 1), (102, 16, 144, -5, -27, 1)),
        (29, (.032, .05, -11, 3, 6, -23), (152, 24, 173, 5, -36, 1), (159, 24, 180, 6, -40, 1)),
        (34, (.06, .045, -8, 2, 5, -16), (137, 39, 170, 16, -8, 1), (149, 37, 173, 11, -10, 1)),
        (43, (.145, .01, 7, -2, -3, 5), (45, 55, 98, 18, 2, .75), (51, 59, 106, 19, 2, .78)),
        (54, _REST, _JAB, _JAB),
    ),
    'Firebreak': (
        (0, _REST, _JAB, _JAB),
        (10, (.12, -.07, -4, -6, -19, 5), (-29, 42, 69, 11, 8, .7), (22, 20, 96, -35, 12, .44)),
        (19, (.23, -.11, 9, -12, -46, 3), (44, 77, 70, 62, -3, 1), (43, 15, 100, -37, 13, .66)),
        (24, (.205, -.08, 13, -6, -25, 1), (67, 56, 81, 66, 1, 1), (14, 34, 81, -30, 5, .64)),
        (28, (.16, .024, 15, 1, 17, 0), (78, 0, 88, -10, 2, 1), (-15, 45, 42, 3, 4, .83)),
        (33, (.165, .095, 12, 8, 51, 1), (77, -55, 96, -74, 3, 1), (-47, 42, 24, 10, 3, .9)),
        (39, (.21, .12, 14, 10, 56, 3), (57, -60, 102, -69, 4, .95), (-61, 37, -18, 17, -1, 1)),
        (48, (.15, .052, 7, 6, 29, 1), (28, -3, 93, -45, 5, .67), (-26, 43, 30, 16, 7, .65)),
        (57, (.08, -.018, 5, -2, -2, 3), (-6, 27, 88, -26, 17, .26), (8, 35, 73, -12, 16, .32)),
        (66, _REST, _JAB, _JAB),
    ),
    'FireSurf': (
        (0, _REST, _JAB, _JAB),
        (11, (.3, -.08, 22, -10, 14, 7), (-26, 43, 36, 9, -5, .7), (10, 33, 84, -13, 12, .53)),
        (24, (.2, -.045, 11, -6, 42, 1), (74, 29, 81, 9, -14, 1), (-61, 55, -47, 43, -11, 1)),
        (41, (.265, .064, 14, 9, 47, 4), (53, 39, 69, 23, -11, .93), (-78, 50, -58, 40, -10, 1)),
        (72, (.17, -.078, 10, -11, 31, 1), (73, 56, 87, 40, -11, 1), (-41, 62, -17, 47, -8, .95)),
        (102, (.285, .063, 18, 10, 49, 5), (41, 32, 75, 12, -12, .95), (-90, 47, -69, 33, -14, 1)),
        (134, (.18, -.052, 8, -8, 37, 0), (78, 49, 83, 33, -15, 1), (-48, 60, -23, 52, -13, .92)),
        (156, (.24, .022, 14, 4, 45, 3), (55, 30, 68, 17, -12, 1), (-71, 58, -44, 36, -6, 1)),
        (168, (.305, .061, 21, 9, 19, 6), (28, 46, 64, 13, -9, .8), (-25, 46, 31, 19, -2, .8)),
        (180, _REST, _JAB, _JAB),
    ),
}

_MARKERS = {
    'Fireball': ('Release', 10), 'FlameBurst': ('Release', 16),
    'JetDash': ('Thrust', 7), 'FlamePillar': ('Lift', 25),
    'Firebreak': ('Cross', 28), 'FireSurf': ('Balance', 24),
}


def _smooth(x):
    t = min(1., max(0., x))
    return t*t*(3.-2.*t)


def _sample(keys, elapsed):
    """Shape-preserving cubic curves retain arcs through the release."""
    i = next(i for i, key in enumerate(keys[1:]) if elapsed <= key[0])
    dt = keys[i+1][0] - keys[i][0]
    u = (elapsed - keys[i][0]) / dt
    w = _smooth(u)

    def channel(part, axis):
        def at(k):
            return keys[k][part][axis]

        def tangent(k):
            if k == 0 or k == len(keys)-1:
                return 0
            a = (at(k)-at(k-1))/(keys[k][0]-keys[k-1][0])
            b = (at(k+1)-at(k))/(keys[k+1][0]-keys[k][0])
            return 2*a*b/(a+b) if a*b > 0 else 0
        return ((1-w)*at(i) + w*at(i+1) +
                dt*u*(1-u)*((1-u)*tangent(i)-u*tangent(i+1)))

    return tuple(tuple(channel(part, j) for j in range(6)) for part in (1, 2, 3))


def _turn(x=0, y=0, z=0):
    return (Quaternion((0, 0, 1), math.radians(z)) @
            Quaternion((0, 1, 0), math.radians(y)) @
            Quaternion((1, 0, 0), math.radians(x)))


def _direction(s, forward, out):
    a, b = math.radians(forward), math.radians(out)
    return Vector((s*math.sin(b), -math.sin(a)*math.cos(b), -math.cos(a)*math.cos(b)))


def build_casts(rig):
    """Return six keyed actions indexed by short move name, leaving the source intact."""
    scene = bpy.context.scene
    animation = rig.animation_data_create()
    old_action = animation.action.name if animation.action else None
    old_frame = scene.frame_current, scene.frame_subframe
    saved = {p.name: p.matrix_basis.copy() for p in rig.pose.bones}
    bones = rig.data.bones
    bind = {b.name: b.matrix_local.to_quaternion() for b in bones}
    identity = Quaternion((1, 0, 0, 0))
    result = {}

    def pose(label, keys, t):
        body, right, left = _sample(keys, t)
        drop, shift, lean, roll, yaw, gaze = body
        mix = _smooth(min(t/keys[1][0], (keys[-1][0]-t)/(keys[-1][0]-keys[-2][0])))
        surf = _smooth(min(t/24, (180-t)/24)) if label == 'FireSurf' else 0
        jet = _smooth(min((t-4)/6, (26-t)/6)) if label == 'JetDash' else 0
        offset = Vector((shift, drop*.36 - jet*.1, -drop))
        world, local = {'Root': identity}, {}

        def set_pose(name, q):
            inherited = world[bones[name].parent.name]
            rest = bind[name]
            local[name] = (rest.inverted() @ inherited.inverted() @ q @ rest).normalized()
            world[name] = q

        def aim(name, direction):
            bone = bones[name]
            inherited = world[bone.parent.name]
            axis = inherited @ (bone.tail_local - bone.head_local)
            set_pose(name, axis.rotation_difference(direction) @ inherited)

        set_pose('Pelvis', _turn(.28*lean*mix, .23*roll, .44*yaw + 24*surf))
        set_pose('Spine', _turn(.64*lean, .68*roll, .7*yaw + 10*surf))
        set_pose('Chest', _turn(lean, roll, yaw))
        set_pose('Neck', _turn(.45*lean+.55*gaze, .5*roll, .45*yaw))
        set_pose('Head', _turn(gaze, .17*roll, .07*yaw))

        for s, side, arm in ((-1, '.R', right), (1, '.L', left)):
            u, spread, f, out, extension, opening = arm
            set_pose('Clavicle'+side, _turn(lean, roll - s*max(0, u-80)*.18, yaw*1.1))
            aim('UpperArm'+side, _direction(s, u, spread))
            aim('Forearm'+side, _direction(s, f, out))
            aim('Hand'+side, _direction(s, f+extension, out*.92))
            # Spread pronation through the arm before the palm opens. Twist
            # about each segment's own long axis to retain the wrist path.
            twist = 0
            if label == 'Fireball' and s < 0:
                twist = -140*_smooth(min((t-3)/7, (20-t)/7))
            elif label == 'FlameBurst':
                twist = s*150*_smooth(min((t-7)/9, (27-t)/10))
            elif label == 'FlamePillar':
                twist = -s*50*_smooth(min((t-20)/7, (43-t)/9))
            elif label == 'Firebreak' and s < 0:
                twist = -36*_smooth(min((t-10)/9, (34-t)/6))
            elif label == 'FireSurf':
                twist = s*85*surf
            if twist:
                for segment, fraction in (('UpperArm', .21), ('Forearm', .71), ('Hand', 1)):
                    part = segment+side
                    bone = bones[part]
                    axis = world[part] @ (bone.tail_local-bone.head_local)
                    set_pose(part, Quaternion(axis, math.radians(twist*fraction)) @ world[part])

            for finger in ('Finger1', 'Finger2', 'Finger3', 'Thumb'):
                name = finger+side
                local[name] = ready[name].slerp(identity, opening)

            # Fixed ankle targets for ground casts. Surf banks on staggered
            # feet and the jet boost lifts the back foot before the lead foot.
            upper, lower, foot = [name+side for name in ('Thigh', 'Shin', 'Foot')]
            hip = (bones['Pelvis'].head_local + offset +
                   world['Pelvis'] @ (bones[upper].head_local - bones['Pelvis'].head_local))
            ankle = bones[foot].head_local + Vector((
                s*.065*surf, s*.39*surf + jet*(.48 + .14*s),
                jet*(.31+.065*s) + .025*math.sin(math.pi*jet) + .10*math.sin(math.pi*surf)))
            axis = ankle-hip
            a, b = bones[upper].length, bones[lower].length
            length = min(a+b-.001, axis.length)
            axis.normalize()
            pole = Vector((s*.33*mix+.64*surf, -1, 0))
            pole = (pole-axis*axis.dot(pole)).normalized()
            along = (a*a-b*b+length*length)/(2*length)
            knee = axis*along + pole*math.sqrt(max(0, a*a-along*along))
            aim(upper, knee)
            aim(lower, axis*length-knee)
            set_pose(foot, _turn(jet*(49+9*s), 0, surf*(39+20*s)))
        for name, q in local.items():
            if not name.startswith(('Thigh', 'Shin', 'Foot', 'Pelvis', 'Thumb', 'Finger')):
                local[name] = ready[name].slerp(q, mix)
        if not mix:
            local = {name: ready[name].copy() for name in local}
        return local, bind['Pelvis'].inverted() @ offset

    try:
        animation.action = None
        for p in rig.pose.bones:
            p.matrix_basis = Matrix.Identity(4)
        animation.action = bpy.data.actions['Heatblast_Punch01']
        scene.frame_set(1)
        ready = {p.name: p.rotation_quaternion.copy() for p in rig.pose.bones}
        animation.action = None
        for label, keys in _BEATS.items():
            name = 'Heatblast_'+label
            old = bpy.data.actions.get(name)
            if old:
                if not old.get('xenoshift_cast'):
                    raise ValueError('Unrelated action named '+name)
                bpy.data.actions.remove(old)
            action = bpy.data.actions.new(name)
            action['xenoshift_cast'] = True
            action['fps'] = 60
            action.use_fake_user = True
            animation.action = action
            previous = {}
            for t in range(keys[-1][0]+1):
                rotations, translation = pose(label, keys, t)
                pelvis = rig.pose.bones['Pelvis']
                pelvis.location = translation
                pelvis.keyframe_insert(data_path='location', frame=t+1, group='Pelvis')
                for part, q in rotations.items():
                    if part in previous and q.dot(previous[part]) < 0:
                        q.negate()
                    p = rig.pose.bones[part]
                    p.rotation_mode = 'QUATERNION'
                    p.rotation_quaternion = q
                    p.keyframe_insert(data_path='rotation_quaternion', frame=t+1, group=part)
                    previous[part] = q.copy()
            for layer in action.layers:
                for strip in layer.strips:
                    for bag in strip.channelbags:
                        for curve in bag.fcurves:
                            for key in curve.keyframe_points:
                                key.interpolation = 'LINEAR'
            marker, t = _MARKERS[label]
            action.pose_markers.new(marker).frame = t+1
            result[label] = action
            animation.action = None
    finally:
        animation.action = None
        for p in rig.pose.bones:
            p.matrix_basis = saved[p.name]
        animation.action = bpy.data.actions.get(old_action) if old_action else None
        scene.frame_set(old_frame[0], subframe=old_frame[1])
    return result
