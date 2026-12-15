import {totals} from './nutrition.js?v=phase4';

export const COOKWARE={
 steamer:{name:'湯鍋（蒸煮）',effect:'營養均衡分 +10%；不額外加油',duration:2.2},
 pan:{name:'平底鍋',effect:'料理較快；烹調油約 +50 大卡',duration:1.5},
 oven:{name:'高效能蒸氣烤箱',effect:'肉類脂質負擔估減 15%；低油健康加分',duration:1.65,upgrade:'oven'}
};
export const MEAL_GROUPS={
 staple:['brown_rice','sweet_potato'],
 protein:['chicken','salmon','egg','tofu','lean_beef','garlic_beef'],
 vegetables:['broccoli','spinach']
};
const meatIds=['chicken','lean_beef','garlic_beef'];
const tips={
 garlic_beef:'瘦牛肉提供蛋白質與鐵；搭配富含維生素 C 的蔬果，有助非血基質鐵吸收。',
 gold_kiwi:'奇異果提供維生素 C；水果可搭配正餐，不必靠含糖飲料補充。',
 walnuts:'核桃含不飽和脂肪，但熱量密度高，記得控制份量。'
};

export function preparedTotals(plate,items,cookware){
 const values=totals(plate,items),result={...values,addedOilEnergy:0,removedFatGrams:0};
 if(cookware==='pan'){result.addedOilEnergy=50;result.fat+=50/9;result.energy+=50}
 if(cookware==='oven'){
  result.removedFatGrams=meatIds.reduce((sum,id)=>{const food=items.find(item=>item.id===id);return sum+(food?.fat||0)*(plate[id]||0)/100*.15},0);
  result.fat=Math.max(0,result.fat-result.removedFatGrams);
  result.energy=Math.max(0,result.energy-result.removedFatGrams*9);
 }
 return result;
}

export function mealReward(plate,items,cookware,basePoints){
 const present=id=>(plate[id]||0)>0;
 const balanced=Object.values(MEAL_GROUPS).every(group=>group.some(present));
 const special=items.find(food=>present(food.id)&&food.nutritionTags?.length&&tips[food.id]);
 const comboBonus=balanced&&special?5:0;
 const toolBonus=cookware==='steamer'?10:cookware==='oven'&&meatIds.some(present)?8:0;
 return {basePoints,toolBonus,comboBonus,totalPoints:basePoints+toolBonus+comboBonus,cookware:COOKWARE[cookware]?.name||COOKWARE.steamer.name,knowledgeTip:comboBonus?tips[special.id]:'',balanced,tag:special?.nutritionTags?.[0]||''};
}
