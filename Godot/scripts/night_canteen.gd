extends Node3D
## 深夜食堂：探索、營養線索與實際餐點配置

const SAVE_PATH := "user://night_canteen_progress.cfg"
const FONT_PATH := "res://assets/fonts/NotoSansTC-VF.ttf"
const FOOD := [
	{"name":"白飯", "emoji":"🍚", "c":28.4, "p":2.7, "f":0.3, "color":Color("f3ead5"), "group":"carb"},
	{"name":"雞胸肉", "emoji":"🍗", "c":0.0, "p":23.3, "f":2.1, "color":Color("e7b982"), "group":"protein"},
	{"name":"雞蛋", "emoji":"🥚", "c":1.6, "p":12.7, "f":8.9, "color":Color("f2d271"), "group":"protein"},
	{"name":"板豆腐", "emoji":"⬜", "c":1.9, "p":9.6, "f":5.5, "color":Color("f6f1dc"), "group":"protein"},
	{"name":"花椰菜", "emoji":"🥦", "c":6.5, "p":3.4, "f":0.4, "color":Color("78a96b"), "group":"veg"},
	{"name":"地瓜", "emoji":"🍠", "c":27.8, "p":1.3, "f":0.2, "color":Color("ca8865"), "group":"carb"},
	{"name":"鮭魚", "emoji":"🐟", "c":0.0, "p":20.2, "f":14.9, "color":Color("f18a72"), "group":"protein", "cost":42, "new":true},
	{"name":"香菇", "emoji":"🍄", "c":4.9, "p":2.4, "f":0.1, "color":Color("a87754"), "group":"veg", "cost":24, "new":true},
]
const CUSTOMERS := [
	{"name":"阿凱", "shirt":Color("397fa6"), "pos":Vector3(-5.4, 0.0, -0.5), "request":"運動後想補充蛋白質，配一點主食和蔬菜。", "needs":["protein", "carb", "veg"], "target":{"白飯":100,"雞胸肉":100,"花椰菜":50}, "pay":70},
	{"name":"小芸", "shirt":Color("ce6f72"), "pos":Vector3(5.5, 0.0, 2.8), "request":"想吃豆蛋類蛋白質，還想搭配一份蔬菜。", "needs":["protein", "veg"], "target":{"雞蛋":100,"板豆腐":50,"花椰菜":100}, "pay":62},
	{"name":"阿哲", "shirt":Color("806bc0"), "pos":Vector3(-2.4, 0.0, 4.05), "request":"今天想吃植物系主食和蔬菜，試試不同搭配。", "needs":["carb", "veg"], "target":{"地瓜":100,"白飯":50,"花椰菜":100}, "pay":58},
	{"name":"奶奶", "shirt":Color("d49349"), "pos":Vector3(5.3, 0.0, 5.05), "request":"幫我準備有主食和豆蛋白質的暖心餐點。", "needs":["protein", "carb"], "target":{"白飯":100,"板豆腐":100,"雞蛋":50}, "pay":66},
]
const ROOM_W := 18.0
const ROOM_D := 13.0
const WOOD := Color("684332")
const INK := Color("fff4df")
const GOLD := Color("f2bd6b")
const TEAL := Color("7bd6c5")
const MINT := Color("67b9a8")
const CREAM := Color("f1d99d")

var player: CharacterBody3D
var player_visual: Node3D
var camera: Camera3D
var hud: CanvasLayer
var prompt_label: Label
var status_label: Label
var journal_panel: PanelContainer
var journal_page := 0
var cook_panel: PanelContainer
var market_panel: PanelContainer
var toast_label: Label
var guide_label: Label
var progress_label: Label
var food_visual_root: Node3D
var waypoint_marker: Node3D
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
var restaurant_cash := 180
var ingredient_stock: Dictionary = {}
var served_customers := 0
var order_scores: Array[int] = []
var order_taken := false
var equipment_condition := 100
var active_event := ""
var event_label := ""
var event_pos := Vector3.ZERO
var event_sign: Label3D
var event_visual: Node3D
var event_step := 0
var event_bag: Array[String] = []
var completed_events := 0
var shift_elapsed := 0.0
var customer_nodes: Array[Node3D] = []


func _ready() -> void:
	_load_progress()
	_build_world()
	_build_audio()
	_build_player()
	_build_ui()
	_update_hud()
	_save_progress()


func _process(delta: float) -> void:
	if message_timer > 0.0:
		message_timer -= delta
		if message_timer <= 0.0:
			toast_label.hide()
	if mode == "cook":
		camera.position = camera.position.lerp(camera_goal, 1.0 - exp(-delta * 2.8))
		camera.quaternion = camera.quaternion.slerp(Basis.from_euler(camera_target).get_rotation_quaternion(), 1.0 - exp(-delta * 2.8))
		camera.size = lerpf(camera.size, camera_zoom_goal, 1.0 - exp(-delta * 2.8))
	else:
		if is_instance_valid(player_visual):
			var moving := Vector2(player.velocity.x, player.velocity.z).length() > 0.2
			var bob := sin(float(Time.get_ticks_msec()) * (0.018 if moving else 0.006)) * (0.045 if moving else 0.012)
			player_visual.position.y = lerpf(player_visual.position.y, bob, 1.0 - exp(-delta * 12.0))
		for i in range(customer_nodes.size()):
			customer_nodes[i].position.y = sin(float(Time.get_ticks_msec()) * 0.0015 + float(i) * 1.7) * 0.018
		var desired := player.global_position + Vector3(8.0, 13.0, 9.0)
		camera.global_position = camera.global_position.lerp(desired, 1.0 - exp(-delta * 5.0))
		var look_direction := (player.global_position + Vector3(0, 1.0, 0) - camera.global_position).normalized()
		camera.quaternion = camera.quaternion.slerp(Basis.looking_at(look_direction, Vector3.UP).get_rotation_quaternion(), 1.0 - exp(-delta * 5.0))
		camera.size = lerpf(camera.size, camera_zoom_goal, 1.0 - exp(-delta * 5.0))
		_update_waypoint(delta)
		if not (is_instance_valid(journal_panel) and journal_panel.visible) and not (is_instance_valid(market_panel) and market_panel.visible):
			_scan_interaction()
			if level >= 2 and not served:
				shift_elapsed += delta
				if shift_elapsed > 92.0 and active_event.is_empty() and served_customers == 0:
					_trigger_event()


