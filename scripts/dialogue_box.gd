extends CanvasLayer

@onready var panel: Panel = $Panel
@onready var portrait: TextureRect = $Panel/Portrait
@onready var name_label: Label = $Panel/CharacterName
@onready var text_label: RichTextLabel = $Panel/DialogueText
@onready var continue_hint: Label = $Panel/ContinueHint
@onready var choices_container: VBoxContainer = $Panel/Choices
@onready var murmur_player: AudioStreamPlayer = $MurmurPlayer

const CHOICE_BUTTON_SCENE = preload("res://scenes/ui/choice_button.tscn")

enum State { IDLE, TYPING, WAITING, TOPIC_MENU }

var _state: State = State.IDLE
var _current_data: Dictionary = {}
var _current_line: Dictionary = {}
var _queue: Array = []        # linhas pendentes na sessão atual
var _available_topics: Array = []
var _after_queue_callback: Callable
var _full_text: String = ""
var _tween: Tween

func _ready() -> void:
	DialogueManager.register_box(self)
	panel.gui_input.connect(_on_panel_input)
	hide()

# --- Ponto de entrada ---

func show_dialogue(data: Dictionary) -> void:
	_current_data = data
	show()
	if data.get("type", "linear") == "topic_menu":
		_start_topic_menu(data)
	else:
		_play_lines(data.get("lines", []), _on_linear_finished)

# --- Linear ---

func _on_linear_finished() -> void:
	hide()
	_execute_action(_current_data.get("on_finish_action", ""))
	DialogueManager.finish()

func _execute_action(action: String) -> void:
	if action == "":
		return
	if action.begins_with("change_scene:"):
		get_tree().change_scene_to_file(action.substr(13))
	elif action.begins_with("call_group:"):
		var parts = action.substr(11).split(":")
		if parts.size() == 2:
			get_tree().call_group(parts[0], parts[1])

# --- Topic Menu ---

func _start_topic_menu(data: Dictionary) -> void:
	_available_topics = []
	for topic in data.get("topics", []):
		if topic.get("visible", true):
			_available_topics.append(topic.duplicate())
	var intro = data.get("intro", [])
	if intro.size() > 0:
		_play_lines(intro, _show_topic_menu)
	else:
		_show_topic_menu()

func _show_topic_menu() -> void:
	_state = State.TOPIC_MENU
	_clear_choices()
	text_label.text = ""
	continue_hint.visible = false
	name_label.text = ""
	portrait.visible = false

	for topic in _available_topics:
		var btn = CHOICE_BUTTON_SCENE.instantiate()
		btn.text = topic.get("label", "")
		btn.pressed.connect(_on_topic_selected.bind(topic))
		choices_container.add_child(btn)

	# botão de saída sempre presente
	var exit_btn = CHOICE_BUTTON_SCENE.instantiate()
	exit_btn.text = _current_data.get("exit_label", "Tchau.")
	exit_btn.pressed.connect(_on_exit_selected)
	choices_container.add_child(exit_btn)

func _on_topic_selected(topic: Dictionary) -> void:
	_clear_choices()
	# remove o tópico da lista
	_available_topics = _available_topics.filter(func(t): return t["id"] != topic["id"])
	# desbloqueia novos tópicos
	for unlock_id in topic.get("unlocks", []):
		_unlock_topic(unlock_id)
	# toca o exchange e volta para o menu
	_play_lines(topic.get("exchange", []), _show_topic_menu)

func _unlock_topic(topic_id: String) -> void:
	for topic in _current_data.get("topics", []):
		if topic["id"] == topic_id and not _topic_in_available(topic_id):
			_available_topics.append(topic.duplicate())

func _topic_in_available(topic_id: String) -> bool:
	return _available_topics.any(func(t): return t["id"] == topic_id)

func _on_exit_selected() -> void:
	_clear_choices()
	var outro = _current_data.get("outro", [])
	if outro.size() > 0:
		_play_lines(outro, _finish_topic_menu)
	else:
		_finish_topic_menu()

func _finish_topic_menu() -> void:
	hide()
	DialogueManager.finish()

# --- Engine de linhas (compartilhado entre linear e exchanges) ---

func _play_lines(lines: Array, on_done: Callable) -> void:
	_queue = lines.duplicate()
	_after_queue_callback = on_done
	_advance_queue()

func _advance_queue() -> void:
	if _queue.is_empty():
		_after_queue_callback.call()
		return
	var line: Dictionary = _queue.pop_front()
	_current_line = line
	var char_id = line.get("character", _current_data.get("character", ""))
	var char_data = DialogueManager.get_character(char_id)
	_setup_portrait(char_data)
	_type_text(line.get("text", ""), char_data)

func _setup_portrait(char_data: Dictionary) -> void:
	name_label.text = char_data.get("name", "")
	var portrait_path = char_data.get("portrait", "")
	if portrait_path != "":
		portrait.texture = load(portrait_path)
		portrait.visible = true
	else:
		portrait.visible = false

func _type_text(text: String, char_data: Dictionary) -> void:
	_state = State.TYPING
	_full_text = text
	text_label.text = ""
	continue_hint.visible = false
	var speed: float = char_data.get("murmur_speed", 0.05)
	if _tween:
		_tween.kill()
	_tween = create_tween()
	for i in range(text.length()):
		_tween.tween_callback(_reveal_char.bind(text, i)).set_delay(speed)
	_tween.tween_callback(_on_typing_done)

func _reveal_char(text: String, index: int) -> void:
	text_label.text = text.left(index + 1)
	var ch = text[index]
	if ch not in [" ", ".", ",", "*", "(", ")", "-"]:
		_play_murmur()

func _on_typing_done() -> void:
	var choices: Array = _current_line.get("choices", [])
	if choices.size() > 0:
		_state = State.TOPIC_MENU
		_show_line_choices(choices)
	else:
		_state = State.WAITING
		continue_hint.visible = true

func _show_line_choices(choices: Array) -> void:
	_clear_choices()
	continue_hint.visible = false
	for choice in choices:
		var btn = CHOICE_BUTTON_SCENE.instantiate()
		btn.text = choice.get("text", "")
		btn.pressed.connect(_on_line_choice_selected.bind(choice))
		choices_container.add_child(btn)

func _on_line_choice_selected(choice: Dictionary) -> void:
	_clear_choices()
	var next_id: String = choice.get("next", "")
	if next_id != "":
		DialogueManager.next(next_id)

func _play_murmur() -> void:
	if murmur_player.stream == null:
		return
	murmur_player.pitch_scale = 1.0 + randf_range(-0.05, 0.05)
	murmur_player.play()

# --- Input ---

func _on_panel_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	match _state:
		State.TYPING:
			if _tween:
				_tween.kill()
			text_label.text = _full_text
			_on_typing_done()
		State.WAITING:
			_state = State.IDLE
			continue_hint.visible = false
			_advance_queue()

func _clear_choices() -> void:
	for child in choices_container.get_children():
		child.queue_free()
