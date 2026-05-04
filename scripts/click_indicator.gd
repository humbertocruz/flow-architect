extends Node2D

var _tween: Tween

func show_at(pos: Vector2) -> void:
	global_position = pos
	modulate.a = 1.0
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "modulate:a", 0.0, 0.4)

func _draw() -> void:
	var size = 6.0
	var color = Color(0.4, 0.8, 1.0, 1.0)
	draw_line(Vector2(-size, -size), Vector2(size, size), color, 2.0)
	draw_line(Vector2(size, -size), Vector2(-size, size), color, 2.0)
