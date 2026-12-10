extends Control

const FONT_PATH := "res://assets/fonts/NotoSansTC-VF.ttf"
const MODEL_PATH := "res://assets/models/nutrition_plate_lab.glb"
const BG := Color("0c1118")
const PANEL := Color("15212dee")
const PANEL_2 := Color("1a2a34ee")
const PANEL_3 := Color("243740ee")
const LINE := Color("40535f")
const INK := Color("eff5f2")
const MUTED := Color("adbec4")
const LIME := Color("c3e66b")
const LIME_DARK := Color("26351d")
const TEAL := Color("70d5c4")
const AMBER := Color("efbd67")
const CORAL := Color("f08b7b")

const BASELINE := [
	{"q":"哪些營養素可以提供熱量？", "options":["醣類、蛋白質、脂肪", "只有醣類", "只有脂肪"], "answer":0},
	{"q":"1 公克醣類約提供幾大卡？", "options":["4 大卡", "9 大卡", "0 大卡"], "answer":0},
	{"q":"2 公克脂肪約提供幾大卡？", "options":["8 大卡", "18 大卡", "4 大卡"], "answer":1},
	{"q":"1 公克蛋白質約提供幾大卡？", "options":["9 大卡", "4 大卡", "2 大卡"], "answer":1}
]
const POSTTEST := [
	{"q":"下列哪一組營養素都能提供能量？", "options":["醣類、脂肪與蛋白質", "水、維生素與礦物質", "只有蛋白質"], "answer":0},
	{"q":"3 公克醣類約提供幾大卡？", "options":["12 大卡", "27 大卡", "9 大卡"], "answer":0},
	{"q":"4 公克脂肪約提供幾大卡？", "options":["16 大卡", "36 大卡", "13 大卡"], "answer":1},
	{"q":"5 公克蛋白質約提供幾大卡？", "options":["45 大卡", "20 大卡", "14 大卡"], "answer":1}
]
const NUTRIENT_NAMES := ["醣類", "蛋白質", "脂肪"]
const FUNCTIONS := ["主要供應能量", "主要參與生長與修補", "能儲存能量並參與細胞結構"]
const LEVEL_TITLES := ["養分搭搭看", "倍率配方", "能量餐盤", "雙盤比較"]
const LEVEL_SUBTITLES := ["配對營養素與主要功能", "設定每公克熱量倍率", "組合餐盤並計算估算熱量", "比較兩份示例餐盤的數值"]
const CHAPTERS := ["封存食材庫", "靜默爐房", "月光餐桌", "回聲秤廳"]
const CHAPTER_NOTES := [
	"翻找食材線索，辨認三大營養素的主要功能。",
	"重新校準爐台倍率，讓每一克都換算正確。",
	"把食材卡放上餐桌，逐步算出能量總和。",
	"在回聲秤廳比較兩份餐盤，找出差值密碼。",
]
const FOODS := [
	{"name":"燕麥碗", "c":30, "p":6, "f":4},
	{"name":"豆腐小菜", "c":3, "p":12, "f":7},
	{"name":"蘋果", "c":18, "p":0, "f":0},
	{"name":"糙米飯", "c":27, "p":3, "f":1},
	{"name":"烤雞肉", "c":0, "p":20, "f":4},
	{"name":"橘子", "c":15, "p":1, "f":0}
]
const PLATE_A := {"c":55, "p":18, "f":12}
const PLATE_B := {"c":48, "p":25, "f":10}

var phase := "welcome"
var current_level := 0
var baseline_index := 0
var baseline_score := 0
var posttest_index := 0
var posttest_score := 0
var level_scores: Array[int] = [-1, -1, -1, -1]
var level_errors: Array[int] = [0, 0, 0, 0]
var hint_used: Array[bool] = [false, false, false, false]
var feedback := ""
var active_macro := -1
var macro_matches: Array[int] = [-1, -1, -1]
var multipliers: Array[int] = [-1, -1, -1]
var chosen_foods: Array[int] = []
var plate_answer := ""
var higher_plate := -1
var difference_answer := ""
var _font: Font
var _model: Node3D


