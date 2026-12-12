extends Node3D

const FoodChip = preload("res://scripts/food_chip.gd")
const FoodBin = preload("res://scripts/food_bin.gd")
const CATEGORIES = [
	{"key":"carb", "label":"🍚 醣類"},
	{"key":"protein", "label":"🍗 蛋白質"},
	{"key":"lipid", "label":"🥑 脂質"},
	{"key":"vitamin", "label":"🥦 維生素／礦物質"}
]
var data: Dictionary = {}
var phase := "start"
var index := 0
var score := 0
var stock := 0
var pre_score := 0
var post_score := 0
var attempts := 0
var wrong_records: Array = []
var assignments: Dictionary = {}
var selected_food := -1
var picked: Array = []
var question_started := 0
var locked := false
var buttons: Array[Button] = []
var focus_index := 0
var header: Label
var content: VBoxContainer
var bonus_label: Label
var portrait: TextureRect
var correct_player: AudioStreamPlayer
var wrong_player: AudioStreamPlayer
var music_player: AudioStreamPlayer

func _ready() -> void:
	var parsed = JSON.parse_string(FileAccess.get_file_as_string("res://game_data.json"))
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("game_data.json 無法讀取")
		return
	data = parsed
	_build_world()
	_build_ui()
	_build_audio()
	_render()

func _build_world() -> void:
	var model: PackedScene = load("res://assets/models/night_canteen_scene.glb")
	if model != null:
		add_child(model.instantiate())
	var camera := Camera3D.new()
	add_child(camera)
	camera.position = Vector3(0, 3.4, 9.5)
	camera.look_at(Vector3(0, 1.1, -0.8))
	camera.fov = 57
	camera.current = true
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-48, 30, 0)
	light.light_energy = 1.5
	add_child(light)
	var warm := OmniLight3D.new()
	warm.position = Vector3(0, 3.6, -1.5)
	warm.light_color = Color("ffd166")
	warm.light_energy = 1.3
	add_child(warm)

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(root)
	var theme := Theme.new()
	theme.default_font = load("res://assets/fonts/NotoSansTC-VF.ttf")
	theme.default_font_size = 20
	root.theme = theme
	var panel := PanelContainer.new()
	panel.anchor_left = 0.13
	panel.anchor_right = 0.87
	panel.anchor_top = 0.045
	panel.anchor_bottom = 0.955
	root.add_child(panel)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.98, 0.97, 1.0, 0.95)
	style.border_color = Color("b56cff")
	style.set_border_width_all(3)
	style.set_corner_radius_all(20)
	style.content_margin_left = 24
	style.content_margin_right = 24
	style.content_margin_top = 18
	style.content_margin_bottom = 18
	panel.add_theme_stylebox_override("panel", style)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 10)
	panel.add_child(layout)
	header = Label.new()
	header.add_theme_color_override("font_color", Color("3b1e6d"))
	header.add_theme_font_size_override("font_size", 23)
	layout.add_child(header)
	bonus_label = Label.new()
	bonus_label.add_theme_color_override("font_color", Color("685280"))
	layout.add_child(bonus_label)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(scroll)
	content = VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 12)
	scroll.add_child(content)

func _build_audio() -> void:
	correct_player = AudioStreamPlayer.new()
	correct_player.stream = load("res://assets/audio/correct.wav")
	add_child(correct_player)
	wrong_player = AudioStreamPlayer.new()
	wrong_player.stream = load("res://assets/audio/wrong.wav")
	add_child(wrong_player)
	music_player = AudioStreamPlayer.new()
	music_player.stream = load("res://assets/audio/bgm_60s.wav")
	if music_player.stream is AudioStreamWAV:
		music_player.stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	music_player.volume_db = -11
	add_child(music_player)

func _process(_delta: float) -> void:
	if phase in ["l1", "l2", "l3"] and not locked:
		var remaining: float = maxf(0.0, 15.0 - float(Time.get_ticks_msec() - question_started) / 1000.0)
		bonus_label.text = "⚡ 快速出餐加分：%d 秒｜時間到仍可作答" % ceili(remaining)
	else:
		bonus_label.text = "⏱️ 全程不限時｜🎵 音樂可切換"

func _label(message: String, font_size := 21) -> Label:
	var label := Label.new()
	label.text = message
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", Color("231942"))
	label.add_theme_font_size_override("font_size", font_size)
	content.add_child(label)
	return label

