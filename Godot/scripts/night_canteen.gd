extends Node3D
## 深夜食堂：探索、營養線索與實際餐點配置

const SAVE_PATH := "user://night_canteen_progress.cfg"
const FONT_PATH := "res://assets/fonts/NotoSansTC-VF.ttf"
const FOOD := [
	{"name":"白飯", "emoji":"🍚", "c":41.0, "p":3.1, "f":0.3, "color":Color("f3ead5")},
	{"name":"雞胸肉", "emoji":"🍗", "c":0.0, "p":23.3, "f":2.1, "color":Color("e7b982")},
	{"name":"雞蛋", "emoji":"🥚", "c":1.6, "p":12.7, "f":8.9, "color":Color("f2d271")},
	{"name":"板豆腐", "emoji":"⬜", "c":1.9, "p":9.6, "f":5.5, "color":Color("f6f1dc")},
	{"name":"花椰菜", "emoji":"🥦", "c":6.5, "p":3.4, "f":0.4, "color":Color("78a96b")},
	{"name":"地瓜", "emoji":"🍠", "c":27.8, "p":1.3, "f":0.2, "color":Color("ca8865")},
]
const ROOM_W := 18.0
const ROOM_D := 13.0
const WOOD := Color("684332")
const INK := Color("fff4df")
const GOLD := Color("f2bd6b")
const TEAL := Color("7bd6c5")

var player: CharacterBody3D
var camera: Camera3D
var hud: CanvasLayer
var prompt_label: Label
var status_label: Label
var journal_panel: PanelContainer
var cook_panel: PanelContainer
var toast_label: Label
var food_visual_root: Node3D
var ambient_player: AudioStreamPlayer
var sfx_player: AudioStreamPlayer
var audio_toggle: Button
var audio_enabled := true
var interactables: Array[Dictionary] = []
var active_interaction: Dictionary = {}
var mode := "explore"
var level := 1
var score1 := 0
var score2 := 0
var clues: Array[String] = []
var talked := false
var nutrient_found := false
var recipe: Dictionary = {}
var cooked := false
var served := false
var serve_errors := 0
var message_timer := 0.0
var camera_goal := Vector3.ZERO
var camera_target := Vector3.ZERO
var camera_zoom_goal := 0.0


func _ready() -> void:
	_load_progress()
	_build_world()
	_build_audio()
	_build_player()
	_build_ui()
	_update_hud()


func _process(delta: float) -> void:
	if message_timer > 0.0:
		message_timer -= delta
		if message_timer <= 0.0:
			toast_label.hide()
	if mode == "cook":
		camera.position = camera.position.lerp(camera_goal, 1.0 - exp(-delta * 2.8))
		camera.quaternion = camera.quaternion.slerp(Basis.from_euler(camera_target).get_rotation_quaternion(), 1.0 - exp(-delta * 2.8))
	else:
		var desired := player.global_position + Vector3(0, 4.0, 6.2)
		camera.global_position = camera.global_position.lerp(desired, 1.0 - exp(-delta * 5.0))
		var look_direction := (player.global_position + Vector3(0, 1.0, 0) - camera.global_position).normalized()
		camera.quaternion = camera.quaternion.slerp(Basis.looking_at(look_direction, Vector3.UP).get_rotation_quaternion(), 1.0 - exp(-delta * 5.0))
	_scan_interaction()


func _physics_process(_delta: float) -> void:
	if mode != "explore":
		return
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := Vector3(input_dir.x, 0, input_dir.y)
	if direction.length() > 0.05:
		direction = direction.normalized()
		player.velocity.x = direction.x * 4.0
		player.velocity.z = direction.z * 4.0
		player.rotation.y = lerp_angle(player.rotation.y, atan2(-direction.x, -direction.z), 0.18)
	else:
		player.velocity.x = move_toward(player.velocity.x, 0, 20.0 * get_physics_process_delta_time())
		player.velocity.z = move_toward(player.velocity.z, 0, 20.0 * get_physics_process_delta_time())
	player.velocity.y -= 22.0 * get_physics_process_delta_time()
	player.move_and_slide()
	player.position.x = clampf(player.position.x, -8.0, 8.0)
	player.position.z = clampf(player.position.z, -5.5, 5.5)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and mode == "explore":
		_interact()
	elif event.is_action_pressed("journal"):
		journal_panel.visible = not journal_panel.visible
	elif event.is_action_pressed("ui_cancel"):
		if mode == "cook":
			_exit_cook()
		elif journal_panel.visible:
			journal_panel.hide()
	elif event.is_action_pressed("cook_action") and mode == "cook":
		_cook_meal()


