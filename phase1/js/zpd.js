export function learningMetrics(state,stageCount=3){
 const recorded=Array.from({length:stageCount},(_,i)=>Number(state.cookingAttempts?.[i])>0),recordedCount=recorded.filter(Boolean).length;
 const attempts=Array.from({length:stageCount},(_,i)=>recorded[i]?Math.max(1,Number(state.cookingAttempts[i])):0);
 const hints=Array.from({length:stageCount},(_,i)=>Math.max(0,Number(state.cookingHints?.[i])||0));
 const independent=recordedCount?Math.round(hints.filter((n,i)=>recorded[i]&&n===0).length/recordedCount*100):0;
 const growth=Math.round(((state.postCorrect||0)-(state.preCorrect||0))/3*100);
 const averageAttempts=recordedCount?attempts.reduce((a,b)=>a+b,0)/recordedCount:0;
 const precision=recordedCount?Math.round(100/averageAttempts):0;
 const comment=recordedCount<stageCount?'部分舊進度沒有嘗試與提示紀錄；完成新一輪料理可取得完整診斷。':growth<0?'先回顧錯題筆記，試著用 4／9／4 熱量公式再配一次餐。':independent>=67&&averageAttempts<=1.5?'你能獨立把營養標示轉成日常份量；外食時也可先看主食、蛋白質與蔬菜。':hints.reduce((a,b)=>a+b,0)>2?'你善用提示完成餐點；下次先看書架，再試著自己估算份量。':'你逐漸掌握食材搭配；下次可先用生活份量估算，再用營養標示核對。';
 return {independent,growth,averageAttempts,precision,attempts,hints,recorded,recordedCount,comment};
}

export function learningReport(state,customers,metrics=learningMetrics(state,customers.length)){
 const lines=['微光深夜食堂｜學習報告',`前測：${state.preCorrect||0}/3；後測：${state.postCorrect||0}/3`,`獨立完成度：${metrics.independent}%`,`營養知識成長：${metrics.growth>=0?'+':''}${metrics.growth} 個百分點`,`生活選食精準度：平均 ${metrics.averageAttempts.toFixed(1)} 次嘗試（指標 ${metrics.precision}%）`,`總積分：${state.score||0}`];
 customers.forEach((c,i)=>lines.push(`${c.name}：${metrics.recorded[i]?`嘗試 ${metrics.attempts[i]} 次、提示 ${metrics.hints[i]} 次`:'舊進度未記錄嘗試與提示'}`));
 lines.push(`探索需求判斷：嘗試 ${(state.level1?.attempts||0)+1} 次、提示 ${state.level1?.attempts||0} 次`);
 lines.push(`生活選食評語：${metrics.comment}`,'錯題摘要：');
 lines.push(...(state.mistakes?.length?state.mistakes.map(m=>`• ${m.question}｜正確答案：${m.answer}｜${m.explanation}`):['無錯題']));
 return lines.join('\n');
}
