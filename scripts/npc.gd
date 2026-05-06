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
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	for body in interaction_area.get_overlapping_bodies():
		if body.name == "Player":
			get_viewport().set_input_as_handled()
			_interact()
			return
	if _click_on_sprite(get_global_mouse_position()):
		get_viewport().set_input_as_handled()
		_interact()

func _click_on_sprite(click_pos: Vector2) -> bool:
	var sprite = get_node_or_null("Sprite2D")
	if not sprite or not sprite.texture:
		return false
	var local = sprite.to_local(click_pos)
	var tex = sprite.texture
	var half_w = tex.get_width() / 2.0
	var half_h = tex.get_height() / 2.0
	return Rect2(-half_w, -half_h, tex.get_width(), tex.get_height()).has_point(local)

func _interact() -> void:
	if dialogue_id == "":
		return
	DialogueManager.start(dialogue_id, dialogue_file, self)

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		_player_nearby = true

func _on_body_exited(body: Node2D) -> void:
	if body.name == "Player":
		_player_nearby = false