func _ready() -> void:
	if ResourceLoader.exists(FONT_PATH):
		_font = load(FONT_PATH) as Font
	_apply_theme()
	get_viewport().size_changed.connect(_on_resize)
	_render()


func _on_resize() -> void:
	_render()


func _apply_theme() -> void:
	var t := Theme.new()
	if _font != null:
		t.default_font = _font
	t.default_font_size = 17
	t.set_color("font_color", "Label", INK)
	t.set_color("font_color", "Button", INK)
	theme = t


func _render() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	_model = null
	var back := ColorRect.new()
	back.color = BG
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(back)
	var atmosphere: Control = preload("res://scripts/atmosphere_backdrop.gd").new()
	atmosphere.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	atmosphere.set_chapter(current_level if phase in ["level", "level_done"] else -1)
	add_child(atmosphere)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for edge in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + edge, 18)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_bottom", 10)
	add_child(margin)
	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation", 12)
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_child(page)
	page.add_child(_header())
	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 10)
	scroll.add_child(content)
	page.add_child(scroll)
	match phase:
		"welcome": _show_welcome(content)
		"baseline": _show_assessment(content, false)
		"level": _show_level(content)
		"level_done": _show_level_done(content)
		"posttest": _show_assessment(content, true)
		"summary": _show_summary(content)
		_: _show_welcome(content)
	page.add_child(_footer())


func _header() -> Control:
	var panel := _panel(PANEL)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	panel.add_child(_pad(row, 7, 10))
	var compact := get_viewport_rect().size.x < 760.0
	var logo := _label("N", 18 if compact else 22, LIME)
	logo.custom_minimum_size = Vector2(26, 28) if compact else Vector2(34, 34)
	logo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	logo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(logo)
	var brand := VBoxContainer.new()
	brand.add_theme_constant_override("separation", 0)
	brand.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	brand.add_child(_label("深夜食堂　·　營養調查隊", 15 if compact else 19, INK))
	brand.add_child(_label("食物中的養分與熱量計算", 10 if compact else 12, MUTED))
	row.add_child(brand)
	if not compact:
		row.add_child(_stat("累積分數", "%d" % _total_score()))
	row.add_child(_key_track())
	return panel


func _stat(caption: String, value: String) -> Control:
	var box := VBoxContainer.new()
	box.custom_minimum_size.x = 52
	box.add_theme_constant_override("separation", 1)
	box.add_child(_label(caption, 9, MUTED))
	box.add_child(_label(value, 15, LIME))
	return box


func _key_track() -> Control:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	box.add_child(_label("KEY", 9, MUTED))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 3)
	for i in range(4):
		var done := level_scores[i] >= 0
		var key := _label("✓" if done else "%02d" % (i + 1), 8, LIME_DARK if done else MUTED)
		key.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		key.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var compact := get_viewport_rect().size.x < 760.0
		key.custom_minimum_size = Vector2(12, 12)
		var chip := PanelContainer.new()
		var chip_style := _flat(LIME if done else PANEL_3, LINE, 4)
		chip_style.content_margin_left = 1
		chip_style.content_margin_right = 1
		chip_style.content_margin_top = 1
		chip_style.content_margin_bottom = 1
		chip.add_theme_stylebox_override("panel", chip_style)
		chip.add_child(key)
		row.add_child(chip)
	box.add_child(row)
	return box


func _footer() -> Control:
	var row := HBoxContainer.new()
	row.add_child(_label("調查隊雙人協作　·　單人即可操作", 12, MUTED))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(spacer)
	row.add_child(_label("不計時　·　醣 4 / 蛋白 4 / 脂肪 9 大卡／公克", 12, MUTED))
	return row


func _show_welcome(page: VBoxContainer) -> void:
	page.add_child(_make_workspace("序章　/　夜行食堂", _welcome_card()))


