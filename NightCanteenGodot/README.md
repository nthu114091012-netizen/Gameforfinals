# 微光深夜食堂：生物體的營養（Godot 3D 版）

Godot 4.7.2 專案。以 Blender 5.3 製作食堂 3D 場景；玩家依序完成 3 題前測、4 題辨認、3 組食材分類、3 位常客配餐與 3 題後測。全程不限時，前 15 秒答對可取得快速加分。辨認與分類答對會取得備料，成功配餐消耗備料。

## 開啟

以 Godot 4.7.2 開啟本資料夾的 `project.godot`，按 F5 或右上角執行鍵。首次開啟須等待 Godot 匯入 GLB、PNG、WAV 和字型。遊戲可離線執行。

## 修改題庫

直接編輯 `game_data.json`：`preTest`、`level1`、`level2`、`level3`、`postTest` 分別對應各階段。增刪題目後，題數會依陣列長度調整。選擇題 `answer` 從 0 起算；分類題使用 `carb`、`protein`、`lipid`、`vitamin`；配餐題的 `needTags` 必須與 `dishes[].tag` 一致。

## 操作與素材

- 滑鼠與觸控：點選選項；分類可拖曳食材到保鮮盒，或先點食材再點保鮮盒。
- 鍵盤：方向鍵移動按鈕焦點，Enter 作答；分類題可用方向鍵及 Enter 點選食材與盒子。
- `assets/models/night_canteen_scene.glb` 由 Blender 5.3 製作；原始 `.blend` 和建立腳本位於 `blender/`。
- `assets/audio/` 是以 `scripts/build_audio.cjs` 產生的原創 WAV：答對、答錯各約 1 秒，背景配樂 60 秒循環、無人聲。
- `assets/portraits/` 是遊戲主角四種表情。中文介面使用 Noto Sans TC，授權見 `assets/fonts/OFL.txt`。

## 已完成的檢查

Godot 4.7.2 無視窗流程檢查已覆蓋前測、三關、後測與結算，輸出 `FLOW_OK`。這項檢查無法代替不同手機或平板上的觸控與畫面檢查。


