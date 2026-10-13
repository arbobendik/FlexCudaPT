# Blender render engine: exports the scene as world-space triangles and path traces it with the bundled OptiX binary.
import addon_utils, bpy, bmesh, fcntl, gpu, math, numpy, os, struct, subprocess, types
from gpu_extras.presets import draw_texture_2d
from mathutils import Matrix

SUN_DISTANCE = 1e5
SUN_MIN_ANGLE = 1e-4  # Blender's parallel sun of angle 0 as the smallest disk, which delivers the same irradiance
VIEWPORT_SAMPLES = 4  # Per redraw
RENDER_SAMPLES = 64  # At most, per update of a final render
BINARY = os.path.join(os.path.dirname(__file__), 'renderer')
MODIFIED = os.path.getmtime(__file__)
# Material: baseColor, emission, then first texel, width, height and ramp of each one's texture; a hidden flag follows
GRAY = [0.8, 0.8, 0.8, 0, 0, 0, 0, 1, 1, 0, 0, 1, 1, 0]

def encode(linear):  # Linear to sRGB
    return numpy.where(linear <= 0.0031308, linear * 12.92, 1.055 * linear.clip(0, 1) ** (1 / 2.4) - 0.055)

# First texel, width and height of an image or of a ramp node's 256 colors, added to the texels as sRGB at first use
def texture(source, textures, texels):
    if source not in textures:
        ramp = source.type == 'VALTORGB'
        pixels = numpy.empty(1024 if ramp else len(source.pixels), 'f')
        if ramp: pixels[:] = numpy.ravel([source.color_ramp.evaluate(i / 255) for i in range(256)])
        else: source.pixels.foreach_get(pixels)
        if ramp or source.is_float or source.colorspace_settings.is_data: pixels = encode(pixels)
        else: pixels[3::4] = encode(pixels[3::4])  # Alpha as well
        textures[source] = sum(map(len, texels)) // 4, *((256, 1) if ramp else source.size)
        texels.append((pixels * 255 + 0.5).clip(0, 255).astype('B'))
    return textures[source]

# The socket's color, or white and the image linked to it, directly or through a color ramp; then the image's first
# texel, width and height and the ramp's first texel, 0 without one
def tint(socket, textures, texels):
    nodes = [link.from_node for link in socket.links]
    ramps = [node for node in nodes if node.type == 'VALTORGB']
    feeds = [link.from_node for ramp in ramps for link in ramp.inputs['Fac'].links] or nodes
    for image in [node.image for node in feeds if hasattr(node, 'image') and node.image and node.image.size[0]]:
        return [1, 1, 1, *texture(image, textures, texels), sum(texture(ramp, textures, texels)[0] for ramp in ramps)]
    return [*socket.default_value[:3], 0, 1, 1, 0]

# The material's surface as rows, one or none: base color and emission of its Principled BSDF, gray without one; none
# for volumes without a surface shader and for textured alpha
def shade(material, textures, texels):
    output = material.node_tree.get_output_node('ALL')
    shaders = [node for node in material.node_tree.nodes if node.type == 'BSDF_PRINCIPLED'][:1]
    if not (output and output.inputs['Surface'].is_linked) or any(node.inputs['Alpha'].is_linked for node in shaders):
        return []
    for node in shaders:
        color = tint(node.inputs['Base Color'], textures, texels)
        emission = tint(node.inputs['Emission Color'], textures, texels)
        strength = node.inputs['Emission Strength'].default_value
        return [[*color[:3], *(c * strength for c in emission[:3]), *color[3:], *emission[3:]]]
    return [GRAY]

