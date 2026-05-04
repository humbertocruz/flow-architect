extends Node2D

@export var dialogue_id: String = ""
@export var dialogue_file: String = ""
@export var interaction_label: String = "Falar"

@onready var interaction_area: Area2D = $InteractionArea

var _player_nearby: bool = false

func _ready() -> void:
	interaction_area.body_entered.connect(_on_body_entered)
	interaction_area.body_exited.connect(_on_body_exited)

func _unhandled_input(event: InputEvent) -> void:
	if not _player_nearby:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var click_pos = get_global_mouse_position()
		# verifica se clicou no NPC
		for area in interaction_area.get_overlapping_bodies():
			if area.name == "Player":
				_interact()
				return
		# ou se clicou diretamente na sprite do NPC
		if _click_on_sprite(click_pos):
			_interact()

func _click_on_sprite(click_pos: Vector2) -> bool:
	var sprite = get_node_or_null("Sprite2D")
	if not sprite:
		return false
	var local = to_local(click_pos)
	var rect = Rect2(-16, -32, 32, 48)
	return rect.has_point(local)

func _interact() -> void:
	if dialogue_id == "":
		return
	DialogueManager.start(dialogue_id, dialogue_file)

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		_player_nearby = true

func _on_body_exited(body: Node2D) -> void:
	if body.name == "Player":
		_player_nearby = false
