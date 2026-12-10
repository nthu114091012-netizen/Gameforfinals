import bpy
import math
from mathutils import Vector

# Original low-poly nutrition lab teaching diorama. The colored tokens represent
# macronutrient categories, not portions or health rankings.
bpy.ops.object.select_all(action='SELECT')
bpy.ops.object.delete(use_global=False)

def material(name, color, roughness=0.62, metallic=0.0):
    m = bpy.data.materials.new(name)
    m.diffuse_color = (*color, 1.0)
    m.use_nodes = True
    bsdf = m.node_tree.nodes.get('Principled BSDF')
    bsdf.inputs['Base Color'].default_value = (*color, 1.0)
    bsdf.inputs['Roughness'].default_value = roughness
    bsdf.inputs['Metallic'].default_value = metallic
    return m

navy = material('Lab enamel • deep navy', (0.075, 0.15, 0.20), 0.36, 0.28)
porcelain = material('Porcelain • cool white', (0.82, 0.88, 0.83), 0.24)
inner = material('Plate center • pale mint', (0.64, 0.81, 0.69), 0.48)
lime = material('Carbohydrate token • lime', (0.72, 0.88, 0.34), 0.32)
teal = material('Protein token • teal', (0.23, 0.72, 0.63), 0.32)
amber = material('Fat token • amber', (0.93, 0.63, 0.25), 0.34)
coral = material('Readout accent • coral', (0.88, 0.33, 0.27), 0.38)
dark = material('Display inset • graphite', (0.04, 0.085, 0.11), 0.25)

def cylinder(name, loc, radius, depth, mat, vertices=48, bevel=0.035):
    bpy.ops.mesh.primitive_cylinder_add(vertices=vertices, radius=radius, depth=depth, location=loc)
    ob = bpy.context.object
    ob.name = name
    ob.data.materials.append(mat)
    if bevel:
        mod = ob.modifiers.new('Soft machined edge', 'BEVEL')
        mod.width = bevel
        mod.segments = 3
        ob.modifiers.new('Weighted corner normals', 'WEIGHTED_NORMAL')
    return ob

def cube(name, loc, scale, mat, bevel=0.04):
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc)
    ob = bpy.context.object
    ob.name = name
    ob.dimensions = scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    ob.data.materials.append(mat)
    if bevel:
        mod = ob.modifiers.new('Rounded lab hardware', 'BEVEL')
        mod.width = bevel
        mod.segments = 3
        ob.modifiers.new('Weighted corner normals', 'WEIGHTED_NORMAL')
    return ob

def sphere(name, loc, scale, mat, segments=16, rings=10):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=segments, ring_count=rings, radius=1, location=loc)
    ob = bpy.context.object
    ob.name = name
    ob.scale = scale
    ob.data.materials.append(mat)
    bpy.ops.object.shade_smooth()
    return ob

def torus(name, loc, major, minor, mat):
    bpy.ops.mesh.primitive_torus_add(major_radius=major, minor_radius=minor, major_segments=64, minor_segments=12, location=loc)
    ob = bpy.context.object
    ob.name = name
    ob.data.materials.append(mat)
    for p in ob.data.polygons:
        p.use_smooth = True
    return ob

# Rounded instrument base with a separate plate pedestal.
cube('Instrument base', (0, -0.34, 0), (7.1, 0.42, 5.8), navy, 0.28)
cube('Luminous base seam', (0, -0.10, 0), (6.85, 0.07, 5.55), teal, 0.22)
cube('Upper work surface', (0, -0.015, 0), (6.72, 0.16, 5.42), navy, 0.22)

# Porcelain nutrition plate, raised rim, and three abstract nutrient tokens.
cylinder('Teaching plate foot', (0, 0.13, 0), 1.78, 0.20, navy, 64, 0.06)
cylinder('Porcelain plate body', (0, 0.28, 0), 2.06, 0.18, porcelain, 64, 0.06)
cylinder('Plate interior', (0, 0.39, 0), 1.67, 0.055, inner, 64, 0.025)
torus('Raised porcelain rim', (0, 0.42, 0), 1.88, 0.085, porcelain)
torus('Inner nutrient ring', (0, 0.43, 0), 1.45, 0.018, teal)