func _physics_process(_delta: float) -> void:
	if mode != "explore" or (is_instance_valid(market_panel) and market_panel.visible):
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
	if is_instance_valid(market_panel) and market_panel.visible:
		if event.is_action_pressed("ui_cancel"):
			market_panel.hide()
		return
	if event.is_action_pressed("interact") and mode == "explore":
		_interact()
	elif event.is_action_pressed("journal"):
		journal_panel.visible = not journal_panel.visible
	elif event.is_action_pressed("ui_cancel"):
		if mode == "cook":
			_exit_cook()
		elif market_panel.visible:
			market_panel.hide()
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
	environment.background_color = Color("9b613f")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("fff0dc")
	environment.ambient_light_energy = 1.15
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.environment = environment
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -25, 0)
	sun.light_color = Color("ffe1b5")
	sun.light_energy = 1.15
	add_child(sun)
	_add_box("溫暖木地板", Vector3(0, -0.2, 0), Vector3(ROOM_W, 0.4, ROOM_D), Color("79513b"), true)
	_add_box("後方陶磚牆", Vector3(0, 2.3, -6.5), Vector3(ROOM_W, 4.6, 0.35), Color("b85f35"), true)
	_add_box("左側陶磚牆", Vector3(-9, 2.3, 0), Vector3(0.35, 4.6, ROOM_D), Color("a95232"), true)
	_add_box("右側陶磚牆", Vector3(9, 2.3, 0), Vector3(0.35, 4.6, ROOM_D), Color("a95232"), true)
	_add_kitchen_tiles()
	_add_box("食堂外夜間街道", Vector3(0, -0.015, 8.3), Vector3(22, 0.08, 4.0), Color("4a514e"), false)
	_add_box("街道中央黃線", Vector3(0, 0.035, 8.3), Vector3(20, 0.025, 0.075), Color("f4c44f"), false)
	_add_box("食堂門前人行道", Vector3(0, 0.02, 6.55), Vector3(18, 0.08, 0.45), Color("d6b07a"), false)
	_add_tree(Vector3(-9.3, 0.0, 8.1))
	_add_tree(Vector3(9.3, 0.0, 8.1))
	# 明亮薄荷色廚房檯面與胡桃木用餐區
	# 木質食堂吧台分成左右兩段，中間留出寬敞通道，玩家可直接走進廚房。
	for side in [-1.0, 1.0]:
		var counter_x: float = side * 3.25
		_add_furniture("木吧台分段", Vector3(counter_x, 0.65, -2.8), Vector3(4.8, 1.3, 1.0), Color("59351f"))
		_add_box("吧台拋光胡桃木檯面", Vector3(counter_x, 1.34, -2.8), Vector3(4.9, 0.12, 1.08), Color("8b512e"), false)
		_add_box("吧台金屬包邊", Vector3(counter_x, 1.41, -2.8), Vector3(4.9, 0.025, 1.08), Color("d49b53"), false)
	# 料理工作區左右展開，中央保留從入口到備餐台的直通走道。
	for side in [-1.0, 1.0]:
		var prep_x: float = side * 3.45
		_add_furniture("加寬不鏽鋼備餐檯", Vector3(prep_x, 0.8, -5.2), Vector3(5.5, 1.6, 0.9), Color("7f6654"))
		_add_box("不鏽鋼檯面", Vector3(prep_x, 1.62, -5.2), Vector3(5.56, 0.12, 0.96), Color("aeb9b5"), false)
		_add_box("厚實木檯面飾條", Vector3(prep_x, 1.68, -5.2), Vector3(5.58, 0.06, 1.0), Color("85502e"), false)
	_add_dining_table("靠窗木桌", Vector3(-5.5, 0, -1.4), Vector2(2.5, 1.5), WOOD)
	_add_box("客桌暖色桌巾", Vector3(-5.5, 1.12, -1.4), Vector3(2.35, 0.08, 1.38), Color("d87d52"), false)
	_add_furniture("客人椅", Vector3(-5.5, 0.25, 0.0), Vector3(1.3, 0.5, 0.8), Color("a85b39"))
	_add_dining_table("窗邊圓桌", Vector3(5.5, 0, 1.7), Vector2(1.9, 1.6), Color("79513b"))
	_add_box("窗邊薄荷桌巾", Vector3(5.5, 1.12, 1.7), Vector3(1.82, 0.08, 1.52), Color("b4d5a3"), false)
	_add_dining_table("角落圓桌", Vector3(-2.4, 0, 3.0), Vector2(1.9, 1.6), Color("79513b"))
	_add_box("角落金黃桌巾", Vector3(-2.4, 1.12, 3.0), Vector3(1.82, 0.08, 1.52), Color("e7b96b"), false)
	_add_dining_table("門邊長桌", Vector3(5.3, 0, 4.0), Vector2(2.0, 1.5), Color("79513b"))
	_add_box("門邊藍綠桌巾", Vector3(5.3, 1.12, 4.0), Vector3(1.92, 0.08, 1.42), Color("72b9ab"), false)
	_add_furniture("薄荷色客椅", Vector3(5.5, 0.28, 3.75), Vector3(0.9, 0.56, 0.62), Color("56978a"))
	_add_furniture("金色客椅", Vector3(-2.4, 0.28, 4.75), Vector3(0.9, 0.56, 0.62), Color("b77b41"))
	_add_box("入口暖色地毯", Vector3(0, 0.035, 4.65), Vector3(3.5, 0.06, 1.3), Color("9b5842"), false)
	_add_furniture("食材桌", Vector3(5.6, 0.45, -1.2), Vector3(2.6, 0.9, 1.5), Color("8c593b"))
	_add_box("冰藍食材桌面", Vector3(5.6, 0.94, -1.2), Vector3(2.65, 0.1, 1.55), Color("8dc8b7"), false)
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
	_add_prop("冰箱", Vector3(7.3, 1.2, -4.8), Vector3(1.2, 2.4, 1.4), Color("9acfc2"))
	_add_box("冰箱門", Vector3(7.3, 1.2, -4.06), Vector3(1.06, 2.24, 0.08), Color("b5ddd0"), false)
	_add_box("冰箱把手", Vector3(7.67, 1.2, -3.98), Vector3(0.06, 0.52, 0.08), Color("567b72"), false)
	_add_prop("木砧板與菜刀", Vector3(-3.8, 1.76, -5.15), Vector3(1.3, 0.10, 0.68), Color("d6b982"))
	_add_prop("備料陶碗", Vector3(-2.5, 1.78, -5.15), Vector3(0.54, 0.22, 0.54), Color("eee0c2"))
	_add_prop("不鏽鋼洗滌槽", Vector3(3.2, 1.78, -5.16), Vector3(1.2, 0.14, 0.65), Color("687c7c"))
	_add_prop("烤箱", Vector3(5.15, 1.12, -5.15), Vector3(0.9, 1.16, 0.78), Color("454b4a"))
	_add_prop("營養筆記", Vector3(-6.4, 1.15, -2.25), Vector3(0.72, 0.06, 0.55), Color("e8d7a9"))
	_add_prop("六大類圖表", Vector3(4.0, 2.5, -6.1), Vector3(1.8, 1.0, 0.06), Color("cfaa69"))
	_add_prop("收銀台與採購簿", Vector3(6.4, 0.8, -0.5), Vector3(1.15, 1.6, 0.85), Color("ad6740"))
	_add_box("收銀台薄荷檯面", Vector3(6.4, 1.62, -0.5), Vector3(1.2, 0.12, 0.9), MINT, false)
	_add_sphere("收銀鈴", Vector3(6.4, 1.76, -0.5), 0.13, GOLD)
	for burner_x in [-4.7, -2.7, 2.7, 4.4]:
		_add_cylinder("鑄鐵爐架", Vector3(burner_x, 1.71, -5.18), 0.34, 0.05, Color("36383c"))
		_add_cylinder("爐心銅環", Vector3(burner_x, 1.745, -5.18), 0.17, 0.035, Color("e27e46"))
	# 老店木櫃、掛鍋架與白磁磚，呼應參考照片的溫暖老派廚房。
	_add_box("後牆白磁磚底色", Vector3(0, 2.35, -6.28), Vector3(12.6, 2.75, 0.08), Color("d8ceb8"), false)
	for side in [-1.0, 1.0]:
		var cabinet_x: float = side * 3.65
		_add_box("老檜木吊櫃", Vector3(cabinet_x, 3.58, -6.02), Vector3(4.65, 1.0, 0.55), Color("69432b"), false)
		_add_box("吊櫃門板", Vector3(cabinet_x, 3.60, -5.72), Vector3(4.43, 0.82, 0.035), Color("8c5b39"), false)
		_add_box("吊櫃黃銅拉手", Vector3(cabinet_x, 3.56, -5.68), Vector3(0.18, 0.055, 0.045), Color("d3a456"), false)
	_add_box("復古掛鍋木架", Vector3(0, 3.42, -5.96), Vector3(3.0, 0.12, 0.18), Color("69432b"), false)
	for hook_x in [-1.15, -0.58, 0.0, 0.58, 1.15]:
		_add_box("鍋具掛鉤", Vector3(hook_x, 3.17, -5.96), Vector3(0.045, 0.42, 0.045), Color("c3b9a4"), false)
	for pot_x in [-1.15, -0.58, 0.0, 0.58, 1.15]:
		_add_cylinder("吊掛銅鍋", Vector3(pot_x, 2.92, -5.96), 0.19, 0.12, Color("9a7960"))
	_add_box("抽油煙機", Vector3(0, 2.58, -5.67), Vector3(2.7, 0.34, 0.8), Color("697d7a"), false)
	_add_box("廚房入口木招牌", Vector3(0, 2.65, -2.1), Vector3(2.5, 0.42, 0.08), Color("68432d"), false)
	food_visual_root = Node3D.new()
	food_visual_root.name = "本次料理食材模型"
	food_visual_root.position = Vector3(-1.7, 1.78, -3.5)
	add_child(food_visual_root)
	var dish_scene := load("res://assets/models/night_canteen_food.glb") as PackedScene
	if dish_scene:
		var dish := dish_scene.instantiate()
		dish.name = "Blender深夜餐盤模型"
		dish.position = Vector3(2.8, 1.0, -1.2)
		dish.scale = Vector3(0.52, 0.52, 0.52)
		add_child(dish)
	customer_nodes.append(_add_character(CUSTOMERS[0].name, CUSTOMERS[0].pos, CUSTOMERS[0].shirt, false))
	for i in range(1, CUSTOMERS.size()):
		var customer: Dictionary = CUSTOMERS[i]
		customer_nodes.append(_add_character(customer.name, customer.pos, customer.shirt, false))
	_register("與客人交談", Vector3(-5.4, 0.8, -0.5), 1.7, "guest")
	for i in range(1, CUSTOMERS.size()):
		var customer: Dictionary = CUSTOMERS[i]
		var guest_contact: Dictionary = {"name":"與%s交談" % customer.name, "pos":customer.pos + Vector3(0, 0.8, 0), "range":1.8, "kind":"customer", "customer_index":i}
		interactables.append(guest_contact)
	_register("閱讀營養筆記", Vector3(-6.4, 1.3, -2.25), 1.5, "note")
	_register("查看六大類圖表", Vector3(4.0, 2.5, -5.7), 2.0, "chart")
	_register("查看冰箱食材", Vector3(7.0, 0.9, -4.6), 2.0, "fridge")
	_register("穿過中央入口前往料理區", Vector3(0.0, 1.7, -2.8), 2.0, "counter")
	interactables.append({"name":"送餐給阿凱", "pos":CUSTOMERS[0].pos + Vector3(0, 0.8, 0.65), "range":1.9, "kind":"serve", "customer_index":0})
	for i in range(1, CUSTOMERS.size()):
		var customer: Dictionary = CUSTOMERS[i]
		var serve_contact: Dictionary = {"name":"送餐給%s" % customer.name, "pos":customer.pos + Vector3(0, 0.8, 0.65), "range":1.9, "kind":"serve", "customer_index":i}
		interactables.append(serve_contact)
	_register("查看採購與設備維修", Vector3(6.3, 1.0, -0.5), 1.8, "register")
	_build_waypoint_marker()
	if not active_event.is_empty():
		interactables.append({"name":"⚡ 處理突發狀況", "pos":event_pos, "range":2.0, "kind":"event"})
		_add_event_marker()


