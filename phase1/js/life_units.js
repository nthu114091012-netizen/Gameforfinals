export function lifeReference(food){
 if(!food.life_unit_g||!food.life_unit_name)return '生活份量待補';
 return `${food.life_unit_g}g ≈ 1 ${food.life_unit_name}`;
}

export function lifeAmount(food,grams){
 if(!food.life_unit_g||!food.life_unit_name)return `${grams}g`;
 const count=Math.round(grams/food.life_unit_g*10)/10;
 return `目前 ${grams}g（約 ${count} ${food.life_unit_name}）`;
}
