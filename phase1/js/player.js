import * as T from 'three';
export function createPlayer(scene,colliders){
 const avatar=new T.Group();avatar.position.set(0,0,2);scene.add(avatar);
 function part(geo,color,x,y,z){const m=new T.Mesh(geo,new T.MeshStandardMaterial({color}));m.position.set(x,y,z);m.castShadow=true;avatar.add(m);return m}
 part(new T.CapsuleGeometry(.27,.55,8,16),'#faf8ff',0,.85,0);part(new T.BoxGeometry(.46,.62,.1),'#3b1e6d',0,.82,-.27);part(new T.BoxGeometry(.48,.08,.12),'#b56cff',0,.72,-.28);
 part(new T.SphereGeometry(.25,24,16),'#ffdac2',0,1.5,0);part(new T.SphereGeometry(.26,24,16),'#231942',0,1.61,.06);
 for(let x of [-.09,.09])part(new T.SphereGeometry(.025,10,8),'#231942',x,1.51,-.235);
 for(let x of [-.37,.37])part(new T.CapsuleGeometry(.085,.32,6,12),'#ffdac2',x,.83,0);
 const legs=[-.14,.14].map(x=>part(new T.CapsuleGeometry(.1,.27,6,12),'#47365b',x,.27,0));
 const keys=new Set(),stick=new T.Vector2();let phase=0;
 addEventListener('keydown',e=>{if(document.querySelector('dialog[open]'))return;if(['w','a','s','d','arrowup','arrowdown','arrowleft','arrowright'].includes(e.key.toLowerCase())){e.preventDefault();keys.add(e.key.toLowerCase())}});
 addEventListener('keyup',e=>keys.delete(e.key.toLowerCase()));addEventListener('blur',()=>{keys.clear();stick.set(0,0)});
 const pad=document.querySelector('#joystick'),knob=pad.firstElementChild;let pointer=null;
 const move=e=>{const r=pad.getBoundingClientRect();stick.set((e.clientX-r.left-r.width/2)/40,(e.clientY-r.top-r.height/2)/40);if(stick.length()>1)stick.normalize();knob.style.transform='translate('+stick.x*35+'px,'+stick.y*35+'px)'};
 pad.onpointerdown=e=>{if(pointer!==null)return;pointer=e.pointerId;pad.setPointerCapture(pointer);move(e)};pad.onpointermove=e=>{if(e.pointerId===pointer)move(e)};
 const reset=()=>{pointer=null;stick.set(0,0);knob.style.transform=''};pad.onpointerup=pad.onpointercancel=pad.onlostpointercapture=reset;
 function input(){const v=new T.Vector2(stick.x+Number(keys.has('d')||keys.has('arrowright'))-Number(keys.has('a')||keys.has('arrowleft')),stick.y+Number(keys.has('s')||keys.has('arrowdown'))-Number(keys.has('w')||keys.has('arrowup')));if(v.length()>1)v.normalize();return v}
 const bounds=new T.Box3();
 function blocked(pos){bounds.min.set(pos.x-.32,.05,pos.z-.32);bounds.max.set(pos.x+.32,1.8,pos.z+.32);return Math.abs(pos.x)>8.5||Math.abs(pos.z)>7.5||colliders.some(b=>bounds.intersectsBox(b))}
 function update(dt,enabled,movement){const v=enabled?(movement||input()):new T.Vector2();if(v.lengthSq()){phase+=dt*10;const delta=dt*3.2,steps=Math.max(1,Math.ceil(delta/.09));for(let n=0;n<steps;n++){let pos=avatar.position.clone();pos.x+=v.x*delta/steps;if(!blocked(pos))avatar.position.copy(pos);pos=avatar.position.clone();pos.z+=v.y*delta/steps;if(!blocked(pos))avatar.position.copy(pos)}avatar.rotation.y=Math.atan2(-v.x,-v.y)}
 legs.forEach((l,i)=>l.rotation.x=v.lengthSq()?Math.sin(phase+i*Math.PI)*.25:0)}
 return {avatar,update,input};
}