func _welcome_card() -> Control:
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 13)
	content.add_child(_label("凌晨的食堂，四座營養燈塔悄悄熄滅。", 25, INK))
	content.add_child(_label("跟著小燈與阿圓穿越四個靜謐場景，找出食物標示裡的線索、修復燈塔，集齊四把 KEY。這是一場單人操作的雙夥伴解謎旅程。", 16, MUTED))
	var crew := HBoxContainer.new()
	crew.add_theme_constant_override("separation", 8)
	crew.add_child(_crew_card("小燈　/　線索手", "找標示、找單位", TEAL))
	crew.add_child(_crew_card("阿圓　/　計算手", "列算式、驗答案", AMBER))
	content.add_child(crew)
	var goals := _panel(PANEL_2)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 8)
	list.add_child(_label("四個場景　/　四個互動謎題", 18, TEAL))
	for i in range(4):
		list.add_child(_label("%02d　%s　·　%s" % [i + 1, CHAPTERS[i], LEVEL_SUBTITLES[i]], 15, INK))
	goals.add_child(_pad(list, 14, 16))
	content.add_child(goals)
	content.add_child(_label("每關解題才會取得 KEY，並顯示本關分數。開場與結束各有四題，完成後查看這次的前後答題變化。", 13, MUTED))
	content.add_child(_label("遊戲使用教學模擬標示，不收集姓名、體重或個人資料。", 13, MUTED))
	if not feedback.is_empty():
		content.add_child(_label(feedback, 13, TEAL))
	var actions := HBoxContainer.new()
	actions.add_child(_button("開始前測", _begin_baseline, true))
	actions.add_child(_button("學習重點與資料來源", _show_source_note, false))
	content.add_child(actions)
	return _panel_with(content)


func _crew_card(role: String, task: String, accent: Color) -> Control:
	var card := _panel(PANEL_2)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 3)
	col.add_child(_label(role, 14, accent))
	col.add_child(_label(task, 12, MUTED))
	card.add_child(_pad(col, 9, 12))
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return card


func _show_source_note() -> void:
	feedback = "換算係數參考中國醫藥大學附設醫院衛教資料。詳細連結見專案 docs/SOURCES.md。"
	_render()


func _begin_baseline() -> void:
	baseline_index = 0
	baseline_score = 0
	phase = "baseline"
	feedback = ""
	_render()


func _show_assessment(page: VBoxContainer, is_post: bool) -> void:
	var questions: Array = POSTTEST if is_post else BASELINE
	var index := posttest_index if is_post else baseline_index
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	content.add_child(_label("結束概念檢視" if is_post else "開場概念檢視", 14, TEAL))
	content.add_child(_label("第 %d / 4 題" % (index + 1), 12, MUTED))
	content.add_child(_label(questions[index]["q"], 21, INK))
	for option_index in range(questions[index]["options"].size()):
		content.add_child(_button(questions[index]["options"][option_index], _answer_assessment.bind(is_post, option_index), false))
	if is_post:
		content.add_child(_label("作答後將看到與開場答對題數的變化。", 13, MUTED))
	page.add_child(_make_workspace("線索紀錄　/　%02d" % (index + 1), _panel_with(content)))


func _answer_assessment(is_post: bool, answer: int) -> void:
	var questions: Array = POSTTEST if is_post else BASELINE
	var index := posttest_index if is_post else baseline_index
	if answer == int(questions[index]["answer"]):
		if is_post:
			posttest_score += 1
		else:
			baseline_score += 1
	if is_post:
		posttest_index += 1
		if posttest_index >= questions.size():
			phase = "summary"
	else:
		baseline_index += 1
		if baseline_index >= questions.size():
			_start_level(0)
	_render()


func _start_level(index: int) -> void:
	current_level = index
	phase = "level"
	feedback = ""
	active_macro = -1
	macro_matches = [-1, -1, -1]
	multipliers = [-1, -1, -1]
	chosen_foods.clear()
	plate_answer = ""
	higher_plate = -1
	difference_answer = ""
	_render()


func _show_level(page: VBoxContainer) -> void:
	var main := VBoxContainer.new()
	main.add_theme_constant_override("separation", 8)
	main.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var heading := HBoxContainer.new()
	heading.add_child(_label("第 %d 關　/　%s" % [current_level + 1, LEVEL_TITLES[current_level]], 21, INK))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(spacer)
	heading.add_child(_label("本關　%d / 100" % _current_score(), 12, LIME))
	main.add_child(heading)
	main.add_child(_label(LEVEL_SUBTITLES[current_level], 13, MUTED))
	main.add_child(_make_workspace("%02d　/　%s" % [current_level + 1, CHAPTERS[current_level]], _level_card()))
	page.add_child(main)


