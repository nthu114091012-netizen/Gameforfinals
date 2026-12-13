export function totals(plate, items){
 const result={protein:0,fat:0,carbohydrate:0,vegetables:0,energy:0};
 for(const [id,grams] of Object.entries(plate)){
  const food=items.find(item=>item.id===id);if(!food||grams<=0)continue;
  for(const key of ['protein','fat','carbohydrate'])result[key]+=food[key]*grams/100;
  if(['broccoli','spinach'].includes(id))result.vegetables+=grams;
 }
 result.energy=result.protein*4+result.fat*9+result.carbohydrate*4;
 return result;
}
export function checkMeal(values,ranges){
 const labels={protein:'蛋白質',fat:'脂質',carbohydrate:'醣類',energy:'熱量',vegetables:'蔬菜'};
 return Object.entries(ranges).flatMap(([key,[min,max]])=>values[key]<min?[`${labels[key]}不足，試著調整含有這項營養的食材與份量。`]:values[key]>max?[`${labels[key]}偏高，試著減少相關食材的份量。`]:[]);
}
export function checkRequirements(plate,requirements={}){
 const sum=ids=>ids.reduce((n,id)=>n+(plate[id]||0),0),issues=[];
 if(requirements.healthyFatSource&&sum(['salmon','avocado','nuts','walnuts'])<requirements.healthyFatSource)issues.push('好油脂食材不足：看看魚、酪梨或堅果。');
 if(requirements.ironSource&&sum(['lean_beef','garlic_beef','spinach'])<requirements.ironSource)issues.push('含鐵食材不足：考慮瘦牛肉或菠菜。');
 if(requirements.vitaminCProduce&&sum(['guava','gold_kiwi','broccoli'])<requirements.vitaminCProduce)issues.push('維生素 C 蔬果不足：考慮芭樂或花椰菜。');
 if(requirements.complexCarbSource&&sum(['brown_rice','sweet_potato'])<requirements.complexCarbSource)issues.push('複合醣類主食不足：看看糙米飯或地瓜。');
 return issues;
}