func _setup_input() -> void:
	var bindings := {"move_forward":[KEY_W, KEY_UP], "move_back":[KEY_S, KEY_DOWN], "move_left":[KEY_A, KEY_LEFT], "move_right":[KEY_D, KEY_RIGHT], "interact":[KEY_E], "journal":[KEY_J], "cook_action":[KEY_SPACE]}
	for action in bindings:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		for key in bindings[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode = key
			InputMap.action_add_event(action, ev)
		InputMap.action_set_deadzone(action, 0.2)


func _build_world() -> void:
	_setup_input()
	var env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("101a28")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("b4b4c4")
	environment.ambient_light_energy = 0.75
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.environment = environment
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -25, 0)
	sun.light_color = Color("ffdbad")
	sun.light_energy = 0.5
	add_child(sun)
	_add_box("木地板", Vector3(0, -0.2, 0), Vector3(ROOM_W, 0.4, ROOM_D), Color("49362e"), true)
	_add_box("後牆", Vector3(0, 2.3, -6.5), Vector3(ROOM_W, 4.6, 0.35), Color("382a2a"), true)
	_add_box("左牆", Vector3(-9, 2.3, 0), Vector3(0.35, 4.6, ROOM_D), Color("34292b"), true)
	_add_box("右牆", Vector3(9, 2.3, 0), Vector3(0.35, 4.6, ROOM_D), Color("34292b"), true)
	_add_box("天花木樑", Vector3(0, 4.7, 0), Vector3(18, 0.25, 13), Color("2b2326"), false)
	# 暖色木桌、吧台和座椅
	_add_furniture("食堂吧台", Vector3(0, 0.65, -3.7), Vector3(8.5, 1.3, 1.0), WOOD)
	_add_furniture("廚房料理檯", Vector3(0, 0.8, -5.0), Vector3(7.5, 1.6, 0.8), Color("5a514a"))
	_add_furniture("客人桌", Vector3(-5.5, 0.55, -1.4), Vector3(2.5, 1.1, 1.5), WOOD)
	_add_furniture("客人椅", Vector3(-5.5, 0.25, 0.0), Vector3(1.3, 0.5, 0.8), Color("51372f"))
	_add_furniture("食材桌", Vector3(5.6, 0.45, -1.2), Vector3(2.6, 0.9, 1.5), Color("514035"))
	# 夜窗、窗外月亮與燈籠
	_add_box("夜窗", Vector3(0, 2.9, -6.25), Vector3(4.8, 2.0, 0.12), Color("162b48"), false)
	_add_sphere("月亮", Vector3(1.5, 3.45, -6.08), 0.35, Color("f3d9a0"))
	for i in range(5):
		_add_box("窗框", Vector3(-2.4 + i * 1.2, 2.9, -6.05), Vector3(0.06, 2.0, 0.08), Color("9a6945"), false)
	_add_box("窗框橫木", Vector3(0, 2.9, -6.04), Vector3(4.8, 0.08, 0.08), Color("9a6945"), false)
	_add_lamp(Vector3(-5.7, 3.7, -1.2))
	_add_lamp(Vector3(0, 3.8, -3.4))
	_add_lamp(Vector3(5.5, 3.5, -1.5))
	# 設備和桌面道具
	_add_prop("冰箱", Vector3(7.3, 1.2, -4.8), Vector3(1.2, 2.4, 1.4), Color("91a9a2"))
	_add_prop("砧板與刀具", Vector3(-2.1, 1.75, -5.0), Vector3(1.35, 0.12, 0.85), Color("d6b982"))
	_add_prop("平底鍋爐台", Vector3(0.0, 1.72, -5.0), Vector3(1.4, 0.16, 1.0), Color("2e3439"))
	_add_prop("湯鍋", Vector3(2.0, 1.78, -5.0), Vector3(1.05, 0.42, 0.9), Color("9a9da0"))
	_add_prop("烤箱", Vector3(4.1, 1.1, -4.95), Vector3(1.1, 1.2, 0.9), Color("575b60"))
	_add_prop("營養筆記", Vector3(-6.4, 1.15, -2.25), Vector3(0.72, 0.06, 0.55), Color("e8d7a9"))
	_add_prop("六大類圖表", Vector3(4.0, 2.5, -6.1), Vector3(1.8, 1.0, 0.06), Color("cfaa69"))
	food_visual_root = Node3D.new()
	food_visual_root.name = "本次料理食材模型"
	food_visual_root.position = Vector3(-1.7, 1.42, -3.5)
	add_child(food_visual_root)
	var dish_scene := load("res://assets/models/night_canteen_food.glb") as PackedScene
	if dish_scene:
		var dish := dish_scene.instantiate()
		dish.name = "Blender深夜餐盤模型"
		dish.position = Vector3(2.8, 1.0, -1.2)
		dish.scale = Vector3(0.52, 0.52, 0.52)
		add_child(dish)
	_add_character("客人", Vector3(-5.4, 0.0, -0.5), Color("465f78"))
	_add_character("老闆", Vector3(-2.8, 0.0, 3.4), Color("e8b86a"))
	_register("與客人交談", Vector3(-5.4, 0.8, -0.5), 1.7, "guest")
	_register("閱讀營養筆記", Vector3(-6.4, 1.3, -2.25), 1.5, "note")
	_register("查看六大類圖表", Vector3(4.0, 2.5, -5.7), 2.0, "chart")
	_register("查看冰箱食材", Vector3(7.0, 0.9, -4.6), 2.0, "fridge")
	_register("前往料理吧檯", Vector3(0.0, 1.7, -3.8), 1.9, "counter")
	_register("送餐給客人", Vector3(-5.5, 0.9, -1.6), 1.9, "serve")


