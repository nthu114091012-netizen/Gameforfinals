export function createEatingOut(data,{onGuideClose}={}){
 const dialog=document.createElement('dialog');dialog.id='eatingOutDialog';dialog.setAttribute('aria-label','營養師推薦外食菜單');document.body.append(dialog);
 const helperButton=document.createElement('button');helperButton.id='nutritionHelperButton';helperButton.type='button';helperButton.textContent='✦ 營養小幫手';helperButton.hidden=true;document.body.append(helperButton);
 let tabIndex=0,mode='menu';
 const add=(parent,tag,text,className)=>{const element=document.createElement(tag);if(text!==undefined)element.textContent=text;if(className)element.className=className;parent.append(element);return element};
 function header(title){const top=add(dialog,'div',undefined,'eatingOutHeader');add(top,'h2',title);const close=add(top,'button','✕ 關閉','eatingOutClose');close.type='button';close.setAttribute('aria-label','關閉營養視窗');close.onclick=()=>dialog.close()}
 function note(text){add(dialog,'p',text,'eatingOutNote')}
 function drawMenu(){
  dialog.replaceChildren();header('營養師推薦外食菜單');add(dialog,'p','看看常見外食如何兼顧主食、蛋白質與蔬菜。','eatingOutIntro');
  const tabs=add(dialog,'div',undefined,'eatingOutTabs');tabs.setAttribute('role','tablist');tabs.setAttribute('aria-label','外食情境');
  data.menus.forEach((menu,index)=>{const button=add(tabs,'button',menu.tab);button.type='button';button.setAttribute('role','tab');button.setAttribute('aria-selected',String(index===tabIndex));button.setAttribute('aria-controls','eatingOutPanel');button.tabIndex=index===tabIndex?0:-1;button.onclick=()=>{tabIndex=index;drawMenu();dialog.querySelectorAll('[role=tab]')[index].focus()};button.onkeydown=event=>{if(event.key!=='ArrowLeft'&&event.key!=='ArrowRight')return;event.preventDefault();tabIndex=(tabIndex+(event.key==='ArrowRight'?1:-1)+data.menus.length)%data.menus.length;drawMenu();dialog.querySelectorAll('[role=tab]')[tabIndex].focus()}});
  const menu=data.menus[tabIndex],content=add(dialog,'section',undefined,'eatingOutPanel');content.id='eatingOutPanel';content.setAttribute('role','tabpanel');
  const visual=add(content,'div',undefined,'eatingOutVisual');add(visual,'span',menu.icon,'eatingOutEmoji');const heading=add(visual,'div');add(heading,'h3',menu.title);add(heading,'strong',menu.energy+'（粗估）','eatingOutEnergy');
  const foods=add(content,'ol',undefined,'eatingOutFoods');menu.foods.forEach(food=>add(foods,'li',food));
  const macros=add(content,'div',undefined,'eatingOutMacros');for(const [label,value] of [['醣類',menu.carbs],['蛋白質',menu.protein],['脂質',menu.fat]]){const card=add(macros,'div');add(card,'strong',label);add(card,'span',value)}
  add(content,'p','老闆筆記｜'+menu.takeaway,'eatingOutTakeaway');note(data.estimateNote);
  const sources=add(dialog,'div',undefined,'eatingOutSources');add(sources,'span','延伸查核：');data.sources.forEach(source=>{let url;try{url=new URL(source.url);if(url.protocol!=='https:')return}catch{return}const link=add(sources,'a',source.label);link.href=url.href;link.target='_blank';link.rel='noopener noreferrer'});
 }
 function drawGuide(){
  dialog.replaceChildren();header(data.guide.title);add(dialog,'p','先抓份量，再看食物種類與實際營養標示。','eatingOutIntro');
  const energy=add(dialog,'section',undefined,'guideEnergy');add(energy,'span','⚡ 一餐基本熱量參考');add(energy,'strong',data.guide.energy);add(energy,'small',data.guide.energyNote);
  const layout=add(dialog,'div',undefined,'guideLayout');const plate=add(layout,'div',undefined,'guidePlate');plate.setAttribute('role','img');plate.setAttribute('aria-label','211 餐盤：半盤蔬菜、四分之一蛋白質、四分之一全穀雜糧');add(plate,'span','211','guidePlateCenter');
  const legend=add(layout,'ul',undefined,'guideLegend');data.guide.plate.forEach(part=>{const item=add(legend,'li');item.className=part.class;add(item,'strong',part.label);add(item,'span',part.detail)});
  add(dialog,'p',data.guide.tip,'eatingOutTakeaway');add(dialog,'p',data.guide.notice,'guideNotice');
 }
 function open(nextMode){mode=nextMode;if(dialog.open)dialog.close();if(mode==='menu')drawMenu();else drawGuide();dialog.showModal()}
 dialog.addEventListener('close',()=>{if(mode==='guide')onGuideClose?.()});
 helperButton.onclick=()=>open('guide');
 return {openMenu(){open('menu')},openGuide(){open('guide')},setAvailable(value){helperButton.hidden=!value},get isOpen(){return dialog.open},close(){dialog.close()}};
}
