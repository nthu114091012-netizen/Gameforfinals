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
