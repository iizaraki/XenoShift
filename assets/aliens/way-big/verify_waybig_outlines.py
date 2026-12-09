"""Run in a fresh background Blender process from any directory.

blender --background --factory-startup --python-exit-code 1 --python verify_waybig_outlines.py

Keep this script beside WayBig.blend and WayBig.glb. The check only reads these files.
"""
from pathlib import Path
import math

import bpy
import numpy as np
from mathutils import Matrix, Quaternion, Vector
from mathutils.kdtree import KDTree


def points(obj):
    evaluated = obj.evaluated_get(bpy.context.evaluated_depsgraph_get())
    coords = np.empty(len(evaluated.data.vertices) * 3, dtype=np.float32)
    evaluated.data.vertices.foreach_get("co", coords)
    world = np.asarray(evaluated.matrix_world)
    return coords.reshape(-1, 3) @ world[:3, :3].T + world[:3, 3]


def triangles(obj):
    obj.data.calc_loop_triangles()
    return np.asarray([tuple(t.vertices) for t in obj.data.loop_triangles])


def normals(points_, triangles_):
    a, b, c = points_[triangles_].transpose(1, 0, 2)
    face_normals = np.cross(b - a, c - a)
    result = np.zeros_like(points_)
    for column in triangles_.T:
        np.add.at(result, column, face_normals)
    return result / np.maximum(np.linalg.norm(result, axis=1, keepdims=True), 1e-10)


def match(rest, wanted):
    tree = KDTree(len(rest))
    for index, vertex in enumerate(rest):
        tree.insert(vertex, index)
    tree.balance()
    hits = [tree.find(v) for v in wanted]
    assert max(h[2] for h in hits) < 0.00008, "Rest mesh differs from the Blender source"
    return np.asarray([h[1] for h in hits])


def character():
    arm, = [obj for obj in bpy.context.scene.objects if obj.type == "ARMATURE"]
    for bone in arm.pose.bones:
        bone.matrix_basis = Matrix.Identity(4)
    bpy.context.view_layer.update()
    meshes = {obj.name.removeprefix("WayBig_"): obj for obj in bpy.context.scene.objects
              if obj.type == "MESH" and obj.name.startswith("WayBig_")}
    assert len(arm.pose.bones) == 42 and len(meshes) == 156
    assert sum(name.startswith("Ink_") for name in meshes) == 50
    assert all(obj.find_armature() == arm for obj in meshes.values())
    return arm, meshes


def check_joint(arm, meshes, original, topology, side, elbow):
    skin = "Arm." + side if elbow else "Torso"
    shell = "Ink_" + skin
    joint = ("Forearm." if elbow else "Shin.") + side
    opposite = ("Hand." if elbow else "Heel.") + ("R" if side == "L" else "L")
    distal = ("Hand." if elbow else "Heel.") + side
    surface0, shell0 = original[skin], original[shell]
    # GLB can split a source vertex at color boundaries and hard normals.
    surface_indices = match(points(meshes[skin]), surface0)
    shell_indices = match(points(meshes[shell]), shell0)
    tr = topology[skin]
    height = 4.74 if elbow else 2.20
    region = ((abs(surface0[:, 2] - height) < .29) &
              (surface0[:, 0] * (1 if side == "L" else -1) > .05))
    initial = (shell0 - surface0)[region]
    length0 = np.linalg.norm(initial, axis=1)
    outward0 = (initial * normals(surface0, tr)[region]).sum(axis=1)
    assert region.sum() > 80 and outward0.min() > .003
    other_rest, distal_rest = points(meshes[opposite]), points(meshes[distal])
    bone = arm.pose.bones[joint]
    basis = (arm.matrix_world @ bone.bone.matrix_local).to_quaternion()
    axis = basis.inverted() @ Vector((1, 0, 0))
    bone.rotation_mode = "QUATERNION"
    low, high, outward = 1., 1., 1.
    for degrees in range(0, 91, 10):
        angle = math.radians(-degrees if elbow else degrees)
        bone.rotation_quaternion = Quaternion(axis, angle)
        bpy.context.view_layer.update()
        surface = points(meshes[skin])[surface_indices]
        offset = (points(meshes[shell])[shell_indices] - surface)[region]
        ratio = np.linalg.norm(offset, axis=1) / length0
        low, high = min(low, ratio.min()), max(high, ratio.max())
        outward = min(outward, ((offset * normals(surface, tr)[region]).sum(axis=1) / outward0).min())
        assert np.linalg.norm(points(meshes[opposite]) - other_rest, axis=1).max() < .00005
    assert np.linalg.norm(points(meshes[distal]) - distal_rest, axis=1).max() > .85
    assert low > .62 and high < 1.004 and outward > .48, (joint, low, high, outward)
    print(f"PASS {joint} across 0–90 degrees, shell/rest thickness {low:.3f}–{high:.3f}, "
          f"minimum outward projection {outward:.3f}")
    bone.matrix_basis = Matrix.Identity(4)
    bpy.context.view_layer.update()


def main():
    if not bpy.app.background:
        raise RuntimeError("Use a fresh background Blender process. This check opens two scenes.")
    folder = Path(__file__).resolve().parent
    bpy.ops.wm.open_mainfile(filepath=str(folder / "WayBig.blend"))
    arm, meshes = character()
    names = ["Torso", "Arm.L", "Arm.R"]
    original = {key: points(meshes[key]) for key in names + ["Ink_" + n for n in names]}
    topology = {k: triangles(meshes[k]) for k in names}
    for source in ("Blender", "GLB"):
        if source == "GLB":
            bpy.ops.wm.read_homefile(use_empty=True, use_factory_startup=True)
            bpy.ops.import_scene.gltf(filepath=str(folder / "WayBig.glb"))
            arm, meshes = character()
        print(source)
        for side in ("L", "R"):
            for elbow in (True, False):
                check_joint(arm, meshes, original, topology, side, elbow)


if __name__ == "__main__":
    main()
