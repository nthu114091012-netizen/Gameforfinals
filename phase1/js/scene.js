import * as T from 'three';
import {GLTFLoader} from 'three/addons/loaders/GLTFLoader.js';
export function createWorld(){
 const scene=new T.Scene();scene.background=new T.Color('#231942');scene.fog=new T.Fog('#231942',24,65);
 const root=new T.Group();scene.add(root);const colliders=[],objects=[];
 function box(name,x,y,z,w,h,d,color,solid=false,parent=root){
 const m=new T.Mesh(new T.BoxGeometry(w,h,d),new T.MeshStandardMaterial({color,roughness:.72}));m.position.set(x,y,z);m.name=name;m.castShadow=true;m.receiveShadow=true;parent.add(m);if(solid){m.updateMatrixWorld(true);colliders.push(new T.Box3().setFromObject(m))}return m}
 function interact(mesh,name,point,text,kind='info'){objects.push({mesh,name,point:new T.Vector3(...point),text,kind})}
 box('地板',0,-.12,0,18,.24,16,'#b78d9c');for(let x=-8.5;x<9;x++)box('木地板接縫',x,.006,0,.025,.01,16,'#926a85');
 box('後牆',0,2,-8,18,4,.25,'#6d4a86',true);box('左牆',-9,1.5,0,.25,3,16,'#80628f',true);
 // Low cutaway walls retain solid room boundaries.
 box('右牆',9,.65,0,.25,1.3,16,'#80628f',true);box('前牆',0,.35,8,18,.7,.25,'#80628f',true);
 box('窗框',3,2.4,-7.8,6,2.4,.18,'#d2b5c9');box('窗外夜色',3,2.4,-7.68,5.7,2.1,.05,'#1e2146');
 for(let i=0;i<9;i++){let x=.4+i*.65;box('窗外建築',x,1.8+(i%3)*.12,-7.61,.5,.8+(i%3)*.24,.05,'#473765');for(let j=0;j<3;j++)box('窗燈',x,1.6+j*.25,-7.57,.12,.1,.02,'#ffd166')}
 box('窗中柱',3,2.4,-7.5,.08,2.1,.05,'#bba0bd');
 const bar=box('料理吧台',0,.65,-2,7,1.3,1.5,'#3b1e6d',true);box('吧台檯面',0,1.36,-2,7.2,.18,1.7,'#efd0b0');box('L型吧台',-3,.65,-4,1,1.3,3,'#3b1e6d',true);box('L型檯面',-3,1.36,-4,1.2,.18,3,'#efd0b0');
 interact(bar,'料理吧台',[0,0,-.95],'進入俯視料理工作區。','cook');
 for(let i=0;i<3;i++){const plate=new T.Mesh(new T.CylinderGeometry(.37,.33,.07,32),new T.MeshStandardMaterial({color:'#faf8ff'}));plate.position.set(-1.3+i*1.3,1.5,-2);root.add(plate)}
 const fridge=box('冰箱',-7,1.25,-6.5,1.7,2.5,1.6,'#c6e2dd',true);box('冰箱把手',-6.4,1.4,-5.65,.08,.6,.08,'#74578f');interact(fridge,'冰箱',[-7,0,-5.5],'冷藏櫃已就緒，後續階段可在這裡選取食材。');
 const computer=box('採購電腦底座',1.5,.48,-5.8,1.05,.95,.62,'#695278',true);const screen=box('發光採購電腦',1.5,1.15,-5.8,.78,.68,.12,'#392450',true);screen.material.emissive=new T.Color('#b56cff');screen.material.emissiveIntensity=.42;box('螢幕畫面',1.5,1.15,-5.71,.64,.49,.02,'#b56cff');box('鍵盤',1.5,1.02,-5.36,.66,.04,.25,'#e4d4f0');interact(screen,'採購電腦',[1.5,0,-4.8],'開啟深夜食堂採購網。');
 const shelf=box('書架',-8,.95,-1,1.3,1.9,2.7,'#ac7898',true);for(let j=0;j<2;j++)for(let i=0;i<6;i++)box('食譜',-7.28,.45+j*.8,-2+i*.34,.15,.52,.24,['#b56cff','#ffd166','#a3d4bf'][i%3]);interact(shelf,'營養書架',[-6.9,0,-1],'這裡收藏了老闆的營養筆記與料理食譜。');
 const chart=box('營養圖表',-2,2,-7.75,2.1,1.5,.15,'#faf8ff');for(let i=0;i<3;i++)box('圖表柱',-2.65+i*.65,1.8,-7.64,.34,.45+i*.22,.04,['#b56cff','#ffd166','#91bdaa'][i]);interact(chart,'牆上圖表',[-2,0,-6.6],'醣類與蛋白質每克約 4 大卡，脂質每克約 9 大卡。');
 for(let i=0;i<2;i++){box('食材箱',-6+i*1.5,.4,4,1.2,.8,1.2,'#cea77d',true);for(let j=0;j<4;j++){const fruit=new T.Mesh(new T.SphereGeometry(.18,12,8),new T.MeshStandardMaterial({color:i?'#ffc172':'#96ba83'}));fruit.position.set(-6+i*1.5+(j%2-.5)*.4,.85,4+(Math.floor(j/2)-.5)*.4);root.add(fruit)}}
 for(let z of [0,4]){box('客桌',5,.75,z,2.3,1.5,1.6,'#d2af9a',true);box('桌面',5,1.55,z,2.5,.12,1.8,'#edcfb7');for(let x of [3.2,6.8]){box('椅子',x,.35,z, .8,.7,.8,'#b56cff',true);box('椅背',x,.9,z+.35,.8,1,.15,'#84649c')}}
 const heatTable=box('桌面熱量表',5,1.65,0,.8,.08,.6,'#ffd166');interact(heatTable,'桌面熱量表',[5,0,1.3],'閱讀熱量換算表。');
 const guest=box('常客',6.8,1,4,.55,1,.5,'#b56cff');const head=new T.Mesh(new T.SphereGeometry(.3,20,16),new T.MeshStandardMaterial({color:'#ffdac2'}));head.position.set(6.8,1.7,4);root.add(head);guest.visible=false;head.visible=false;interact(guest,'晚歸的常客',[7.5,0,4],'……老闆，今天也辛苦了。');
 scene.add(new T.HemisphereLight('#e0cbff','#51405e',2));const sun=new T.DirectionalLight('#ffe3c0',2.5);sun.position.set(3,10,6);sun.castShadow=true;sun.shadow.mapSize.set(2048,2048);Object.assign(sun.shadow.camera,{left:-12,right:12,top:12,bottom:-12});scene.add(sun);
 for(let x of [-3,0,3]){const lamp=new T.Mesh(new T.SphereGeometry(.35,20,16),new T.MeshStandardMaterial({color:'#ffd166',emissive:'#ffd166',emissiveIntensity:.7}));lamp.scale.y=1.35;lamp.position.set(x,3.6,-2);root.add(lamp);box('燈繩',x,4.25,-2,.03,.7,.03,'#3b1e6d');const light=new T.PointLight('#ffd166',14,7,2);light.position.set(x,3.1,-2);scene.add(light)}
 // Manifest avoids a missing-model 404 on a new Pages deployment.
 async function loadModel(){try{const response=await fetch('./assets/models/diner_room.glb',{method:'HEAD'});if(!response.ok)return;
 const gltf=await new GLTFLoader().loadAsync('./assets/models/diner_room.glb');scene.add(gltf.scene);
 // Registered fallback furniture stays as the interaction/collision contract.
 const b=new T.Box3().setFromObject(gltf.scene);if(!b.isEmpty()){const s=b.getSize(new T.Vector3()),scale=16/Math.max(s.x,s.z,1);gltf.scene.scale.setScalar(scale);const c=b.getCenter(new T.Vector3());gltf.scene.position.set(-c.x*scale,-b.min.y*scale,-c.z*scale);gltf.scene.visible=true}
 }catch{console.info('模型未能載入，已使用完整幾何食堂。')}}
 loadModel();return {scene,colliders,objects,root};
}

