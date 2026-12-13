const CASES=[
 {title:'食堂突發事件 1｜排隊客人頭暈',question:'客人排隊時突然冒冷汗、頭暈疑似低血糖，老闆該立刻先給哪一樣應急？',options:['葡萄糖溫水','橄欖油','水煮蛋白','生菜'],answer:0,hint:'想想哪一種可以較快提供可吸收的醣類。',explain:'葡萄糖屬單醣，通常比脂質、蛋白質或高纖蔬菜更快提供可吸收的醣。若有意識不清等嚴重狀況，應立即尋求醫療協助。'},
 {title:'食堂突發事件 2｜冰箱短暫停電',question:'冰箱溫度上升時，哪類富含水分與蛋白質的食材最容易腐敗，必須優先處理？',options:['生鮮魚肉','乾燥白米','食用油','整顆堅果'],answer:0,hint:'找出水分多、蛋白質豐富且通常需要低溫保存的食材。',explain:'生鮮魚肉水分與蛋白質含量高，溫度上升時微生物容易繁殖。應檢查保存溫度與時間，不能只靠外觀判定安全。'}
 ];
export function createEvents({state,save,onCorrect,onDone,sound}){
 state.eventsDone ??=[];const dialog=document.createElement('dialog');dialog.id='eventDialog';document.body.append(dialog);let active=0,answered=false;
 function add(tag,text){const n=document.createElement(tag);n.textContent=text;dialog.append(n);return n}
 function draw(){const data=CASES[active];dialog.replaceChildren();add('h2',data.title);add('p',data.question);const feedback=add('p','');feedback.setAttribute('role','status');if(!answered){for(const [i,option] of data.options.entries()){const b=add('button',option);b.onclick=()=>{answered=true;const correct=i===data.answer;if(correct){onCorrect();sound(true);feedback.textContent='……嗯，判斷得準。額外獲得 50 金幣。'}else{sound(false);feedback.textContent=`方向提示：${data.hint}　解析：${data.explain}　正確選項：${data.options[data.answer]}。不扣分，可繼續遊戲。`}for(const x of dialog.querySelectorAll('button'))x.disabled=true;const next=add('button','繼續營業');next.onclick=finish}}}else add('button','繼續營業').onclick=finish}
 function finish(){if(!state.eventsDone.includes(active+1))state.eventsDone.push(active+1);save();dialog.close();onDone()}
 function open(number){if(number<1||number>2||state.eventsDone.includes(number))return false;active=number-1;answered=false;draw();dialog.showModal();return true}
 dialog.addEventListener('cancel',e=>{e.preventDefault();if(answered){finish();return}answered=true;const data=CASES[active];draw();dialog.querySelector('[role="status"]').textContent=`方向提示：${data.hint}　解析：${data.explain}　正確選項：${data.options[data.answer]}。不扣分，可繼續遊戲。`});return {open,get isOpen(){return dialog.open}};
}
