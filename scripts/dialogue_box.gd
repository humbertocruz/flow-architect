extends CanvasLayer

@onready var panel: Panel = $Panel
@onready var portrait: TextureRect = $Panel/Portrait
@onready var name_label: Label = $Panel/CharacterName
@onready var text_label: RichTextLabel = $Panel/DialogueText
@onready var continue_hint: Label = $Panel/ContinueHint
@onready var choices_container: VBoxContainer = $Panel/Choices
@onready var murmur_player: AudioStreamPlayer = $MurmurPlayer

const CHOICE_BUTTON_SCENE = preload("res://scenes/ui/choice_button.tscn")

var _lines: Array = []
var _current_line: int = 0
var _character: Dictionary = {}
var _is_typing: bool = false
var _full_text: String = ""
var _tween: Tween

func _ready() -> void:
	DialogueManager.register_box(self)
	hide()

func show_dialogue(data: Dictionary) -> void:
	_character = DialogueManager.get_character(data.get("character", ""))
	_lines = data.get("lines", [])
	_current_line = 0
	_setup_character()
	show()
	_show_line()

func _setup_character() -> void:
	name_label.text = _character.get("name", "")
	var portrait_path = _character.get("portrait", "")
	if portrait_path != "":
		portrait.texture = load(portrait_path)
		portrait.visible = true
	else:
		portrait.visible = false

func _show_line() -> void:
	if _current_line >= _lines.size():
		_finish()
		return

	_clear_choices()
	continue_hint.visible = false

	var line: Dictionary = _lines[_current_line]
	_full_text = line.get("text", "")
	_type_text(_full_text)

func _type_text(text: String) -> void:
	_is_typing = true
	text_label.text = ""
	var speed: float = _character.get("murmur_speed", 0.05)

	if _tween:
		_tween.kill()
	_tween = create_tween()

	for i in range(text.length()):
		_tween.tween_callback(_reveal_char.bind(text, i)).set_delay(speed)

	_tween.tween_callback(_on_typing_finished)

func _reveal_char(text: String, index: int) -> void:
	text_label.text = text.left(index + 1)
	var ch = text[index]
	if ch != " " and ch != "." and ch != "," and ch != "*" and ch != "(":
		_play_murmur()

func _play_murmur() -> void:
	if murmur_player.stream == null:
		return
	murmur_player.pitch_scale = _character.get("murmur_pitch", 1.0) + randf_range(-0.05, 0.05)
	murmur_player.play()

func _on_typing_finished() -> void:
	_is_typing = false
	var line: Dictionary = _lines[_current_line]
	var choices = line.get("choices", null)

	if choices:
		_show_choices(choices)
	else:
		continue_hint.visible = true

func _show_choices(choices: Array) -> void:
	for choice in choices:
		var btn = CHOICE_BUTTON_SCENE.instantiate()
		btn.text = choice.get("text", "")
		var next_id = choice.get("next", "")
		btn.pressed.connect(_on_choice_selected.bind(next_id))
		choices_container.add_child(btn)

func _on_choice_selected(next_id: String) -> void:
	_clear_choices()
	DialogueManager.next(next_id)

func _clear_choices() -> void:
	for child in choices_container.get_children():
		child.queue_free()

func _finish() -> void:
	var last_line = _lines[_lines.size() - 1] if _lines.size() > 0 else {}
	var next_dialogue = last_line.get("next_dialogue", "")
	hide()
	if next_dialogue != "":
		DialogueManager.next(next_dialogue)
	else:
		DialogueManager.finish()

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if _is_typing:
			# skip para o texto completo
			if _tween:
				_tween.kill()
			text_label.text = _full_text
			_on_typing_finished()
		elif choices_container.get_child_count() == 0:
			_current_line += 1
			_show_line()
		get_viewport().set_input_as_handled()
