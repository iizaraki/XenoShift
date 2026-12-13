"""Render review PNGs with Blender 5.1 and Cycles CPU.

blender --background Heatblast_Remodel.blend --python present.py -- --hero
blender --background Heatblast_Remodel.blend --python present.py -- --pose action
blender --background Heatblast_Remodel.blend --python present.py -- --quality final --pose ready --hero --output ./review

Run as a Blender text block for the default draft or call present() directly.
The temporary stage uses a snapshot of the evaluated mesh, leaving the original
rig, lights, backdrop, animation and render settings in the file untouched.
"""
import argparse
from math import cos, radians, sin
from pathlib import Path
import sys
from time import perf_counter

import bpy
from mathutils import Matrix, Vector


def _snapshot(source, pose, action="Ready", at=1):
    obj = source.objects["Heatblast"]
    rig = source.objects["Heatblast_Rig"]
    if pose == "ready" and not bpy.data.actions.get("Heatblast_"+action):
        raise ValueError("Missing Heatblast_"+action)
    anim = rig.animation_data
    previous = anim.action if anim else None
    basis = [bone.matrix_basis.copy() for bone in rig.pose.bones]
    old_pose = rig.data.pose_position
    frame, sub = source.frame_current, source.frame_subframe
    try:
        if pose == "ready":
            # Some clips only key the upper body. Clear the previous pose
            # first to prevent carrying sprint legs into a stationary cast.
            rig.animation_data_create().action = None
            for bone in rig.pose.bones:
                bone.matrix_basis = Matrix.Identity(4)
            rig.animation_data.action = bpy.data.actions["Heatblast_"+action]
            rig.data.pose_position = "POSE"
            source.frame_set(at)
        else:
            rig.data.pose_position = "REST"
        graph = bpy.context.evaluated_depsgraph_get()
        evaluated = obj.evaluated_get(graph)
        mesh = bpy.data.meshes.new_from_object(evaluated, depsgraph=graph)
        mesh.transform(evaluated.matrix_world)
        return mesh
    finally:
        rig.data.pose_position = old_pose
        if pose == "ready":
            rig.animation_data.action = None
            for bone, original in zip(rig.pose.bones, basis):
                bone.matrix_basis = original
            if anim:
                anim.action = previous
            else:
                rig.animation_data_clear()
        source.frame_set(frame, subframe=sub)


def _glare(scene, keep):
    graph = keep(bpy.data.node_groups.new("Seam glow", "CompositorNodeTree"))
    scene.compositing_node_group = graph
    graph.interface.new_socket(name="Image", in_out="OUTPUT", socket_type="NodeSocketColor")
    source = graph.nodes.new("CompositorNodeRLayers")
    source.scene = scene
    glow = graph.nodes.new("CompositorNodeGlare")
    glow.inputs["Type"].default_value = "Bloom"
    glow.inputs["Quality"].default_value = "Medium"
    glow.inputs["Threshold"].default_value = 1.05
    glow.inputs["Smoothness"].default_value = .3
    glow.inputs["Strength"].default_value = .13
    glow.inputs["Size"].default_value = .38
    output = graph.nodes.new("NodeGroupOutput")
    graph.links.new(source.outputs["Image"], glow.inputs["Image"])
    graph.links.new(glow.outputs["Image"], output.inputs["Image"])
    scene.render.use_compositing = True


def _aim(obj, position, target):
    obj.location = position
    obj.rotation_euler = (Vector(target)-obj.location).to_track_quat("-Z", "Y").to_euler()