func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Player"
	player.position = Vector3(0, 0.1, 4.3)
	player_visual = Node3D.new()
	player_visual.name = "角色細節模型"
	player.add_child(player_visual)
	_build_chibi_visual(player_visual, "老闆", Color("e88443"), true)
	var collider := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.32
	shape.height = 1.5
	collider.shape = shape
	collider.position.y = 0.76
	player.add_child(collider)
	add_child(player)
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 17.0
	camera_zoom_goal = 17.0
	camera.position = player.position + Vector3(8, 13, 9)
	camera.current = true
	add_child(camera)
	camera.look_at(player.position + Vector3(0, 1, 0), Vector3.UP)


func _build_ui() -> void:
	hud = CanvasLayer.new()
	add_child(hud)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var ui_theme := Theme.new()
	if ResourceLoader.exists(FONT_PATH):
		var base_font := load(FONT_PATH) as Font
		var bold_font := FontVariation.new()
		bold_font.base_font = base_font
		bold_font.variation_embolden = 0.45
		ui_theme.default_font = bold_font
		ui_theme.default_font_size = 18
	root.theme = ui_theme
	hud.add_child(root)
	var top := _panel(root, Rect2(18, 18, 590, 218), Color(0.08, 0.1, 0.12, 0.94))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 5)
	top.add_child(v)
	var title := _label("🌙  深夜食堂｜營養調查隊", 28, GOLD)
	v.add_child(title)
	status_label = _label("第一關｜拜訪客人，探索營養線索", 20, INK)
	v.add_child(status_label)
	guide_label = _label("下一步：找到客人，靠近後按 E 交談。", 20, Color("fff5dc"))
	guide_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	guide_label.custom_minimum_size.y = 50
	v.add_child(guide_label)
	progress_label = _label("任務清單　□ 客人需求　□ 營養筆記", 16, TEAL)
	v.add_child(progress_label)
	audio_toggle = _button("🔊 食堂環境音：開", _toggle_audio)
	audio_toggle.custom_minimum_size.y = 42
	v.add_child(audio_toggle)
	var score_box := _panel(root, Rect2(0, 0, 350, 110), Color(0.08, 0.1, 0.12, 0.94))
	score_box.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	score_box.offset_left = -370
	score_box.offset_top = 18
	score_box.offset_right = -18
	score_box.offset_bottom = 218
	var sv := VBoxContainer.new()
	sv.add_theme_constant_override("separation", 6)
	score_box.add_child(sv)
	sv.add_child(_label("🏅 關卡成績", 19, GOLD))
	var score := _label("營業金　$%d\n調查關　%d 分\n訂單 1　—　訂單 2　—\n訂單 3　—　訂單 4　—" % [restaurant_cash, score1], 16, TEAL)
	score.name = "ScoreLabel"
	sv.add_child(score)
	var controls := _panel(root, Rect2(18, -106, 500, 88), Color(0.08, 0.1, 0.12, 0.94))
	controls.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	controls.position = Vector2(18, -106)
	controls.add_child(_label("WASD／方向鍵 移動　 E 互動　 J 任務日誌\nSpace 開始料理　 Esc 返回　｜　跟著金色標記走", 16, Color("fff0d4")))
	prompt_label = _label("", 23, Color("fff8e7"))
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	prompt_label.position.y = -152
	root.add_child(prompt_label)
	toast_label = _label("", 21, Color("fff4dd"))
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	toast_label.position.y = 250
	root.add_child(toast_label)
	journal_panel = _build_journal(root)
	journal_panel.hide()
	cook_panel = _build_cook_panel(root)
	cook_panel.hide()
	market_panel = _build_market_panel(root)
	market_panel.hide()


func _build_journal(root: Control) -> PanelContainer:
	var p := _panel(root, Rect2(0, 0, 780, 590), Color(0.06, 0.09, 0.1, 0.98))
	_center_panel(p)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	p.add_child(box)
	box.add_child(_label("📖 老闆的營養調查日誌", 24, GOLD))
	var body := _label("", 17, INK)
	body.name = "JournalBody"
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.custom_minimum_size.y = 435
	box.add_child(body)
	var nav := HBoxContainer.new()
	box.add_child(nav)
	var prev := _button("◀ 上一頁", func(): _turn_journal_page(-1))
	prev.name = "JournalPrev"
	nav.add_child(prev)
	var page_label := _label("第 1 / 4 頁", 16, GOLD)
	page_label.name = "JournalPageLabel"
	page_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nav.add_child(page_label)
	var next := _button("下一頁 ▶", func(): _turn_journal_page(1))
	next.name = "JournalNext"
	nav.add_child(next)
	var close := _button("收起日誌（J）", func(): journal_panel.hide())
	box.add_child(close)
	return p


func _build_cook_panel(root: Control) -> PanelContainer:
	var p := _panel(root, Rect2(0, 0, 1030, 650), Color(0.07, 0.09, 0.1, 0.97))
	_center_panel(p)
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 8)
	p.add_child(outer)
	outer.add_child(_label("🍳 第二關｜深夜料理委託", 25, GOLD))
	var order_goal := _label("", 17, Color("fff0d4"))
	order_goal.name = "OrderTargetLabel"
	order_goal.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	order_goal.custom_minimum_size.y = 72
	outer.add_child(order_goal)
	var split := HBoxContainer.new()
	split.add_theme_constant_override("separation", 16)
	outer.add_child(split)
	var list := VBoxContainer.new()
	list.custom_minimum_size.x = 360
	split.add_child(list)
	list.add_child(_label("冷藏櫃｜照任務單取料（P蛋白／F脂質／C醣類；每 100 g）", 15, TEAL))
	for i in range(FOOD.size()):
		var row := HBoxContainer.new()
		var info: Dictionary = FOOD[i]
		var stock := int(ingredient_stock.get(info.name, 0))
		var target_amount := int(_current_order_target().get(info.name, 0))
		var selected_amount := int(recipe.get(info.name, 0))
		var in_order := target_amount > 0
		var add := _button("＋ %s　目標 %d g｜已取 %d g\nP %.1f／F %.1f／C %.1f　庫存 %d g" % [info.name, target_amount, selected_amount, info.p, info.f, info.c, stock] if in_order else "%s　不在本單任務內" % info.name, func(): _add_food(i))
		add.name = "FoodButton%d" % i
		add.custom_minimum_size = Vector2(350, 54)
		add.disabled = stock < 50 or not in_order or selected_amount >= target_amount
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
	var science := _label("學科補給：醣類與蛋白質每克約 4 大卡；脂質每克約 9 大卡。水、維生素、礦物質不直接供能，但對身體運作很重要。", 14, Color("c2c7c5"))
	science.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	outer.add_child(science)
	return p


func _build_market_panel(root: Control) -> PanelContainer:
	var p := _panel(root, Rect2(0, 0, 700, 660), Color(0.07, 0.09, 0.1, 0.98))
	_center_panel(p)
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 8)
	p.add_child(outer)
	outer.add_child(_label("🧾 食堂收銀台｜採購與修繕", 26, GOLD))
	var account := _label("", 18, TEAL)
	account.name = "MarketAccount"
	outer.add_child(account)
	outer.add_child(_label("把服務客人的營業金用於修理爐台，或進貨解鎖新食材。", 15, INK))
	var repair := _button("", _repair_equipment)
	repair.name = "RepairButton"
	outer.add_child(repair)
	outer.add_child(_label("今日進貨單｜每次補貨 200 g。新食材首次採購會解鎖。", 16, CREAM))
	var list := VBoxContainer.new()
	list.name = "MarketList"
	list.add_theme_constant_override("separation", 3)
	outer.add_child(list)
	for i in range(FOOD.size()):
		var button := _button("", _buy_ingredient.bind(i))
		button.name = "MarketFood%d" % i
		button.custom_minimum_size.y = 38
		list.add_child(button)
	outer.add_child(_button("收起採購單（Esc）", func(): market_panel.hide()))
	return p


func _update_market_ui() -> void:
	if not is_instance_valid(market_panel): return
	var account := market_panel.find_child("MarketAccount", true, false) as Label
	account.text = "可用營業金　$%d　　設備狀況　%d%%　　已服務 %d / %d" % [restaurant_cash, equipment_condition, served_customers, CUSTOMERS.size()]
	var repair := market_panel.find_child("RepairButton", true, false) as Button
	repair.text = "🔧 維修爐台與抽風設備　$55　（目前狀況 %d%%）" % equipment_condition
	repair.disabled = equipment_condition >= 95 or restaurant_cash < 55
	for i in range(FOOD.size()):
		var item: Dictionary = FOOD[i]
		var button := market_panel.find_child("MarketFood%d" % i, true, false) as Button
		var stock := int(ingredient_stock.get(item.name, 0))
		var price := int(item.get("cost", 38)) if bool(item.get("new", false)) else 20
		var suffix := "（首次解鎖）" if bool(item.get("new", false)) and stock == 0 else ""
		button.text = "%s %s　庫存 %d g　｜進貨 200 g　$%d %s" % [item.emoji, item.name, stock, price, suffix]
		button.disabled = restaurant_cash < price


