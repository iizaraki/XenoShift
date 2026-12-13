"""Export the grayscale Roblox emission mask from the packed Blender material.
blender -b Heatblast_Remodel.blend --python export_mask.py -- <output_folder>
"""
from pathlib import Path
import sys
import bpy
import numpy as np

folder = Path(sys.argv[sys.argv.index("--")+1]) if "--" in sys.argv else Path(bpy.data.filepath).parent
assert folder.is_dir()
source = bpy.data.images["Heatblast_Fissures"]
w, h = source.size
pixels = np.empty(w*h*4, dtype=np.float32)
source.pixels.foreach_get(pixels)
pixels = pixels.reshape((-1, 4))
# Studio multiplies its scalar emission by albedo. Leave the crest, stone
# and dial dark. Use the red channel to recover the full seam width.
value = np.clip((pixels[:, 0] - .04) / .96, 0, 1).copy()
assert value.min() == 0 and value.max() > .98 and .02 < (value > .6).mean() < .8
pixels[:, :3] = value[:, None]
output = bpy.data.images.new("Heatblast_StudioMask", w, h, alpha=False)
output.colorspace_settings.name = "Non-Color"
output.pixels.foreach_set(pixels.ravel())
output.filepath_raw = str(folder/"Heatblast_StudioMask.png")
output.file_format = "PNG"
output.update()
output.save()
print("Mask", output.filepath_raw, w, h, "lit fraction", float((value > .6).mean()))
