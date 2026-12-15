import {lifeReference} from './life_units.js?v=phase8';
export function createLevel1(data, ingredients, showInfo, hooks={}){
 const config=data.level1,found=new Set(),chosen=new Set(),booksRead=new Set();let talked=false,complete=false,attempts=0,audio;
 const journal=document.createElement('dialog');journal.id='journal';journal.setAttribute('aria-label','任務日誌');document.body.append(journal);
 const toggle=document.createElement('button');toggle.id='journalButton';toggle.textContent='任務日誌 J · 0/4';document.body.append(toggle);
 const status=document.createElement('p');status.id='questStatus';document.querySelector('header').append(status);
 function sound(){try{audio??=new AudioContext();audio.resume();[523,659,784].forEach((f,i)=>{const o=audio.createOscillator(),g=audio.createGain(),t=audio.currentTime+i*.15;o.frequency.value=f;g.gain.setValueAtTime(.0001,t);g.gain.exponentialRampToValueAtTime(.1,t+.02);g.gain.exponentialRampToValueAtTime(.0001,t+.6);o.connect(g).connect(audio.destination);o.start(t);o.stop(t+.7)})}catch{}}
 function refresh(){toggle.textContent='任務日誌 J · '+found.size+'/4'+(complete?' ✓':'');status.textContent=complete?'第一關完成 · 料理吧台已解鎖':!talked?'① 走到右側座位區，與常客交談':found.size<3?'② 探索營養線索 '+found.size+'/4 · 至少取得3條':'③ 打開日誌，確認客人的營養需求'}
 function draw(){
 journal.replaceChildren();const title=document.createElement('h2');title.textContent='老闆的任務日誌';journal.append(title);
 const desc=document.createElement('p');desc.textContent=complete?'✓ 第一關完成！回到中央料理吧台按 E，進入第二關料理操作模式。':talked?config.customer.name+'：'+config.customer.story:'尚未接到委託。請先與右側座位區的常客對話。';journal.append(desc);
 const progress=document.createElement('h3');progress.textContent='知識線索 '+found.size+'/4 · 至少需要 '+config.requiredClues+' 條';journal.append(progress);const bookProgress=document.createElement('p');bookProgress.textContent='營養書籍已讀 '+booksRead.size+'/5';journal.append(bookProgress);
 for(const c of config.objects.filter(o=>o.kind==='clue')){const item=document.createElement('details'),summary=document.createElement('summary');summary.textContent=(found.has(c.id)?'✓ ':'□ ')+c.title+' · '+c.location;item.append(summary);const body=document.createElement('p');body.textContent=found.has(c.id)?c.body:'走近場景中的物件，按 E 閱讀後收錄。';item.append(body);if(found.has(c.id)&&c.showIngredients)item.append(table());journal.append(item)}
 const field=document.createElement('fieldset');field.disabled=complete||!talked||found.size<config.requiredClues;const legend=document.createElement('legend');legend.textContent='客人這一餐最需要補充哪些主要營養素？';field.append(legend);
 config.options.forEach(o=>{const label=document.createElement('label'),input=document.createElement('input');input.type='checkbox';input.checked=chosen.has(o.id);input.onchange=()=>{if(input.checked)chosen.add(o.id);else chosen.delete(o.id);persist()};label.append(input,document.createTextNode(o.label));field.append(label)});
 const confirm=document.createElement('button');confirm.textContent=complete?'已完成需求判斷':'確認配置';confirm.onclick=()=>{
 const ok=chosen.size===config.customer.needs.length&&config.customer.needs.every(x=>chosen.has(x));
 if(!ok){attempts++;hooks.onWrong?.();feedback.textContent=config.hint+'（可調整後再試）';persist();return}
 complete=true;field.disabled=true;confirm.textContent='第一關已完成';feedback.textContent='……嗯，想得很周到。料理吧台已解鎖，去準備這份晚餐吧。';refresh();sound();persist();hooks.onComplete?.()
 };field.append(confirm);journal.append(field);const feedback=document.createElement('p');feedback.setAttribute('role','status');feedback.textContent=complete?'料理吧台已解鎖。':!talked||found.size<config.requiredClues?'先與客人交談，並蒐集至少三條線索。':'';journal.append(feedback);
 const close=document.createElement('button');close.textContent='收起日誌 · J / Esc';close.onclick=()=>journal.close();journal.append(close)
 }
 function table(){const wrap=document.createElement('div');wrap.className='nutritionTable';const t=document.createElement('table');t.innerHTML='<caption>每 100 g 教學估值（g）</caption><thead><tr><th>食材</th><th>蛋白質</th><th>脂質</th><th>醣類</th><th>生活份量</th></tr></thead>';const body=document.createElement('tbody');for(const i of ingredients.items){const r=document.createElement('tr');for(const value of [i.name,i.protein,i.fat,i.carbohydrate,lifeReference(i)]){const cell=document.createElement('td');cell.textContent=value;r.append(cell)}body.append(r)}t.append(body);wrap.append(t);return wrap}
 function open(){if(document.querySelector('#dialog').open||document.querySelector('#fridgeDialog[open],#booksDialog[open],#orderDialog[open]'))return;if(journal.open)journal.close();else {draw();journal.showModal()}}
 toggle.onclick=open;addEventListener('keydown',e=>{if(e.repeat)return;if(e.key.toLowerCase()==='j'){e.preventDefault();open()}});
 function handle(item){
 if(item.kind==='cook'&&!complete){showInfo('料理吧台尚未開放','先與常客交談並蒐集至少三條線索，再到任務日誌確認需求。');return true}
 const c=config.objects.find(o=>o.sceneName===item.name);if(!c)return false;
 if(c.kind==='customer'){talked=true;showInfo(config.customer.name,config.customer.story)}
 else {found.add(c.id);showInfo(c.title,c.body+(c.showIngredients?'（完整標示已收錄於日誌。）':''))}
 refresh();persist();return true
 }
 function collect(id){found.add(id);refresh();persist()}
 function markBook(id){booksRead.add(id);collect('book')}
 function persist(){hooks.onChange?.({talked,found:[...found],chosen:[...chosen],booksRead:[...booksRead],complete,attempts})}
 function restore(s){if(!s)return;talked=!!s.talked;complete=!!s.complete;attempts=s.attempts||0;found.clear();chosen.clear();booksRead.clear();for(const id of s.found||[])found.add(id);for(const id of s.chosen||[])chosen.add(id);for(const id of s.booksRead||[])booksRead.add(id);refresh()}
 restore(hooks.restore);refresh();return {handle,collect,markBook,restore,get isOpen(){return journal.open},get complete(){return complete},get talked(){return talked},get found(){return [...found]}};
}


