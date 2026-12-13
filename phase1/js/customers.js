import * as T from 'three';
const mat=color=>new T.MeshStandardMaterial({color,roughness:.8});
export function createCustomerMesh(type){
 const group=new T.Group(),body=new T.Group();group.add(body);
 const add=(geometry,color,x,y,z,parent=body)=>{const m=new T.Mesh(geometry,mat(color));m.position.set(x,y,z);m.castShadow=true;parent.add(m);return m};
 const sphere=(r,color,x,y,z)=>add(new T.SphereGeometry(r,16,12),color,x,y,z);
 const box=(w,h,d,color,x,y,z)=>add(new T.BoxGeometry(w,h,d),color,x,y,z);
 const cylinder=(top,bottom,h,color,x,y,z)=>add(new T.CylinderGeometry(top,bottom,h,12),color,x,y,z);
 const coat=type==='runner'?'#3b1e6d':type==='engineer'?'#748fa9':'#b56cff';
 cylinder(.31,.35,.72,coat,0,.98,0);sphere(.26,'#f6c7aa',0,1.56,0);
 for(const x of [-.14,.14]){cylinder(.11,.12,.42,type==='engineer'?'#3e516b':'#665276',x,.3,0);box(.18,.1,.3,'#352d4d',x,.08,-.07)}
 for(const x of [-.4,.4])cylinder(.085,.08,.54,coat,x,1.01,0);
 if(type==='runner'){
  sphere(.27,'#252036',0,1.72,.06);box(.58,.075,.43,'#ffd166',0,1.66,-.16);box(.3,.39,.2,'#e3ad5e',.39,.96,.25);sphere(.16,'#e3ad5e',.45,.78,.28);box(.15,.06,.08,'#ffd166',0,1.04,-.34);
 }else if(type==='engineer'){
  for(let i=0;i<6;i++)sphere(.11,'#1c202b',-.23+i*.09,1.79+(i%2)*.06,-.03);
  for(const x of [-.13,.13]){const lens=new T.Mesh(new T.TorusGeometry(.105,.018,6,20),mat('#161722'));lens.position.set(x,1.59,-.235);body.add(lens)}box(.08,.025,.03,'#161722',0,1.59,-.245);
  box(.12,.16,.025,'#faf8ff',0,.93,-.37);box(.03,.2,.025,'#ffd166',0,1.12,-.36);box(.49,.14,.16,'#596f84',0,1.22,-.27);
 }else{
  sphere(.28,'#4b302c',0,1.74,.04);sphere(.14,'#4b302c',.19,1.78,.25);cylinder(.12,.14,.55,'#4b302c',.28,1.42,.32);box(.44,.15,.22,'#ead9b9',0,1.31,-.24);box(.14,.4,.07,'#ead9b9',.13,1.1,-.32);box(.35,.1,.14,'#e6ccad',0,.85,-.31);
 }
 group.userData.body=body;return group;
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