func _open_market() -> void:
	_update_market_ui()
	market_panel.show()
	_show_toast("採購小提醒：服務客人可以賺取營業金；修爐台能提升料理品質，進貨可補足食材。")


func _repair_equipment() -> void:
	if equipment_condition >= 95 or restaurant_cash < 55: return
	restaurant_cash -= 55
	equipment_condition = 100
	_update_market_ui()
	_update_hud()
	_save_progress()
	_show_toast("設備修繕完成！爐台恢復 100%，接下來的料理可取得完整品質分。")


func _buy_ingredient(index: int) -> void:
	var item: Dictionary = FOOD[index]
	var key: String = item.name
	var stock := int(ingredient_stock.get(key, 0))
	var price := int(item.get("cost", 38)) if bool(item.get("new", false)) else 20
	if restaurant_cash < price:
		_show_toast("營業金不足；先完成送餐，累積收入後再採購。")
		return
	restaurant_cash -= price
	ingredient_stock[key] = stock + 200
	_update_market_ui()
	_update_hud()
	_save_progress()
	_show_toast("進貨完成：%s 200 g，剩餘營業金 $%d。" % [key, restaurant_cash])


func _add_food(index: int) -> void:
	var food: Dictionary = FOOD[index]
	var key: String = food.name
	var target_amount := int(_current_order_target().get(key, 0))
	var selected_amount := int(recipe.get(key, 0))
	if target_amount == 0:
		_show_toast("這項食材不在客人的任務單上；請只挑有標示目標克數的食材。")
		return
	if selected_amount >= target_amount:
		_show_toast("%s 已達任務份量 %d g；請看左側清單補齊其他指定食材。" % [key, target_amount])
		return
	if int(ingredient_stock.get(key, 0)) < 50:
		_show_toast("%s 庫存不足！到收銀台進貨，或改用其他食材。" % key)
		return
	recipe[key] = int(recipe.get(key, 0)) + 50
	ingredient_stock[key] = int(ingredient_stock.get(key, 0)) - 50
	cooked = false
	_update_recipe_ui()
	_show_toast("取用 %s 50 g：%d / %d g；查看餐盤分析的熱量變化。" % [key, int(recipe[key]), target_amount])


func _remove_food(food_name: String) -> void:
	var amount: int = int(recipe.get(food_name, 0)) - 50
	if amount <= 0:
		recipe.erase(food_name)
	else:
		recipe[food_name] = amount
	ingredient_stock[food_name] = int(ingredient_stock.get(food_name, 0)) + 50
	cooked = false
	_update_recipe_ui()


func _update_recipe_ui() -> void:
	var list := cook_panel.find_child("RecipeList", true, false) as VBoxContainer
	var target: Dictionary = _current_order_target()
	var goal_label := cook_panel.find_child("OrderTargetLabel", true, false) as Label
	var order_customer: Dictionary = {}
	if served_customers < CUSTOMERS.size():
		order_customer = CUSTOMERS[served_customers]
	var target_lines: Array[String] = []
	for food_name in target:
		target_lines.append("%s %d g" % [food_name, int(target[food_name])])
	goal_label.text = "%s 的明確備餐單：%s\n按下左側「＋」取用，每次 50 g；照克數逐項補齊，非任務食材不能加入。" % [str(order_customer.get("name", "客人")), "　＋　".join(target_lines)]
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
		_build_food_cluster(food_visual_root, name, data, Vector3(float(food_index % 3) * 1.05, 0.10, -float(food_index / 3) * 0.9), float(recipe[name]) / 50.0)
		food_index += 1
	var c := 0.0; var p := 0.0; var f := 0.0
	for name in recipe:
		var entry: Dictionary = _food_by_name(name)
		var scale := float(recipe[name]) / 100.0
		c += entry.c * scale; p += entry.p * scale; f += entry.f * scale
	var kcal := int(round(c * 4.0 + p * 4.0 + f * 9.0))
	var macro_label := cook_panel.find_child("MacroLabel", true, false) as Label
	macro_label.text = "餐盤營養分析\n蛋白質(P) %.1f g　脂質(F) %.1f g　醣類(C) %.1f g\n估算熱量 %d 大卡　＝ P×4 ＋ F×9 ＋ C×4" % [p, f, c, kcal]
	for i in range(FOOD.size()):
		var food_button := cook_panel.find_child("FoodButton%d" % i, true, false) as Button
		if food_button:
			var info: Dictionary = FOOD[i]
			var stock := int(ingredient_stock.get(info.name, 0))
			var amount := int(recipe.get(info.name, 0))
			var required := int(target.get(info.name, 0))
			food_button.text = "＋ %s　目標 %d g｜已取 %d g\nP %.1f／F %.1f／C %.1f　庫存 %d g" % [info.name, required, amount, info.p, info.f, info.c, stock] if required > 0 else "%s　不在本單任務內" % info.name
			food_button.disabled = stock < 50 or required == 0 or amount >= required
	_save_progress()


func _food_by_name(name: String) -> Dictionary:
	for entry in FOOD:
		if entry.name == name: return entry
	return {"c":0.0,"p":0.0,"f":0.0,"group":""}


func _current_order_target() -> Dictionary:
	if served_customers >= CUSTOMERS.size():
		return {}
	return CUSTOMERS[served_customers].target


func _recipe_matches_order() -> bool:
	var target := _current_order_target()
	if target.is_empty() or recipe.size() != target.size():
		return false
	for food_name in target:
		if int(recipe.get(food_name, 0)) != int(target[food_name]):
			return false
	return true


func _build_food_cluster(parent: Node3D, food_name: String, info: Dictionary, origin: Vector3, amount_units: float) -> void:
	var count := clampi(int(ceil(amount_units * 1.4)), 3, 9)
	var edible := _mat(info.color, 0.48)
	var cream := _mat(Color("fff1d8"), 0.42)
	var gold := _mat(Color("ffd369"), 0.36)
	for i in range(count):
		var piece := MeshInstance3D.new()
		piece.name = food_name + "食物造型%d" % i
		var offset := Vector3(float(i % 3) * 0.26 - 0.22, 0.0, -float(i / 3) * 0.24)
		match food_name:
			"白飯":
				var grain := SphereMesh.new()
				grain.radius = 0.105
				grain.height = 0.12
				piece.mesh = grain
				piece.scale = Vector3(1.0, 0.65, 1.45)
				piece.position = origin + offset + Vector3(0, 0.04 + float(i % 2) * 0.04, 0)
				piece.material_override = cream
			"雞胸肉", "鮭魚":
				var cut := CapsuleMesh.new()
				cut.radius = 0.16 if food_name == "雞胸肉" else 0.14
				cut.height = 0.42
				piece.mesh = cut
				piece.scale = Vector3(1.15, 0.50, 0.82)
				piece.rotation.y = float(i % 2) * 0.36
				piece.position = origin + offset + Vector3(0, 0.045, 0)
				piece.material_override = edible
				if food_name == "鮭魚":
					var stripe := MeshInstance3D.new()
					var stripe_mesh := BoxMesh.new()
					stripe_mesh.size = Vector3(0.025, 0.025, 0.25)
					stripe.mesh = stripe_mesh
					stripe.position = piece.position + Vector3(0, 0.07, 0)
					stripe.rotation.y = piece.rotation.y
					stripe.material_override = cream
					parent.add_child(stripe)
			"雞蛋":
				var white := SphereMesh.new()
				white.radius = 0.18
				white.height = 0.12
				piece.mesh = white
				piece.scale = Vector3(1.25, 0.65, 1.05)
				piece.position = origin + offset + Vector3(0, 0.035, 0)
				piece.material_override = cream
				parent.add_child(piece)
				var yolk := MeshInstance3D.new()
				var yolk_mesh := SphereMesh.new()
				yolk_mesh.radius = 0.075
				yolk_mesh.height = 0.08
				yolk.mesh = yolk_mesh
				yolk.position = piece.position + Vector3(0, 0.075, 0)
				yolk.material_override = gold
				parent.add_child(yolk)
				continue
			"板豆腐":
				var tofu := BoxMesh.new()
				tofu.size = Vector3(0.22, 0.12, 0.20)
				piece.mesh = tofu
				piece.position = origin + offset + Vector3(0, 0.065, 0)
				piece.material_override = cream
			"花椰菜":
				var floret := SphereMesh.new()
				floret.radius = 0.15
				floret.height = 0.22
				piece.mesh = floret
				piece.position = origin + offset + Vector3(0, 0.095, 0)
				piece.scale = Vector3(1.0, 0.78, 1.0)
				piece.material_override = edible
				var stem := MeshInstance3D.new()
				var stem_mesh := CylinderMesh.new()
				stem_mesh.top_radius = 0.045
				stem_mesh.bottom_radius = 0.07
				stem_mesh.height = 0.16
				stem.mesh = stem_mesh
				stem.position = piece.position + Vector3(0, -0.09, 0)
				stem.material_override = _mat(Color("d4dc92"))
				parent.add_child(stem)
			"地瓜":
				var slice := CylinderMesh.new()
				slice.top_radius = 0.16
				slice.bottom_radius = 0.16
				slice.height = 0.09
				piece.mesh = slice
				piece.rotation.x = deg_to_rad(68)
				piece.position = origin + offset + Vector3(0, 0.06, 0)
				piece.material_override = edible
			"香菇":
				var cap := SphereMesh.new()
				cap.radius = 0.16
				cap.height = 0.13
				piece.mesh = cap
				piece.scale = Vector3(1.1, 0.52, 1.0)
				piece.position = origin + offset + Vector3(0, 0.095, 0)
				piece.material_override = edible
				var stem := MeshInstance3D.new()
				var stem_mesh := CylinderMesh.new()
				stem_mesh.top_radius = 0.045
				stem_mesh.bottom_radius = 0.065
				stem_mesh.height = 0.14
				stem.mesh = stem_mesh
				stem.position = piece.position + Vector3(0, -0.08, 0)
				stem.material_override = cream
				parent.add_child(stem)
		parent.add_child(piece)


