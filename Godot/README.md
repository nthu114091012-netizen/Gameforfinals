# 養分與熱量：營養實驗室

國中七年級繁體中文 Godot Web 遊戲。玩家在溫暖明亮的等角 3D 食堂裡走動、接單、備料、配置餐點、料理及送餐，服務四位各有不同需求的客人。每次送餐後會出現隨機突發事件；營業所得可用於修繕爐台及補貨／解鎖食材。角色有個別髮型、表情、制服配件；餐點會以不同造型呈現。左上任務與金色標記持續帶路。

## Windows 開啟

雙擊 `開啟遊戲.bat`。它會啟動本機網頁伺服器並開啟預設瀏覽器；若本機伺服器無法啟動，會改用 Godot 桌面版開啟專案。Godot Web 匯出依賴 WebAssembly 與資源封裝，請勿直接雙擊 `dist/index.html`。

部署到靜態網站時，請完整上傳 `dist` 資料夾內的 HTML、JavaScript、WASM、PCK 和圖示檔案。瀏覽器需支援 WebAssembly 和 WebGL 2。

## Godot 專案

使用 Godot 4.7.2 開啟本資料夾的 `project.godot`。Web 匯出預設已儲存於 `export_presets.cfg`。命令列重新匯出：

```powershell
C:\Godot\Godot_v4.7.2-stable_win64_console.exe --headless --path C:\Godot\NutritionKeysProject --export-release Web C:\Godot\NutritionKeysProject\dist\index.html
```

## 內容與分數

- 營養調查關：和阿凱交談、閱讀營養筆記，理解蛋白質與餐點搭配需求，取得調查 KEY。
- 深夜營業關：依序服務四位客人。每張訂單需求不同；挑選白飯、雞胸肉、雞蛋、板豆腐、花椰菜、地瓜，或花錢解鎖鮭魚和香菇，按每次 50 g 配置並查看動態營養分析。
- 隨機事件包含清理掉落食材、爐台跳電、供應商臨時送貨。事件位置會亮起驚嘆號及金色導覽標記；處理事件可得額外現金或食材。
- 每次成功送餐可賺取營業金。收銀台可花 $55 完整維修設備，或依食材補貨。設備狀況低於 60% 時料理分會受影響；鮭魚和香菇首次採購會解鎖。
- 營養需求調查得 100 分；料理分依四位客人的成功送餐表現計算平均分，漏掉訂單需求會顯示缺項提示，修正後仍可送餐。
- 熱量採教學公式：蛋白質 × 4 + 脂質 × 9 + 醣類 × 4。食材營養數據、版本與公式差異說明見專案根目錄 `docs/food-data.md`。
- 線索、料理配置、關卡和分數存於瀏覽器的 Godot `user://` 儲存區；不收集姓名、體重或個人資料。

## 資產

- `assets/models/night_canteen_food.glb`：Blender 製作的深夜餐盤模型；料理期間會以米粒、蛋、蔬菜花朵、豆腐塊、魚片等程序化 3D 食物造型呈現配置。
- Blender 原始專案、GLB 和建模腳本：`C:\blender\NightCanteenProject`。
- `assets/fonts/NotoSansTC-VF.ttf`：繁體中文字型；授權見 `assets/fonts/OFL.txt`。
- 營養事實來源與素材紀錄見本專案 `docs/`；教學答案與提問見 `docs/TEACHER_GUIDE.md`。
