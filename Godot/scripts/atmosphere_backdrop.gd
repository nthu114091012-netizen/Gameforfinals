extends Control

var chapter := -1

const ROOM_TINTS := [
	Color("86b3b4"),
	Color("d0a16a"),
	Color("8db9a1"),
	Color("b8a1cc"),
]


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	queue_redraw()


func set_chapter(value: int) -> void:
	chapter = value
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	if w < 1.0 or h < 1.0:
		return
	var tint: Color = ROOM_TINTS[chapter] if chapter >= 0 else Color("91bdb4")
	draw_rect(Rect2(Vector2.ZERO, size), Color("0c1118"))

	# Soft window glow and a wide beam make the room feel staged, without
	# hiding any controls or flashing the screen.
	var glow := Vector2(w * 0.82, h * 0.18)
	for ring in range(15, 0, -1):
		var radius := 26.0 + float(ring) * 15.0
		draw_circle(glow, radius, Color(tint.r, tint.g, tint.b, 0.006))
	draw_colored_polygon(PackedVector2Array([
		glow + Vector2(-w * 0.085, 0),
		glow + Vector2(w * 0.085, 0),
		Vector2(w * 0.98, h * 0.88),
		Vector2(w * 0.56, h * 0.88),
	]), Color(tint.r, tint.g, tint.b, 0.045))

	# Tall window frame, distant shelves and floor lines create a gentle
	# 2.5D adventure backdrop. All shapes are original vector geometry.
	var window := Rect2(w * 0.73, h * 0.08, w * 0.18, h * 0.32)
	draw_rect(window, Color("1b2931"))
	draw_rect(window.grow(-6.0), Color(tint.r, tint.g, tint.b, 0.18))
	draw_line(Vector2(window.position.x + window.size.x * 0.5, window.position.y), Vector2(window.position.x + window.size.x * 0.5, window.end.y), Color("25363b"), 5.0)
	draw_line(Vector2(window.position.x, window.position.y + window.size.y * 0.54), Vector2(window.end.x, window.position.y + window.size.y * 0.54), Color("25363b"), 5.0)

	var floor_y := h * 0.86
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, floor_y), Vector2(w, floor_y), Vector2(w, h), Vector2(0, h),
	]), Color("0b1116", 0.94))
	draw_line(Vector2(0, floor_y), Vector2(w, floor_y), Color(tint.r, tint.g, tint.b, 0.25), 2.0)
	for tile in range(1, 9):
		var x := w * float(tile) / 9.0
		draw_line(Vector2(x, floor_y + 2.0), Vector2(x - w * 0.035, h), Color("41545a", 0.24), 1.0)

	# Chapter silhouette: pantry, warming oven, shared table, or weighing hall.
	match chapter:
		0:
			_draw_shelves(w, h)
		1:
			_draw_oven(w, h, tint)
		2:
			_draw_table(w, h, tint)
		3:
			_draw_scale_hall(w, h, tint)
		_:
			_draw_shelves(w, h)

	# A few still dust motes add depth without motion or gameplay distraction.
	var motes := [Vector2(0.17, 0.21), Vector2(0.38, 0.13), Vector2(0.62, 0.28), Vector2(0.92, 0.51), Vector2(0.28, 0.52)]
	for i in range(motes.size()):
		var point: Vector2 = motes[i] * size
		draw_circle(point, 2.0 if i % 2 == 0 else 1.4, Color(tint.r, tint.g, tint.b, 0.46))


func _draw_shelves(w: float, h: float) -> void:
	var x := w * 0.055
	var y := h * 0.27
	var shelf_w := w * 0.22
	for row in range(3):
		var shelf_y := y + float(row) * h * 0.15
		draw_rect(Rect2(x, shelf_y, shelf_w, 7.0), Color("26353a", 0.9))
		for jar in range(4):
			var jar_x := x + 12.0 + float(jar) * shelf_w * 0.225
			var jar_h := h * (0.045 + float((jar + row) % 3) * 0.012)
			draw_rect(Rect2(jar_x, shelf_y - jar_h, shelf_w * 0.12, jar_h), Color("41544e", 0.52))
			draw_rect(Rect2(jar_x + 3.0, shelf_y - jar_h - 4.0, shelf_w * 0.12 - 6.0, 4.0), Color("997d50", 0.56))


func _draw_oven(w: float, h: float, tint: Color) -> void:
	var rect := Rect2(w * 0.73, h * 0.44, w * 0.18, h * 0.35)
	draw_rect(rect, Color("182329", 0.96))
	draw_rect(Rect2(rect.position + Vector2(12, 14), rect.size - Vector2(24, 26)), Color(tint.r, tint.g * 0.65, tint.b * 0.38, 0.42))
	draw_rect(Rect2(rect.position.x + rect.size.x * 0.18, rect.end.y - 14, rect.size.x * 0.64, 7), Color("64716b", 0.78))
	for pipe in range(3):
		var px := rect.position.x + rect.size.x * (0.22 + float(pipe) * 0.28)
		draw_line(Vector2(px, rect.position.y - 55), Vector2(px, rect.position.y + 5), Color("35464a", 0.85), 6.0)


func _draw_table(w: float, h: float, tint: Color) -> void:
	var center := Vector2(w * 0.82, h * 0.65)
	_draw_oval(center + Vector2(0, 30), Vector2(w * 0.19, h * 0.045), Color("26343a", 0.92))
	draw_line(Vector2(w * 0.65, h * 0.68), Vector2(w * 0.65, h * 0.86), Color("29383b"), 9.0)
	draw_line(Vector2(w * 0.99, h * 0.68), Vector2(w * 0.99, h * 0.86), Color("29383b"), 9.0)
	_draw_oval(center, Vector2(w * 0.085, h * 0.034), Color(tint.r, tint.g, tint.b, 0.25))
	_draw_oval(center, Vector2(w * 0.05, h * 0.02), Color("162126", 0.9))


func _draw_scale_hall(w: float, h: float, tint: Color) -> void:
	var center_x := w * 0.82
	draw_line(Vector2(center_x, h * 0.43), Vector2(center_x, h * 0.75), Color("71807a", 0.72), 5.0)
	draw_line(Vector2(center_x - w * 0.11, h * 0.55), Vector2(center_x + w * 0.11, h * 0.55), Color(tint.r, tint.g, tint.b, 0.7), 4.0)
	for side: float in [-1.0, 1.0]:
		var anchor_x := center_x + side * w * 0.105
		draw_line(Vector2(anchor_x, h * 0.55), Vector2(anchor_x, h * 0.66), Color("75827e", 0.68), 2.0)
		_draw_oval(Vector2(anchor_x, h * 0.68), Vector2(w * 0.055, h * 0.02), Color("35464a", 0.92))
	_draw_oval(Vector2(center_x, h * 0.76), Vector2(w * 0.13, h * 0.04), Color(tint.r, tint.g, tint.b, 0.14))


func _draw_oval(center: Vector2, radius: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for i in range(32):
		var angle := TAU * float(i) / 32.0
		points.append(center + Vector2(cos(angle) * radius.x, sin(angle) * radius.y))
	draw_colored_polygon(points, color)
