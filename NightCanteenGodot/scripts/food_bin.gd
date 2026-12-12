extends Button

signal food_dropped(food_index: int, category: String)
var category := ""

func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	return typeof(data) == TYPE_INT

func _drop_data(_at_position: Vector2, data: Variant) -> void:
	food_dropped.emit(data, category)
