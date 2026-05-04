extends Area2D

var _used := false

func _ready() -> void:
	input_pickable = true
	input_event.connect(_on_input_event)

func _on_input_event(_viewport, event: InputEvent, _shape_idx) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if _used:
			return
		# primeira interação: diálogo de descoberta + abre puzzle
		DialogueManager.start("acordar", "ep1_intro")
		DialogueManager.dialogue_finished.connect(_open_puzzle, CONNECT_ONE_SHOT)

func _open_puzzle() -> void:
	_used = true
	var puzzle = get_tree().get_first_node_in_group("pipe_puzzle")
	if puzzle:
		puzzle.open("res://data/puzzles/tutorial_pia.json")
