import * as T from 'three';
import {createWorld} from './scene.js?v=phase15';
import {createPlayer} from './player.js?v=phase15';
import {createCamera} from './camera.js?v=phase15';
import {createInteraction} from './interact.js?v=phase15';
import {createLevel1} from './level1.js?v=phase14';
import {createCooking} from './cooking.js?v=phase14';
import {createFridge} from './fridge.js?v=phase14';
import {createBooks} from './books.js?v=phase8';
import {createFlow} from './game_flow.js?v=phase14';
import {difficultyConfig} from './difficulty.js?v=phase14';
import {createCustomerDirector} from './customers.js?v=phase10';
import {createEconomy} from './economy.js?v=phase12';
import {createEvents} from './events.js?v=phase6';
import {createEatingOut} from './eating_out.js?v=phase13';
const el=id=>document.getElementById(id);
try{
 const [ingredients,data,eatingOutData]=await Promise.all(['./data/ingredients.json?v=phase8','./data/game_data.json?v=phase8','./data/eating_out.json?v=phase11'].map(async path=>{const r=await fetch(path);if(!r.ok)throw new Error('資料載入失敗 '+path);return r.json()}));
 const renderer=new T.WebGLRenderer({canvas:el('game'),antialias:true});renderer.setPixelRatio(Math.min(devicePixelRatio,matchMedia('(pointer:coarse)').matches?1.25:1.5));renderer.setSize(innerWidth,innerHeight);renderer.shadowMap.enabled=true;renderer.shadowMap.type=T.PCFSoftShadowMap;renderer.toneMapping=T.ACESFilmicToneMapping;
 const world=createWorld(),player=createPlayer(world.scene,world.colliders),view=createCamera(),interaction=createInteraction(world.objects),clock=new T.Clock();
 const director=createCustomerDirector(world.scene,world.objects.find(o=>o.name==='晚歸的常客'),world.door);
 function showInfo(title,text){el('title').textContent=title;el('text').textContent=text;el('dialog').showModal()}
 let level,cooking,events;const flow=createFlow(data,{onExplore(){if(!director.current)director.place(data.level2.customers[Math.min(flow.state.task,2)].type);if(flow.state.phase==='cook'&&!level.complete){level.restore({talked:true,found:data.level1.objects.filter(o=>o.kind==='clue').slice(0,3).map(o=>o.id),complete:true})}},onFinish(){leave()},async onNext(index){view.focusDoor(true);try{await director.animate('enter',data.level2.customers[index].type)}finally{view.focusDoor(false)}},onBetween(number){return events?.open(number)}});
 const orderDialog=document.createElement('dialog');orderDialog.id='orderDialog';document.body.append(orderDialog);
 function showOrder(){const guest=data.level2.customers[flow.state.task];orderDialog.replaceChildren();const title=document.createElement('h2'),story=document.createElement('p'),theme=document.createElement('p'),confirmButton=document.createElement('button'),closeButton=document.createElement('button');title.textContent=`${guest.name}的餐點需求`;story.textContent=guest.story;theme.textContent=`營養主題：${guest.theme}`;confirmButton.textContent='我已了解，確認本次菜單需求';confirmButton.onclick=()=>{flow.state.hasTakenOrder=true;flow.save();orderDialog.close();showInfo('已記下餐點需求','現在可以前往冰箱挑選食材。地面箭頭會指向冰箱。')};closeButton.textContent='稍後再問';closeButton.onclick=()=>orderDialog.close();orderDialog.append(title,story,theme,confirmButton,closeButton);orderDialog.showModal()}
 const economy=createEconomy({state:flow.state,save:flow.save,ingredients,scene:world.scene});
 events=createEvents({state:flow.state,save:flow.save,onCorrect:economy.rewardEvent,onDone:flow.show,sound:flow.sound});
 if(['explore','cook'].includes(flow.state.phase))director.place(data.level2.customers[Math.min(flow.state.task,2)].type);
 level=createLevel1(data,ingredients,showInfo,{restore:flow.state.level1,onChange(s){flow.state.level1=s;flow.save()},onComplete(){flow.finishLevel1()},onWrong(){if(!flow.state.mistakes.some(m=>m.question==='小宇的主要營養素配置'))flow.state.mistakes.push({question:'小宇的主要營養素配置',answer:'醣類與蛋白質',explanation:'運動後需要能量，也需要組織修補的材料。'});flow.sound(false);flow.save()}});
 if(flow.state.hasTakenOrder===undefined){flow.state.hasTakenOrder=flow.state.served===0&&(level.complete||flow.state.phase==='cook');flow.save()}
 flow.state.basket ||= [];
 const fridge=createFridge({ingredients,getBasket:()=>flow.state.basket,getDifficulty:()=>flow.state.difficulty,canOpen:()=>flow.state.hasTakenOrder,onLocked:()=>showInfo('請先詢問客人','請先詢問客人的餐點需求喔！地面箭頭會帶你到客人座位。'),onHintOpen(){cooking?.pauseTimer();eatingOut.openGuide()},onChange(ids){flow.state.basket=ids;cooking?.prune(ids);flow.save()},onCollect(){level.collect('fridge')}});
 const books=createBooks({ingredients,onRead:id=>level.markBook(id)});
 const eatingOut=createEatingOut(eatingOutData,{onGuideClose(){cooking?.resumeTimer()}});
 cooking=createCooking({scene:world.scene,cookingLid:world.cookingLid,ingredients,customers:data.level2.customers,getBasket:()=>flow.state.basket,getDifficulty:()=>flow.state.difficulty,getCustomerMesh:()=>director.current,hasUpgrade:economy.has,onRefill(){leave();showInfo('返回冰箱補拿食材','從吧台走向左後方的冰箱，按 E 再選食材。原餐盤會保留。')},save(){flow.state.plate=cooking.plate;flow.state.task=cooking.task;flow.state.cookware=cooking.cookware;flow.state.patienceRemaining=cooking.patienceRemaining;flow.state.patienceLimit=cooking.patienceLimit;flow.state.cookingAttempts=cooking.attempts;flow.state.cookingHints=cooking.hintsUsed;flow.save()},async onServe(task,points,patienceExpired,reward){flow.state.cookingAttempts=cooking.attempts;flow.state.cookingHints=cooking.hintsUsed;flow.save();leave();view.focusDoor(true);try{await director.animate('exit')}finally{view.focusDoor(false)}flow.served(points,reward);economy.rewardMeal(reward?.basePoints??points,patienceExpired);flow.state.basket=[];flow.state.patienceRemaining=null;flow.save();flow.show()},sound:flow.sound});cooking.restore(flow.state);if(flow.state.position)player.avatar.position.set(flow.state.position.x,0,flow.state.position.z);
 const stepHud=document.createElement('div');stepHud.id='stepGuide';document.body.append(stepHud);
 const modeBadge=document.createElement('div');modeBadge.id='modeBadge';document.body.append(modeBadge);
 const guestTarget=world.objects.find(o=>o.name==='晚歸的常客'),fridgeTarget=world.objects.find(o=>o.name==='冰箱'),counterTarget=world.objects.find(o=>o.name==='料理吧台');
 let clueTarget=null;
 function currentGuide(){
  if(!['explore','cook'].includes(flow.state.phase))return null;
  if(view.cooking)return {label:'步驟 3：調整餐盤份量並送餐',target:null};
  if(!level.complete){
   if(!level.talked)return {label:'步驟 1：前往右側座位，與小宇對話',target:guestTarget};
   const found=new Set(level.found);
   if(found.size<data.level1.requiredClues){
    const unseen=data.level1.objects.filter(o=>o.kind==='clue'&&o.id!=='fridge'&&!found.has(o.id)).map(c=>world.objects.find(o=>o.name===c.sceneName)).filter(Boolean);
    unseen.sort((a,b)=>a.point.distanceTo(player.avatar.position)-b.point.distanceTo(player.avatar.position));
    if(!unseen.includes(clueTarget)||clueTarget.point.distanceTo(player.avatar.position)>unseen[0].point.distanceTo(player.avatar.position)+2)clueTarget=unseen[0];
    return {label:`步驟 2：探索營養線索（${found.size}/${data.level1.requiredClues}）`,target:clueTarget}
   }
   return {label:'步驟 3：按 J 開任務日誌，確認營養需求',target:null}
  }
  clueTarget=null;
  if(!flow.state.hasTakenOrder)return {label:`第 ${flow.state.task+1} 位客人｜步驟 1：先詢問並確認餐點需求`,target:guestTarget};
  if(!flow.state.basket.length)return {label:`第 ${flow.state.task+1} 位客人｜步驟 2：前往冰箱拿食材`,target:fridgeTarget};
  return {label:`第 ${flow.state.task+1} 位客人｜步驟 3：前往料理吧台`,target:counterTarget}
 }
 function leave(){if(cooking.busy)return;view.leave();cooking.close();el('cook').hidden=true;el('mode').textContent='食堂探索'}
 function act(){if(flow.state.phase!=='explore'&&flow.state.phase!=='cook')return;if(view.cooking||el('dialog').open||level.isOpen||fridge.isOpen||books.isOpen||economy.isOpen||events.isOpen||eatingOut.isOpen||orderDialog.open)return;const item=interaction.nearest;if(!item)return;
 if(item.kind==='menu'){eatingOut.openMenu();return}
 if(item.name==='採購電腦'){economy.open();return}
 if(item.name==='冰箱'){fridge.open();return}
 if(item.name==='營養書架'){books.open();return}
 if(item.name==='晚歸的常客'&&flow.state.task>0){showOrder();return}
 if(level.handle(item))return;
 if(item.kind==='cook'){if(!flow.state.hasTakenOrder){showInfo('請先詢問客人','請先與客人對話並確認本次菜單需求。');return}if(!flow.state.basket.length){showInfo('請先到冰箱備料','到左後方冰箱按 E，勾選要帶去料理吧台的食材。');return}view.enter();el('cook').hidden=false;el('mode').textContent='料理操作 · 俯視';cooking.open();return}
 showInfo(item.name,item.text)}
 addEventListener('keydown',e=>{if(e.repeat)return;if(e.key==='Escape'&&eatingOut.isOpen){eatingOut.close();return}if(e.key.toLowerCase()==='e')act();if(e.key==='Escape'&&!level.isOpen&&!el('dialog').open&&!orderDialog.open&&!economy.isOpen&&!events.isOpen)leave();if(view.cooking&&['+','='].includes(e.key))view.scale(.1);if(view.cooking&&e.key==='-')view.scale(-.1)});
 el('touchE').onclick=act;el('back').onclick=leave;el('plus').onclick=()=>view.scale(.1);el('minus').onclick=()=>view.scale(-.1);el('close').onclick=()=>el('dialog').close();
 const menuPoster=world.objects.find(o=>o.kind==='menu'),fridgeObject=world.objects.find(o=>o.name==='冰箱'),raycaster=new T.Raycaster(),mouse=new T.Vector2();
 function objectAt(event,object){if(view.cooking||eatingOut.isOpen||orderDialog.open||el('dialog').open||!['explore','cook'].includes(flow.state.phase))return false;const rect=el('game').getBoundingClientRect();mouse.set((event.clientX-rect.left)/rect.width*2-1,-(event.clientY-rect.top)/rect.height*2+1);raycaster.setFromCamera(mouse,view.camera);return !!object?.mesh&&raycaster.intersectObject(object.mesh,true).length>0}
 const posterAt=event=>objectAt(event,menuPoster);
 el('game').addEventListener('pointermove',event=>{const hover=posterAt(event);interaction.setHovered(hover?menuPoster:null);const cursor=hover?'pointer':'';if(el('game').style.cursor!==cursor)el('game').style.cursor=cursor});
 el('game').addEventListener('pointerleave',()=>{interaction.setHovered(null);el('game').style.cursor='' });
 el('game').addEventListener('click',event=>{if(posterAt(event)){interaction.setHovered(null);eatingOut.openMenu()}else if(objectAt(event,fridgeObject)){if(!flow.state.hasTakenOrder)fridge.open();else if(fridgeObject.point.distanceTo(player.avatar.position)<=2.2)fridge.open();else el('prompt').textContent='請走近冰箱，再按 E 或點擊開啟。'}});
 el('game').addEventListener('wheel',e=>{if(view.cooking){e.preventDefault();view.scale(-Math.sign(e.deltaY)*.08)}},{passive:false});
 addEventListener('resize',()=>renderer.setSize(innerWidth,innerHeight));
 const neutralInput=new T.Vector2();let positionDirty=false,lastPositionSave=0,modalFrameDrawn=false;
 addEventListener('pagehide',()=>{if(positionDirty)flow.save()});
 renderer.setAnimationLoop(()=>{
  const dt=Math.min(clock.getDelta(),.05);
  const modalOpen=el('flowDialog').open||el('dialog').open||level.isOpen||fridge.isOpen||books.isOpen||economy.isOpen||events.isOpen||eatingOut.isOpen||orderDialog.open;
  const enabled=!view.cooking&&!view.cinematic&&!modalOpen&&['explore','cook'].includes(flow.state.phase);
  const movement=player.input();
  world.door.update(dt);director.update(dt);cooking.update(dt);economy.update(dt);player.update(dt,enabled,movement);
  if(enabled&&movement.lengthSq()){
   flow.state.position??={x:0,z:0};flow.state.position.x=player.avatar.position.x;flow.state.position.z=player.avatar.position.z;positionDirty=true;
  }
  if(positionDirty&&performance.now()-lastPositionSave>=500){flow.save();positionDirty=false;lastPositionSave=performance.now()}
  view.update(dt,player.avatar.position,modalOpen?neutralInput:movement);
  eatingOut.setAvailable(enabled);
  const item=interaction.update(player.avatar.position,enabled),guidance=currentGuide();
  const hideGuide=!guidance||!enabled;
  if(stepHud.hidden!==hideGuide)stepHud.hidden=hideGuide;
  const guideText=guidance?.label||'';if(stepHud.textContent!==guideText)stepHud.textContent=guideText;
  const modeText=difficultyConfig(flow.state.difficulty).label+'模式';if(modeBadge.textContent!==modeText)modeBadge.textContent=modeText;
  const hideMode=!['explore','cook','between'].includes(flow.state.phase);if(modeBadge.hidden!==hideMode)modeBadge.hidden=hideMode;
  world.guide.update(player.avatar.position,guidance?.target,enabled,dt);
  const promptText=view.cooking?'料理工作區 · Esc 返回':view.cinematic?'客人正在通過食堂拉門…':item?.name==='冰箱'&&!flow.state.hasTakenOrder?'請先詢問客人的餐點需求喔！':item?item.name+' · 按 E 互動':'走近冰箱、書架、常客、電腦或料理吧台';
  if(el('prompt').textContent!==promptText)el('prompt').textContent=promptText;
  if(!modalOpen||view.cinematic||cooking.busy){renderer.render(world.scene,view.camera);modalFrameDrawn=false}
  else if(!modalFrameDrawn){renderer.render(world.scene,view.camera);modalFrameDrawn=true}
 });
 flow.show();
}catch(err){el('prompt').textContent='無法啟動 3D 畫面，請確認瀏覽器支援 WebGL 並重新整理。';console.error(err)}