def disk(bm, sides, x, y, z):  # Polygon at height z around the ellipse with diameters x, y
    bmesh.ops.create_circle(bm, cap_ends=True, segments=sides, radius=0.5 / math.cos(math.pi / sides),
        matrix=Matrix.Translation((0, 0, z)) @ Matrix.Diagonal((x, y, 1, 1)) @ Matrix.Rotation(math.pi / sides, 4, 'Z'))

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

    def __init__(self, source):  # Blender calls it twice: with the engine it made, then with this instance itself
        super().__init__(source)
        if source is self: return
        self.visible = ()  # Names of the instances the renderer was last started on
        self.mirrored = False  # Whether the view last asked for is, by its camera's negative scale
        self.upended = False  # Whether the scene last piped was exported for such a view
        self.facing = None  # Whether a viewport's view is one, none of a render, whose scene's camera tells
        self.texture = None  # The viewport's view as last traced

    def start(self, depsgraph):  # Starts the renderer on the exported scene
        scene = depsgraph.scene_eval
        vertices = []
        uvs = []
        materials = []
        rows = {None: [GRAY]}  # Rows of the surface each material renders; an empty slot renders gray
        textures = {}  # First texel, width, height per image; first texel per ramp
        texels = [numpy.full(4, 255, 'B')]  # sRGB bytes after the white texel of untextured colors
        for instance in depsgraph.object_instances:
            ob = instance.object
            bm = bmesh.new()
            if ob.hide_render: continue
            if ob.type in {'MESH', 'CURVE', 'SURFACE', 'FONT', 'META'}:
                bm.from_mesh(ob.to_mesh())
                ob.to_mesh_clear()
                for slot in ob.material_slots:
                    if slot.material not in rows: rows[slot.material] = shade(slot.material, textures, texels)
                shades = [rows[slot.material] for slot in ob.material_slots] or [[GRAY]]
            # Emitter faces use material 0, black faces shaping the light material 1; lights shine down -z.
            if ob.type == 'LIGHT':
                light = ob.data
                radius = max(light.shadow_soft_size, 0.01)
                # Cone tangent to the emitter, rim 6 radii wide on the spot cone: soft edge centered on spot_size
                if light.type == 'SPOT':
                    angle = min(light.spot_size / 2, 1.5)
                    apex = radius / math.sin(angle - math.asin(math.sin(angle) / 6))
                    depth = apex + 6 * radius / math.tan(angle)
                    bmesh.ops.create_cone(bm, segments=32, radius1=6 * radius / math.cos(math.pi / 32), radius2=0,
                        depth=depth, matrix=Matrix.Translation((0, 0, apex - depth / 2)))
                if light.type == 'AREA':  # Back side
                    sides = 4 if light.shape in {'SQUARE', 'RECTANGLE'} else 32
                    size = light.size, light.size_y if light.shape in {'RECTANGLE', 'ELLIPSE'} else light.size
                    disk(bm, sides, *size, 1e-3)
                for face in bm.faces: face.material_index = 1
                if light.type == 'AREA': disk(bm, sides, *size, 0)
                elif light.type == 'SUN':
                    disk(bm, 32, *2 * [2 * SUN_DISTANCE * math.tan(max(light.angle, SUN_MIN_ANGLE) / 2)], SUN_DISTANCE)
                else: bmesh.ops.create_icosphere(bm, subdivisions=3, radius=radius)
            bmesh.ops.triangulate(bm, faces=bm.faces[:])
            bm.transform(instance.matrix_world)
            if ob.type == 'LIGHT':
                area = sum(face.calc_area() for face in bm.faces if not face.material_index)
                # Sun irradiance, else watts
                radiance = light.energy * (SUN_DISTANCE ** 2 if light.type == 'SUN' else 1 / math.pi) / area
                # Black reflects nothing
                shades = [[[0, 0, 0, *(c * radiance for c in light.color), 0, 1, 1, 0, 0, 1, 1, 0]],
                    [[0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 1, 1, 0]]]
            uv = bm.loops.layers.uv.verify()
            for face in bm.faces:
                for row in shades[face.material_index]:  # No row for a surface that is not rendered
                    vertices.extend(c for vertex in face.verts for c in vertex.co)
                    uvs.extend(c for loop in face.loops for c in loop[uv].uv)
                    materials.extend((*row, not ob.visible_camera))
        world = [0, 0, 0, 0, 1, 1, 0]
        for node in scene.world.node_tree.nodes if scene.world else ():
            if node.type == 'BACKGROUND':
                world = tint(node.inputs['Color'], textures, texels)
                world[:3] = [c * node.inputs['Strength'].default_value for c in world[:3]]
        materials.extend((*world[:3], 0, 0, 0, *world[3:], 0, 1, 1, 0, 0))
        triangles = numpy.array(vertices, 'f').reshape(-1, 3, 3)
        materials = numpy.array(materials).reshape(-1, 15)
        texels = numpy.concatenate(texels)
        # Cumulative doubled area times summed emission per triangle: the binary picks light samples by it. In doubles,
        # tiny emitters after bright ones keep intervals of their power.
        normals = numpy.cross(triangles[:, 1] - triangles[:, 0], triangles[:, 2] - triangles[:, 0])
        power = numpy.cumsum(numpy.linalg.norm(normals, axis=1) * materials[:-1, 3:6].sum(1))
        # Scene on stdin: triangle count, texel count; per triangle 9 vertex floats, 6 UV floats, a material of 6 floats
        # and 9 integers (then the world's), the power; then the texels.
        # The engine keeps only the renderer's pipes, taken off the Popen, which Python keeps alive while its process
        # runs: once the engine drops them, the renderer reads the end of its input and exits.
        process = subprocess.Popen(BINARY, stdin=subprocess.PIPE, stdout=subprocess.PIPE)
        self.requests = process.stdin
        self.answers = process.stdout
        process.stdin = process.stdout = None
        # Frames arrive slowly and unevenly through the default 64 KiB
        fcntl.fcntl(self.answers, fcntl.F_SETPIPE_SZ, 1 << 20)
        self.requests.write(b''.join((struct.pack('<II', len(power), len(texels) // 4), triangles.tobytes(),
            numpy.array(uvs, 'f').tobytes(),
            numpy.hstack((materials[:, :6].astype('f').view('I'), materials[:, 6:].astype('I'))).tobytes(),
            power.astype('d').tobytes(), texels.tobytes())))

    # Radiance sums and sample count per pixel, rows bottom to top, after up to launches more samples, samples at most,
    # of the view from the camera's matrix through its perspective projection; no rows if the view already had its
    # samples. A view other than the last starts over.
    def trace(self, width, height, samples, launches, matrix, projection):
        right = matrix.col[0].xyz
        up = matrix.col[1].xyz
        back = matrix.col[2].xyz
        x = right / projection[0][0]
        y = up / projection[1][1]
        center = x * projection[0][2] + y * projection[1][2] - back
        # The renderer looks along the cross product of the rays' directions per NDC y and x, which points backwards in
        # a camera mirrored by a negative scale. It is asked for that camera upside down, one not mirrored, up
        # turned over, whose picture is then read from its other end
        self.mirrored = mirrored = matrix.determinant() < 0
        if mirrored: y = -y
        # Request on stdin: samples, launches, size, the camera's origin and its ray direction per NDC x, per NDC y and
        # at the center.
        self.requests.write(struct.pack('<4I12f', samples, launches, width, height, *matrix.translation,
            *x, *y, *center))
        self.requests.flush()
        launched, = struct.unpack('I', self.answers.read(4))  # Answer: samples launched, then the sums if any were
        sums = self.answers.read(16 * width * height * bool(launched))
        return numpy.frombuffer(sums, 'f').reshape(-1, width, 4)[
            ::1 if self.mirrored else -1]

    def render(self, depsgraph):
        with Reported(self): self.render_layer(depsgraph)

    # Each view of a render of several, as stereo's eyes, by its own camera and alone, else the one of no name
    def render_layer(self, depsgraph):
        render, self.eye = depsgraph.scene.render, None
        views = [view.name for view in (render.stereo_views if render.views_format == 'STEREO_3D' else render.views)
            if view.use] if render.use_multiview else ['']
        for k, view in enumerate(views):
            if k and self.test_break(): return
            self.render_view(depsgraph, view, k, len(views))

    # The camera of the view rendered, its matrix and its projection, as Blender offsets, turns and shifts it for an eye
    def viewer(self, depsgraph):
        render, camera = depsgraph.scene.render, self.camera_override
        x, y = render.resolution_x, render.resolution_y
        projection = camera.calc_matrix_camera(depsgraph, x=x, y=y)
        fit, aspect = camera.data.sensor_fit, y * render.pixel_aspect_y / (x * render.pixel_aspect_x)
        side = 1 if fit == 'HORIZONTAL' or fit == 'AUTO' and aspect <= 1 else aspect  # What shifts are shares of
        shift = 2 * side * (self.camera_shift_x(camera) - camera.data.shift_x)
        if projection[3][3] == 1: projection[0][3] -= shift
        else: projection[0][2] += shift
        return Matrix(self.camera_model_matrix(camera)), projection, camera

    # Shows the result after ever larger batches of samples, until it has them all or the render is cancelled
    def render_view(self, depsgraph, view, k, views):
        scene = depsgraph.scene_eval
        width = self.resolution_x
        height = self.resolution_y
        if view:
            self.active_view_set(view)
            matrix, _, camera = self.viewer(depsgraph)
            self.eye = camera, matrix
        # Past the first view what changed is piped: anew where the camera's kind or place needs it alone
        self.start(types.SimpleNamespace(scene_eval=depsgraph.scene_eval, scene=scene, mode=depsgraph.mode, updates=[],
            object_instances=depsgraph.object_instances, view_layer=depsgraph.view_layer) if k else depsgraph)
        if view: camera = self.viewer(depsgraph)[:2]
        else: camera = (scene.camera.matrix_world.normalized(),
            scene.camera.calc_matrix_camera(depsgraph, x=scene.render.resolution_x, y=scene.render.resolution_y))
        # Of this view layer alone, else the first of them all is written; Blender clips it to the render border
        result = self.begin_result(0, 0, width, height, layer=depsgraph.view_layer.name, view=view)
        border = depsgraph.scene.render
        x = int(border.use_border * border.border_min_x * width)
        y = int(border.use_border * border.border_min_y * height)
        count = 1
        while (len(sums := self.trace(width, height, scene.flex_samples, min(count, RENDER_SAMPLES), *camera))
                and not self.test_break()):
            count = int(sums[0, 0, 3])
            pixels = sums[y:y + result.resolution_y, x:x + result.resolution_x] * (1 / count)
            result.layers[0].passes['Combined'].rect.foreach_set(pixels.ravel())
            self.update_result(result)
            self.update_progress((k + count / scene.flex_samples) / views)
        self.end_result(result)

    # Restarts the renderer when what it renders changed. Blender also reports selection, scene settings and cameras
    # here, which need none.
    def view_update(self, context, depsgraph):
        self.facing = context.region_data.view_matrix.determinant() < 0
        visible = [instance.object.name for instance in depsgraph.object_instances]
        if visible != self.visible or any(not isinstance(update.id, (bpy.types.Scene, bpy.types.Camera))
                and getattr(update.id, 'type', '') != 'CAMERA' for update in depsgraph.updates):
            self.visible = visible
            self.start(depsgraph)

    def view_draw(self, context, depsgraph):  # Draws the viewport's view, after a few more samples while it lacks any
        region = context.region
        scene = depsgraph.scene
        sums = self.trace(region.width, region.height, scene.flex_samples, VIEWPORT_SAMPLES,
            context.region_data.view_matrix.inverted(), context.region_data.window_matrix)
        if len(sums):
            pixels = (sums * (1 / sums[0, 0, 3])).ravel()
            self.texture = gpu.types.GPUTexture((region.width, region.height), format='RGBA32F',
                data=gpu.types.Buffer('FLOAT', len(pixels), pixels))
            self.tag_redraw()
        if self.texture is None: return  # No view traced yet: the renderer stopped before its first
        gpu.state.blend_set('ALPHA_PREMULT')
        self.bind_display_space_shader(scene)
        draw_texture_2d(self.texture, (0, 0), region.width, region.height)
        self.unbind_display_space_shader()
        gpu.state.blend_set('NONE')

class RENDER_PT_flex(bpy.types.Panel):  # Render properties of the Flex engine
    bl_label = 'Flex'
    bl_space_type = 'PROPERTIES'
    bl_region_type = 'WINDOW'
    bl_context = 'render'

    @classmethod
    def poll(cls, context): return context.engine == Flex.bl_idname

    def draw(self, context):
        self.layout.use_property_split = True
        self.layout.prop(context.scene, 'flex_samples')
        for name in ('resolution_x', 'resolution_y', 'resolution_percentage'):
            self.layout.prop(context.scene.render, name)

# Timer: once make install has replaced this build, has Blender unregister, reload and register the extension
def reload():
    if os.path.exists(__file__) and os.path.getmtime(__file__) != MODIFIED:
        bpy.app.timers.register(lambda: addon_utils.enable(__package__) and None)
    return 1

def register():
    os.chmod(BINARY, 0o755)  # Extension installs drop the executable bit
    bpy.app.timers.register(reload, persistent=True)
    bpy.types.Scene.flex_samples = bpy.props.IntProperty(name='Max Samples', description='Paths traced per pixel',
        default=1024, min=1)
    bpy.utils.register_class(Flex)
    bpy.utils.register_class(RENDER_PT_flex)

def unregister():
    bpy.app.timers.unregister(reload)
    bpy.utils.unregister_class(RENDER_PT_flex)
    bpy.utils.unregister_class(Flex)
    del bpy.types.Scene.flex_samples