func _level_card() -> Control:
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 9)
	match current_level:
		0: _build_match_task(content)
		1: _build_multiplier_task(content)
		2: _build_plate_task(content)
		3: _build_compare_task(content)
	var hint_row := HBoxContainer.new()
	hint_row.add_child(_button("查看本關提示　·　扣 10 分", _use_hint, false))
	hint_row.add_child(_label("答錯可修改重試；不計作答速度。", 12, MUTED))
	content.add_child(hint_row)
	if hint_used[current_level]:
		content.add_child(_label("提示：%s" % _hint_for_level(), 13, AMBER))
	if not feedback.is_empty():
		content.add_child(_label(feedback, 13, CORAL if feedback.begins_with("再") or feedback.begins_with("還") else TEAL))
	return _panel_with(content)


func _build_match_task(parent: VBoxContainer) -> void:
	parent.add_child(_label("先選一張營養素卡，再選最適合的主要功能。完成三組配對後提交。", 14, MUTED))
	var macros := HFlowContainer.new()
	macros.add_theme_constant_override("h_separation", 7)
	for index in range(3):
		var text: String = NUTRIENT_NAMES[index]
		if macro_matches[index] >= 0:
			text += "　✓"
		var button := _button(text, _select_macro.bind(index), active_macro == index)
		macros.add_child(button)
	parent.add_child(macros)
	parent.add_child(_label("選擇中的營養素：%s" % ("尚未選取" if active_macro < 0 else NUTRIENT_NAMES[active_macro]), 13, TEAL))
	var roles := VBoxContainer.new()
	roles.add_theme_constant_override("separation", 5)
	for role_index in range(FUNCTIONS.size()):
		var role_text: String = FUNCTIONS[role_index]
		for macro_index in range(3):
			if macro_matches[macro_index] == role_index:
				role_text += "　·　" + NUTRIENT_NAMES[macro_index]
		roles.add_child(_button(role_text, _assign_role.bind(role_index), false))
	parent.add_child(roles)
	parent.add_child(_button("確認三組配對", _submit_matches, true))


func _select_macro(index: int) -> void:
	active_macro = index
	feedback = "已選取 %s，接著選它的主要功能。" % NUTRIENT_NAMES[index]
	_render()


func _assign_role(role: int) -> void:
	if active_macro < 0:
		feedback = "請先選一張營養素卡。"
		_render()
		return
	for i in range(macro_matches.size()):
		if macro_matches[i] == role:
			macro_matches[i] = -1
	macro_matches[active_macro] = role
	feedback = "%s已配對。" % NUTRIENT_NAMES[active_macro]
	active_macro = -1
	_render()


func _submit_matches() -> void:
	if macro_matches.has(-1):
		feedback = "還有營養素尚未配對。"
		_render()
		return
	if macro_matches == [0, 1, 2]:
		_complete_level("三種營養素都完成配對。")
	else:
		_wrong("再看線索並調整配對：三大營養素都能提供能量，但主要功能各有不同。")


func _build_multiplier_task(parent: VBoxContainer) -> void:
	parent.add_child(_label("依序為三大營養素設定每公克大卡數。全部答對才會取得 KEY。", 14, MUTED))
	for nutrient_index in range(3):
		var row := VBoxContainer.new()
		row.add_theme_constant_override("separation", 3)
		var chosen_text := "未設定" if multipliers[nutrient_index] < 0 else "%d 大卡／公克" % multipliers[nutrient_index]
		row.add_child(_label("%s　·　目前：%s" % [NUTRIENT_NAMES[nutrient_index], chosen_text], 14, TEAL))
		var options := HFlowContainer.new()
		options.add_theme_constant_override("h_separation", 5)
		for value in [2, 4, 6, 9]:
			var text := "%d 大卡" % value
			options.add_child(_button(text, _set_multiplier.bind(nutrient_index, value), multipliers[nutrient_index] == value))
		row.add_child(options)
		parent.add_child(row)
	parent.add_child(_thin_rule())
	parent.add_child(_button("確認倍率設定", _submit_multipliers, true))


