import * as T from 'three';
import {createWorld} from './scene.js?v=phase2';
import {createPlayer} from './player.js?v=phase2';
import {createCamera} from './camera.js?v=phase2';
import {createInteraction} from './interact.js?v=phase2';
import {createLevel1} from './level1.js?v=phase2';
const el=id=>document.getElementById(id);
try{
 const [ingredients,data]=await Promise.all(['./data/ingredients.json','./data/game_data.json'].map(async path=>{const r=await fetch(path);if(!r.ok)throw new Error('資料載入失敗 '+path);return r.json()}));
 const renderer=new T.WebGLRenderer({canvas:el('game'),antialias:true});renderer.setPixelRatio(Math.min(devicePixelRatio,2));renderer.setSize(innerWidth,innerHeight);renderer.shadowMap.enabled=true;renderer.shadowMap.type=T.PCFSoftShadowMap;renderer.toneMapping=T.ACESFilmicToneMapping;
 const world=createWorld(),player=createPlayer(world.scene,world.colliders),view=createCamera(),interaction=createInteraction(world.objects),clock=new T.Clock();
 function showInfo(title,text){el('title').textContent=title;el('text').textContent=text;el('dialog').showModal()}
 const level=createLevel1(data,ingredients,showInfo);
 function leave(){view.leave();el('cook').hidden=true;el('mode').textContent='食堂探索'}
 function act(){if(view.cooking||el('dialog').open||level.isOpen)return;const item=interaction.nearest;if(!item)return;
 if(level.handle(item))return;
 if(item.kind==='cook'){view.enter();el('cook').hidden=false;el('mode').textContent='料理操作 · 俯視';return}
 el('title').textContent=item.name;el('text').textContent=item.text;el('dialog').showModal()}
 addEventListener('keydown',e=>{if(e.repeat)return;if(e.key.toLowerCase()==='e')act();if(e.key==='Escape'&&!level.isOpen&&!el('dialog').open)leave();if(view.cooking&&['+','='].includes(e.key))view.scale(.1);if(view.cooking&&e.key==='-')view.scale(-.1)});
 el('touchE').onclick=act;el('back').onclick=leave;el('plus').onclick=()=>view.scale(.1);el('minus').onclick=()=>view.scale(-.1);el('close').onclick=()=>el('dialog').close();
 el('game').addEventListener('wheel',e=>{if(view.cooking){e.preventDefault();view.scale(-Math.sign(e.deltaY)*.08)}},{passive:false});
 addEventListener('resize',()=>renderer.setSize(innerWidth,innerHeight));
 renderer.setAnimationLoop(()=>{const dt=Math.min(clock.getDelta(),.05),enabled=!view.cooking&&!el('dialog').open&&!level.isOpen;player.update(dt,enabled);view.update(dt,player.avatar.position,(el('dialog').open||level.isOpen)?new T.Vector2():player.input());const item=interaction.update(player.avatar.position,enabled);el('prompt').textContent=view.cooking?'料理工作區 · Esc 返回':item?item.name+' · 按 E 互動':'走近冰箱、書架、常客或料理吧台';renderer.render(world.scene,view.camera)});
}catch(err){el('prompt').textContent='無法啟動 3D 畫面，請確認瀏覽器支援 WebGL 並重新整理。';console.error(err)}



