export function createBooks({ingredients,onRead}){
 const books=[
 {id:'macros',title:'三大營養素與熱量秘笈',body:'醣類是重要能量來源，蛋白質提供組織修補材料，脂質供能並協助吸收脂溶性維生素。每克醣類 4、蛋白質 4、脂質 9 大卡。熱量可用克數乘上 4／9／4 加總估算。'},
 {id:'vitamins',title:'維生素與礦物質圖鑑',body:'維生素 A 有助維持暗處視覺與皮膚健康；深綠色蔬菜可提供其前驅物。維生素 C 可幫助植物性鐵吸收，芭樂與花椰菜是常見來源。缺乏維生素 A 可能影響暗處視力；鐵不足可能使人疲倦，仍需由醫療專業判斷。'},
 {id:'groups',title:'六大類食物對照表',body:'六大類食物：全穀雜糧、豆魚蛋肉、乳品、蔬菜、水果、油脂與堅果種子。糙米與地瓜屬全穀雜糧；雞肉、魚、蛋、豆腐屬豆魚蛋肉；酪梨與堅果可提供脂質。食物分類與營養素並不是同一件事。'},
 {id:'energy',title:'深夜食材熱量手札',body:'以每100g教學估值比較，實際營養會受品牌與烹調影響。下面的數值能幫你組合餐點，記得份量增加時營養素也按比例增加。'}
 ];
 const dialog=document.createElement('dialog');dialog.id='booksDialog';dialog.setAttribute('aria-label','深夜食堂營養書架');document.body.append(dialog);let active=0;
 function draw(){dialog.replaceChildren();const heading=document.createElement('h2');heading.textContent='深夜食堂營養書架';dialog.append(heading);const tabs=document.createElement('div');tabs.className='bookTabs';tabs.setAttribute('role','tablist');dialog.append(tabs);books.forEach((book,i)=>{const button=document.createElement('button');button.textContent=book.title;button.setAttribute('role','tab');button.setAttribute('aria-selected',String(i===active));button.onclick=()=>{active=i;onRead(book.id);draw()};tabs.append(button)});const page=document.createElement('article');page.className='bookPage';page.setAttribute('role','tabpanel');const h=document.createElement('h3');h.textContent='《'+books[active].title+'》';const p=document.createElement('p');p.textContent=books[active].body;page.append(h,p);if(books[active].id==='energy'){const table=document.createElement('table');table.innerHTML='<thead><tr><th>食材</th><th>蛋白質</th><th>脂質</th><th>醣類</th></tr></thead>';for(const f of ingredients.items){const row=document.createElement('tr');for(const value of [f.name,f.protein,f.fat,f.carbohydrate]){const cell=document.createElement('td');cell.textContent=value;row.append(cell)}table.append(row)}page.append(table)}dialog.append(page);const close=document.createElement('button');close.textContent='收起書籍';close.onclick=()=>dialog.close();dialog.append(close)}
 function open(){active=0;onRead(books[0].id);draw();dialog.showModal()}
 return {open,get isOpen(){return dialog.open}};
}
