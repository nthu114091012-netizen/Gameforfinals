# 夜行食堂｜養分與熱量 KEY 任務

七年級繁體中文營養教育遊戲。玩家在溫暖的 3D 深夜食堂自由移動，和客人交談、探索營養筆記，再進料理模式實際選擇食材及份量、查看即時營養分析並完成送餐。兩關分別評量需求判讀與餐點配置，保存線索、料理進度及每關分數，最後呈現學習成果。詳見 [食材資料與計算方式](docs/food-data.md)。

## Play

Online: https://nthu114091012-netizen.github.io/Gameforfinals/?v=nightfood4

The repository root page forwards to the complete exported `Godot/dist/` Web build. If GitHub Pages is not enabled yet, open the repository's **Settings → Pages**, select **Deploy from a branch**, choose `main` and `/(root)`, then save. GitHub will publish the game at the link above after deployment finishes.

On Windows, you can also launch `Godot/開啟遊戲.bat` to serve the Web build locally. If the local server cannot start, it falls back to the installed Godot desktop application. Do not open the Godot export's `index.html` directly with `file://`.

## Project contents

- `Godot/` — Godot 4.7.2 project and Web export (`HTML`, JavaScript, WebAssembly, PCK).
- `Blender/` — editable `.blend`, runtime `.glb`, and procedural Blender Python source. A copy of the current Blender project is also in `C:\blender\NightCanteenProject`.
- `docs/TEACHER_GUIDE.md` — learning goals, answer notes, and classroom prompts.
- `docs/SOURCES.md` — nutrition teaching references.
- `docs/ASSET_REGISTER.md` — asset source and licensing notes.
- `docs/BRIEF.md` and `docs/GAMEPLAY_DECISION.md` — requirements and design decision record.
- `visual-directions.html` — selected visual direction and comparison reference.

## Learning and health framing

The game teaches approximate energy arithmetic: carbohydrate 4 kcal/g, protein 4 kcal/g, fat 9 kcal/g. Ingredient macros are based on Taiwan FDA food composition data; gameplay calories follow the stated classroom formula and may differ from official adjusted energy values. The game does not set personal calorie goals, compare bodies, or label a meal healthy based only on its energy total.

## License

No license is declared for the game source or original assets. The bundled Noto Sans TC font is separately licensed under SIL Open Font License 1.1; see `Godot/assets/fonts/OFL.txt`.