func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Player"
	player.position = Vector3(0, 0.1, 4.3)
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.32
	capsule.height = 1.5
	var visual := MeshInstance3D.new()
	visual.mesh = capsule
	visual.position.y = 0.76
	visual.material_override = _mat(Color("d7a35b"))
	player.add_child(visual)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.24
	head_mesh.height = 0.48
	head.mesh = head_mesh
	head.position = Vector3(0, 1.55, 0)
	head.material_override = _mat(Color("e5bb8d"))
	player.add_child(head)
	var collider := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.32
	shape.height = 1.5
	collider.shape = shape
	collider.position.y = 0.76
	player.add_child(collider)
	add_child(player)
	camera = Camera3D.new()
	camera.position = player.position + Vector3(0, 4, 6.2)
	camera.current = true
	camera.fov = 56
	add_child(camera)
	camera.look_at(player.position + Vector3(0, 1, 0))


func _build_ui() -> void:
	hud = CanvasLayer.new()
	add_child(hud)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var ui_theme := Theme.new()
	if ResourceLoader.exists(FONT_PATH):
		ui_theme.default_font = load(FONT_PATH) as Font
		ui_theme.default_font_size = 16
	root.theme = ui_theme
	hud.add_child(root)
	var top := _panel(root, Rect2(22, 18, 450, 100), Color(0.08, 0.1, 0.12, 0.82))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	top.add_child(v)
	var title := _label("🌙  深夜食堂｜營養調查隊", 22, GOLD)
	v.add_child(title)
	status_label = _label("第一關｜拜訪客人，探索營養線索", 16, INK)
	v.add_child(status_label)
	var hint := _label("WASD／方向鍵移動　E 互動　J 任務日誌　Esc 返回", 14, Color("c4c8c9"))
	v.add_child(hint)
	audio_toggle = _button("🔊 食堂環境音：開", _toggle_audio)
	v.add_child(audio_toggle)
	var score_box := _panel(root, Rect2(22, 130, 200, 72), Color(0.08, 0.1, 0.12, 0.78))
	var sv := VBoxContainer.new()
	score_box.add_child(sv)
	sv.add_child(_label("本關得分", 13, Color("bec6c3")))
	var score := _label("第 1 關  %d 分　｜　第 2 關  %d 分" % [score1, score2], 16, TEAL)
	score.name = "ScoreLabel"
	sv.add_child(score)
	var controls := _panel(root, Rect2(22, -90, 340, 68), Color(0.08, 0.1, 0.12, 0.8))
	controls.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	controls.position = Vector2(22, -88)
	controls.add_child(_label("提示：探索物件有暖光標記；靠近後按 E", 15, GOLD))
	prompt_label = _label("", 21, INK)
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	prompt_label.position.y = -112
	root.add_child(prompt_label)
	toast_label = _label("", 18, GOLD)
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	toast_label.position.y = 140
	root.add_child(toast_label)
	journal_panel = _build_journal(root)
	journal_panel.hide()
	cook_panel = _build_cook_panel(root)
	cook_panel.hide()


