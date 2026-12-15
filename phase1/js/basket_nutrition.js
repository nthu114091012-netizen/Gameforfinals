import {totals} from './nutrition.js?v=phase4';
import {MEAL_GROUPS} from './meal_mechanics.js?v=phase12';

export const BEGINNER_CUSTOMER_LIMIT = 2;
export const MEAL_ENERGY_REFERENCE = [500, 700];
const TARGET_SERVINGS = {vegetables: 2, protein: 1, staple: 1};

const status = (value, minimum, maximum) => value < minimum ? 'low' : value > maximum ? 'high' : 'good';

export function basketNutrition(ids, items) {
 const selected = new Set(ids);
 // The fridge has no gram controls. One checked item means one everyday serving.
 const previewPlate = Object.fromEntries(items.filter(food => selected.has(food.id)).map(food => [food.id, food.life_unit_g || 100]));
 const nutrients = totals(previewPlate, items);
 const servings = Object.fromEntries(Object.entries(MEAL_GROUPS).map(([group, members]) => [group, members.filter(id => selected.has(id)).length]));
 const counted = Object.values(servings).reduce((sum, count) => sum + count, 0);
 const shares = Object.fromEntries(Object.entries(servings).map(([group, count]) => [group, counted ? count / counted : 0]));
 const groupStatus = Object.fromEntries(Object.entries(servings).map(([group, count]) => [group, status(count, TARGET_SERVINGS[group], TARGET_SERVINGS[group])]));
 const energyStatus = status(nutrients.energy, ...MEAL_ENERGY_REFERENCE);
 return {nutrients, servings, shares, groupStatus, energyStatus, previewPlate};
}

export function basketDirection(summary) {
 if (summary.groupStatus.vegetables === 'low') return '蔬菜看起來有點少，試著增加不同顏色的蔬菜。';
 if (summary.groupStatus.protein === 'low') return '這餐少了修補身體所需的蛋白質來源。';
 if (summary.groupStatus.staple === 'low') return '記得搭配全穀雜糧主食，補足活動所需能量。';
 if (summary.energyStatus === 'high' || summary.nutrients.fat * 9 > summary.nutrients.energy * .35) return '這餐好像偏油或熱量偏高，留意高脂食材的份量。';
 if (Object.values(summary.groupStatus).every(value => value === 'good')) return '主食、蛋白質與蔬菜的比例看起來很均衡！';
 return '種類已接近均衡，再看看各類食物的份量。';
}
