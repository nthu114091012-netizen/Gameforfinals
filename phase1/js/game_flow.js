export function createFlow(data,{onExplore,onFinish}){
 const key='microglow-phase3-v1';let state;try{state=JSON.parse(localStorage.getItem(key))}catch{}state||={phase:'start',pre:0,post:0,score:0,served:0,task:0,plate:{},mistakes:[]};
 const save=()=>{try{localStorage.setItem(key,JSON.stringify(state))}catch{}};
 const overlay=document.createElement('dialog');overlay.id='flowDialog';document.body.append(overlay);
 const audioButton=document.createElement('button');audioButton.id='audioButton';document.body.append(audioButton);let muted=false,context;
 function sound(ok){if(muted)return;try{context??=new AudioContext();context.resume();const o=context.createOscillator(),g=context.createGain();o.type='sine';o.frequency.setValueAtTime(ok?600:350,context.currentTime);o.frequency.setValueAtTime(ok?790:300,context.currentTime+.13);g.gain.setValueAtTime(.08,context.currentTime);g.gain.exponentialRampToValueAtTime(.001,context.currentTime+.45);o.connect(g).connect(context.destination);o.start();o.stop(context.currentTime+.46)}catch{}}
 audioButton.onclick=()=>{muted=!muted;audioButton.textContent=muted?'音效：關':'音效：開'};audioButton.textContent='音效：開';
 const add=(tag,text)=>{const n=document.createElement(tag);n.textContent=text;overlay.append(n);return n};
 const reset=()=>{if(confirm('清除目前進度並從前測重新開始？')){localStorage.removeItem(key);location.reload()}};
 function show(){overlay.replaceChildren();if(state.phase==='explore'||state.phase==='cook'){overlay.close();onExplore();return}if(!overlay.open)overlay.showModal();
 if(state.phase==='start'){add('h2','微光深夜食堂');add('p','與常客交談、尋找營養線索，最後為兩位客人配置餐點。全程不限時。');add('button','開始營業').onclick=()=>{state.phase='pre';save();show()};add('button','清除紀錄重新開始').onclick=reset;return}
 if(state.phase==='result'){add('h2','深夜學習成果');add('p',`前測 ${state.pre}/3　→　後測 ${state.post}/3　進步 ${state.post-state.pre>=0?'+':''}${state.post-state.pre} 題`);add('p',`總積分：${state.score}`);add('h3','錯題筆記本');if(!state.mistakes.length)add('p','沒有錯題，做得很好！');for(const m of state.mistakes)add('p',`${m.question}　正確答案：${m.answer}。${m.explanation}`);add('button','清除紀錄重新開始').onclick=reset;onFinish();return}
 const pre=state.phase==='pre',questions=pre?data.preTest:data.postTest,index=pre?state.pre:state.post,q=questions[index];add('h2',pre?'開店前盤點':'打烊前總檢');add('p',`第 ${index+1}/3 題 · ${q.question}`);const options=add('div','');options.className='quizOptions';q.options.forEach((option,i)=>{const b=document.createElement('button');b.textContent=option;b.onclick=()=>{clearInterval(timer);if(i!==q.answer){state.mistakes.push({question:q.question,answer:q.options[q.answer],explanation:q.explanation});sound(false)}else sound(true);if(pre)state.pre++;else state.post++;state.score+=i===q.answer?100+Math.max(0,15-Math.floor((Date.now()-started)/1000))*4:0;if((pre?state.pre:state.post)===3){state.phase=pre?'explore':'result'}save();show()};options.append(b)});add('button','清除紀錄重新開始').onclick=reset;
 }
 return {state,save,show,sound,finishLevel1(){state.phase='cook';state.score+=100;save()},served(points){state.served++;state.task=state.served;state.plate={};state.score+=points;save()},finishCooking(){state.phase='post';save();show()}};
}

