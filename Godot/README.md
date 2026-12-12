# 養分與熱量：營養實驗室

國中七年級繁體中文 Godot Web 遊戲。玩家在明亮等角俯視的 3D 深夜食堂走動探索，和客人交談、找出營養筆記，再進料理模式配置食材和份量並完成送餐。左上逐步目標與金色標記會引導下一個互動位置。

## Windows 開啟

雙擊 `開啟遊戲.bat`。它會啟動本機網頁伺服器並開啟預設瀏覽器；若本機伺服器無法啟動，會改用 Godot 桌面版開啟專案。Godot Web 匯出依賴 WebAssembly 與資源封裝，請勿直接雙擊 `dist/index.html`。

部署到靜態網站時，請完整上傳 `dist` 資料夾內的 HTML、JavaScript、WASM、PCK 和圖示檔案。瀏覽器需支援 WebAssembly 和 WebGL 2。

## Godot 專案

使用 Godot 4.7.2 開啟本資料夾的 `project.godot`。Web 匯出預設已儲存於 `export_presets.cfg`。命令列重新匯出：

```powershell
C:\Godot\Godot_v4.7.2-stable_win64_console.exe --headless --path C:\Godot\NutritionKeysProject --export-release Web C:\Godot\NutritionKeysProject\dist\index.html
```

## 內容與分數

- 第一關：與客人交談並找到營養筆記，判斷蛋白質與餐點搭配需求，完成後取得需求 KEY。
- 第二關：從冰箱選白飯、雞胸肉、雞蛋、板豆腐、青花菜或地瓜，調整份量，查看動態營養分析、料理並送餐取得料理 KEY。
- 第一關完成需求判讀得 100 分；第二關初始 100 分，送出不完整餐點每次扣 10 分，最低 60 分，完成送餐後記錄本關得分。
- 熱量採教學公式：蛋白質 × 4 + 脂質 × 9 + 醣類 × 4。食材營養數據、版本與公式差異說明見專案根目錄 `docs/food-data.md`。
- 線索、料理配置、關卡和分數存於瀏覽器的 Godot `user://` 儲存區；不收集姓名、體重或個人資料。

## 資產

- `assets/models/night_canteen_food.glb`：Blender 製作的深夜餐盤模型；料理期間也會依食材配置顯示即時 3D 食材模型。
- Blender 原始專案、GLB 和建模腳本：`C:\blender\NightCanteenProject`。
- `assets/fonts/NotoSansTC-VF.ttf`：繁體中文字型；授權見 `assets/fonts/OFL.txt`。
- 營養事實來源與素材紀錄見本專案 `docs/`；教學答案與提問見 `docs/TEACHER_GUIDE.md`。