func _build_journal(root: Control) -> PanelContainer:
	var p := _panel(root, Rect2(0, 0, 540, 380), Color(0.06, 0.09, 0.1, 0.96))
	p.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	p.add_child(box)
	box.add_child(_label("📖 老闆的營養調查日誌", 24, GOLD))
	var body := _label("", 17, INK)
	body.name = "JournalBody"
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size.y = 245
	box.add_child(body)
	var close := _button("收起日誌（J）", func(): journal_panel.hide())
	box.add_child(close)
	return p


func _build_cook_panel(root: Control) -> PanelContainer:
	var p := _panel(root, Rect2(0, 0, 1030, 650), Color(0.07, 0.09, 0.1, 0.97))
	p.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 8)
	p.add_child(outer)
	outer.add_child(_label("🍳 第二關｜深夜料理委託", 25, GOLD))
	outer.add_child(_label("客人運動後想補充修補身體所需的蛋白質，也需要適量主食與蔬菜。調整食材和份量，觀察即時營養分析。", 15, INK))
	var split := HBoxContainer.new()
	split.add_theme_constant_override("separation", 16)
	outer.add_child(split)
	var list := VBoxContainer.new()
	list.custom_minimum_size.x = 360
	split.add_child(list)
	list.add_child(_label("食材庫｜每 100 g 營養資料", 18, TEAL))
	for i in range(FOOD.size()):
		var row := HBoxContainer.new()
		var info: Dictionary = FOOD[i]
		var add := _button("＋ %s　P %.1f／F %.1f／C %.1f" % [info.name, info.p, info.f, info.c], func(): _add_food(i))
		add.custom_minimum_size = Vector2(350, 45)
		row.add_child(add)
		list.add_child(row)
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	split.add_child(right)
	right.add_child(_label("餐盤配置｜每次調整 50 g", 18, TEAL))
	var recipe_list := VBoxContainer.new()
	recipe_list.name = "RecipeList"
	recipe_list.custom_minimum_size.y = 205
	right.add_child(recipe_list)
	var macros := _label("", 18, INK)
	macros.name = "MacroLabel"
	macros.custom_minimum_size.y = 100
	right.add_child(macros)
	var action_row := HBoxContainer.new()
	right.add_child(action_row)
	action_row.add_child(_button("Space｜開始料理", _cook_meal))
	action_row.add_child(_button("完成並返回（Esc）", _exit_cook))
	outer.add_child(_label("教學公式：熱量（大卡）＝蛋白質 × 4 ＋ 脂質 × 9 ＋ 醣類 × 4。食材值按份量換算。", 14, Color("c2c7c5")))
	return p


func _add_food(index: int) -> void:
	var food: Dictionary = FOOD[index]
	var key: String = food.name
	recipe[key] = int(recipe.get(key, 0)) + 50
	cooked = false
	_update_recipe_ui()
	_show_toast("加入 %s 50 g；數值已即時更新" % key)


func _remove_food(food_name: String) -> void:
	var amount: int = int(recipe.get(food_name, 0)) - 50
	if amount <= 0:
		recipe.erase(food_name)
	else:
		recipe[food_name] = amount
	cooked = false
	_update_recipe_ui()


func _update_recipe_ui() -> void:
	var list := cook_panel.find_child("RecipeList", true, false) as VBoxContainer
	for child in list.get_children():
		list.remove_child(child)
		child.queue_free()
	for child in food_visual_root.get_children():
		food_visual_root.remove_child(child)
		child.queue_free()
	if recipe.is_empty():
		list.add_child(_label("尚未放入食材，從左側選擇。", 16, Color("c2c7c5")))
	var food_index := 0
	for name in recipe:
		var row := HBoxContainer.new()
		row.add_child(_label("%s　%d g" % [name, recipe[name]], 16, INK))
		row.add_child(_button("− 50 g", func(): _remove_food(name)))
		list.add_child(row)
		var data := _food_by_name(name)
		var token := MeshInstance3D.new()
		var token_mesh := SphereMesh.new()
		token_mesh.radius = 0.28
		token_mesh.height = 0.34
		token.mesh = token_mesh
		token.position = Vector3(float(food_index % 5) * 0.78, 0.10, -float(food_index / 5) * 0.72)
		token.scale = Vector3.ONE * clampf(0.7 + float(recipe[name]) / 300.0, 0.8, 1.6)
		token.material_override = _mat(data.color)
		food_visual_root.add_child(token)
		food_index += 1
	var c := 0.0; var p := 0.0; var f := 0.0
	for name in recipe:
		var entry: Dictionary = _food_by_name(name)
		var scale := float(recipe[name]) / 100.0
		c += entry.c * scale; p += entry.p * scale; f += entry.f * scale
	var kcal := int(round(c * 4.0 + p * 4.0 + f * 9.0))
	var macro_label := cook_panel.find_child("MacroLabel", true, false) as Label
	macro_label.text = "餐盤營養分析\n蛋白質  %.1f g      脂質  %.1f g      醣類  %.1f g\n估算熱量  %d 大卡　（P×4 + F×9 + C×4）" % [p, f, c, kcal]
	_save_progress()


