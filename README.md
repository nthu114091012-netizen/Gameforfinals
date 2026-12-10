# Nutrition Lab Keys｜養分與熱量實驗室

七年級繁體中文營養教育遊戲。玩家逐關配對養分功能、設定熱量換算係數、組成並計算餐盤，最後比較兩份教學用示例標示。每關答對取得一把 KEY，完成後查看關卡分數與前後測答對題數變化。

## Play

Use the complete exported `Godot/dist/` folder. On Windows, launch `Godot/開啟遊戲.bat`; the launcher serves the Web build locally and opens the browser. If the local server cannot start, it falls back to the installed Godot desktop application. Do not open `index.html` directly with `file://`.

## Project contents

- `Godot/` — Godot 4.7.2 project and Web export (`HTML`, JavaScript, WebAssembly, PCK).
- `Blender/` — editable `.blend`, runtime `.glb`, and procedural Blender Python source.
- `docs/TEACHER_GUIDE.md` — learning goals, answer notes, and classroom prompts.
- `docs/SOURCES.md` — nutrition teaching references.
- `docs/ASSET_REGISTER.md` — asset source and licensing notes.
- `docs/BRIEF.md` and `docs/GAMEPLAY_DECISION.md` — requirements and design decision record.
- `visual-directions.html` — selected visual direction and comparison reference.

## Learning and health framing

The game teaches approximate energy arithmetic: carbohydrate 4 kcal/g, protein 4 kcal/g, fat 9 kcal/g. All example nutrition figures are fictional practice labels. The game does not set personal calorie goals, compare bodies, or label a meal healthy based only on its energy total. The pre/post score is a one-session comparison, not evidence of long-term learning.

## License

No license is declared for the game source or original assets. The bundled Noto Sans TC font is separately licensed under SIL Open Font License 1.1; see `Godot/assets/fonts/OFL.txt`.
