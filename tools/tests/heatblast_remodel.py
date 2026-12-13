"""Check Heatblast's mounted rig, skin, actions and optionally the GLB in Blender 5.1.

Run from the repo root (one line). The process never saves the open file.
blender -b --factory-startup --disable-autoexec assets/aliens/heatblast/remodel/Heatblast_Remodel.blend
    --python-exit-code 1 --python tools/tests/heatblast_remodel.py -- --glb path/to/export.glb

By default check every frame and any sibling GLB. --step N keeps all markers
and endpoints. --glb makes the export mandatory even if it does not exist.
"""
import argparse
from collections import Counter
from pathlib import Path
import sys

import bpy
from mathutils import Matrix
from mathutils.kdtree import KDTree
import numpy as np


REFERENCE = Path(__file__).resolve().parents[2] / "assets/aliens/heatblast/animations/Heatblast_Actions.blend"
SOCKETS = {"FX_Palm.L", "FX_Palm.R"}
LOOPS = {"Ready", "Run", "Sprint", "GuardHold"}
TOL = 1e-4


def check(condition, reason):
    if not condition:
        raise RuntimeError(reason)


def parent_name(bone):
    return bone.parent.name if bone.parent else None


def reference_check(rig, actions):
    check(len(rig.data.bones) == 31 and SOCKETS <= set(rig.data.bones.keys()), "Expected 31 Heatblast bones")
    check(len(actions) == 15, f"Expected 15 Heatblast actions, found {len(actions)}")
    if Path(bpy.data.filepath).resolve() == REFERENCE:
        return  # Running the harness against the original library itself.
    with bpy.data.libraries.load(str(REFERENCE)) as (source, loaded):
        names = [name for name in source.actions if name.startswith("Heatblast_")]
        loaded.actions = names.copy()
        loaded.armatures = source.armatures
    original, = loaded.armatures
    check(set(original.bones.keys()) == set(rig.data.bones.keys()), "Changed source bone names")
    for bone in original.bones:
        actual = rig.data.bones[bone.name]
        # The existing crown socket now deforms the sculpted plume. Its bind
        # matrix and parent must still match the original library exactly.
        expected = bone.use_deform or bone.name == "FX_Crown"
        check(parent_name(actual) == parent_name(bone) and actual.use_deform == expected
              and np.allclose(actual.matrix_local, bone.matrix_local, atol=1e-6, rtol=0),
              f"Changed bind or hierarchy at {bone.name}")
    check(set(actions) == set(names), "Action names differ from the packed animation source")
    for name, ref in zip(names, loaded.actions):
        action = actions[name]
        markers = lambda a: sorted((m.frame, m.name) for m in a.pose_markers)
        check(tuple(action.frame_range) == tuple(ref.frame_range) and markers(action) == markers(ref),
              f"Changed frame range or markers in {name}")
    print("Reference bind, hierarchy, clips and marker timing match")


def coordinates(obj):
    bpy.context.view_layer.update()
    evaluated = obj.evaluated_get(bpy.context.evaluated_depsgraph_get())
    mesh = evaluated.data
    check(len(mesh.vertices) == len(obj.data.vertices), f"{obj.name} modifiers change vertex count")
    points = np.empty((len(mesh.vertices), 3), dtype=np.float32)
    mesh.vertices.foreach_get("co", points.ravel())
    world = np.asarray(evaluated.matrix_world)
    result = points @ world[:3, :3].T + world[:3, 3]
    check(np.isfinite(result).all(), f"{obj.name} nonfinite vertices on frame {bpy.context.scene.frame_current}")
    return result


def rest_and_weights(mesh, rig):
    skin, = [m for m in mesh.modifiers if m.type == "ARMATURE" and m.object == rig]
    check(skin.show_viewport and skin.use_vertex_groups, f"{mesh.name} missing active skin")
    rig.data.pose_position = "REST"
    rest = coordinates(mesh)
    skin.show_viewport = False
    drift = np.linalg.norm(rest - coordinates(mesh), axis=1).max()
    skin.show_viewport = True
    check(drift < TOL, f"{mesh.name} rest drift {drift}")

    groups = [group.name for group in mesh.vertex_groups]
    deform = {b.name for b in rig.data.bones if b.use_deform} - SOCKETS - {"Root"}
    weights = []
    for v in mesh.data.vertices:
        row = {groups[g.group]: g.weight for g in v.groups if groups[g.group] in deform and g.weight != 0}
        check(1 <= len(row) <= 4 and min(row.values()) > 0 and abs(sum(row.values()) - 1) < TOL,
              f"{mesh.name} invalid deform weights at vertex {v.index}: {row}")
        weights.append(row)
    print(f"{mesh.name}: {len(rest)} vertices, max {max(map(len, weights))} influences, "
          f"0 unweighted, rest drift {drift:.8g}")
    return rest, weights