func _set_multiplier(nutrient_index: int, value: int) -> void:
	multipliers[nutrient_index] = value
	feedback = "%s倍率已設定。" % NUTRIENT_NAMES[nutrient_index]
	_render()


func _submit_multipliers() -> void:
	if multipliers.has(-1):
		feedback = "請先設定三種營養素的倍率。"
		_render()
		return
	if multipliers == [4, 4, 9]:
		_complete_level("換算倍率設定正確：4、4、9 大卡／公克。")
	else:
		_wrong("再檢查一次倍率：脂肪每公克提供的熱量與醣類、蛋白質不同。")


func _build_plate_task(parent: VBoxContainer) -> void:
	parent.add_child(_label("從下方選 3 種食物卡，讀取標示，計算餐盤總熱量並輸入答案。", 14, MUTED))
	var cards := GridContainer.new()
	cards.columns = 3 if get_viewport_rect().size.x >= 1000.0 else 2
	cards.add_theme_constant_override("h_separation", 6)
	cards.add_theme_constant_override("v_separation", 6)
	for i in range(FOODS.size()):
		var food: Dictionary = FOODS[i]
		var active := chosen_foods.has(i)
		var text := "%s%s\n醣 %dg　蛋白 %dg　脂肪 %dg" % [food["name"], "　✓" if active else "", food["c"], food["p"], food["f"]]
		var button := _button(text, _toggle_food.bind(i), active)
		button.custom_minimum_size.y = 52
		button.disabled = not active and chosen_foods.size() >= 3
		cards.add_child(button)
	parent.add_child(cards)
	var c_total := 0
	var p_total := 0
	var f_total := 0
	for food_index in chosen_foods:
		var food: Dictionary = FOODS[food_index]
		c_total += int(food["c"])
		p_total += int(food["p"])
		f_total += int(food["f"])
	parent.add_child(_label("你的餐盤　·　已選 %d / 3" % chosen_foods.size(), 14, TEAL))
	parent.add_child(_label("醣 %dg × 4　＋　蛋白質 %dg × 4　＋　脂肪 %dg × 9　＝　？大卡" % [c_total, p_total, f_total], 15, INK))
	var answer_row := HBoxContainer.new()
	answer_row.add_child(_label("估算總熱量", 14, MUTED))
	var field := LineEdit.new()
	field.placeholder_text = "輸入整數"
	field.text = plate_answer
	field.custom_minimum_size = Vector2(160, 42)
	field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	field.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER
	field.text_changed.connect(_on_plate_answer_changed)
	field.text_submitted.connect(func(_value: String): _submit_plate())
	answer_row.add_child(field)
	answer_row.add_child(_label("大卡", 14, MUTED))
	parent.add_child(answer_row)
	parent.add_child(_button("提交餐盤計算", _submit_plate, true))


func _toggle_food(index: int) -> void:
	if chosen_foods.has(index):
		chosen_foods.erase(index)
	else:
		if chosen_foods.size() >= 3:
			feedback = "餐盤最多選三張食物卡。"
			_render()
			return
		chosen_foods.append(index)
	feedback = "餐盤內容已更新。"
	_render()


func _on_plate_answer_changed(value: String) -> void:
	plate_answer = value


func _submit_plate() -> void:
	if chosen_foods.size() != 3:
		feedback = "請先為餐盤選滿三種食物卡。"
		_render()
		return
	if plate_answer.strip_edges().is_empty():
		feedback = "請輸入估算總熱量。"
		_render()
		return
	var total := 0
	for food_index in chosen_foods:
		var food: Dictionary = FOODS[food_index]
		total += int(food["c"]) * 4 + int(food["p"]) * 4 + int(food["f"]) * 9
	if not plate_answer.is_valid_int() or int(plate_answer) != total:
		_wrong("再核對三組乘法與加總；食物卡可取消後重新選擇。")
		return
	_complete_level("你選的三張食物卡合計 %d 大卡（依題目數據估算）。" % total)


