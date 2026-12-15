// Adjust these values to tune both modes without changing scoring or guest targets.
export const DIFFICULTY_CONFIG = Object.freeze({
 easy: Object.freeze({label:'簡單',prepareSeconds:150,showExactBasket:true,energyTolerance:50}),
 hard: Object.freeze({label:'困難',prepareSeconds:90,showExactBasket:false,energyTolerance:0})
});

export const difficultyConfig = mode => DIFFICULTY_CONFIG[mode] || DIFFICULTY_CONFIG.easy;

export function mealRangesForDifficulty(ranges,mode){
 const tolerance=difficultyConfig(mode).energyTolerance;
 return ranges.energy?{...ranges,energy:[Math.max(0,ranges.energy[0]-tolerance),ranges.energy[1]+tolerance]}:{...ranges};
}
