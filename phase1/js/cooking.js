import * as T from 'three';
import {totals,checkMeal,checkRequirements} from './nutrition.js?v=phase4';
export function createCooking({scene,ingredients,customers,save,onServe,sound}){
 const panel=document.createElement('section');panel.id='mealPanel';panel.hidden=true;document.body.append(panel);
 const plateGroup=new T.Group();plateGroup.position.set(0,1.56,-2);scene.add(plateGroup);
 let plate={},task=0,started=Date.now(),feedback='';const toast=document.createElement('div');toast.id='serveToast';toast.hidden=true;document.body.append(toast);function celebrate(){toast.textContent='✦ 完成送餐！營養與美味都到位 ✦';toast.hidden=false;toast.classList.remove('pop');void toast.offsetWidth;toast.classList.add('pop');setTimeout(()=>toast.hidden=true,1700)}
 const colors={lean_beef:0x9b514c,guava:0x91bb63,brown_rice:0xab8060,sweet_potato:0xe58d52,chicken:0xecc69c,salmon:0xf68473,egg:0xffe8a7,tofu:0xf7e9cf,avocado:0x96b871,nuts:0xb5815b,broccoli:0x4d9b59,spinach:0x3c8c58};
 function model(){plateGroup.clear();Object.entries(plate).filter(([,g])=>g>0).forEach(([id,grams],i)=>{const amount=Math.min(4,Math.max(1,Math.ceil(grams/80)));for(let n=0;n<amount;n++){const mesh=new T.Mesh(new T.SphereGeometry(.12,12,8),new T.MeshStandardMaterial({color:colors[id]||0xffffff,roughness:.8}));const angle=(i*4+n)*2.399,rad=.13+.1*((i+n)%3);mesh.position.set(Math.cos(angle)*rad,.07,Math.sin(angle)*rad);mesh.scale.set(1.2,.6,1);mesh.castShadow=true;plateGroup.add(mesh)}})}
 const node=(tag,text,parent)=>{const e=document.createElement(tag);if(text!==undefined)e.textContent=text;parent.append(e);return e};
 function render(){panel.replaceChildren();const customer=customers[task],v=totals(plate,ingredients.items);node('h2',`第 ${task+1}/3 關 · ${customer.name}`,panel);node('p',customer.theme+'｜'+customer.story,panel);node('p','點選食材，再調整份量。每次送餐後可依提示修正。',panel);
  const list=node('div',undefined,panel);list.className='foodList';ingredients.items.forEach(food=>{const row=node('div',undefined,list);row.className='foodRow';const b=node('button',`${food.name} ＋50g`,row);b.onclick=()=>{plate[food.id]=Math.min(500,(plate[food.id]||0)+50);save();model();render()};node('small',`每100g｜蛋 ${food.protein}・脂 ${food.fat}・醣 ${food.carbohydrate}g`,row);if(plate[food.id]){const ctl=node('div',undefined,row);ctl.className='portion';node('span',`${plate[food.id]}g`,ctl);const range=node('input',undefined,ctl);range.type='range';range.min=0;range.max=500;range.step=10;range.value=plate[food.id];range.setAttribute('aria-label',`${food.name}份量`);range.oninput=()=>{plate[food.id]=Number(range.value);save();model();render()};const remove=node('button','移除',ctl);remove.onclick=()=>{delete plate[food.id];save();model();render()}}});
  node('h3','即時營養儀表板',panel);node('p',`蛋白質 ${v.protein.toFixed(1)}g　脂質 ${v.fat.toFixed(1)}g　醣類 ${v.carbohydrate.toFixed(1)}g　蔬菜 ${v.vegetables}g`,panel);node('strong',`總熱量 ${v.energy.toFixed(0)} 大卡`,panel);node('p','熱量換算：蛋白質 4、脂質 9、醣類 4 大卡／克。',panel);
  const total=v.energy||1;for(const [key,label,color,mult] of [['carbohydrate','醣類','#b56cff',4],['protein','蛋白質','#ffd166',4],['fat','脂質','#86bda5',9]]){const share=v[key]*mult/total*100;const bar=node('div',`${label} ${share.toFixed(0)}%`,panel);bar.className='nutrientBar';const fill=node('span',undefined,bar);fill.style.width=`${share}%`;fill.style.background=color}
  const labels={protein:'蛋白質',fat:'脂質',carbohydrate:'醣類',energy:'熱量',vegetables:'蔬菜'};node('p','目標：'+Object.entries(customer.ranges).map(([key,[a,b]])=>`${labels[key]} ${a}–${b}${key==='energy'?'大卡':'g'}`).join('、'),panel);if(customer.requirements){const names={healthyFatSource:'好油脂食材',ironSource:'含鐵食材',vitaminCProduce:'維生素 C 蔬果',complexCarbSource:'複合醣類主食'};node('p',Object.entries(customer.requirements).map(([key,g])=>`${names[key]}至少 ${g}g`).join('、'),panel)}
  const bonus=Math.max(0,15-Math.floor((Date.now()-started)/1000));const meter=node('progress',undefined,panel);meter.max=15;meter.value=bonus;node('small',`快速出餐獎勵：剩餘 ${bonus} 秒 × 4；歸零後仍可繼續。`,panel);
  const serve=node('button','送餐並檢查',panel);serve.onclick=()=>{const issues=[...checkMeal(totals(plate,ingredients.items),customer.ranges),...checkRequirements(plate,customer.requirements)];if(issues.length){feedback=issues.join(' ');sound(false);render();return}const points=100+Math.max(0,15-Math.floor((Date.now()-started)/1000))*4;sound(true);celebrate();feedback=`完成！獲得 ${points} 分。`;const servedIndex=task;task++;plate={};started=Date.now();model();panel.hidden=true;onServe(servedIndex,points)};const msg=node('p',feedback,panel);msg.setAttribute('role','status');
 }
 function open(){if(task>=customers.length)return;panel.hidden=false;feedback='';started=Date.now();render()}
 function close(){panel.hidden=true}
 function restore(state){plate=state.plate||{};task=state.task||0;model()}
 return {open,close,restore,get plate(){return plate},get task(){return task},get active(){return !panel.hidden}};
}