func _build_compare_task(parent: VBoxContainer) -> void:
	parent.add_child(_label("兩份都是教學用示例數據。分別用 4、4、9 計算，再選出熱量較高者並輸入差值。", 14, MUTED))
	var data := [PLATE_A, PLATE_B]
	var names := ["示例餐盤 A", "示例餐盤 B"]
	for i in range(2):
		var d: Dictionary = data[i]
		var card := _panel(PANEL_2)
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 4)
		col.add_child(_label(names[i] + "　·　模擬標示", 15, TEAL))
		col.add_child(_label("醣類 %dg　× 4　＋　蛋白質 %dg　× 4　＋　脂肪 %dg　× 9" % [d["c"], d["p"], d["f"]], 13, INK))
		card.add_child(_pad(col, 9, 12))
		parent.add_child(card)
	parent.add_child(_label("哪一盤估算熱量較高？", 15, INK))
	var choice_row := HFlowContainer.new()
	choice_row.add_theme_constant_override("h_separation", 7)
	choice_row.add_child(_button("A 較高", _choose_higher.bind(0), higher_plate == 0))
	choice_row.add_child(_button("B 較高", _choose_higher.bind(1), higher_plate == 1))
	parent.add_child(choice_row)
	var row := HBoxContainer.new()
	row.add_child(_label("相差", 14, MUTED))
	var field := LineEdit.new()
	field.placeholder_text = "輸入大卡差值"
	field.text = difference_answer
	field.custom_minimum_size = Vector2(190, 42)
	field.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER
	field.text_changed.connect(_on_difference_changed)
	row.add_child(field)
	row.add_child(_label("大卡", 14, MUTED))
	parent.add_child(row)
	parent.add_child(_button("確認兩盤分析", _submit_compare, true))
	parent.add_child(_label("依題目數據估算；熱量高低不代表餐盤健康排名。", 12, AMBER))


func _choose_higher(index: int) -> void:
	higher_plate = index
	feedback = "已選擇比較結果。"
	_render()


func _on_difference_changed(value: String) -> void:
	difference_answer = value


func _submit_compare() -> void:
	if higher_plate < 0 or difference_answer.strip_edges().is_empty():
		feedback = "請選出較高的餐盤並輸入差值。"
		_render()
		return
	if higher_plate == 0 and difference_answer.is_valid_int() and int(difference_answer) == 18:
		_complete_level("A 盤估算 400 大卡、B 盤 382 大卡，依題目數據相差 18 大卡。")
	else:
		_wrong("再檢查兩盤的三項乘法與總和，然後比較差值。")


func _use_hint() -> void:
	if hint_used[current_level]:
		feedback = "本關提示已使用。"
	else:
		hint_used[current_level] = true
		feedback = "提示已開啟；本關最高分將扣 10 分。"
	_render()


func _hint_for_level() -> String:
	match current_level:
		0: return "三大營養素都可提供能量；蛋白質常與生長、修補相關，脂肪也參與儲能和細胞結構。"
		1: return "醣類與蛋白質每公克約 4 大卡；脂肪每公克約 9 大卡。"
		2: return "逐張食物卡分別計算醣×4、蛋白質×4、脂肪×9，再把各張卡的能量加總。"
		_: return "A 盤計算式是 55×4＋18×4＋12×9；B 盤是 48×4＋25×4＋10×9。"


func _wrong(message: String) -> void:
	level_errors[current_level] += 1
	feedback = message
	_render()


func _complete_level(message: String) -> void:
	level_scores[current_level] = maxi(40, 100 - level_errors[current_level] * 10 - (10 if hint_used[current_level] else 0))
	feedback = message
	phase = "level_done"
	_save_progress()
	_render()