func _food_by_name(name: String) -> Dictionary:
	for entry in FOOD:
		if entry.name == name: return entry
	return {"c":0.0,"p":0.0,"f":0.0}


func _cook_meal() -> void:
	if recipe.is_empty():
		_show_toast("先從冰箱選擇食材，再開始料理。")
		return
	cooked = true
	_play_sfx("pan_sizzle")
	_show_toast("滋——香氣升起！餐點完成，靠近客人桌按 E 送餐。")
	_exit_cook()


func _finish_cook() -> void:
	_cook_meal()


func _enter_cook() -> void:
	if not talked or not nutrient_found:
		_show_toast("先和客人交談並讀取營養筆記，確認需求再料理。")
		return
	mode = "cook"
	cook_panel.show()
	_update_recipe_ui()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	camera_goal = Vector3(0, 7.2, -3.8)
	camera_target = Vector3(deg_to_rad(-76), 0, 0)
	_show_toast("俯視料理模式：加入、移除食材；Space 翻炒完成。")


func _exit_cook() -> void:
	mode = "explore"
	cook_panel.hide()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_save_progress()


func _scan_interaction() -> void:
	var nearest: Dictionary = {}
	var nearest_distance := 999.0
	for item in interactables:
		var d: float = player.global_position.distance_to(item.pos)
		if d < item.range and d < nearest_distance:
			nearest = item
			nearest_distance = d
	active_interaction = nearest
	if nearest.is_empty():
		prompt_label.text = ""
	else:
		prompt_label.text = "按 E  %s" % nearest.name


func _interact() -> void:
	if active_interaction.is_empty(): return
	match active_interaction.kind:
		"guest":
			talked = true
			if level == 1:
				_show_toast("客人：運動後肌肉需要修補，想吃蛋白質充足、搭配主食與蔬菜的餐點。")
				if nutrient_found: _complete_level_one()
			else:
				_show_toast("客人：謝謝你！這份餐點讓我補充到需要的營養。")
			_update_hud()
		"note":
			nutrient_found = true
			_add_clue("營養筆記：蛋白質參與身體組織的生長與修補；醣類是重要能量來源；脂質也能提供能量。")
			_show_toast("筆記線索：蛋白質參與身體組織的生長與修補。已記入日誌。")
			if talked and level == 1: _complete_level_one()
		"chart":
			_add_clue("餐盤小抄：均衡搭配六大類食物，主食、豆魚蛋肉、蔬菜都要留意份量。")
			_show_toast("圖表線索已記入日誌：餐點要有主食、豆魚蛋肉與蔬菜。")
		"fridge":
			if level == 1:
				_show_toast("冰箱有白飯、雞胸、雞蛋、豆腐、花椰菜和地瓜。完成需求調查後再料理。")
			else:
				_enter_cook()
		"counter":
			_enter_cook()
		"serve":
			_serve_meal()
	_update_hud()
	_save_progress()


func _complete_level_one() -> void:
	if level != 1: return
	level = 2
	score1 = 100
	_add_clue("需求判讀完成：客人需要蛋白質來源，並搭配適量醣類和蔬菜。")
	_show_toast("第一關完成！取得「營養需求 KEY」；廚房料理委託已解鎖。")
	_update_hud()
	_save_progress()