func _cook_meal() -> void:
	if recipe.is_empty():
		_show_toast("先照左側任務單從冷藏櫃取出指定食材。")
		return
	if not _recipe_matches_order():
		_show_toast("任務單尚未配齊！核對每項指定食材的目標克數，再開始料理。")
		return
	cooked = true
	_play_sfx("pan_sizzle")
	_show_toast("滋——香氣升起！餐點完成，靠近客人桌按 E 送餐。")
	_exit_cook()


func _finish_cook() -> void:
	_cook_meal()


func _enter_cook() -> void:
	if served:
		_show_toast("今晚訂單已全部完成！按 J 回顧學習重點與營業成果。")
		return
	if not talked or not nutrient_found:
		_show_toast("先和客人交談並讀取營養筆記，確認需求再料理。")
		return
	if level >= 2 and not order_taken:
		_show_toast("先走到目前等候的客人身邊按 E，聽取他的訂單。")
		return
	mode = "cook"
	cook_panel.show()
	_update_recipe_ui()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	camera_goal = Vector3(0, 7.2, -3.8)
	camera_target = Vector3(deg_to_rad(-76), 0, 0)
	camera_zoom_goal = 9.0
	waypoint_marker.hide()
	_show_toast("俯視料理模式：加入、移除食材；Space 翻炒完成。")


func _exit_cook() -> void:
	mode = "explore"
	cook_panel.hide()
	camera_zoom_goal = 17.0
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
		prompt_label.text = "E  互動：%s" % nearest.name


func _interact() -> void:
	if active_interaction.is_empty(): return
	match active_interaction.kind:
		"guest":
			_talk_to_customer(0)
		"customer":
			_talk_to_customer(int(active_interaction.get("customer_index", 0)))
		"note":
			nutrient_found = true
			_add_clue("營養筆記：醣類、蛋白質每克約 4 大卡，脂質每克約 9 大卡。蛋白質參與生長與修補；脂質也構成細胞膜並協助吸收脂溶性維生素。")
			_show_toast("營養筆記：記住醣 4、蛋白質 4、脂質 9 大卡／克；完整重點可按 J 查閱。")
			if talked and level == 1: _complete_level_one()
		"chart":
			_add_clue("六大類食物：全穀雜糧（飯、地瓜）、豆魚蛋肉（豆腐、蛋、魚、肉）、乳品（奶）、蔬菜（花椰菜）、水果（蘋果、橘子）、油脂與堅果種子（植物油、堅果）。不同類別營養不同，應多樣化搭配。")
			_show_toast("六大類圖表線索已記入日誌；按 J 查看分類例子與營養重點。")
		"fridge":
			if level == 1:
				_show_toast("冰箱備有主食、豆蛋肉類與蔬菜；完成需求調查後會出現逐項列克數的備餐單。")
			else:
				_enter_cook()
		"counter":
			_enter_cook()
		"serve":
			if int(active_interaction.get("customer_index", served_customers)) == served_customers:
				_serve_meal()
			else:
				_show_toast("餐點要送給目前正在等候的客人，看看金色導覽標記。")
		"register":
			_open_market()
		"event":
			_resolve_event()
	_update_hud()
	_save_progress()


func _talk_to_customer(index: int) -> void:
	if level == 1 and index == 0:
		talked = true
		_show_toast("阿凱：運動後肌肉需要修補，想吃蛋白質充足、搭配主食與蔬菜的餐點。")
		if nutrient_found: _complete_level_one()
		_update_hud()
		return
	if level < 2:
		_show_toast("先完成營養調查，確認客人需求後再開始營業。")
		return
	if index < served_customers:
		_show_toast("%s 已經拿到餐點，開心地和你揮手。" % CUSTOMERS[index].name)
		return
	if index != served_customers:
		_show_toast("其他客人正在排隊；先服務 %s 的訂單喔。" % CUSTOMERS[served_customers].name)
		return
	if not order_taken:
		order_taken = true
		_show_toast("%s：%s　記得看清需求再搭配食材！" % [CUSTOMERS[index].name, CUSTOMERS[index].request])
	else:
		_show_toast("%s：%s" % [CUSTOMERS[index].name, CUSTOMERS[index].request])
	_update_hud()


func _complete_level_one() -> void:
	if level != 1: return
	level = 2
	order_taken = false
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
	if served_customers >= CUSTOMERS.size(): return
	if not order_taken:
		_show_toast("先和正在等候的客人交談，聽清楚餐點需求再送餐。")
		return
	if not _recipe_matches_order():
		_show_toast("送餐前請照任務單核對食材與克數；少一項或份量不同都要回廚房調整。")
		return
	var c := 0.0; var p := 0.0; var f := 0.0
	for name in recipe:
		var d := _food_by_name(name); var scale := float(recipe[name]) / 100.0
		c += d.c * scale; p += d.p * scale; f += d.f * scale
	var missing: Array[String] = []
	var customer: Dictionary = CUSTOMERS[served_customers]
	for need in customer.needs:
		if not _recipe_has_group(need): missing.append(_group_name(need))
	if not missing.is_empty():
		serve_errors += 1
		_show_toast("%s 提醒：餐點還缺少「%s」；回冰箱修改餐盤，再試一次。" % [customer.name, "、".join(missing)])
		_update_hud()
		_save_progress()
		return
	var order_score := maxi(55, 100 - serve_errors * 7 - (8 if equipment_condition < 60 else 0))
	var energy_kcal := int(round(c * 4.0 + p * 4.0 + f * 9.0))
	order_scores.append(order_score)
	served_customers += 1
	score2 = int(round(float(_sum_order_scores()) / float(order_scores.size())))
	restaurant_cash += int(customer.pay)
	order_taken = false
	_play_sfx("service_bell")
	_add_clue("%s 餐盤練習：醣類 %.1f g、蛋白質 %.1f g、脂質 %.1f g；依 4／4／9 估算約 %d 大卡。" % [customer.name, c, p, f, energy_kcal])
	_show_toast("%s 收下餐點！得 %d 分，營業金 +$%d；P %.1f g、F %.1f g、C %.1f g，估算 %d 大卡。" % [customer.name, order_score, customer.pay, p, f, c, energy_kcal])
	if served_customers >= CUSTOMERS.size():
		served = true
		_show_toast("🌟 四位客人都吃飽了！本夜平均料理分 %d，按 J 查看學習成果。" % score2)
	else:
		recipe.clear()
		cooked = false
		_trigger_event()
	_update_hud()
	_save_progress()


func _sum_order_scores() -> int:
	var total := 0
	for value in order_scores: total += value
	return total


func _recipe_has_group(group_name: String) -> bool:
	for food_name in recipe:
		if str(_food_by_name(food_name).get("group", "")) == group_name:
			return true
	return false


func _group_name(group_name: String) -> String:
	match group_name:
		"protein": return "蛋白質食材"
		"carb": return "主食"
		"veg": return "蔬菜"
	return group_name


func _trigger_event() -> void:
	if not active_event.is_empty() or served_customers >= CUSTOMERS.size(): return
	if event_bag.is_empty():
		event_bag = ["spill", "fuse", "supplier"]
		event_bag.shuffle()
	active_event = event_bag.pop_back()
	event_step = 0
	match active_event:
		"spill":
			event_label = "突發狀況：地板灑了食材！快去清理，避免交叉污染。"
			event_pos = Vector3(-2.4, 0.8, 2.3)
		"fuse":
			event_label = "突發狀況：爐台跳電！到配電箱檢查並安全復電。"
			event_pos = Vector3(1.8, 1.0, -4.2)
			equipment_condition = 35
		"supplier":
			event_label = "突發事件：食材商提前送貨！去冰箱驗收，鮭魚與香菇限時免費補貨。"
			event_pos = Vector3(7.0, 1.0, -4.6)
	var event_item: Dictionary = {"name":"⚡ 處理突發狀況", "pos":event_pos, "range":2.0, "kind":"event"}
	interactables.append(event_item)
	_add_event_marker()
	_show_toast(event_label)
	_update_hud()
	_save_progress()


