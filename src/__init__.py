# Blender render engine: path traces a fixed scene with the bundled OptiX binary.
import bpy, numpy, os, subprocess

SAMPLES = 1024
BINARY = os.path.join(os.path.dirname(__file__), 'renderer')

# What an engine's render raises, as of a scene the export refuses, is its report's too, without which Blender would save a
# blank picture or, into OpenEXR, crash
class Reported:
    def __init__(self, engine): self.engine = engine
    def __enter__(self): pass
    def __exit__(self, kind, error, trace):
        if error:
            self.engine.report({'ERROR'}, f'{error}' if f'{error}'.startswith('Flex') else f'Flex: {error!r}')

class Flex(bpy.types.RenderEngine):
    bl_idname = 'FLEX'
    bl_label = 'Flex'

    def render(self, depsgraph):
        with Reported(self): self.render_layer(depsgraph)

    def render_layer(self, depsgraph):
        width = self.resolution_x
        height = self.resolution_y
        # Radiance sums and sample count per pixel on stdout.
        output = subprocess.run([BINARY, str(width), str(height), str(SAMPLES)],
            stdout=subprocess.PIPE, check=True).stdout
        # Blender rows run bottom to top
        sums = numpy.frombuffer(output, numpy.float32).reshape(height, width, 4)[::-1]
        # Of this view layer alone, else the first of them all is written; Blender clips it to the render border
        result = self.begin_result(0, 0, width, height, layer=depsgraph.view_layer.name)
        border = depsgraph.scene.render
        x = int(border.use_border * border.border_min_x * width)
        y = int(border.use_border * border.border_min_y * height)
        pixels = (sums / sums[..., 3:])[y:y + result.resolution_y, x:x + result.resolution_x]
        result.layers[0].passes['Combined'].rect.foreach_set(pixels.ravel())
        self.end_result(result)

def register():
    os.chmod(BINARY, 0o755)  # Extension installs drop the executable bit
    bpy.utils.register_class(Flex)

def unregister(): bpy.utils.unregister_class(Flex)