func _show_level_done(page: VBoxContainer) -> void:
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 11)
	content.add_child(_label("KEY %02d　已解鎖" % (current_level + 1), 14, LIME))
	content.add_child(_label("%s　·　任務完成" % LEVEL_TITLES[current_level], 23, INK))
	content.add_child(_label("本關得分　%d / 100" % level_scores[current_level], 24, LIME))
	content.add_child(_label("%s 的營養燈塔重新亮起。" % CHAPTERS[current_level], 14, AMBER))
	content.add_child(_label(feedback, 15, TEAL))
	content.add_child(_label("你可以查看算式理由，再前往下一關。", 13, MUTED))
	var next_text := "查看進步成果" if current_level == 3 else "前往下一關"
	content.add_child(_button(next_text, _advance, true))
	page.add_child(_make_workspace("區域修復　/　KEY %02d" % (current_level + 1), _panel_with(content)))


func _advance() -> void:
	if current_level >= 3:
		phase = "posttest"
		posttest_index = 0
		posttest_score = 0
	else:
		_start_level(current_level + 1)
	_render()


func _show_summary(page: VBoxContainer) -> void:
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 9)
	var delta := posttest_score - baseline_score
	var delta_text := "+%d 題" % delta if delta >= 0 else "%d 題" % delta
	content.add_child(_label("調查成果　·　四座營養燈塔全數點亮", 22, LIME))
	content.add_child(_label("前測　%d / 4　 →　後測　%d / 4　·　變化 %s" % [baseline_score, posttest_score, delta_text], 19, INK))
	content.add_child(_label("前後測題目不同但概念相對應；這是本次答題表現變化，不能單獨證明長期學習成效。", 12, MUTED))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 7)
	for i in range(4):
		var cell := _panel(PANEL_2)
		var info := VBoxContainer.new()
		info.add_child(_label("KEY %02d　%s" % [i + 1, LEVEL_TITLES[i]], 14, TEAL))
		info.add_child(_label("得分 %d / 100　·　錯誤重試 %d 次%s" % [level_scores[i], level_errors[i], "　·　用過提示" if hint_used[i] else ""], 12, INK))
		cell.add_child(_pad(info, 8, 10))
		grid.add_child(cell)
	content.add_child(grid)
	content.add_child(_label("關卡總分　%d / 400" % _total_score(), 17, LIME))
	var actions := HBoxContainer.new()
	actions.add_child(_button("重新開始", _restart, true))
	actions.add_child(_button("回到實驗室首頁", _go_home, false))
	content.add_child(actions)
	page.add_child(_make_workspace("終章　/　本次任務紀錄", _panel_with(content)))


func _restart() -> void:
	level_scores = [-1, -1, -1, -1]
	level_errors = [0, 0, 0, 0]
	hint_used = [false, false, false, false]
	baseline_score = 0
	posttest_score = 0
	_begin_baseline()


func _go_home() -> void:
	phase = "welcome"
	_render()


func _save_progress() -> void:
	var config := ConfigFile.new()
	config.set_value("run", "scores", level_scores)
	config.set_value("run", "keys", _key_count())
	config.save("user://nutrition_lab_progress.cfg")


func _key_count() -> int:
	var n := 0
	for score in level_scores:
		if score >= 0:
			n += 1
	return n


func _total_score() -> int:
	var total := 0
	for score in level_scores:
		if score >= 0:
			total += score
	return total


func _current_score() -> int:
	return maxi(40, 100 - level_errors[current_level] * 10 - (10 if hint_used[current_level] else 0))


func _make_workspace(caption: String, mission: Control) -> Control:
	var outer: BoxContainer
	if get_viewport_rect().size.x < 960.0:
		outer = VBoxContainer.new()
	else:
		outer = HBoxContainer.new()
	outer.add_theme_constant_override("separation", 12)
	outer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	outer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var left := _panel(PANEL)
	left.custom_minimum_size = Vector2(260, 0)
	left.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN if get_viewport_rect().size.x >= 960.0 else Control.SIZE_EXPAND_FILL
	left.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var left_content := VBoxContainer.new()
	left_content.add_theme_constant_override("separation", 9)
	left_content.add_child(_label(caption, 12, TEAL))
	if phase in ["level", "level_done"]:
		left_content.add_child(_label(CHAPTER_NOTES[current_level], 13, MUTED))
	left_content.add_child(_make_lab_model())
	left_content.add_child(_label("ENERGY FACTORS", 11, MUTED))
	left_content.add_child(_formula_card("醣類　× 4", "大卡／公克", LIME))
	left_content.add_child(_formula_card("蛋白質　× 4", "大卡／公克", TEAL))
	left_content.add_child(_formula_card("脂肪　× 9", "大卡／公克", AMBER))
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_content.add_child(spacer)
	left_content.add_child(_label("本次只比較題目數據，不評價食物或個人。", 11, MUTED))
	left.add_child(_pad(left_content, 13, 14))
	outer.add_child(left)
	mission.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mission.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mission.custom_minimum_size = Vector2(640, 0) if get_viewport_rect().size.x >= 960.0 else Vector2(0, 0)
	outer.add_child(mission)
	return outer