# Three clear abstract token groups; they do not encode recommended quantities.
for i, angle in enumerate([math.radians(-145), math.radians(-25), math.radians(95)]):
    cx = 0.93 * math.cos(angle)
    cz = 0.93 * math.sin(angle)
    palette = [lime, teal, amber][i]
    group = ['Carbohydrate token cluster', 'Protein token cluster', 'Fat token cluster'][i]
    sphere(group + ' center', (cx, 0.54, cz), (0.28, 0.13, 0.23), palette)
    sphere(group + ' bead 1', (cx - 0.23, 0.52, cz + 0.20), (0.13, 0.12, 0.12), palette)
    sphere(group + ' bead 2', (cx + 0.24, 0.52, cz + 0.14), (0.12, 0.12, 0.12), palette)

# Three small assay wells stand beside the plate as colored category markers.
well_x = [-2.55, 2.55, 2.55]
well_z = [1.72, 1.72, -1.72]
well_mats = [lime, teal, amber]
well_names = ['Carbohydrate assay well', 'Protein assay well', 'Fat assay well']
for i in range(3):
    cylinder(well_names[i] + ' socket', (well_x[i], 0.16, well_z[i]), 0.40, 0.10, dark, 32, 0.025)
    cylinder(well_names[i] + ' ring', (well_x[i], 0.23, well_z[i]), 0.32, 0.045, well_mats[i], 32, 0.018)
    sphere(well_names[i] + ' token', (well_x[i], 0.33, well_z[i]), (0.22, 0.11, 0.22), well_mats[i])

# Numeric display on the front edge; no baked-in answer or calorie target.
cube('Calculator display housing', (0, 0.13, -2.25), (2.15, 0.20, 0.73), dark, 0.10)
cube('Display left accent', (-0.87, 0.245, -2.25), (0.06, 0.035, 0.42), lime, 0.018)
cube('Display right accent', (0.87, 0.245, -2.25), (0.06, 0.035, 0.42), coral, 0.018)
for i in range(5):
    x = -0.48 + i * 0.24
    cube('Display digit segment %d' % i, (x, 0.248, -2.25), (0.095, 0.035, 0.34), teal if i != 2 else lime, 0.025)

# Fine measuring tick marks around the front edge.
for i in range(11):
    x = -2.42 + i * 0.484
    height = 0.20 if i % 5 == 0 else 0.11
    cube('Calibration mark %02d' % i, (x, 0.095, -2.67), (0.025, 0.035, height), teal, 0.008)

# Studio lighting and camera used by Blender source; Web view uses its own camera.
world = bpy.data.worlds.new('Nutrition Lab • calm studio')
world.use_nodes = True
world.node_tree.nodes['Background'].inputs['Color'].default_value = (0.07, 0.12, 0.15, 1)
world.node_tree.nodes['Background'].inputs['Strength'].default_value = 0.55
scene = bpy.context.scene
scene.world = world
scene.render.engine = 'BLENDER_EEVEE'
scene.render.resolution_x = 1200
scene.render.resolution_y = 900
scene.render.resolution_percentage = 100

camera_data = bpy.data.cameras.new('Nutrition Lab camera')
camera = bpy.data.objects.new('Nutrition Lab camera', camera_data)
scene.collection.objects.link(camera)
camera.location = (7.3, 8.6, 8.0)
camera.rotation_euler = (Vector((0, 0.1, 0)) - camera.location).to_track_quat('-Z', 'Y').to_euler()
camera_data.type = 'ORTHO'
camera_data.ortho_scale = 9.2
scene.camera = camera

key_data = bpy.data.lights.new('Cool key softbox', 'AREA')
key = bpy.data.objects.new('Cool key softbox', key_data)
scene.collection.objects.link(key)
key.location = (0, 8, 4)
key_data.energy = 1200
key_data.shape = 'DISK'
key_data.size = 7

fill_data = bpy.data.lights.new('Teal fill', 'AREA')
fill = bpy.data.objects.new('Teal fill', fill_data)
scene.collection.objects.link(fill)
fill.location = (-5, 4, -2)
fill_data.energy = 550
fill_data.color = (0.33, 0.82, 0.73)
fill_data.size = 5

out_dir = r'C:\blender\NutritionKeysProject'
blend_path = out_dir + r'\nutrition_plate_lab.blend'
glb_path = out_dir + r'\nutrition_plate_lab.glb'
bpy.ops.object.select_all(action='DESELECT')
for ob in scene.objects:
    if ob.type == 'MESH':
        ob.select_set(True)
bpy.context.view_layer.objects.active = bpy.context.selected_objects[0]
bpy.ops.wm.save_as_mainfile(filepath=blend_path)
bpy.ops.export_scene.gltf(filepath=glb_path, export_format='GLB', use_selection=True, export_apply=True)
print('Saved Blender source:', blend_path)
print('Exported GLB:', glb_path)
