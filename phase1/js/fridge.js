import {lifeReference} from './life_units.js?v=phase8';
export function createFridge({ingredients,getBasket,onChange,onCollect}){
 const dialog=document.createElement('dialog');dialog.id='fridgeDialog';dialog.setAttribute('aria-label','冰箱食材挑選');document.body.append(dialog);
 const title=document.createElement('h2');title.textContent='冰箱 · 本次備料籃';dialog.append(title);
 const help=document.createElement('p');help.textContent='勾選要帶去吧台的食材；份量稍後在餐盤上調整。';dialog.append(help);
 const list=document.createElement('div');list.className='fridgeList';dialog.append(list);
 const status=document.createElement('p');status.setAttribute('role','status');dialog.append(status);
 const close=document.createElement('button');close.textContent='帶著備料籃返回食堂';close.onclick=()=>dialog.close();dialog.append(close);
 function draw(){list.replaceChildren();const basket=getBasket();for(const food of ingredients.items){const label=document.createElement('label'),check=document.createElement('input'),info=document.createElement('span');check.type='checkbox';check.checked=basket.includes(food.id);check.setAttribute('aria-label',food.name);check.onchange=()=>{const next=new Set(getBasket());if(check.checked)next.add(food.id);else next.delete(food.id);onChange([...next]);status.textContent=`已選 ${next.size} 種食材`};info.textContent=`${food.name}${food.nutritionTags?.length?'｜✨ '+food.nutritionTags.join('・'):''}｜每100g：蛋白質 ${food.protein}g、脂質 ${food.fat}g、醣類 ${food.carbohydrate}g｜生活參照：${lifeReference(food)}`;label.append(check,info);list.append(label)}status.textContent=`已選 ${basket.length} 種食材`}
 function open(){draw();dialog.showModal();onCollect()}
 return {open,get isOpen(){return dialog.open}};
}