func _formula_card(title: String, unit: String, color: Color) -> Control:
	var card := _panel(PANEL_2)
	var row := HBoxContainer.new()
	row.add_child(_label(title, 14, color))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(spacer)
	row.add_child(_label(unit, 11, MUTED))
	card.add_child(_pad(row, 7, 9))
	return card


func _make_lab_model() -> Control:
	var shell := _panel(PANEL_2)
	shell.custom_minimum_size = Vector2(230, 210)
	var view := SubViewportContainer.new()
	view.stretch = true
	view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	view.custom_minimum_size = Vector2(230, 210)
	var sub := SubViewport.new()
	sub.size = Vector2i(720, 520)
	sub.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	view.add_child(sub)
	var world := Node3D.new()
	sub.add_child(world)
	var env_node := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("172832")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("c9dfd1")
	env.ambient_light_energy = 0.8
	env_node.environment = env
	world.add_child(env_node)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-42, -28, 0)
	light.light_energy = 1.5
	world.add_child(light)
	var camera := Camera3D.new()
	camera.position = Vector3(5.6, 6.8, 7.0)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 6.2
	camera.look_at_from_position(camera.position, Vector3(0, 0.2, 0), Vector3.UP)
	world.add_child(camera)
	camera.current = true
	if ResourceLoader.exists(MODEL_PATH):
		var packed := load(MODEL_PATH) as PackedScene
		if packed != null:
			_model = packed.instantiate() as Node3D
			if _model != null:
				_model.scale = Vector3(1.15, 1.15, 1.15)
				world.add_child(_model)
	var stack := VBoxContainer.new()
	stack.add_child(view)
	shell.add_child(stack)
	return shell


func _panel_with(content: Control) -> PanelContainer:
	var panel := _panel(PANEL)
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_child(_pad(content, 16, 17))
	return panel


func _panel(color: Color) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _flat(color, LINE, 12))
	return panel


func _flat(color: Color, border: Color, radius: int = 10) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(radius)
	style.content_margin_left = 9
	style.content_margin_right = 9
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	return style


func _pad(control: Control, vertical: int = 12, horizontal: int = 14) -> MarginContainer:
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", horizontal)
	margin.add_theme_constant_override("margin_right", horizontal)
	margin.add_theme_constant_override("margin_top", vertical)
	margin.add_theme_constant_override("margin_bottom", vertical)
	margin.add_child(control)
	return margin


func _label(text: String, size: int = 16, color: Color = INK) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return label


func _button(text: String, callback: Callable, primary: bool = false) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(0, 42)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.focus_mode = Control.FOCUS_ALL
	button.pressed.connect(callback)
	var base_color := LIME if primary else PANEL_3
	var foreground := LIME_DARK if primary else INK
	button.add_theme_stylebox_override("normal", _flat(base_color, LINE, 8))
	button.add_theme_stylebox_override("hover", _flat(TEAL if primary else Color("344b58"), TEAL, 8))
	button.add_theme_stylebox_override("pressed", _flat(AMBER, AMBER, 8))
	button.add_theme_stylebox_override("focus", _flat(base_color, LIME, 8))
	button.add_theme_color_override("font_color", foreground)
	button.add_theme_color_override("font_hover_color", LIME_DARK if primary else INK)
	button.add_theme_color_override("font_pressed_color", LIME_DARK)
	return button


func _thin_rule() -> Control:
	var line := HSeparator.new()
	line.add_theme_color_override("separator_color", LINE)
	return line
