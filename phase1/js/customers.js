import * as T from 'three';
const mat=color=>new T.MeshStandardMaterial({color,roughness:.8});
// All accessory offsets are local to an anatomical anchor, in the same units as the body.
// Scaling or moving the customer root keeps every accessory aligned.
export const ACCESSORY_OFFSETS={
 runner:{hair:{anchor:'head',position:[0,.16,.06]},headband:{anchor:'head',position:[0,.10,-.16]},bag:{anchor:'torso',position:[.39,-.02,.25]},bagPouch:{anchor:'torso',position:[.45,-.20,.28]},badge:{anchor:'torso',position:[0,.06,-.34]}},
 engineer:{hair:{anchor:'head',position:[0,.23,-.03]},glasses:{anchor:'face',position:[0,.03,0]},idCard:{anchor:'torso',position:[0,-.05,-.37]},idStrap:{anchor:'torso',position:[0,.14,-.36]},hood:{anchor:'torso',position:[0,.24,-.27]}},
 student:{hair:{anchor:'head',position:[0,.18,.04]},ponytail:{anchor:'head',position:[.19,.22,.25]},ponytailFall:{anchor:'head',position:[.28,-.14,.32]},scarf:{anchor:'neck',position:[0,0,-.24]},scarfTail:{anchor:'neck',position:[.13,-.21,-.32]},scarfEnd:{anchor:'torso',position:[0,-.13,-.31]}}
};
export function createCustomerMesh(type){
 const group=new T.Group(),body=new T.Group();group.add(body);
 const anchors={};for(const [name,position] of Object.entries({head:[0,1.56,0],face:[0,1.56,-.235],torso:[0,.98,0],neck:[0,1.31,0]})){const anchor=new T.Group();anchor.name=`${name}Anchor`;anchor.position.set(...position);body.add(anchor);anchors[name]=anchor}
 const add=(geometry,color,x,y,z,parent=body)=>{const m=new T.Mesh(geometry,mat(color));m.position.set(x,y,z);m.castShadow=true;parent.add(m);return m};
 const sphere=(r,color,x,y,z)=>add(new T.SphereGeometry(r,16,12),color,x,y,z);
 const box=(w,h,d,color,x,y,z)=>add(new T.BoxGeometry(w,h,d),color,x,y,z);
 const cylinder=(top,bottom,h,color,x,y,z)=>add(new T.CylinderGeometry(top,bottom,h,12),color,x,y,z);
 const accessory=(name,geometry,color,adjust=[0,0,0])=>{const {anchor,position}=ACCESSORY_OFFSETS[type][name],mesh=add(geometry,color,position[0]+adjust[0],position[1]+adjust[1],position[2]+adjust[2],anchors[anchor]);mesh.name=`${type}:${name}`;return mesh};
 const coat=type==='runner'?'#3b1e6d':type==='engineer'?'#748fa9':'#b56cff';
 cylinder(.31,.35,.72,coat,0,.98,0);sphere(.26,'#f6c7aa',0,1.56,0);
 for(const x of [-.14,.14]){cylinder(.11,.12,.42,type==='engineer'?'#3e516b':'#665276',x,.3,0);box(.18,.1,.3,'#352d4d',x,.08,-.07)}
 for(const x of [-.4,.4])cylinder(.085,.08,.54,coat,x,1.01,0);
 if(type==='runner'){
  accessory('hair',new T.SphereGeometry(.27,16,12),'#252036');accessory('headband',new T.BoxGeometry(.58,.075,.43),'#ffd166');accessory('bag',new T.BoxGeometry(.3,.39,.2),'#e3ad5e');accessory('bagPouch',new T.SphereGeometry(.16,16,12),'#e3ad5e');accessory('badge',new T.BoxGeometry(.15,.06,.08),'#ffd166');
 }else if(type==='engineer'){
  for(let i=0;i<6;i++)accessory('hair',new T.SphereGeometry(.11,12,8),'#1c202b',[-.23+i*.09,(i%2)*.06,0]);
  for(const x of [-.13,.13])accessory('glasses',new T.TorusGeometry(.105,.018,6,20),'#161722',[x,0,0]);accessory('glasses',new T.BoxGeometry(.08,.025,.03),'#161722',[0,0,-.01]);
  accessory('idCard',new T.BoxGeometry(.12,.16,.025),'#faf8ff');accessory('idStrap',new T.BoxGeometry(.03,.2,.025),'#ffd166');accessory('hood',new T.BoxGeometry(.49,.14,.16),'#596f84');
 }else{
  accessory('hair',new T.SphereGeometry(.28,16,12),'#4b302c');accessory('ponytail',new T.SphereGeometry(.14,16,12),'#4b302c');accessory('ponytailFall',new T.CylinderGeometry(.12,.14,.55,12),'#4b302c');accessory('scarf',new T.BoxGeometry(.44,.15,.22),'#ead9b9');accessory('scarfTail',new T.BoxGeometry(.14,.4,.07),'#ead9b9');accessory('scarfEnd',new T.BoxGeometry(.35,.1,.14),'#e6ccad');
 }
 group.userData.body=body;group.userData.anchors=anchors;return group;
}
export function createCustomerDirector(scene,interaction,slidingDoor){
 const seat=new T.Vector3(6.8,0,4),entrance=new T.Vector3(7.7,0,9.3),bubble=document.createElement('div');bubble.id='customerBubble';bubble.hidden=true;document.body.append(bubble);
 let current=null,motion=null,resolveMotion=null,activeType=null;
 function dispose(){if(!current)return;scene.remove(current);current.traverse(o=>{o.geometry?.dispose();if(o.material?.dispose)o.material.dispose()});current=null;interaction.mesh=new T.Group()}
 function place(type){dispose();activeType=type;current=createCustomerMesh(type);current.position.copy(seat);current.userData.body.position.y=-.18;scene.add(current);interaction.mesh=current;return current}
 function animate(kind,type){if(kind==='enter'){place(type);current.userData.body.position.y=0;current.position.copy(entrance);current.scale.setScalar(.85)}else if(!current)return Promise.resolve();slidingDoor?.setOpen(true);bubble.hidden=true;return new Promise(resolve=>{resolveMotion=resolve;motion={kind,elapsed:0,duration:kind==='exit'?2.1:2.4,from:current.position.clone(),to:kind==='exit'?entrance.clone():seat.clone()}})}
 function update(dt){if(!motion||!current)return;motion.elapsed=Math.min(motion.duration,motion.elapsed+dt);const p=motion.elapsed/motion.duration,s=p*p*(3-2*p);current.position.lerpVectors(motion.from,motion.to,s);current.userData.body.position.y=Math.sin(p*Math.PI*12)*.035;current.rotation.y=motion.kind==='enter'?Math.PI:0;current.scale.setScalar(motion.kind==='exit'?1-s*.8:.85+s*.15);if(p>=1){const kind=motion.kind;motion=null;slidingDoor?.setOpen(false);current.userData.body.position.y=kind==='enter'?-.18:0;if(kind==='exit')dispose();else{bubble.textContent=typeLabel(activeType);bubble.hidden=false;setTimeout(()=>bubble.hidden=true,3600)}resolveMotion?.();resolveMotion=null}}
 function typeLabel(type){return type==='engineer'?'阿哲：眼睛好累，今晚想吃些蔬菜與好油脂。':type==='student'?'小涵：準備考試需要穩定能量，也想補鐵。':'小宇：訓練後需要補充能量與蛋白質。'}
 return {place,animate,update,get current(){return current}};
}

