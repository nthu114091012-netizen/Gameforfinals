import * as T from 'three';
export function createInteraction(objects){
 let nearest=null,hovered=null;const warm=new T.Color('#ffd166');
 const originals=new Map();for(const o of objects)o.mesh.traverse(m=>{if(m.material?.emissive){m.material=m.material.clone();originals.set(m,{color:m.material.emissive.clone(),intensity:m.material.emissiveIntensity})}});
 function update(pos,enabled){nearest=null;let min=2.2;
 for(const o of objects){const d=pos.distanceTo(o.point);if(enabled&&d<=min){min=d;nearest=o}}
 for(const o of objects)o.mesh.traverse(m=>{let old=originals.get(m);if(!old&&m.material?.emissive){m.material=m.material.clone();old={color:m.material.emissive.clone(),intensity:m.material.emissiveIntensity};originals.set(m,old)}if(old){const active=o===nearest||o===hovered;m.material.emissive.copy(active?warm:old.color);m.material.emissiveIntensity=active ? 0.32 : old.intensity}});
 return nearest}
 return {update,setHovered(object){hovered=object},get nearest(){return nearest}};
}

