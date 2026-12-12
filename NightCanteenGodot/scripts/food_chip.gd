extends Button

var food_index := 0

func _get_drag_data(_at_position: Vector2) -> Variant:
	var preview := Label.new()
	preview.text = text
	preview.add_theme_color_override("font_color", Color(0.23, 0.12, 0.43))
	set_drag_preview(preview)
	return food_index
