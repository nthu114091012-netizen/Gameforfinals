import {lifeReference} from './life_units.js?v=phase8';
import {basketNutrition,basketDirection,MEAL_ENERGY_REFERENCE} from './basket_nutrition.js?v=phase13';
import {difficultyConfig} from './difficulty.js?v=phase14';

export function createFridge({ingredients,getBasket,onChange,onCollect,getDifficulty,onHintOpen,canOpen,onLocked}){
 const dialog=document.createElement('dialog');dialog.id='fridgeDialog';dialog.setAttribute('aria-label','冰箱食材挑選');document.body.append(dialog);
 const top=document.createElement('div');top.className='fridgeHeader';dialog.append(top);
 const title=document.createElement('h2');title.textContent='冰箱 · 本次備料籃';top.append(title);
 const hint=document.createElement('button');hint.type='button';hint.textContent='？營養提示';hint.setAttribute('aria-label','開啟 211 餐盤營養提示');hint.onclick=onHintOpen;top.append(hint);
 const help=document.createElement('p');help.textContent='勾選要帶去吧台的食材；此頁以每項一個生活單位預估，實際克數稍後在餐盤上調整。';dialog.append(help);
 const dashboard=document.createElement('aside');dashboard.className='basketDashboard';dashboard.setAttribute('aria-label','即時營養狀態儀表板');dashboard.setAttribute('aria-live','polite');dialog.append(dashboard);
 const list=document.createElement('div');list.className='fridgeList';dialog.append(list);
 const status=document.createElement('p');status.setAttribute('role','status');dialog.append(status);
 const close=document.createElement('button');close.textContent='帶著備料籃返回食堂';close.onclick=()=>dialog.close();dialog.append(close);
 const add=(tag,text,parent)=>{const element=document.createElement(tag);element.textContent=text;parent.append(element);return element};
 function drawDashboard(){
  const summary=basketNutrition(getBasket(),ingredients.items),beginner=difficultyConfig(getDifficulty?.()).showExactBasket;
  dashboard.replaceChildren();add('h3','即時營養狀態儀表板',dashboard);
  if(beginner){
   const energy=add('p',`單餐預估：${Math.round(summary.nutrients.energy)} kcal（參考 ${MEAL_ENERGY_REFERENCE[0]}–${MEAL_ENERGY_REFERENCE[1]} kcal）`,dashboard);energy.className='basketStatus '+summary.energyStatus;
   const names={vegetables:'蔬菜',protein:'蛋白質',staple:'全穀雜糧'},targets={vegetables:2,protein:1,staple:1};
   for(const group of ['vegetables','protein','staple']){
    const row=add('div','',dashboard);row.className='basketRow '+summary.groupStatus[group];
    add('span',`${names[group]}：${summary.servings[group]} / ${targets[group]} 份 · 佔三大類 ${Math.round(summary.shares[group]*100)}%`,row);
    const bar=add('progress','',row);bar.max=targets[group];bar.value=Math.min(summary.servings[group],targets[group]);
   }
   add('small','燈號：黃色不足、綠色達標、紅色過量。211 是餐盤份量概念，不代表各類食物克數相同。',dashboard);
  }else{
   add('p','困難模式｜先看食物類型與份量，試著自己判斷。',dashboard);
   add('p',basketDirection(summary),dashboard).className='basketQualitative';
   add('small','依每項一個生活單位估算；實際餐點仍以吧台設定克數與客人需求為準。',dashboard);
  }
 }
 function draw(){
  list.replaceChildren();const basket=getBasket();
  for(const food of ingredients.items){const label=document.createElement('label'),check=document.createElement('input'),info=document.createElement('span');check.type='checkbox';check.checked=basket.includes(food.id);check.setAttribute('aria-label',food.name);check.onchange=()=>{const next=new Set(getBasket());if(check.checked)next.add(food.id);else next.delete(food.id);onChange([...next]);status.textContent=`已選 ${next.size} 種食材`;drawDashboard()};info.textContent=`${food.name}${food.nutritionTags?.length?'｜✨ '+food.nutritionTags.join('・'):''}｜每100g：蛋白質 ${food.protein}g、脂質 ${food.fat}g、醣類 ${food.carbohydrate}g｜生活參照：${lifeReference(food)}`;label.append(check,info);list.append(label)}
  status.textContent=`已選 ${basket.length} 種食材`;drawDashboard();
 }
 function open(){if(canOpen?.()===false){onLocked?.();return false}draw();dialog.showModal();onCollect();return true}
 return {open,get isOpen(){return dialog.open}};
}
