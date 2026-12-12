"""Run with Blender --background XLR8_Actions.blend --python pack_studio.py.
Read the editable actions, preserving every authored 60 Hz sample.
"""
import base64
import json
from pathlib import Path
import struct

import bpy

folder = Path(bpy.data.filepath).parent
clips = json.loads((folder / 'clips.json').read_text(encoding='utf-8'))
rig = bpy.data.objects['XLR8_Rig']
bones = list(rig.pose.bones)
assert len(bones) == 32
rows = []
data = bytearray()


def scaled(value, factor):
    sample = round(value * factor)
    assert -32768 <= sample <= 32767
    return sample


for label, props in clips.items():
    name = label.removeprefix('XLR8_')
    count = props['frames']
    assert props['fps'] == 60
    rig.animation_data.action = bpy.data.actions[label]
    loop = str(props['loop']).lower()
    rows.append(f'\t\t{name} = {{ offset = {len(data)}, intervals = {count - 1}, loop = {loop} }},')
    for frame in range(1, count + 1):
        bpy.context.scene.frame_set(frame)
        # Convert authored local channels back into the shared rest basis.
        # Blender forward -Y and up +Z map to Roblox forward -Z and up +Y.
        hips = rig.pose.bones['Hips']
        shift = hips.bone.matrix_local.to_quaternion() @ hips.location
        data.extend(struct.pack('<3h', *(scaled(v, 8192) for v in (-shift.x, shift.z, shift.y))))
        for bone in bones:
            bind = bone.bone.matrix_local.to_quaternion()
            q = (bind @ bone.rotation_quaternion @ bind.inverted()).normalized()
            data.extend(struct.pack('<4h', *(scaled(v, 32767) for v in (-q.x, q.z, q.y, q.w))))

assert len(data) == 543 * (6 + len(bones) * 8)
encoded = base64.b64encode(data).decode('ascii')
lines = '\n'.join(encoded[i:i+1024] for i in range(0, len(encoded), 1024))
names = ', '.join(json.dumps(b.name) for b in bones)
source = f'''-- Generated from XLR8_Actions.blend by pack_studio.py. Signed little-endian 16-bit channels.
local encoded = [[
{lines}
]]
return {{
    data = game:GetService("EncodingService"):Base64Decode(buffer.fromstring((encoded:gsub("%s", "")))),
    names = {{ {names} }},
    clips = {{
{chr(10).join(rows)}
    }},
}}
'''
target = folder.parents[3] / 'src' / 'shared' / 'XLR8Clips.luau'
target.write_text(source, encoding='utf-8', newline='\n')
print('Packed', len(data), 'bytes into', target, len(source))