func _serve_meal() -> void:
	if not cooked:
		_show_toast("餐點還沒完成，先到料理吧檯配置並料理。")
		return
	if served: return
	var c := 0.0; var p := 0.0; var f := 0.0
	for name in recipe:
		var d := _food_by_name(name); var scale := float(recipe[name]) / 100.0
		c += d.c * scale; p += d.p * scale; f += d.f * scale
	var balanced := recipe.has("雞胸肉") or recipe.has("雞蛋") or recipe.has("板豆腐")
	var has_veg := recipe.has("花椰菜")
	var has_carb := recipe.has("白飯") or recipe.has("地瓜")
	if not balanced or not has_veg or not has_carb:
		serve_errors += 1
		score2 = maxi(60, 100 - serve_errors * 10)
		var missing: Array[String] = []
		if not balanced: missing.append("蛋白質食材")
		if not has_carb: missing.append("主食")
		if not has_veg: missing.append("蔬菜")
		_show_toast("客人提醒：餐點還缺少「%s」，調整餐盤再送來吧。這次料理暫得 %d 分。" % ["、".join(missing), score2])
		_update_hud()
		_save_progress()
		return
	score2 = maxi(60, 100 - serve_errors * 10)
	served = true
	_play_sfx("service_bell")
	_show_toast("客人滿意地點頭！蛋白質 %.1f g、脂質 %.1f g、醣類 %.1f g。料理得分 %d。按 J 查看進步成果。" % [p, f, c, score2])
	_update_hud()
	_save_progress()


func _add_clue(text: String) -> void:
	if not clues.has(text): clues.append(text)
	_update_journal()


func _update_journal() -> void:
	var body := journal_panel.find_child("JournalBody", true, false) as Label
	var lines := ["任務：和客人交談、閱讀線索，再完成營養合宜的餐點。", "\n進度：第 1 關 %s　｜　第 2 關 %s" % ["完成" if score1 > 0 else "進行中", "完成" if served else "進行中"], "\n線索："]
	for clue in clues: lines.append("• " + clue)
	if served:
		lines.append("\n🌱 進步成果：需求判讀得 %d 分；餐點設計得 %d 分。" % [score1, score2])
		lines.append("你從認識營養素功能，進步到依份量配置食材並估算熱量。")
	body.text = "\n".join(lines)
	if mode == "cook":
		_update_recipe_ui()


func _update_hud() -> void:
	if not is_instance_valid(status_label): return
	status_label.text = ("第一關｜找客人並蒐集營養線索" if level == 1 else "第二關｜選食材、料理並送餐") + "　線索 %d" % clues.size()
	var score_label := hud.find_child("ScoreLabel", true, false) as Label
	if score_label: score_label.text = "第 1 關  %d 分　｜　第 2 關  %d 分" % [score1, score2]
	_update_journal()


func _save_progress() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("progress", "level", level)
	cfg.set_value("progress", "score1", score1)
	cfg.set_value("progress", "score2", score2)
	cfg.set_value("progress", "clues", clues)
	cfg.set_value("progress", "talked", talked)
	cfg.set_value("progress", "nutrient_found", nutrient_found)
	cfg.set_value("progress", "recipe", recipe)
	cfg.set_value("progress", "cooked", cooked)
	cfg.set_value("progress", "served", served)
	cfg.set_value("progress", "serve_errors", serve_errors)
	cfg.save(SAVE_PATH)


func _build_audio() -> void:
	ambient_player = AudioStreamPlayer.new()
	ambient_player.name = "食堂夜間環境音"
	var ambience := load("res://assets/audio/night_ambience.wav") as AudioStreamWAV
	if ambience:
		ambience.loop_mode = AudioStreamWAV.LOOP_FORWARD
		ambience.loop_end = 396900
		ambient_player.stream = ambience
		ambient_player.volume_db = -23.0
		add_child(ambient_player)
		ambient_player.play()
	sfx_player = AudioStreamPlayer.new()
	sfx_player.name = "互動音效"
	sfx_player.volume_db = -4.0
	add_child(sfx_player)


func _play_sfx(file_name: String) -> void:
	if not audio_enabled or not is_instance_valid(sfx_player): return
	sfx_player.stream = load("res://assets/audio/%s.wav" % file_name) as AudioStreamWAV
	sfx_player.play()


func _toggle_audio() -> void:
	audio_enabled = not audio_enabled
	if audio_enabled:
		ambient_player.play()
		audio_toggle.text = "🔊 食堂環境音：開"
	else:
		ambient_player.stop()
		sfx_player.stop()
		audio_toggle.text = "🔇 食堂環境音：關"