def _stage(scene, keep, add):
    # A curved cyclorama keeps the floor shadows with no visible horizon.
    profile = [(-24, 0), (1.85, 0)]
    for i in range(1, 25):
        a = radians(i*90/24)
        profile.append((1.85+2.3*sin(a), 2.3*(1-cos(a))))
    profile.append((4.15, 18))
    vertices = [(x, y, z) for y, z in profile for x in (-20, 20)]
    faces = [(i, i+1, i+3, i+2) for i in range(0, len(vertices)-2, 2)]
    mesh = keep(bpy.data.meshes.new("Seamless sweep"))
    mesh.from_pydata(vertices, [], faces)
    for poly in mesh.polygons:
        poly.use_smooth = True
    add("Slate stage", mesh)
    surface = keep(bpy.data.materials.new("Midnight slate"))
    mesh.materials.append(surface)
    nodes, link = surface.node_tree.nodes, surface.node_tree.links.new
    nodes.clear()
    geometry = nodes.new("ShaderNodeNewGeometry")
    xyz = nodes.new("ShaderNodeSeparateXYZ")
    link(geometry.outputs["Position"], xyz.inputs[0])
    # Fade from a light-catching floor into a dim, self-lit slate backdrop.
    height = nodes.new("ShaderNodeMapRange")
    height.inputs["From Max"].default_value = 4.45
    link(xyz.outputs["Z"], height.inputs["Value"])
    colors = nodes.new("ShaderNodeValToRGB")
    colors.color_ramp.interpolation = "EASE"
    colors.color_ramp.elements[0].color = (.051, .077, .113, 1)
    colors.color_ramp.elements[1].color = (.009, .014, .026, 1)
    link(height.outputs["Result"], colors.inputs["Fac"])
    wall = nodes.new("ShaderNodeEmission")
    link(colors.outputs["Color"], wall.inputs["Color"])
    floor = nodes.new("ShaderNodeBsdfDiffuse")
    floor.inputs["Color"].default_value = (.043, .064, .092, 1)
    fade = nodes.new("ShaderNodeMapRange")
    fade.interpolation_type = "SMOOTHERSTEP"
    fade.inputs["From Min"].default_value = .18
    fade.inputs["From Max"].default_value = 2.6
    link(xyz.outputs["Y"], fade.inputs["Value"])
    mix = nodes.new("ShaderNodeMixShader")
    link(fade.outputs["Result"], mix.inputs[0])
    link(floor.outputs[0], mix.inputs[1])
    link(wall.outputs[0], mix.inputs[2])
    link(mix.outputs[0], nodes.new("ShaderNodeOutputMaterial").inputs["Surface"])

    scene.world = keep(bpy.data.worlds.new("Cool ambient"))
    scene.world.color = (.09, .115, .17)
    for name, pos, size, power, color in (
        ("Soft key", (-3.4, -5.1, 6.1), (7.0, 3.8), 780, (1., .83, .69)),
        ("Sky fill", (4.2, -3.7, 3.7), (5.8, 3.8), 460, (.61, .76, 1.)),
        ("Amber rim", (2.6, 2.6, 5.1), (6.5, .95), 1150, (1., .48, .21)),
        ("Ice rim", (-3.7, 1.8, 4.4), (5.5, .72), 830, (.42, .68, 1.)),
    ):
        data = keep(bpy.data.lights.new(name, "AREA"))
        data.shape = "RECTANGLE"
        data.size, data.size_y = size
        data.energy, data.color = power, color
        _aim(add(name, data), pos, (0, 0, 1.93))


