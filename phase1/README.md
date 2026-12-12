# 微光深夜食堂 Phase 3

開啟 `./index.html`。需使用 HTTP 靜態伺服器；直接以 `file://` 開啟無法讀取 JSON。Three.js 從 CDN 載入，其餘程式、資料與字型皆使用 `./` 相對路徑。

流程：開始營業 → 前測三題 → 與常客對話、找至少三條線索並完成日誌判斷 → 到吧台按 E 製作兩位常客的餐點 → 後測三題 → 成果與錯題筆記。WASD／方向鍵移動、E 互動、J 開日誌，Esc 返回食堂。料理時可調整食材份量並查看即時營養數值與熱量比例。遊戲不限時；15 秒僅提供快速送餐加分。

進度會保存在此瀏覽器的 localStorage。可按「清除紀錄重新開始」重置。食材數值為每 100g 教學估值。詳細題目與兩位常客的過關區間在 `./data/game_data.json`，食材資料在 `./data/ingredients.json`。

GitHub Pages：將本資料夾一併推送到 main，於 Repository Settings → Pages 選擇 Deploy from a branch、main、/(root)。網址為 `https://<帳號>.github.io/<儲存庫>/phase1/`。更新後可在網址加上 `?v=<commit>` 以避開頁面快取。字型授權見 `./assets/fonts/LICENSE`。