func _load_progress() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK: return
	level = int(cfg.get_value("progress", "level", 1))
	score1 = int(cfg.get_value("progress", "score1", 0))
	score2 = int(cfg.get_value("progress", "score2", 0))
	clues = cfg.get_value("progress", "clues", [])
	talked = bool(cfg.get_value("progress", "talked", false))
	nutrient_found = bool(cfg.get_value("progress", "nutrient_found", false))
	recipe = cfg.get_value("progress", "recipe", {})
	cooked = bool(cfg.get_value("progress", "cooked", false))
	served = bool(cfg.get_value("progress", "served", false))
	serve_errors = int(cfg.get_value("progress", "serve_errors", 0))


func _panel(parent: Control, rect: Rect2, color: Color) -> PanelContainer:
	var p := PanelContainer.new()
	p.position = rect.position; p.size = rect.size
	var style := StyleBoxFlat.new()
	style.bg_color = color; style.set_corner_radius_all(16); style.set_border_width_all(1); style.border_color = Color("80664d")
	p.add_theme_stylebox_override("panel", style)
	parent.add_child(p)
	return p


func _label(text: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text; label.add_theme_font_size_override("font_size", size); label.add_theme_color_override("font_color", color)
	label.add_theme_constant_override("outline_size", 1); label.add_theme_color_override("font_outline_color", Color("201914"))
	return label


func _button(text: String, callback: Callable) -> Button:
	var b := Button.new(); b.text = text; b.custom_minimum_size.y = 38
	b.add_theme_font_size_override("font_size", 14)
	var style := StyleBoxFlat.new(); style.bg_color = Color("24363a"); style.set_corner_radius_all(8); style.set_border_width_all(1); style.border_color = Color("59786c")
	b.add_theme_stylebox_override("normal", style)
	var hover := style.duplicate(); hover.bg_color = Color("365047"); b.add_theme_stylebox_override("hover", hover)
	b.pressed.connect(callback)
	return b


func _mat(color: Color, roughness := 0.82) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.albedo_color = color; m.roughness = roughness; return m


func _add_box(label: String, pos: Vector3, size: Vector3, color: Color, collider: bool) -> Node3D:
	var body := StaticBody3D.new() if collider else Node3D.new()
	body.name = label; body.position = pos
	var mesh := MeshInstance3D.new(); var box := BoxMesh.new(); box.size = size; mesh.mesh = box; mesh.material_override = _mat(color); body.add_child(mesh)
	if collider:
		var shape := CollisionShape3D.new(); var box_shape := BoxShape3D.new(); box_shape.size = size; shape.shape = box_shape; body.add_child(shape)
	add_child(body); return body


func _add_furniture(label: String, pos: Vector3, size: Vector3, color: Color) -> void:
	_add_box(label, pos, size, color, true)


func _add_prop(label: String, pos: Vector3, size: Vector3, color: Color) -> void:
	_add_box(label, pos, size, color, false)
	_add_sphere("互動暖光", pos + Vector3(0, size.y * 0.5 + 0.18, 0), 0.10, GOLD)


func _add_sphere(label: String, pos: Vector3, radius: float, color: Color) -> void:
	var node := MeshInstance3D.new(); node.name = label; node.position = pos
	var mesh := SphereMesh.new(); mesh.radius = radius; mesh.height = radius * 2; node.mesh = mesh; node.material_override = _mat(color)
	add_child(node)


func _add_character(label: String, pos: Vector3, color: Color) -> void:
	var body := MeshInstance3D.new(); body.name = label; body.position = pos + Vector3(0, 0.75, 0)
	var mesh := CapsuleMesh.new(); mesh.radius = 0.34; mesh.height = 1.5; body.mesh = mesh; body.material_override = _mat(color); add_child(body)
	_add_sphere(label + "頭部", pos + Vector3(0, 1.62, 0), 0.24, Color("e4b88a"))


func _add_lamp(pos: Vector3) -> void:
	var light := OmniLight3D.new(); light.position = pos; light.light_color = Color("ffbd71"); light.light_energy = 2.0; light.omni_range = 7.0; add_child(light)
	_add_sphere("燈籠", pos, 0.20, Color("ffb44f"))


func _register(label: String, pos: Vector3, range: float, kind: String) -> void:
	interactables.append({"name":label, "pos":pos, "range":range, "kind":kind})


func _show_toast(text: String) -> void:
	toast_label.text = text; toast_label.show(); message_timer = 5.5