def present(output=None, pose="rest", quality="draft", hero=False, bloom=True, samples=None):
    """Render a front, three-quarter profile and rear lineup, plus an optional portrait."""
    if quality not in ("draft", "final") or pose not in ("rest", "ready", "action"):
        raise ValueError("Use quality='draft' or 'final' and pose='rest', 'ready' or 'action'.")
    started = perf_counter()
    folder = Path(bpy.path.abspath(str(output or "//"))).resolve()
    folder.mkdir(exist_ok=True, parents=True)
    source = bpy.context.scene
    prefix = Path(bpy.data.filepath).stem or "Heatblast_Remodel"
    final = quality == "final"
    owned, images = [], []

    def keep(item):
        owned.append(item)
        return item

    def add(name, data):
        ob = keep(bpy.data.objects.new(name, data))
        studio.collection.objects.link(ob)
        return ob

    def save(label, width, height):
        path = folder/f"{prefix}_{label}.png"
        studio.render.resolution_x, studio.render.resolution_y = width, height
        studio.render.filepath = str(path)
        bpy.ops.render.render(scene=studio.name, write_still=True)
        images.append(path)
        print(f"{path} | {width}x{height} | {perf_counter()-started:.1f}s elapsed", flush=True)

    try:
        mesh = keep(_snapshot(source, pose))
        studio = keep(bpy.data.scenes.new("Character review"))
        studio.render.engine = "CYCLES"
        cycles = studio.cycles
        cycles.device = "CPU"
        cycles.samples = samples or (32 if final else 4)
        cycles.use_adaptive_sampling = final
        cycles.adaptive_threshold = .022
        cycles.use_denoising = True
        cycles.denoiser = "OPENIMAGEDENOISE"
        cycles.max_bounces = 3 if final else 1
        cycles.diffuse_bounces = 1
        cycles.glossy_bounces = 1
        cycles.caustics_reflective = cycles.caustics_refractive = False
        cycles.sample_clamp_indirect = 3
        studio.render.image_settings.file_format = "PNG"
        studio.render.image_settings.color_mode = "RGB"
        studio.render.image_settings.compression = 20
        studio.render.resolution_percentage = 100
        studio.view_settings.view_transform = "Khronos PBR Neutral"
        studio.view_settings.look = "None"
        studio.view_settings.exposure = -.62
        studio.render.use_compositing = False
        if bloom:
            _glare(studio, keep)
        _stage(studio, keep, add)
        camera = add("Review camera", keep(bpy.data.cameras.new("Review lens")))
        studio.camera = camera
        xyz = [v.co.copy() for v in mesh.vertices]
        bottom = min(v.z for v in xyz)
        height = max(v.z for v in xyz) - bottom

        if pose == "action":
            # Keep the contact frames in actual world space, including height
            # above the ground. Choose the view per pose so hands clear the face.
            poses = [("Sprint", 9, 67), ("GuardHold", 4, 28),
                     ("Punch02", 9, -50), ("Fireball", 10, 38)]
            cursor = 0
            actors = []
            for action, at, degrees in poses:
                geo = keep(_snapshot(source, "ready", action, at))
                actor = add(action, geo)
                a = radians(degrees)
                actor.rotation_euler.z = a
                x = [cos(a)*v.co.x - sin(a)*v.co.y for v in geo.vertices]
                actor.location.x = cursor - min(x)
                cursor += max(x) - min(x) + height*.11
                actors.append(actor)
            span = cursor - height*.11
            for actor in actors:
                actor.location.x -= span/2
            camera.data.type = "ORTHO"
            camera.data.ortho_scale = span + .26*height
            _aim(camera, (0, -16, .495*height+1.5), (0, 0, .495*height))
            image_h = 860 if final else 520
            image_w = 2*round(image_h*camera.data.ortho_scale/(2*1.15*height))
            save("Action", image_w, image_h)
            return images

        def bounds(angle):
            x = [cos(angle)*v.x - sin(angle)*v.y for v in xyz]
            return min(x), max(x)

        # Measure silhouettes in projection so all gaps remain even,
        # including a foreshortened front arm in the combat stance.
        angles = [0, radians(39), radians(90), radians(180)]
        limits = [bounds(a) for a in angles]
        gap = .14*height
        width = sum(right-left for left, right in limits) + (len(angles)+1)*gap
        image_h = 1050 if final else 672
        image_w = 2*round(image_h*width/(2*1.13*height))
        cursor = -.5*width + gap
        figures = []
        for a, (left, right) in zip(angles, limits):
            model = add("Turnaround", mesh)
            model.rotation_euler.z = a
            model.location = (cursor-left, 0, -bottom)
            cursor += right-left + gap
            figures.append(model)
        camera.data.type = "ORTHO"
        camera.data.ortho_scale = width
        _aim(camera, (0, -16, .49*height+1.05), (0, 0, .49*height))
        save("Turnaround", image_w, image_h)

        if hero:
            for idx, obj in enumerate(figures):
                obj.hide_render = idx != 1
            angle = radians(29)
            figures[1].rotation_euler.z = angle
            figures[1].location.x = -.5*sum(bounds(angle))
            camera.data.type = "PERSP"
            camera.data.lens = 90
            camera.data.sensor_fit = "VERTICAL"
            camera.data.sensor_height = 36
            distance = 1.155*height*camera.data.lens/camera.data.sensor_height
            _aim(camera, (0, -distance, .465*height), (0, 0, .495*height))
            save("Hero", *((1080, 1350) if final else (672, 840)))
    finally:
        if owned:
            bpy.data.batch_remove(ids=owned)
    return images


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description="Heatblast model review")
    cli.add_argument("--output", help="Output folder, defaults to the open blend's folder")
    cli.add_argument("--hero", action="store_true", help="Also render a portrait")
    cli.add_argument("--pose", choices=("rest", "ready", "action"), default="rest")
    cli.add_argument("--quality", choices=("draft", "final"), default="draft")
    cli.add_argument("--samples", type=int, help="Override Cycles sample count")
    cli.add_argument("--no-bloom", action="store_false", dest="bloom")
    args = sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else []
    present(**vars(cli.parse_args(args)))
