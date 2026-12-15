import * as T from 'three';
import {GLTFLoader} from 'three/addons/loaders/GLTFLoader.js';
export function createWorld(){
 const scene=new T.Scene();scene.background=new T.Color('#231942');scene.fog=new T.Fog('#231942',24,65);
 const root=new T.Group();scene.add(root);const colliders=[],objects=[];
 function box(name,x,y,z,w,h,d,color,solid=false,parent=root){
 const m=new T.Mesh(new T.BoxGeometry(w,h,d),new T.MeshStandardMaterial({color,roughness:.72}));m.position.set(x,y,z);m.name=name;m.castShadow=solid;m.receiveShadow=true;parent.add(m);if(solid){m.updateMatrixWorld(true);colliders.push(new T.Box3().setFromObject(m))}return m}
 function interact(mesh,name,point,text,kind='info'){objects.push({mesh,name,point:new T.Vector3(...point),text,kind})}
 box('地板',0,-.12,0,18,.24,16,'#b78d9c');for(let x=-8.5;x<9;x++)box('木地板接縫',x,.006,0,.025,.01,16,'#926a85');
 box('後牆',0,2,-8,18,4,.25,'#6d4a86',true);box('左牆',-9,1.5,0,.25,3,16,'#80628f',true);
 // Low cutaway walls retain solid room boundaries.
 box('右牆',9,.65,0,.25,1.3,16,'#80628f',true);box('前牆',-1.15,.35,8,15.7,.7,.25,'#80628f',true);box('入口右牆',8.85,.35,8,.3,.7,.25,'#80628f',true);
 // 輕量巷弄：低面數幾何與少量暖光源，不增加貼圖下載。
 box('深夜柏油路',0,-.17,13,19,.16,11,'#343640');for(const x of [-9.5,9.5])box('巷弄人行道',x,-.06,13,1,.18,11,'#867c83');
 for(const x of [-7,7]){box('路燈柱',x,1.55,12,.09,3.1,.09,'#44414b');box('路燈橫臂',x+.35,3.05,12,.7,.08,.08,'#44414b');const lamp=box('暖黃路燈',x+.68,2.94,12,.22,.17,.25,'#ffd166');lamp.material.emissive=new T.Color('#ffd166');lamp.material.emissiveIntensity=.8;const glow=new T.PointLight('#ffd166',3,5,2);glow.position.copy(lamp.position);scene.add(glow)}
 for(const [x,z,h] of [[-7,18,4],[-2,18,5],[3,19,3.7],[8,18,4.6]]){box('遠景建築剪影',x,h/2,z,3.6,h,.4,'#2a293b');for(let j=0;j<3;j++)box('巷弄窗燈',x-1+j,1.8+(j%2)*.7,z-.23,.23,.28,.02,'#c09b6c')}
 const sign=box('食堂發光招牌',7.65,3.25,8.15,2.15,.55,.13,'#ffd166');sign.material.emissive=new T.Color('#ffd166');sign.material.emissiveIntensity=.8;
 box('拉門左門框',6.72,1.35,8,.15,2.7,.35,'#744e45',true);box('拉門右門框',8.68,1.35,8,.15,2.7,.35,'#744e45',true);box('拉門上框',7.7,2.67,8,2.1,.17,.35,'#744e45',true);
 const slidingDoor=box('木質滑動拉門',7.7,1.28,8,1.77,2.47,.12,'#9c6d50');box('拉門紙窗',0,.25,-.08,1.42,1.55,.03,'#eedec1',false,slidingDoor);for(const x of [-.45,0,.45])box('拉門格柵',x,.25,-.105,.055,1.6,.04,'#744e45',false,slidingDoor);const doorCollider=new T.Box3().setFromObject(slidingDoor);colliders.push(doorCollider);let doorTarget=0;const door={setOpen(open){doorTarget=open?1:0},update(dt){const targetX=7.7+doorTarget*1.9;if(Math.abs(targetX-slidingDoor.position.x)<.001)return;slidingDoor.position.x+=(targetX-slidingDoor.position.x)*Math.min(1,dt*5);slidingDoor.updateMatrixWorld(true);doorCollider.setFromObject(slidingDoor)}};
 box('窗框',3,2.4,-7.8,6,2.4,.18,'#d2b5c9');box('窗外夜色',3,2.4,-7.68,5.7,2.1,.05,'#1e2146');
 for(let i=0;i<9;i++){let x=.4+i*.65;box('窗外建築',x,1.8+(i%3)*.12,-7.61,.5,.8+(i%3)*.24,.05,'#473765');for(let j=0;j<3;j++)box('窗燈',x,1.6+j*.25,-7.57,.12,.1,.02,'#ffd166')}
 box('窗中柱',3,2.4,-7.5,.08,2.1,.05,'#bba0bd');
 const bar=box('料理吧台',0,.65,-2,7,1.3,1.5,'#3b1e6d',true);box('吧台檯面',0,1.36,-2,7.2,.18,1.7,'#efd0b0');box('L型吧台',-3,.65,-4,1,1.3,3,'#3b1e6d',true);box('L型檯面',-3,1.36,-4,1.2,.18,3,'#efd0b0');
 interact(bar,'料理吧台',[0,0,-.95],'進入俯視料理工作區。','cook');
 for(let i=0;i<3;i++){const plate=new T.Mesh(new T.CylinderGeometry(.37,.33,.07,32),new T.MeshStandardMaterial({color:'#faf8ff'}));plate.position.set(-1.3+i*1.3,1.5,-2);root.add(plate)}
 const board=box('木質砧板',-2.45,1.52,-2,.82,.055,.58,'#b9875c');board.material.roughness=.86;box('菜刀金屬刀身',-2.52,1.58,-2.12,.52,.035,.14,'#c8d2d9');box('菜刀深色刀柄',-2.13,1.58,-2.12,.3,.055,.11,'#352b43');
 const soupPot=new T.Group();soupPot.name='湯鍋';soupPot.position.set(2.55,1.57,-2);root.add(soupPot);const potBody=new T.Mesh(new T.CylinderGeometry(.32,.28,.28,16),new T.MeshStandardMaterial({color:'#8c929d',metalness:.55,roughness:.38}));potBody.position.y=.13;soupPot.add(potBody);const cookingLid=new T.Group();soupPot.add(cookingLid);const potLid=new T.Mesh(new T.CylinderGeometry(.34,.34,.045,16),new T.MeshStandardMaterial({color:'#c6ccd2',metalness:.5,roughness:.4}));potLid.position.y=.29;cookingLid.add(potLid);box('湯鍋蓋把',0,.34,0,.13,.07,.13,'#352b43',false,cookingLid);
 for(const [i,color] of ['#e9d6a8','#b87973','#85a27f'].entries()){const jar=new T.Mesh(new T.CylinderGeometry(.1,.11,.26,10),new T.MeshStandardMaterial({color,roughness:.55}));jar.position.set(2.9+i*.21,1.59,-2.55);root.add(jar);const cap=new T.Mesh(new T.CylinderGeometry(.115,.115,.05,10),new T.MeshStandardMaterial({color:'#5a4055'}));cap.position.set(jar.position.x,1.75,jar.position.z);root.add(cap)}
 const fridge=box('冰箱',-7,1.25,-6.5,1.7,2.5,1.6,'#c6e2dd',true);box('冰箱把手',-6.4,1.4,-5.65,.08,.6,.08,'#74578f');interact(fridge,'冰箱',[-7,0,-5.5],'冷藏櫃已就緒，後續階段可在這裡選取食材。');
 const computer=box('採購電腦底座',1.5,.48,-5.8,1.05,.95,.62,'#695278',true);const screen=box('發光採購電腦',1.5,1.15,-5.8,.78,.68,.12,'#392450',true);screen.material.emissive=new T.Color('#b56cff');screen.material.emissiveIntensity=.42;box('螢幕畫面',1.5,1.15,-5.71,.64,.49,.02,'#b56cff');box('鍵盤',1.5,1.02,-5.36,.66,.04,.25,'#e4d4f0');interact(screen,'採購電腦',[1.5,0,-4.8],'開啟深夜食堂採購網。');
 const shelf=box('書架',-8,.95,-1,1.3,1.9,2.7,'#ac7898',true);for(let j=0;j<2;j++)for(let i=0;i<6;i++)box('食譜',-7.28,.45+j*.8,-2+i*.34,.15,.52,.24,['#b56cff','#ffd166','#a3d4bf'][i%3]);interact(shelf,'營養書架',[-6.9,0,-1],'這裡收藏了老闆的營養筆記與料理食譜。');
 const chart=box('營養圖表',-2,2,-7.75,2.1,1.5,.15,'#faf8ff');for(let i=0;i<3;i++)box('圖表柱',-2.65+i*.65,1.8,-7.64,.34,.45+i*.22,.04,['#b56cff','#ffd166','#91bdaa'][i]);interact(chart,'牆上圖表',[-2,0,-6.6],'醣類與蛋白質每克約 4 大卡，脂質每克約 9 大卡。');
 const menuPoster=box('外食菜單海報',-5.5,1.92,-7.76,1.65,2.15,.13,'#3b1e6d');menuPoster.material.emissive=new T.Color('#b56cff');menuPoster.material.emissiveIntensity=.12;box('海報霧紫內頁',0,0,.075,1.46,1.94,.02,'#faf8ff',false,menuPoster);box('海報暖黃標題',0,.72,.092,1.2,.2,.025,'#ffd166',false,menuPoster);for(let i=0;i<3;i++){box('海報餐盤圖示',-.43+i*.43,.12,.095,.25,.35,.025,['#b56cff','#ffd166','#91bdaa'][i],false,menuPoster);box('海報菜單列',0,-.36-i*.25,.095,1.05,.09,.025,'#d9c9e6',false,menuPoster)}interact(menuPoster,'營養師推薦外食菜單',[-5.5,0,-6.55],'查看常見外食的均衡搭配。','menu');
 for(let i=0;i<2;i++){box('食材箱',-6+i*1.5,.4,4,1.2,.8,1.2,'#cea77d',true);for(let j=0;j<4;j++){const fruit=new T.Mesh(new T.SphereGeometry(.18,12,8),new T.MeshStandardMaterial({color:i?'#ffc172':'#96ba83'}));fruit.position.set(-6+i*1.5+(j%2-.5)*.4,.85,4+(Math.floor(j/2)-.5)*.4);root.add(fruit)}}
 for(let z of [0,4]){box('客桌',5,.75,z,2.3,1.5,1.6,'#d2af9a',true);box('桌面',5,1.55,z,2.5,.12,1.8,'#edcfb7');for(let x of [3.2,6.8]){box('椅子',x,.35,z, .8,.7,.8,'#b56cff',true);box('椅背',x,.9,z+.35,.8,1,.15,'#84649c')}}
 const heatTable=box('桌面熱量表',5,1.65,0,.8,.08,.6,'#ffd166');interact(heatTable,'桌面熱量表',[5,0,1.3],'閱讀熱量換算表。');
 const guest=box('常客',6.8,1,4,.55,1,.5,'#b56cff');const head=new T.Mesh(new T.SphereGeometry(.3,20,16),new T.MeshStandardMaterial({color:'#ffdac2'}));head.position.set(6.8,1.7,4);root.add(head);guest.visible=false;head.visible=false;interact(guest,'晚歸的常客',[7.5,0,4],'……老闆，今天也辛苦了。');
 scene.add(new T.HemisphereLight('#e0cbff','#51405e',2));const sun=new T.DirectionalLight('#ffe3c0',2.5);sun.position.set(3,10,6);sun.castShadow=true;sun.shadow.mapSize.set(1024,1024);sun.shadow.normalBias=.02;Object.assign(sun.shadow.camera,{left:-12,right:12,top:12,bottom:-12});scene.add(sun);
 for(let x of [-3,0,3]){const lamp=new T.Mesh(new T.SphereGeometry(.35,20,16),new T.MeshStandardMaterial({color:'#ffd166',emissive:'#ffd166',emissiveIntensity:.7}));lamp.scale.y=1.35;lamp.position.set(x,3.6,-2);root.add(lamp);box('燈繩',x,4.25,-2,.03,.7,.03,'#3b1e6d');const light=new T.PointLight('#ffd166',14,7,2);light.position.set(x,3.1,-2);scene.add(light)}
 const arrowShape=new T.Shape();arrowShape.moveTo(0,.46);arrowShape.lineTo(-.3,-.12);arrowShape.lineTo(-.12,-.12);arrowShape.lineTo(-.12,-.42);arrowShape.lineTo(.12,-.42);arrowShape.lineTo(.12,-.12);arrowShape.lineTo(.3,-.12);arrowShape.closePath();
 const arrowGeometry=new T.ShapeGeometry(arrowShape),arrowGroup=new T.Group();arrowGroup.name='navigationArrow';scene.add(arrowGroup);
 const arrowShadow=new T.Mesh(new T.CircleGeometry(.46,32),new T.MeshBasicMaterial({color:'#ffd166',transparent:true,opacity:.18,depthWrite:false,side:T.DoubleSide}));arrowShadow.rotation.x=-Math.PI/2;arrowShadow.position.y=.015;arrowGroup.add(arrowShadow);
 const arrowGlow=new T.Mesh(arrowGeometry,new T.MeshBasicMaterial({color:'#ffd166',transparent:true,opacity:.28,depthWrite:false,side:T.DoubleSide,blending:T.AdditiveBlending}));arrowGlow.rotation.x=-Math.PI/2;arrowGlow.scale.setScalar(1.25);arrowGroup.add(arrowGlow);
 const arrow=new T.Mesh(arrowGeometry,new T.MeshBasicMaterial({color:'#ffd166',transparent:true,opacity:.94,depthWrite:false,side:T.DoubleSide}));arrow.rotation.x=-Math.PI/2;arrowGroup.add(arrow);
 const label=new T.Sprite(new T.SpriteMaterial({transparent:true,depthWrite:false,depthTest:false}));label.scale.set(2,.5,1);arrowGroup.add(label);
 const targetRing=new T.Mesh(new T.RingGeometry(.57,.72,40),new T.MeshBasicMaterial({color:'#ffd166',transparent:true,opacity:.5,side:T.DoubleSide,depthWrite:false,blending:T.AdditiveBlending}));targetRing.name='navigationTargetRing';targetRing.rotation.x=-Math.PI/2;scene.add(targetRing);
 arrowGroup.visible=false;targetRing.visible=false;
 const warmGuide=new T.Color('#ffd166'),labels={'晚歸的常客':'與客人對話','冰箱':'前往冰箱','料理吧台':'前往廚房','營養書架':'閱讀營養書架','牆上圖表':'點這裡探索','桌面熱量表':'查看熱量表'};
 let guideTime=0,activeTarget=null,activeMesh=null,previousMaterials=[],activeLabel='';
 function setGuideLabel(value){if(value===activeLabel)return;activeLabel=value;const canvas=document.createElement('canvas');canvas.width=512;canvas.height=128;const ctx=canvas.getContext('2d');ctx.fillStyle='#231942';ctx.fillRect(8,18,496,92);ctx.strokeStyle='#ffd166';ctx.lineWidth=5;ctx.strokeRect(8,18,496,92);ctx.fillStyle='#ffd166';ctx.font='bold 47px "jf open 粉圓", "Microsoft JhengHei", sans-serif';ctx.textAlign='center';ctx.textBaseline='middle';ctx.fillText(value,256,64);label.material.map?.dispose();label.material.map=new T.CanvasTexture(canvas);label.material.needsUpdate=true}
 function restoreTarget(){for(const [material,color,intensity] of previousMaterials){material.emissive.copy(color);material.emissiveIntensity=intensity}previousMaterials=[];activeTarget=null;activeMesh=null}
 const guide={update(pos,target,enabled=true,dt=0){
  guideTime+=dt;arrowGroup.visible=false;targetRing.visible=false;
  if(!enabled||!target){if(activeTarget)restoreTarget();return}
  if(target!==activeTarget||target.mesh!==activeMesh){restoreTarget();activeTarget=target;activeMesh=target.mesh;const seen=new Set();target.mesh.traverse(m=>{const material=m.material;if(material?.emissive&&!seen.has(material)){seen.add(material);previousMaterials.push([material,material.emissive.clone(),material.emissiveIntensity])}});setGuideLabel(labels[target.name]||'點這裡探索')}
  const pulse=(Math.sin(guideTime*4)+1)/2;
  for(const [material] of previousMaterials){material.emissive.copy(warmGuide);material.emissiveIntensity=.12+pulse*.08}
  targetRing.visible=true;targetRing.position.set(target.point.x,.04,target.point.z);targetRing.scale.setScalar(1+pulse*.12);targetRing.material.opacity=.28+pulse*.14;
  const dx=target.point.x-pos.x,dz=target.point.z-pos.z,distance=Math.hypot(dx,dz);if(distance<=2.2)return;
  arrowGroup.visible=true;arrowGroup.position.set(pos.x+dx/distance*.8,0,pos.z+dz/distance*.8);arrowGroup.rotation.y=Math.atan2(-dx,-dz);
  const bob=Math.sin(guideTime*3)*.04;arrow.position.y=.16+bob;arrowGlow.position.y=.13+bob;arrowGlow.material.opacity=.2+pulse*.1;label.position.y=.75+bob;arrowShadow.scale.setScalar(1+pulse*.06);arrowShadow.material.opacity=.15+pulse*.06;
 }};
 // Manifest avoids a missing-model 404 on a new Pages deployment.
 async function loadModel(){try{const response=await fetch('./assets/models/diner_room.glb',{method:'HEAD'});if(!response.ok)return;
 const gltf=await new GLTFLoader().loadAsync('./assets/models/diner_room.glb');scene.add(gltf.scene);
 // Registered fallback furniture stays as the interaction/collision contract.
 const b=new T.Box3().setFromObject(gltf.scene);if(!b.isEmpty()){const s=b.getSize(new T.Vector3()),scale=16/Math.max(s.x,s.z,1);gltf.scene.scale.setScalar(scale);const c=b.getCenter(new T.Vector3());gltf.scene.position.set(-c.x*scale,-b.min.y*scale,-c.z*scale);gltf.scene.visible=true}
 }catch{console.info('模型未能載入，已使用完整幾何食堂。')}}
 loadModel();return {scene,colliders,objects,root,door,guide,cookingLid};
}

