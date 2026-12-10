# 養分與熱量：營養實驗室

國中七年級繁體中文 Godot Web 遊戲。玩家逐關完成營養素功能配對、4/4/9 倍率設定、示例餐盤組合計算和雙盤比較，答對取得 KEY。每關獨立顯示分數，結尾比較四題前測與不同但對應的後測。

## Windows 開啟

雙擊 `開啟遊戲.bat`。它會啟動本機網頁伺服器並開啟預設瀏覽器；若本機伺服器無法啟動，會改用 Godot 桌面版開啟專案。Godot Web 匯出依賴 WebAssembly 與資源封裝，請勿直接雙擊 `dist/index.html`。

部署到靜態網站時，請完整上傳 `dist` 資料夾內的 HTML、JavaScript、WASM、PCK 和圖示檔案。瀏覽器需支援 WebAssembly 和 WebGL 2。

## Godot 專案

使用 Godot 4.7.2 開啟本資料夾的 `project.godot`。Web 匯出預設已儲存於 `export_presets.cfg`。命令列重新匯出：

```powershell
C:\Godot\Godot_v4.7.2-stable_win64_console.exe --headless --path C:\Godot\NutritionKeysProject --export-release Web C:\Godot\NutritionKeysProject\dist\index.html
```

## 內容與分數

- 四關：養分搭搭看、倍率配方、能量餐盤、雙盤比較。
- 每關基礎 100 分；錯誤重試每次扣 10 分，使用一次提示扣 10 分，最低 40 分；不計答題速度。
- 4/4/9 是教學用近似換算係數；所有餐點數據明示為練習用模擬標示，不提供個人每日熱量建議。
- 前後測顯示本次答對題數變化；分數不宣稱長期學習成效。
- 進度只保存在本機遊戲儲存區，不收集姓名、體重或個人資料。

## 資產

- `assets/models/nutrition_plate_lab.glb`：Blender 製作的營養實驗台模型；彩色圓點表示營養素種類，不代表份量或健康排名。
- Blender 原始專案、GLB 和建模腳本：`C:\blender\NutritionKeysProject`。
- `assets/fonts/NotoSansTC-VF.ttf`：繁體中文字型；授權見 `assets/fonts/OFL.txt`。
- 營養事實來源與素材紀錄見本專案 `docs/`；教學答案與提問見 `docs/TEACHER_GUIDE.md`。
