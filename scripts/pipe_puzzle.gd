extends CanvasLayer

signal puzzle_solved

const PipeTileScript = preload("res://scripts/pipe_tile.gd")

@onready var overlay: ColorRect     = $Overlay
@onready var panel: Panel           = $Panel
@onready var title_label: Label     = $Panel/Title
@onready var subtitle_label: Label  = $Panel/Subtitle
@onready var grid_root: Node2D      = $Panel/Grid
@onready var status_label: Label    = $Panel/Status

var _grid: Array  = []  # Array[Array[Node2D]]
var _cols: int    = 0
var _rows: int    = 0
var _tile_size: int = 96
var _source: Vector2i
var _sink: Vector2i
var _data: Dictionary = {}
var _solved: bool = false

const TYPE_MAP := {
	"empty":      PipeTileScript.Type.EMPTY,
	"straight":   PipeTileScript.Type.STRAIGHT,
	"elbow":      PipeTileScript.Type.ELBOW,
	"t":          PipeTileScript.Type.T_JUNCTION,
	"cross":      PipeTileScript.Type.CROSS,
	"source":     PipeTileScript.Type.SOURCE,
	"sink":       PipeTileScript.Type.SINK,
}

# ── Abertura ────────────────────────────────────────────────

func open(puzzle_path: String) -> void:
	var file := FileAccess.open(puzzle_path, FileAccess.READ)
	if not file:
		push_error("Puzzle file not found: " + puzzle_path)
		return
	_data = JSON.parse_string(file.get_as_text())
	_solved = false
	title_label.text    = _data.get("title", "")
	subtitle_label.text = _data.get("subtitle", "")
	status_label.text   = ""
	show()
	# build depois do show para panel.size estar correto
	call_deferred("_build_grid")

func _build_grid() -> void:
	for child in grid_root.get_children():
		child.queue_free()
	_grid.clear()

	_cols = _data["cols"]
	_rows = _data["rows"]
	_tile_size = _data.get("tile_size", 96)

	# centraliza o grid no panel
	var grid_w := _cols * _tile_size
	var grid_h := _rows * _tile_size
	var panel_size: Vector2 = panel.size
	grid_root.position = Vector2(
		(panel_size.x - grid_w) * 0.5,
		80.0
	)

	var raw_tiles: Array = _data["tiles"]
	for row in range(_rows):
		var tile_row: Array = []
		for col in range(_cols):
			var td = raw_tiles[row][col]
			var tile := Node2D.new()
			tile.set_script(PipeTileScript)
			tile.position = Vector2(col * _tile_size, row * _tile_size)

			var t_type: int = PipeTileScript.Type.EMPTY
			var t_rot: int  = 0
			var t_fixed: bool = false

			if td is Dictionary:
				t_type  = TYPE_MAP.get(td.get("type", "empty"), PipeTileScript.Type.EMPTY)
				t_rot   = td.get("rotation", 0)
				t_fixed = td.get("fixed", false)
			elif td is String and td != "empty":
				t_type = TYPE_MAP.get(td, PipeTileScript.Type.EMPTY)

			tile.setup(t_type, t_rot, t_fixed, _tile_size)
			tile.rotated.connect(_on_tile_rotated)

			if t_type == PipeTileScript.Type.SOURCE:
				_source = Vector2i(col, row)
			elif t_type == PipeTileScript.Type.SINK:
				_sink = Vector2i(col, row)

			grid_root.add_child(tile)
			tile_row.append(tile)
		_grid.append(tile_row)

# ── Verificação de solução (BFS) ─────────────────────────────

func _on_tile_rotated() -> void:
	_clear_water()
	if _check_solution():
		_animate_water()

func _check_solution() -> bool:
	var visited := {}
	var queue: Array[Vector2i] = [_source]
	visited[_source] = true

	while queue.size() > 0:
		var pos: Vector2i = queue.pop_front()
		if pos == _sink:
			return true
		var tile = _get_tile(pos)
		if not tile:
			continue
		for side in tile.get_open_sides():
			var neighbor := _neighbor(pos, side)
			if visited.has(neighbor):
				continue
			var nb_tile = _get_tile(neighbor)
			if not nb_tile:
				continue
			var opposite: String = PipeTileScript.OPPOSITE[side]
			if nb_tile.has_side(opposite):
				visited[neighbor] = true
				queue.append(neighbor)
	return false

func _get_connected_path() -> Array:
	# BFS que retorna o caminho de source até sink
	var visited := {}
	var parent := {}
	var queue: Array[Vector2i] = [_source]
	visited[_source] = true

	while queue.size() > 0:
		var pos: Vector2i = queue.pop_front()
		if pos == _sink:
			var path: Array[Vector2i] = []
			var cur := pos
			while parent.has(cur):
				path.append(cur)
				cur = parent[cur]
			path.append(_source)
			return path
		var tile = _get_tile(pos)
		if not tile:
			continue
		for side in tile.get_open_sides():
			var neighbor := _neighbor(pos, side)
			if visited.has(neighbor):
				continue
			var nb_tile = _get_tile(neighbor)
			if not nb_tile:
				continue
			if nb_tile.has_side(PipeTileScript.OPPOSITE[side]):
				visited[neighbor] = true
				parent[neighbor] = pos
				queue.append(neighbor)
	return []

func _clear_water() -> void:
	for row in _grid:
		for tile in row:
			tile.set_water(false)

func _animate_water() -> void:
	var path: Array = _get_connected_path()
	if path.is_empty():
		return
	path.reverse()
	var delay := 0.0
	for pos in path:
		var tile = _get_tile(pos)
		if tile:
			var t := create_tween()
			t.tween_callback(tile.set_water.bind(true)).set_delay(delay)
			delay += 0.08
	# após animação, marca como resolvido
	var finish := create_tween()
	finish.tween_callback(_on_solved).set_delay(delay + 0.3)

func _on_solved() -> void:
	if _solved:
		return
	_solved = true
	status_label.text = "Consertado!"
	puzzle_solved.emit()
	var t := create_tween()
	t.tween_callback(_finish).set_delay(1.8)

func _finish() -> void:
	hide()
	var dlg_id: String   = _data.get("on_solved_dialogue", "")
	var dlg_file: String = _data.get("on_solved_dialogue_file", "")
	if dlg_id != "":
		DialogueManager.start(dlg_id, dlg_file)

# ── Helpers ──────────────────────────────────────────────────

func _get_tile(pos: Vector2i) -> Node2D:
	if pos.y < 0 or pos.y >= _rows or pos.x < 0 or pos.x >= _cols:
		return null
	return _grid[pos.y][pos.x]

func _neighbor(pos: Vector2i, side: String) -> Vector2i:
	match side:
		"N": return pos + Vector2i(0, -1)
		"S": return pos + Vector2i(0,  1)
		"E": return pos + Vector2i(1,  0)
		"W": return pos + Vector2i(-1, 0)
	return pos

# ── Fechar com ESC ───────────────────────────────────────────

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel"):
		hide()
		get_viewport().set_input_as_handled()