func _add_event_marker() -> void:
	if active_event.is_empty(): return
	event_visual = Node3D.new()
	event_visual.name = "突發事件場景物件"
	event_visual.position = Vector3(event_pos.x, 0.08, event_pos.z)
	add_child(event_visual)
	if active_event == "spill":
		var puddle := MeshInstance3D.new()
		var puddle_mesh := CylinderMesh.new()
		puddle_mesh.top_radius = 0.52
		puddle_mesh.bottom_radius = 0.46
		puddle_mesh.height = 0.035
		puddle.mesh = puddle_mesh
		puddle.material_override = _mat(Color("bd6949"), 0.25)
		event_visual.add_child(puddle)
		for i in range(4): _add_chibi_sphere(event_visual, "灑落食材", Vector3(-0.25 + float(i) * 0.16, 0.06, 0.07 * float(i % 2)), Vector3(0.07, 0.055, 0.065), Color("f1dfa7"))
	elif active_event == "supplier":
		var crate := MeshInstance3D.new()
		var crate_mesh := BoxMesh.new()
		crate_mesh.size = Vector3(0.72, 0.48, 0.58)
		crate.mesh = crate_mesh
		crate.position.y = 0.26
		crate.material_override = _mat(Color("b78450"))
		event_visual.add_child(crate)
		var tape := MeshInstance3D.new()
		var tape_mesh := BoxMesh.new()
		tape_mesh.size = Vector3(0.13, 0.51, 0.61)
		tape.mesh = tape_mesh
		tape.position.y = 0.25
		tape.material_override = _mat(MINT)
		event_visual.add_child(tape)
	else:
		var spark := MeshInstance3D.new()
		var spark_mesh := SphereMesh.new()
		spark_mesh.radius = 0.24
		spark_mesh.height = 0.34
		spark.mesh = spark_mesh
		spark.position.y = 1.45
		spark.material_override = _mat(Color("ff9447"), 0.2)
		event_visual.add_child(spark)
	event_sign = Label3D.new()
	event_sign.name = "突發狀況提示"
	event_sign.text = "!"
	event_sign.font_size = 56
	event_sign.modulate = Color("ff704f")
	event_sign.position = event_pos + Vector3(0, 1.4, 0)
	event_sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(event_sign)


func _resolve_event() -> void:
	match active_event:
		"spill":
			if event_step == 0:
				event_step = 1
				event_label = "地面已清潔，接著要消毒，避免細菌污染下一份餐點。"
				_show_toast("第一步完成：先清除食材和污漬。再按 E 使用消毒液完成第二步。")
				_update_hud()
				return
			_show_toast("你用專用清潔工具清理地面！先清潔、再消毒，才不會讓髒污沾到食材。事件獎勵 +$24。")
			restaurant_cash += 24
		"fuse":
			if event_step == 0:
				event_step = 1
				event_label = "電源已切斷。確認爐台旋鈕關閉後，再按 E 復電。"
				_show_toast("安全第一：已先切斷電源。確認爐火旋鈕關閉後，再按 E 復電。")
				_update_hud()
				return
			equipment_condition = 50
			_show_toast("安全復電完成！付 $55 做完整檢修可恢復料理品質。事件獎勵 +$18。")
			restaurant_cash += 18
		"supplier":
			ingredient_stock["鮭魚"] = int(ingredient_stock.get("鮭魚", 0)) + 200
			ingredient_stock["香菇"] = int(ingredient_stock.get("香菇", 0)) + 200
			restaurant_cash += 12
			_show_toast("核對冷藏食材並收進冰箱！鮭魚、香菇各補貨 200 g，另得 +$12。")
	completed_events += 1
	for i in range(interactables.size() - 1, -1, -1):
		if interactables[i].kind == "event": interactables.remove_at(i)
	active_event = ""
	if is_instance_valid(event_sign): event_sign.queue_free()
	event_sign = null
	if is_instance_valid(event_visual): event_visual.queue_free()
	event_visual = null
	_update_hud()
	_save_progress()


func _add_clue(text: String) -> void:
	if not clues.has(text): clues.append(text)
	_update_journal()


func _update_journal() -> void:
	var body := journal_panel.find_child("JournalBody", true, false) as Label
	var score_text: Array[String] = []
	for value in order_scores: score_text.append(str(value))
	var overview := "任務：和客人交談、閱讀線索，再完成營養合宜的餐點。\n\n營養調查：%s　｜　深夜營業：%d / %d 位客人\n餐廳帳目：$%d　｜　設備狀況：%d%%　｜　突發事件：%d 次\n\n各單成績：%s\n\n線索：\n%s" % ["完成" if score1 > 0 else "進行中", served_customers, CUSTOMERS.size(), restaurant_cash, equipment_condition, completed_events, "、".join(score_text) if not score_text.is_empty() else "尚無", "\n".join(clues) if not clues.is_empty() else "尚未發現線索"]
	var energy := "學科補給站｜營養與熱量\n\n醣類、蛋白質、脂質是供能的三大營養素。\n熱量估算：醣類克數×4＋蛋白質克數×4＋脂質克數×9（大卡）。\n\n蛋白質：身體生長與組織修補的重要材料。\n醣類：身體重要能量來源。\n脂質：提供能量、參與細胞膜構成，也幫助吸收脂溶性維生素。\n\n水、維生素、礦物質不直接提供熱量，卻參與身體正常運作。蔬果也能提供膳食纖維。\n\n本遊戲食材數值為每 100 g 教學估值；品種、品牌、烹調與含水量都會影響實際營養標示。"
	var groups := "學科補給站｜六大類食物\n\n① 全穀雜糧：白飯、地瓜，主要提供醣類。\n② 豆魚蛋肉：豆腐、蛋、魚、肉，提供蛋白質等營養。\n③ 乳品：牛奶、優格等，提供蛋白質與鈣。\n④ 蔬菜：花椰菜等，提供纖維及多種微量營養素。\n⑤ 水果：提供醣類、纖維及多種微量營養素。\n⑥ 油脂與堅果種子：提供脂質與能量。\n\n同一類食物也要適量輪替；均衡餐盤要兼顧不同類別與份量。參考衛福部國健署《每日飲食指南》。"
	var progress := "經營與學習成果\n\n目前排隊訂單：\n"
	if level >= 2 and not served:
		for i in range(served_customers, CUSTOMERS.size()):
			var customer: Dictionary = CUSTOMERS[i]
			progress += "• %s：%s\n" % [customer.name, customer.request]
	if served:
		progress += "\n🌱 營養調查 %d 分\n四個訂單分數：%s\n料理平均：%d 分\n\n你從理解營養素功能，進步到依不同訂單選食材、估份量，並運用營收管理食材與設備。" % [score1, "、".join(score_text), score2]
	elif level < 2:
		progress += "完成客人訪談與營養筆記後，即可開始料理委託。"
	else:
		progress += "完成訂單並服務客人，查看個人料理得分與本夜學習成果。"
	var pages: Array[String] = [overview, energy, groups, progress]
	journal_page = clampi(journal_page, 0, pages.size() - 1)
	body.text = pages[journal_page]
	var page_label := journal_panel.find_child("JournalPageLabel", true, false) as Label
	page_label.text = "第 %d / %d 頁" % [journal_page + 1, pages.size()]
	(journal_panel.find_child("JournalPrev", true, false) as Button).disabled = journal_page == 0
	(journal_panel.find_child("JournalNext", true, false) as Button).disabled = journal_page == pages.size() - 1
	if mode == "cook":
		_update_recipe_ui()


func _turn_journal_page(amount: int) -> void:
	journal_page += amount
	_update_journal()


func _update_hud() -> void:
	if not is_instance_valid(status_label): return
	status_label.text = "營養調查｜了解客人需求" if level == 1 else "深夜營業｜客人 %d / %d" % [mini(served_customers + 1, CUSTOMERS.size()), CUSTOMERS.size()]
	guide_label.text = _guide_text()
	progress_label.text = _progress_text()
	var score_label := hud.find_child("ScoreLabel", true, false) as Label
	if score_label:
		var score_rows := ["營業金　$%d" % restaurant_cash, "調查關　%d 分" % score1]
		for i in range(CUSTOMERS.size()):
			var score_text := "%d 分" % order_scores[i] if i < order_scores.size() else "—"
			score_rows.append("訂單 %d　%s" % [i + 1, score_text])
		score_rows.append("料理平均　%d 分" % score2 if not order_scores.is_empty() else "料理平均　—")
		score_label.text = "\n".join(score_rows)
	_update_journal()


func _guide_text() -> String:
	if not active_event.is_empty():
		return "⚡ %s　跟隨驚嘆號標記，靠近後按 E 處理。" % event_label
	if served:
		return "🌟 本夜營業完成！四位客人都已送餐，按 J 查看營養與經營成果。"
	if level == 1 and not talked:
		return "① 找到藍衣客人，走近後按 E 交談，了解他運動後的餐點需求。"
	if level == 1 and not nutrient_found:
		return "② 到客人桌旁找發光的營養筆記，走近後按 E 閱讀線索；記住醣 4、蛋白質 4、脂質 9 大卡／克。"
	if level == 1:
		return "需求與營養線索都已取得；從前方吧台中央的寬通道走進廚房，再按 E 接單備餐。"
	if level == 2 and not order_taken:
		return "① 找金色標記下的客人按 E 接單；每位客人要的營養組合不同。"
	if level == 2 and not cooked and recipe.is_empty():
		return "② 走進吧台中央通道到冷藏櫃；照任務單取料，每次 50 g。金色標記會帶路。"
	if level == 2 and not cooked:
		return "③ 配好客人要求的食材後按 Space 料理；缺貨可到收銀台進貨。"
	return "④ 把完成的餐點送給目前等候的客人；突發事件會亮起驚嘆號標記。"