def pose_checks(mesh, rig, actions, rest, weights, args):
    scene = bpy.context.scene
    owner = np.array([max(row, key=row.get) for row in weights])
    feet = [owner == "Foot." + side for side in "LR"]
    check(all(mask.any() for mask in feet), "Missing foot skin")
    edges = np.empty((len(mesh.data.edges), 2), dtype=np.int32)
    mesh.data.edges.foreach_get("vertices", edges.ravel())

    def lengths(points):
        return np.linalg.norm(points[edges[:, 0]] - points[edges[:, 1]], axis=1)

    base = lengths(rest)
    check(np.all(base > 1e-9), "Zero-length rest edge")
    rig.data.pose_position = "POSE"
    worst, total, by_bone = (-1, "", 0), 0, Counter()
    for name, action in sorted(actions.items()):
        label = name.removeprefix("Heatblast_")
        rig.animation_data.action = None
        for bone in rig.pose.bones:
            bone.matrix_basis = Matrix.Identity(4)
        rig.animation_data.action = action
        first, last = map(int, action.frame_range)
        markers = {m.frame for m in action.pose_markers}
        frames = sorted(set(range(first, last, args.step)) | markers | {first, last})
        low, high, floor = np.full(3, np.inf), np.full(3, -np.inf), np.full(2, np.inf)
        lo, hi, count, motion = np.inf, 0, -1, 0
        for frame in frames:
            scene.frame_set(frame)
            points = coordinates(mesh)
            if frame == first:
                start = points
            motion = max(motion, np.abs(points - start).max())
            low, high = np.minimum(low, points.min(axis=0)), np.maximum(high, points.max(axis=0))
            floor = np.minimum(floor, [points[mask, 2].min() for mask in feet])
            ratio = lengths(points) / base
            lo, hi = min(lo, ratio.min()), max(hi, ratio.max())
            bad = (ratio < .45) | (ratio > 1.8)
            by_bone.update(owner[edges[bad, 0]].tolist())
            if bad.sum() > count:
                count, at = int(bad.sum()), frame
        if len(frames) > 2:
            check(motion > 1e-6, f"{name} did not deform the mesh")
        if label in LOOPS:
            check(np.abs(points-start).max() < TOL, f"{name} loop seam")
        total += len(frames)
        worst = max(worst, (count, label, at))
        print(f"{label:12} n={len(frames):3} markers={sorted(markers)} "
              f"feetZ={floor.round(4)} bounds={low.round(3)}..{high.round(3)} "
              f"edge ratio={lo:.3f}..{hi:.3f} outside={count}@{at}")
    print(f"{total} samples, worst {worst[0]}/{len(base)} edges outside 0.45..1.8 "
          f"on {worst[1]} frame {worst[2]}, by dominant bone across poses {by_bone.most_common(5)}")
    check(worst[0] <= args.max_bad, f"Exceeded --max-bad {args.max_bad}")


def export_check(path, rig, mesh, rest, weights):
    before = set(bpy.data.objects)
    check("FINISHED" in bpy.ops.import_scene.gltf(filepath=str(path)), f"Import failed: {path}")
    imported = set(bpy.data.objects) - before
    arm, = [o for o in imported if o.type == "ARMATURE"]
    # The importer may create an additional helper mesh for displaying bones.
    body, = [o for o in imported if o.type == "MESH" and o.find_armature() == arm]
    points, skin = rest_and_weights(body, arm)
    names = set(rig.data.bones.keys())
    check(names - SOCKETS <= set(arm.data.bones.keys()) <= names, "GLB missing or unexpected joints")
    for bone in arm.data.bones:
        ref = rig.data.bones[bone.name]
        drift = (arm.matrix_world @ bone.head_local - rig.matrix_world @ ref.head_local).length
        check(drift < TOL and parent_name(bone) == parent_name(ref), f"GLB bind mismatch {bone.name}")
    triangles = len(mesh.data.loop_triangles)
    check(len(body.data.loop_triangles) == triangles, "GLB triangle count changed")
    # UV and material seams can split exported vertices. Compare both ways,
    # including skin weights at coincident points, without relying on indices.
    for src, src_skin, dst, dst_skin in ((rest, weights, points, skin), (points, skin, rest, weights)):
        tree = KDTree(len(dst))
        for i, point in enumerate(dst):
            tree.insert(point, i)
        tree.balance()
        for i, point in enumerate(src):
            row = src_skin[i]
            check(any(row.keys() == dst_skin[j].keys()
                      and all(abs(w - dst_skin[j][k]) < TOL for k, w in row.items())
                      for _, j, _ in tree.find_range(point, TOL)),
                  f"GLB rest point or weight mismatch at {point}")
    print(f"GLB matched {triangles} triangles, rest positions, skin and {len(arm.data.bones)} joint origins")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--glb", type=Path)
    parser.add_argument("--step", type=int, default=1)
    parser.add_argument("--max-bad", type=int, default=400)
    args = parser.parse_args(sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else [])
    check(args.step > 0, "Frame step must be positive")
    rig, mesh = bpy.data.objects["Heatblast_Rig"], bpy.data.objects["Heatblast"]
    actions = {a.name: a for a in bpy.data.actions if a.name.startswith("Heatblast_")}
    reference_check(rig, actions)
    rest, weights = rest_and_weights(mesh, rig)
    if Path(bpy.data.filepath).resolve() != REFERENCE:
        crown = np.array([row.get("FX_Crown", 0) for row in weights])
        check(crown.max() > .95 and (crown > 0).sum() >= 60, "Missing flexible flame tip")
        check(rest[crown>0,2].min() > 3.08, "Crown weights below the flame")
    pose_checks(mesh, rig, actions, rest, weights, args)
    glb = args.glb or Path(bpy.data.filepath).with_suffix(".glb")
    if args.glb or glb.is_file():
        export_check(glb.resolve(), rig, mesh, rest, weights)
    else:
        print("GLB check skipped. Pass --glb to require an export.")
    print("Heatblast checks passed")


if __name__ == "__main__":
    main()
