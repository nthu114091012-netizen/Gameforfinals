# 夜行食堂｜養分與熱量 KEY 任務

七年級繁體中文營養教育遊戲。玩家探索 3D 深夜食堂、讀懂營養線索，再為四位不同客人接單、備料、計算餐點並送餐。隨機突發事件、營業收入、設備修繕及食材採購讓每一輪經營都有變化；完成後可查看關卡得分和學習成果。詳見 [食材資料與計算方式](docs/food-data.md)。

## Play

Online: https://nthu114091012-netizen.github.io/Gameforfinals/?v=nightfood13

The repository root page forwards to the complete exported `Godot/dist/` Web build. If GitHub Pages is not enabled yet, open the repository's **Settings → Pages**, select **Deploy from a branch**, choose `main` and `/(root)`, then save. GitHub will publish the game at the link above after deployment finishes.

On Windows, you can also launch `Godot/開啟遊戲.bat` to serve the Web build locally. If the local server cannot start, it falls back to the installed Godot desktop application. Do not open the Godot export's `index.html` directly with `file://`.

## Project contents

- `Godot/` — Godot 4.7.2 project and Web export (`HTML`, JavaScript, WebAssembly, PCK).
- `NightCanteenGodot/` — 另一款「微光深夜食堂：生物體的營養」Godot 4.7.2 版本，含前後測、三關題目、Blender 場景原始檔與音效。以 Godot 開啟 `NightCanteenGodot/project.godot`，按 F5 遊玩；題庫請編輯 `NightCanteenGodot/game_data.json`。
- `Blender/` — editable `.blend`, runtime `.glb`, and procedural Blender Python source. A copy of the current Blender project is also in `C:\blender\NightCanteenProject`.
- `docs/TEACHER_GUIDE.md` — learning goals, answer notes, and classroom prompts.
- `docs/SOURCES.md` — nutrition teaching references.
- `docs/ASSET_REGISTER.md` — asset source and licensing notes.
- `docs/BRIEF.md` and `docs/GAMEPLAY_DECISION.md` — requirements and design decision record.
- `visual-directions.html` — selected visual direction and comparison reference.

## Restaurant shift

- Serve four guests with different requests; the order checklist tells you which food groups their plate needs.
- Clear random spill, equipment outage, and supplier events for money or ingredients.
- Spend sales income at the register to repair equipment or restock ingredients. First purchase unlocks salmon and shiitake.
- The food display now uses ingredient-specific shapes. Customers have individual colors, hair, face details, name badges, and uniforms.

## Learning and health framing

The game teaches approximate energy arithmetic: carbohydrate 4 kcal/g, protein 4 kcal/g, fat 9 kcal/g. Ingredient macros are based on Taiwan FDA food composition data; gameplay calories follow the stated classroom formula and may differ from official adjusted energy values. The game does not set personal calorie goals, compare bodies, or label a meal healthy based only on its energy total.

## License

No license is declared for the game source or original assets. The bundled Noto Sans TC font is separately licensed under SIL Open Font License 1.1; see `Godot/assets/fonts/OFL.txt`.
