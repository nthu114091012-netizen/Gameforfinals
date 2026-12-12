import bpy
import math
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / 'assets' / 'models' / 'night_canteen_scene.glb'
BLEND = ROOT / 'blender' / 'night_canteen_scene.blend'
bpy.ops.object.select_all(action='SELECT')
bpy.ops.object.delete(use_global=False)

def material(name, color, roughness=0.7):
    m = bpy.data.materials.new(name)
    m.diffuse_color = (*color, 1)
    m.use_nodes = True
    bsdf = m.node_tree.nodes.get('Principled BSDF')
    bsdf.inputs['Base Color'].default_value = (*color, 1)
    bsdf.inputs['Roughness'].default_value = roughness
    return m

purple = material('Midnight purple', (0.23, 0.12, 0.43))
lavender = material('Lavender', (0.71, 0.42, 1.0))
gold = material('Lantern gold', (1.0, 0.82, 0.4))
wood = material('Warm wood', (0.37, 0.20, 0.15))
cream = material('Ceramic cream', (0.94, 0.89, 0.77), 0.25)
rice = material('Rice', (0.97, 0.94, 0.80))
green = material('Vegetables', (0.18, 0.50, 0.28))
red = material('Protein', (0.67, 0.31, 0.18))

def cube(name, location, scale, mat):
    bpy.ops.mesh.primitive_cube_add(size=1, location=location)
    o=bpy.context.object; o.name=name; o.dimensions=scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    o.data.materials.append(mat)
    b=o.modifiers.new('Soft edges', 'BEVEL'); b.width=0.06; b.segments=2
    o.modifiers.new('Weighted normals', 'WEIGHTED_NORMAL')
    return o

def cyl(name, location, radius, depth, mat, vertices=32):
    bpy.ops.mesh.primitive_cylinder_add(vertices=vertices, radius=radius, depth=depth, location=location)
    o=bpy.context.object; o.name=name; o.data.materials.append(mat)
    b=o.modifiers.new('Soft rim', 'BEVEL'); b.width=0.04; b.segments=2
    o.modifiers.new('Weighted normals', 'WEIGHTED_NORMAL')
    return o

def sphere(name, location, scale, mat):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=20, ring_count=10, location=location)
    o=bpy.context.object; o.name=name; o.scale=scale; o.data.materials.append(mat)
    bpy.ops.object.shade_smooth()
    return o

# A compact diner diorama with an unobstructed center for the game UI.
cube('Diner floor', (0,0,-0.17), (9,6,0.24), wood)
cube('Rear wall', (0,2.85,1.6), (9,0.22,3.3), purple)
cube('Counter front', (0,1.25,0.73), (7.2,0.68,1.45), purple)
cube('Counter top', (0,1.23,1.51), (7.6,1.15,0.16), wood)
for x in (-2.6, 0, 2.6):
    cyl('Counter lantern stem', (x,2.28,2.15),0.035,1.0,wood)
    sphere('Warm lantern', (x,2.28,1.68),(0.32,0.32,0.38),gold)
for x in (-2.5,-0.9,0.9,2.5):
    cyl('Guest stool base', (x,-0.45,0.13),0.42,0.2,wood)
    cyl('Guest stool leg', (x,-0.45,0.52),0.09,0.75,wood)
    cyl('Guest stool seat', (x,-0.45,0.91),0.48,0.14,lavender)
for i,x in enumerate((-2.2,0,2.2)):
    cyl('Ceramic dinner plate %d'%i,(x,1.1,1.64),0.65,0.12,cream)
    sphere('Rice portion %d'%i,(x-0.24,1.12,1.76),(0.26,0.23,0.12),rice)
    sphere('Protein portion %d'%i,(x+0.19,0.93,1.77),(0.23,0.17,0.12),red)
    for j in range(3):
        a=j*math.tau/3
        sphere('Vegetable %d %d'%(i,j),(x+0.22+0.16*math.cos(a),1.33+0.12*math.sin(a),1.76),(0.11,0.11,0.10),green)
for x in (-3.8,3.8):
    cube('Wall trim', (x,2.70,1.65),(0.10,0.15,3.1),gold)

scene=bpy.context.scene
scene.render.engine='BLENDER_EEVEE'
scene.world.color=(0.10,0.08,0.14)
bpy.ops.wm.save_as_mainfile(filepath=str(BLEND))
bpy.ops.export_scene.gltf(filepath=str(OUT), export_format='GLB', export_apply=True)
print('Saved', BLEND)
print('Exported', OUT)