func _progress_text() -> String:
	if level == 1:
		return "調查進度　%s 客人需求　%s 營養筆記" % ["✓" if talked else "□", "✓" if nutrient_found else "□"]
	return "營業進度　已送餐 %d / %d　%s 本單配置　%s 完成料理" % [served_customers, CUSTOMERS.size(), "✓" if not recipe.is_empty() else "□", "✓" if cooked else "□"]


func _guide_goal() -> Dictionary:
	var kind := ""
	if served:
		return {}
	if not active_event.is_empty():
		return {"pos":event_pos}
	if level == 1:
		kind = "guest" if not talked else "note" if not nutrient_found else "counter"
	elif not order_taken:
		var guest: Dictionary = CUSTOMERS[served_customers]
		return {"pos":guest.pos + Vector3(0, 0.8, 0)}
	elif not cooked and recipe.is_empty():
		kind = "fridge"
	elif not cooked:
		kind = "counter"
	else:
		var customer: Dictionary = CUSTOMERS[served_customers]
		return {"pos":customer.pos + Vector3(0, 0.8, 0.65)}
	for item in interactables:
		if item.kind == kind:
			return item
	return {}


func _build_waypoint_marker() -> void:
	waypoint_marker = Node3D.new()
	waypoint_marker.name = "任務導航金色標記"
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color(1.0, 0.66, 0.20, 0.84)
	glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glow.emission_enabled = true
	glow.emission = Color("ff9d37")
	glow.emission_energy_multiplier = 1.2
	var shaft := MeshInstance3D.new()
	var shaft_mesh := CylinderMesh.new()
	shaft_mesh.top_radius = 0.075
	shaft_mesh.bottom_radius = 0.075
	shaft_mesh.height = 0.75
	shaft.mesh = shaft_mesh
	shaft.position.y = 0.42
	shaft.material_override = glow
	waypoint_marker.add_child(shaft)
	var tip := MeshInstance3D.new()
	var cone := CylinderMesh.new()
	cone.bottom_radius = 0.26
	cone.top_radius = 0.0
	cone.height = 0.5
	tip.mesh = cone
	tip.position.y = 0.10
	tip.rotation.x = PI
	tip.material_override = glow
	waypoint_marker.add_child(tip)
	var ground_glow := MeshInstance3D.new()
	var disc := CylinderMesh.new()
	disc.top_radius = 0.58
	disc.bottom_radius = 0.58
	disc.height = 0.035
	ground_glow.mesh = disc
	ground_glow.position.y = -1.55
	ground_glow.material_override = glow
	waypoint_marker.add_child(ground_glow)
	add_child(waypoint_marker)
	waypoint_marker.hide()


func _update_waypoint(_delta: float) -> void:
	if not is_instance_valid(waypoint_marker):
		return
	var goal := _guide_goal()
	if goal.is_empty():
		waypoint_marker.hide()
		return
	var destination: Vector3 = goal.pos
	var hover := sin(float(Time.get_ticks_msec()) * 0.003) * 0.12
	waypoint_marker.global_position = Vector3(destination.x, maxf(destination.y + 1.75, 2.15) + hover, destination.z)
	waypoint_marker.show()


func _save_progress() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("progress", "version", 3)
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
	cfg.set_value("progress", "restaurant_cash", restaurant_cash)
	cfg.set_value("progress", "ingredient_stock", ingredient_stock)
	cfg.set_value("progress", "served_customers", served_customers)
	cfg.set_value("progress", "order_scores", order_scores)
	cfg.set_value("progress", "order_taken", order_taken)
	cfg.set_value("progress", "equipment_condition", equipment_condition)
	cfg.set_value("progress", "completed_events", completed_events)
	cfg.set_value("progress", "active_event", active_event)
	cfg.set_value("progress", "event_label", event_label)
	cfg.set_value("progress", "event_pos", event_pos)
	cfg.set_value("progress", "event_step", event_step)
	cfg.set_value("progress", "event_bag", event_bag)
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
	for item in FOOD:
		ingredient_stock[item.name] = 0 if bool(item.get("new", false)) else 250
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK: return
	var save_version := int(cfg.get_value("progress", "version", 0))
	if save_version < 2:
		# Introduce the new restaurant shift while preserving the existing project install.
		level = 1
		score1 = 0
		score2 = 0
		clues.clear()
		talked = false
		nutrient_found = false
		recipe.clear()
		cooked = false
		served = false
		serve_errors = 0
		return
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
	restaurant_cash = int(cfg.get_value("progress", "restaurant_cash", 180))
	ingredient_stock = cfg.get_value("progress", "ingredient_stock", ingredient_stock)
	served_customers = int(cfg.get_value("progress", "served_customers", 0))
	order_taken = bool(cfg.get_value("progress", "order_taken", false))
	equipment_condition = int(cfg.get_value("progress", "equipment_condition", 100))
	completed_events = int(cfg.get_value("progress", "completed_events", 0))
	active_event = str(cfg.get_value("progress", "active_event", ""))
	event_label = str(cfg.get_value("progress", "event_label", ""))
	event_pos = cfg.get_value("progress", "event_pos", Vector3.ZERO)
	event_step = int(cfg.get_value("progress", "event_step", 0))
	event_bag.clear()
	for event_type in cfg.get_value("progress", "event_bag", []): event_bag.append(str(event_type))
	order_scores.clear()
	for value in cfg.get_value("progress", "order_scores", []):
		order_scores.append(int(value))
	if save_version < 3:
		# Return partially selected legacy ingredients to inventory before switching to exact order cards.
		for food_name in recipe:
			ingredient_stock[food_name] = int(ingredient_stock.get(food_name, 0)) + int(recipe[food_name])
		recipe.clear()
		cooked = false


func _panel(parent: Control, rect: Rect2, color: Color) -> PanelContainer:
	var p := PanelContainer.new()
	p.position = rect.position; p.size = rect.size
	var style := StyleBoxFlat.new()
	style.bg_color = color; style.set_corner_radius_all(18); style.set_border_width_all(2); style.border_color = Color("d8a15c")
	p.add_theme_stylebox_override("panel", style)
	parent.add_child(p)
	return p


func _center_panel(panel: Control) -> void:
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -panel.size.x * 0.5
	panel.offset_top = -panel.size.y * 0.5
	panel.offset_right = panel.size.x * 0.5
	panel.offset_bottom = panel.size.y * 0.5


