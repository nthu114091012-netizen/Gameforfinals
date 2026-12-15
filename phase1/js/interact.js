import * as T from 'three';
export function createInteraction(objects){
 let nearest=null,hovered=null,lastNearest=null,lastHovered=null;const warm=new T.Color('#ffd166');
 const originals=new Map(),registeredMeshes=new Map();
 function register(object){if(registeredMeshes.get(object)===object.mesh)return false;registeredMeshes.set(object,object.mesh);object.mesh.traverse(m=>{if(m.material?.emissive){m.material=m.material.clone();originals.set(m,{color:m.material.emissive.clone(),intensity:m.material.emissiveIntensity})}});return true}
 function highlight(object){object.mesh.traverse(m=>{if(originals.has(m)){m.material.emissive.copy(warm);m.material.emissiveIntensity=.32}})}
 for(const object of objects)register(object);
 function update(pos,enabled){nearest=null;let min=2.2;
 for(const o of objects){const d=pos.distanceTo(o.point);if(enabled&&d<=min){min=d;nearest=o}}
 let changed=nearest!==lastNearest||hovered!==lastHovered;
 for(const o of objects)if(register(o))changed=true;
 if(changed){for(const o of objects)o.mesh.traverse(m=>{const old=originals.get(m);if(old){const active=o===nearest||o===hovered;m.material.emissive.copy(active?warm:old.color);m.material.emissiveIntensity=active ? 0.32 : old.intensity}});lastNearest=nearest;lastHovered=hovered}
 else {if(nearest)highlight(nearest);if(hovered&&hovered!==nearest)highlight(hovered)}
 return nearest}
 return {update,setHovered(object){hovered=object},get nearest(){return nearest}};
}

