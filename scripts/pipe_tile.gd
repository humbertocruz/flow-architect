extends Node2D

enum Type { EMPTY, STRAIGHT, ELBOW, T_JUNCTION, CROSS, SOURCE, SINK }

# lados abertos em rotation=0 para cada tipo
const BASE_OPEN := {
	Type.EMPTY:      [],
	Type.STRAIGHT:   ["W", "E"],
	Type.ELBOW:      ["N", "E"],
	Type.T_JUNCTION: ["N", "E", "S"],
	Type.CROSS:      ["N", "E", "S", "W"],
	Type.SOURCE:     ["E"],
	Type.SINK:       ["W"],
}

const CW := {"N": "E", "E": "S", "S": "W", "W": "N"}
const OPPOSITE := {"N": "S", "S": "N", "E": "W", "W": "E"}

var type: int = Type.EMPTY
var rotation_steps: int = 0
var fixed: bool = false
var has_water: bool = false
var tile_size: int = 96

signal rotated

func setup(p_type: int, p_rotation: int, p_fixed: bool, p_size: int) -> void:
	type = p_type
	rotation_steps = p_rotation
	fixed = p_fixed
	tile_size = p_size

func get_open_sides() -> Array:
	var sides: Array = BASE_OPEN[type].duplicate()
	for _i in range(rotation_steps % 4):
		sides = sides.map(func(s): return CW[s])
	return sides

func has_side(side: String) -> bool:
	return side in get_open_sides()

func rotate_cw() -> void:
	if fixed:
		return
	rotation_steps = (rotation_steps + 1) % 4
	queue_redraw()
	rotated.emit()

func set_water(value: bool) -> void:
	if has_water == value:
		return
	has_water = value
	queue_redraw()

func _input(event: InputEvent) -> void:
	if fixed or type == Type.EMPTY:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var local := to_local(get_global_mouse_position())
		if Rect2(0, 0, tile_size, tile_size).has_point(local):
			rotate_cw()
			get_viewport().set_input_as_handled()

func _draw() -> void:
	var sz := float(tile_size)
	var c := Vector2(sz * 0.5, sz * 0.5)
	var pw := sz * 0.2

	# fundo
	draw_rect(Rect2(0, 0, sz, sz), Color(0.04, 0.08, 0.2))
	draw_rect(Rect2(0, 0, sz, sz), Color(0.08, 0.18, 0.38), false, 1.5)

	if type == Type.EMPTY:
		return

	var pipe_col: Color = Color(0.25, 0.65, 1.0) if has_water else Color(0.12, 0.35, 0.65)
	var ends := {
		"N": Vector2(c.x, 0.0),
		"E": Vector2(sz,  c.y),
		"S": Vector2(c.x, sz),
		"W": Vector2(0.0, c.y),
	}

	for side in get_open_sides():
		draw_line(c, ends[side], pipe_col, pw, true)

	if get_open_sides().size() > 0:
		draw_circle(c, pw * 0.55, pipe_col)

	# marcadores de source / sink
	if type == Type.SOURCE:
		draw_circle(c, sz * 0.14, Color(0.0, 1.0, 0.85))
		draw_circle(c, sz * 0.14, Color(0.0, 1.0, 0.85), false, 2.0)
	elif type == Type.SINK:
		draw_circle(c, sz * 0.14, Color(0.3, 0.7, 1.0))
		draw_circle(c, sz * 0.14, Color(0.3, 0.7, 1.0), false, 2.0)

	# destaque se pode ser girado
	if not fixed and not has_water:
		draw_rect(Rect2(0, 0, sz, sz), Color(1, 1, 1, 0.04), false, 1.0)