func _button(message: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = message
	b.custom_minimum_size.y = 52
	b.focus_mode = Control.FOCUS_ALL
	b.pressed.connect(action)
	content.add_child(b)
	buttons.append(b)
	return b

func _portrait(mood: String) -> void:
	portrait = TextureRect.new()
	portrait.custom_minimum_size = Vector2(130, 130)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.texture = load("res://assets/portraits/player_%s.png" % mood)
	content.add_child(portrait)

func _mood(mood: String) -> void:
	if portrait != null:
		portrait.texture = load("res://assets/portraits/player_%s.png" % mood)

func _clear() -> void:
	for child in content.get_children():
		content.remove_child(child)
		child.queue_free()
	buttons.clear()
	focus_index = 0
	portrait = null
	header.text = "🌙 微光深夜食堂   ⭐ %d 分   🥕 備料 %d" % [score, stock]

func _render() -> void:
	_clear()
	if phase == "start":
		_portrait("neutral")
		_label("微光深夜食堂：生物體的營養", 31)
		_label("常客們最近總是疲倦、飲食不均。你是寡言但細心的老闆，今晚要用營養知識替他們重新設計餐點。")
		_label("前測 → 辨認 → 分類 → 應用 → 後測 → 營業結算")
		_button("開始營業", _start)
	elif phase in ["pre", "l1", "post"]:
		_render_quiz()
	elif phase == "l2":
		_render_classify()
	elif phase == "l3":
		_render_meal()
	else:
		_render_end()
	_button("🎵 音樂：%s" % ("開" if music_player.playing else "關"), _toggle_music)
	if not buttons.is_empty():
		buttons[0].grab_focus()

func _start() -> void:
	phase = "pre"
	index = 0
	score = 0
	stock = 0
	pre_score = 0
	post_score = 0
	wrong_records.clear()
	_new_question()

func _new_question() -> void:
	attempts = 0
	locked = false
	assignments.clear()
	selected_food = -1
	picked.clear()
	question_started = Time.get_ticks_msec()
	_render()

func _render_quiz() -> void:
	var q: Dictionary = data["level1" if phase == "l1" else ("preTest" if phase == "pre" else "postTest")][index]
	_portrait("thinking")
	_label("%s　%d / %d" % ["第 1 關・辨認" if phase == "l1" else ("開店前盤點" if phase == "pre" else "打烊前檢核"), index+1, data["level1" if phase == "l1" else ("preTest" if phase == "pre" else "postTest")].size()], 25)
	_label(q["question"])
	for i in range(q["options"].size()):
		var choice := i
		_button("%s　%s" % [char(65+i), q["options"][i]], func(): _answer_quiz(choice))

func _answer_quiz(choice: int) -> void:
	if locked: return
	var q: Dictionary = data["level1" if phase == "l1" else ("preTest" if phase == "pre" else "postTest")][index]
	if phase in ["pre", "post"]:
		locked = true
		if choice == int(q["answer"]):
			correct_player.play(); _mood("happy")
			if phase == "pre": pre_score += 1
			else: post_score += 1
			_label("已記錄作答。")
		else:
			wrong_player.play(); _mood("sad")
			_record_wrong(q["question"], q["options"][q["answer"]], q["explanation"])
			_label("已記錄作答；解析會在結算頁顯示。")
		_button("下一題", _advance)
	elif choice == int(q["answer"]):
		locked = true
		correct_player.play(); _mood("happy")
		_award(100, 60)
		stock += 1
		header.text = "🌙 微光深夜食堂   ⭐ %d 分   🥕 備料 %d" % [score, stock]
		_label("選得準確，取得 1 份備料。%s" % q["explanation"])
		_button("繼續備料", _advance)
	else:
		wrong_player.play(); _mood("sad")
		attempts += 1
		_record_wrong(q["question"], q["options"][q["answer"]], q["explanation"])
		_label("提示：%s" % (q["hint"] if attempts == 1 else q["explanation"]))

func _render_classify() -> void:
	var q: Dictionary = data["level2"][index]
	_portrait("thinking")
	_label("第 2 關・分類收納　%d / %d" % [index+1, data["level2"].size()], 25)
	_label(q["prompt"])
	_label("拖曳食材至保鮮盒；也可點食材再點盒子。")
	for i in range(q["items"].size()):
		var item: Dictionary = q["items"][i]
		var item_index := i
		var chip = FoodChip.new()
		chip.food_index = i
		chip.text = "%s　→　%s" % [item["name"], _category_name(assignments.get(str(i), "未分類"))]
		chip.custom_minimum_size.y = 48
		chip.pressed.connect(func(): selected_food = item_index)
		content.add_child(chip)
		buttons.append(chip)
	for cat in CATEGORIES:
		var bin = FoodBin.new()
		bin.category = cat["key"]
		bin.text = cat["label"]
		bin.custom_minimum_size.y = 48
		bin.pressed.connect(func(): _assign_classification(selected_food, bin.category))
		bin.food_dropped.connect(_assign_classification)
		content.add_child(bin)
		buttons.append(bin)
	_button("確認分類", _submit_classification)
	_button("重設分類", func(): assignments.clear(); _render())

func _category_name(key: String) -> String:
	for cat in CATEGORIES:
		if cat["key"] == key: return cat["label"]
	return key

func _assign_classification(food_index: int, category: String) -> void:
	if locked or food_index < 0: return
	assignments[str(food_index)] = category
	selected_food = -1
	_render()

func _submit_classification() -> void:
	if locked: return
	var q: Dictionary = data["level2"][index]
	if assignments.size() < q["items"].size():
		_label("還有食材未分類。先完成每一項，再確認。")
		return
	var correct := true
	for i in range(q["items"].size()):
		if assignments.get(str(i), "") != q["items"][i]["category"]: correct = false
	if correct:
		locked = true; correct_player.play(); _mood("happy")
		_award(100, 60); stock += 1
		header.text = "🌙 微光深夜食堂   ⭐ %d 分   🥕 備料 %d" % [score, stock]
		_label("分類完成，取得 1 份備料。%s" % q["explanation"])
		_button("下一組食材", _advance)
	else:
		wrong_player.play(); _mood("sad"); attempts += 1
		_record_wrong(q["prompt"], q["explanation"], q["explanation"])
		_label("提示：%s" % (q["hint"] if attempts == 1 else q["explanation"]))
		_button("重新調整", func(): _render())

func _render_meal() -> void:
	var q: Dictionary = data["level3"][index]
	_portrait("thinking")
	_label("第 3 關・常客專屬餐盤　%d / %d" % [index+1, data["level3"].size()], 25)
	_label("%s：%s" % [q["customer"], q["story"]])
	_label("請選 %d 道料理（已選 %d 道）。" % [q["pickCount"], picked.size()])
	for i in range(q["dishes"].size()):
		var choice := i
		var dish: Dictionary = q["dishes"][i]
		_button("%s %s%s" % [dish["emoji"], dish["name"], "　✔" if picked.has(i) else ""], func(): _pick_dish(choice))
	_button("端上餐點", _submit_meal)
	_button("清空餐盤", func(): picked.clear(); _render())

func _pick_dish(choice: int) -> void:
	if locked: return
	var q: Dictionary = data["level3"][index]
	if picked.has(choice): picked.erase(choice)
	elif picked.size() < int(q["pickCount"]): picked.append(choice)
	_render()

func _submit_meal() -> void:
	if locked: return
	var q: Dictionary = data["level3"][index]
	if picked.size() != int(q["pickCount"]):
		_label("餐盤還沒裝滿。請選 %d 道。" % q["pickCount"])
		return
	var tags: Array = []
	for i in picked: tags.append(q["dishes"][i]["tag"])
	var satisfied := true
	for needed in q["needTags"]:
		if not tags.has(needed): satisfied = false
	if satisfied:
		locked = true; correct_player.play(); _mood("happy")
		_award(120, 80); stock = maxi(0, stock - 1)
		header.text = "🌙 微光深夜食堂   ⭐ %d 分   🥕 備料 %d" % [score, stock]
		_label("客人滿意地享用餐點。%s" % q["explanation"])
		_button("接待下一位／進入後測", _advance)
	else:
		wrong_player.play(); _mood("sad"); attempts += 1
		_record_wrong(q["customer"], q["explanation"], q["explanation"])
		var status := "營養檢核："
		for needed in q["needTags"]: status += "%s %s　" % [needed, "✔" if tags.has(needed) else "✘"]
		_label(status)
		_label("提示：%s" % (q["hint"] if attempts == 1 else q["explanation"]))

func _award(first_points: int, retry_points: int) -> void:
	var bonus := 0
	if attempts == 0:
		var seconds_left: float = maxf(0.0, 15.0 - float(Time.get_ticks_msec() - question_started) / 1000.0)
		bonus = roundi(seconds_left * 4.0)
	score += (first_points if attempts == 0 else retry_points) + bonus

func _record_wrong(question: String, answer: String, explanation: String) -> void:
	for record in wrong_records:
		if record["question"] == question: return
	wrong_records.append({"question":question, "answer":answer, "explanation":explanation})

func _advance() -> void:
	var key := "level1" if phase == "l1" else ("level2" if phase == "l2" else ("level3" if phase == "l3" else ("preTest" if phase == "pre" else "postTest")))
	index += 1
	if index >= data[key].size():
		index = 0
		match phase:
			"pre": phase = "l1"
			"l1": phase = "l2"
			"l2": phase = "l3"
			"l3": phase = "post"
			"post": phase = "end"
	_new_question()

func _render_end() -> void:
	_portrait("happy")
	_label("營業結算報告", 31)
	_label("前測：%d / %d　後測：%d / %d" % [pre_score, data["preTest"].size(), post_score, data["postTest"].size()])
	_label("食堂積分：%d　｜　待複習題目：%d" % [score, wrong_records.size()])
	for record in wrong_records:
		_label("📖 %s\n答案：%s\n解析：%s" % [record["question"], record["answer"], record["explanation"]], 17)
	_button("再次營業", _start)

func _toggle_music() -> void:
	if music_player.playing: music_player.stop()
	else: music_player.play()
	_render()

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo or buttons.is_empty(): return
	if event.keycode in [KEY_DOWN, KEY_RIGHT]:
		focus_index = (focus_index + 1) % buttons.size()
		buttons[focus_index].grab_focus()
		get_viewport().set_input_as_handled()
	elif event.keycode in [KEY_UP, KEY_LEFT]:
		focus_index = (focus_index - 1 + buttons.size()) % buttons.size()
		buttons[focus_index].grab_focus()
		get_viewport().set_input_as_handled()
