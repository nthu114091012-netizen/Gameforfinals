import bpy
import math
from mathutils import Vector
from pathlib import Path

SCRIPT_DIR = Path(__file__).resolve().parent
PROJECT_MODELS = SCRIPT_DIR.parent / "Godot" / "assets" / "models"
OUT = PROJECT_MODELS if PROJECT_MODELS.exists() else SCRIPT_DIR
OUT.mkdir(parents=True, exist_ok=True)
bpy.ops.object.select_all(action="SELECT")
bpy.ops.object.delete(use_global=False)

def mat(name, color, rough=0.72, metallic=0.0):
    m=bpy.data.materials.new(name); m.diffuse_color=(*color,1); m.use_nodes=True
    bs=m.node_tree.nodes.get("Principled BSDF"); bs.inputs["Base Color"].default_value=(*color,1)
    bs.inputs["Roughness"].default_value=rough; bs.inputs["Metallic"].default_value=metallic
    return m

ceramic=mat("Moonlight glaze",(0.86,0.81,0.68),0.25)
rice=mat("Steamed rice",(0.97,0.92,0.79))
chicken=mat("Roasted chicken",(0.63,0.30,0.12))
broccoli=mat("Broccoli green",(0.12,0.34,0.17))
leaf=mat("Leaf highlights",(0.34,0.55,0.20))
eggwhite=mat("Egg white",(0.98,0.95,0.82))
yolk=mat("Egg yolk",(0.96,0.59,0.12))
wood=mat("Serving board",(0.32,0.16,0.09))

def uv(name, loc, scale, material, seg=24, rings=12):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=seg, ring_count=rings, location=loc)
    o=bpy.context.object; o.name=name; o.scale=scale; o.data.materials.append(material)
    bpy.ops.object.shade_smooth(); return o

def cylinder(name, loc, radius, depth, material, vertices=48):
    bpy.ops.mesh.primitive_cylinder_add(vertices=vertices, radius=radius, depth=depth, location=loc)
    o=bpy.context.object; o.name=name; o.data.materials.append(material)
    bevel=o.modifiers.new("Soft ceramic rim", "BEVEL"); bevel.width=0.06; bevel.segments=3
    o.modifiers.new("Weighted highlights", "WEIGHTED_NORMAL"); return o

# Low, readable serving tray, with separated ingredient forms to support gameplay props.
cylinder("Warm wood tray",(0,0,0.08),1.28,0.15,wood)
cylinder("Ceramic plate",(0,0,0.23),1.08,0.16,ceramic)
uv("Rice bed",(-0.40,0.08,0.43),(0.47,0.42,0.19),rice)
for i in range(18):
    a=i*2.399; r=0.1+0.29*math.sqrt((i+1)/18)
    uv("Rice grain %02d"%i,(-0.4+math.cos(a)*r,0.08+math.sin(a)*r,0.55),(0.075,0.045,0.035),rice,12,8)
for i in range(4):
    uv("Chicken medallion %d"%i,(0.28+(i%2)*0.34,-0.34+(i//2)*0.4,0.43),(0.25,0.18,0.12),chicken)
    uv("Grill mark %d"%i,(0.28+(i%2)*0.34,-0.34+(i//2)*0.4,0.54),(0.19,0.025,0.012),wood,16,8)
for i in range(6):
    a=i*math.tau/6
    x=0.58+math.cos(a)*0.27; y=0.36+math.sin(a)*0.25
    uv("Broccoli crown %d"%i,(x,y,0.43),(0.19,0.17,0.18),broccoli)
    uv("Broccoli leaf %d"%i,(x+0.06,y+0.04,0.54),(0.09,0.08,0.1),leaf,16,8)
uv("Half egg white",(-0.34,-0.55,0.43),(0.28,0.19,0.1),eggwhite)
uv("Golden yolk",(-0.34,-0.55,0.52),(0.13,0.13,0.07),yolk)

# Ingredient tokens arranged as small inspectable models to the right of the main dish.
for i,(name, material, sx, sy, sz) in enumerate([
    ("Rice ingredient",rice,0.30,0.26,0.12),("Chicken ingredient",chicken,0.28,0.2,0.13),
    ("Broccoli ingredient",broccoli,0.22,0.2,0.22),("Egg ingredient",eggwhite,0.27,0.19,0.17),
]):
    x=2.1+(i%2)*0.9; y=-0.4+(i//2)*0.9
    uv(name,(x,y,0.22),(sx,sy,sz),material)

# Scene metadata and lights make the .blend source convenient to inspect in Blender.
scene=bpy.context.scene; scene.render.engine="BLENDER_EEVEE"
scene.world.color=(0.12,0.12,0.12)
area_data=bpy.data.lights.new("Warm counter softbox","AREA"); area_data.energy=800; area_data.shape="DISK"; area_data.size=7
area=bpy.data.objects.new("Warm counter softbox",area_data); scene.collection.objects.link(area); area.location=(1,-3,6)
camera_data=bpy.data.cameras.new("Food asset preview camera"); camera=bpy.data.objects.new("Food asset preview camera",camera_data); scene.collection.objects.link(camera)
camera.location=(3,-6,7); camera.rotation_euler=(Vector((0,0,0.25))-camera.location).to_track_quat("-Z","Y").to_euler(); camera_data.type="ORTHO"; camera_data.ortho_scale=6; scene.camera=camera
scene.render.resolution_x=900; scene.render.resolution_y=700; scene.render.resolution_percentage=100

bpy.ops.wm.save_as_mainfile(filepath=str(SCRIPT_DIR/"night_canteen_food.blend"))
bpy.ops.object.select_all(action="SELECT")
bpy.ops.export_scene.gltf(filepath=str(OUT/"night_canteen_food.glb"), export_format="GLB", use_selection=True, export_apply=True)
print("Created", SCRIPT_DIR/"night_canteen_food.blend")
print("Exported", OUT/"night_canteen_food.glb")
