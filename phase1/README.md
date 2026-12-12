# 微光深夜食堂 Phase 1
純前端 Three.js 0.170.0，部署此資料夾至 GitHub Pages 即可。入口為 ./index.html。
本機使用 HTTP 靜態伺服器開啟，ES Modules 無法透過 file:// 直接載入。
WASD／方向鍵移動，E 互動。料理吧台位於場景中央偏後，從出生點向前走即可接近。
進入料理模式後以方向鍵平移，滾輪或 +/- 縮放，Esc 返回。模式切換不修改玩家位置。
小螢幕或觸控裝置顯示虛擬搖桿與互動按鈕。
預設完整幾何場景不需要 GLB。模型可放在 ./assets/models/diner_room.glb。
Three.js CDN 是唯一外部依賴，其餘資源與模組均使用相對路徑。

