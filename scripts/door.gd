extends Area2D

@export var confirm_dialogue: String = "sair_confirmacao"
@export var dialogue_file: String = "global"

func _ready() -> void:
	input_pickable = true
	input_event.connect(_on_input_event)

func _on_input_event(_viewport, event: InputEvent, _shape_idx) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		DialogueManager.start(confirm_dialogue, dialogue_file)