func _label(text: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text; label.add_theme_font_size_override("font_size", size); label.add_theme_color_override("font_color", color)
	label.add_theme_constant_override("outline_size", 2); label.add_theme_color_override("font_outline_color", Color("18232c"))
	return label


func _button(text: String, callback: Callable) -> Button:
	var b := Button.new(); b.text = text; b.custom_minimum_size.y = 44
	b.add_theme_font_size_override("font_size", 18)
	b.add_theme_color_override("font_color", Color("fff6e8"))
	b.add_theme_color_override("font_hover_color", Color("ffffff"))
	var style := StyleBoxFlat.new(); style.bg_color = Color("31594f"); style.set_corner_radius_all(10); style.set_border_width_all(2); style.border_color = Color("9bcdb4")
	b.add_theme_stylebox_override("normal", style)
	var hover := style.duplicate(); hover.bg_color = Color("427665"); b.add_theme_stylebox_override("hover", hover)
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


func _add_dining_table(label: String, pos: Vector3, size: Vector2, color: Color) -> void:
	_add_box(label + "桌面", Vector3(pos.x, 1.02, pos.z), Vector3(size.x, 0.18, size.y), color, true)
	for x_sign in [-1.0, 1.0]:
		for z_sign in [-1.0, 1.0]:
			var leg_pos := Vector3(pos.x + x_sign * (size.x * 0.5 - 0.13), 0.51, pos.z + z_sign * (size.y * 0.5 - 0.13))
			_add_box(label + "木桌腳", leg_pos, Vector3(0.15, 1.02, 0.15), color.darkened(0.12), true)


func _add_prop(label: String, pos: Vector3, size: Vector3, color: Color) -> void:
	_add_box(label, pos, size, color, false)
	_add_sphere("互動暖光", pos + Vector3(0, size.y * 0.5 + 0.18, 0), 0.10, GOLD)


func _add_sphere(label: String, pos: Vector3, radius: float, color: Color) -> void:
	var node := MeshInstance3D.new(); node.name = label; node.position = pos
	var mesh := SphereMesh.new(); mesh.radius = radius; mesh.height = radius * 2; node.mesh = mesh; node.material_override = _mat(color)
	add_child(node)


func _add_kitchen_tiles() -> void:
	var tile_colors := [Color("f2d798"), Color("e7c47b")]
	for row in range(5):
		for column in range(15):
			var x := -5.74 + float(column) * 0.82
			var z := -6.1 + float(row) * 0.82
			var shade := (row + column) % 2
			_add_box("廚房棋盤磚", Vector3(x, 0.025, z), Vector3(0.79, 0.045, 0.79), tile_colors[shade], false)


func _add_tree(pos: Vector3) -> void:
	var trunk := _add_box("街樹樹幹", pos + Vector3(0, 0.75, 0), Vector3(0.34, 1.5, 0.34), Color("75513a"), false)
	_add_sphere("街樹樹冠", pos + Vector3(0, 2.0, 0), 0.9, Color("4f8052"))
	_add_sphere("街樹樹冠亮面", pos + Vector3(0.38, 2.25, 0.1), 0.54, Color("6c9a58"))
	_add_furniture("街樹花台", pos + Vector3(0, 0.2, 0), Vector3(1.0, 0.4, 1.0), Color("9a6846"))


func _add_cylinder(label: String, pos: Vector3, radius: float, height: float, color: Color) -> void:
	var node := MeshInstance3D.new()
	node.name = label
	node.position = pos
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	node.mesh = mesh
	node.material_override = _mat(color, 0.45)
	add_child(node)


func _build_chibi_visual(parent: Node3D, label: String, shirt: Color, chef_hat: bool) -> void:
	var hair_palette: Array[Color] = [Color("49332e"), Color("302b38"), Color("744735"), Color("423b34")]
	var hair_color: Color = hair_palette[abs(label.hash()) % hair_palette.size()]
	var torso := MeshInstance3D.new()
	torso.name = label + "制服"
	var torso_mesh := CylinderMesh.new()
	torso_mesh.top_radius = 0.24
	torso_mesh.bottom_radius = 0.31
	torso_mesh.height = 0.66
	torso.mesh = torso_mesh
	torso.position.y = 0.64
	torso.material_override = _mat(shirt)
	parent.add_child(torso)
	var apron := MeshInstance3D.new()
	var apron_mesh := BoxMesh.new()
	apron_mesh.size = Vector3(0.38, 0.48, 0.055)
	apron.mesh = apron_mesh
	apron.position = Vector3(0, 0.67, -0.27)
	apron.material_override = _mat(Color("fff0d0"))
	parent.add_child(apron)
	_add_chibi_box(parent, label + "圍裙口袋", Vector3(0, 0.56, -0.31), Vector3(0.20, 0.13, 0.035), Color("d3a56b"))
	_add_chibi_box(parent, label + "圍裙肩帶左", Vector3(-0.13, 0.89, -0.25), Vector3(0.06, 0.30, 0.045), Color("fff0d0"))
	_add_chibi_box(parent, label + "圍裙肩帶右", Vector3(0.13, 0.89, -0.25), Vector3(0.06, 0.30, 0.045), Color("fff0d0"))
	_add_chibi_box(parent, label + "制服領口", Vector3(0, 0.94, -0.20), Vector3(0.22, 0.09, 0.06), Color("f8dba7"))
	for button_y in [0.73, 0.86]:
		_add_chibi_sphere(parent, label + "制服鈕扣", Vector3(0, button_y, -0.255), Vector3(0.035, 0.035, 0.02), GOLD)
	for side in [-1.0, 1.0]:
		var leg := MeshInstance3D.new()
		var leg_mesh := BoxMesh.new()
		leg_mesh.size = Vector3(0.15, 0.31, 0.18)
		leg.mesh = leg_mesh
		leg.position = Vector3(side * 0.13, 0.17, 0.02)
		leg.material_override = _mat(Color("49342f"))
		parent.add_child(leg)
		_add_chibi_sphere(parent, label + "工作鞋", Vector3(side * 0.14, 0.07, -0.07), Vector3(0.14, 0.08, 0.20), Color("342b2c"))
		var arm := MeshInstance3D.new()
		var arm_mesh := CapsuleMesh.new()
		arm_mesh.radius = 0.09
		arm_mesh.height = 0.39
		arm.mesh = arm_mesh
		arm.position = Vector3(side * 0.34, 0.69, -0.02)
		arm.rotation.z = side * deg_to_rad(-18)
		arm.material_override = _mat(shirt)
		parent.add_child(arm)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.29
	head_mesh.height = 0.58
	head.mesh = head_mesh
	head.position.y = 1.20
	head.material_override = _mat(Color("f1c79b"))
	parent.add_child(head)
	var hair := MeshInstance3D.new()
	var hair_mesh := SphereMesh.new()
	hair_mesh.radius = 0.285
	hair_mesh.height = 0.26
	hair.mesh = hair_mesh
	hair.position = Vector3(0, 1.42, 0.015)
	hair.material_override = _mat(hair_color)
	parent.add_child(hair)
	for side in [-1.0, 1.0]:
		_add_chibi_sphere(parent, label + "眼白", Vector3(side * 0.105, 1.225, -0.264), Vector3(0.061, 0.068, 0.026), Color("fff7e7"))
		_add_chibi_sphere(parent, label + "虹膜", Vector3(side * 0.105, 1.225, -0.286), Vector3(0.035, 0.044, 0.018), Color("533c34"))
		_add_chibi_sphere(parent, label + "眼睛高光", Vector3(side * 0.095, 1.242, -0.302), Vector3(0.012, 0.014, 0.009), Color("ffffff"))
		_add_chibi_box(parent, label + "眉毛", Vector3(side * 0.105, 1.32, -0.255), Vector3(0.105, 0.025, 0.025), hair_color)
		_add_chibi_sphere(parent, label + "臉頰紅暈", Vector3(side * 0.19, 1.13, -0.245), Vector3(0.055, 0.030, 0.012), Color("e99280"))
	_add_chibi_sphere(parent, label + "鼻尖", Vector3(0, 1.17, -0.294), Vector3(0.032, 0.028, 0.025), Color("d99c73"))
	_add_chibi_box(parent, label + "微笑", Vector3(0, 1.105, -0.287), Vector3(0.09, 0.022, 0.018), Color("794239"))
	if chef_hat:
		_add_chibi_cylinder(parent, label + "廚師帽帽沿", Vector3(0, 1.50, 0), 0.28, 0.11, Color("fff4dc"))
		_add_chibi_sphere(parent, label + "廚師帽", Vector3(0, 1.64, 0), Vector3(0.22, 0.18, 0.22), Color("fff8e9"))
		for puff in [-0.13, 0.0, 0.13]:
			_add_chibi_sphere(parent, label + "廚師帽蓬鬆摺", Vector3(puff, 1.70, -0.01), Vector3(0.10, 0.12, 0.105), Color("fff8e9"))
	else:
		_add_chibi_sphere(parent, label + "髮髻", Vector3(0, 1.35, 0.19), Vector3(0.17, 0.18, 0.16), hair_color)
		_add_chibi_sphere(parent, label + "瀏海左", Vector3(-0.13, 1.34, -0.18), Vector3(0.14, 0.10, 0.14), hair_color)
		_add_chibi_sphere(parent, label + "瀏海右", Vector3(0.12, 1.36, -0.18), Vector3(0.13, 0.09, 0.14), hair_color)
		var accessory_color: Color = Color("ffd878") if abs(label.hash()) % 2 == 0 else Color("f3e2c1")
		_add_chibi_box(parent, label + "客人識別名牌", Vector3(0.12, 0.76, -0.29), Vector3(0.11, 0.07, 0.025), accessory_color)


func _add_chibi_box(parent: Node3D, label: String, pos: Vector3, size: Vector3, color: Color) -> void:
	var node := MeshInstance3D.new()
	node.name = label
	var mesh := BoxMesh.new()
	mesh.size = size
	node.mesh = mesh
	node.position = pos
	node.material_override = _mat(color)
	parent.add_child(node)


func _add_chibi_cylinder(parent: Node3D, label: String, pos: Vector3, radius: float, height: float, color: Color) -> void:
	var node := MeshInstance3D.new()
	node.name = label
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	node.mesh = mesh
	node.position = pos
	node.material_override = _mat(color)
	parent.add_child(node)


func _add_chibi_sphere(parent: Node3D, label: String, pos: Vector3, scale: Vector3, color: Color) -> void:
	var node := MeshInstance3D.new()
	node.name = label
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 2.0
	node.mesh = mesh
	node.position = pos
	node.scale = scale
	node.material_override = _mat(color)
	parent.add_child(node)


func _add_character(label: String, pos: Vector3, color: Color, chef_hat := false) -> Node3D:
	var character := Node3D.new()
	character.name = label
	character.position = pos
	add_child(character)
	_build_chibi_visual(character, label, color, chef_hat)
	return character


func _add_lamp(pos: Vector3) -> void:
	var light := OmniLight3D.new(); light.position = pos; light.light_color = Color("ffbd71"); light.light_energy = 2.0; light.omni_range = 7.0; add_child(light)
	_add_sphere("燈籠", pos, 0.20, Color("ffb44f"))


func _register(label: String, pos: Vector3, range: float, kind: String) -> void:
	interactables.append({"name":label, "pos":pos, "range":range, "kind":kind})


func _show_toast(text: String) -> void:
	toast_label.text = text; toast_label.show(); message_timer = 5.5
