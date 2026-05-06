extends Node

signal dialogue_started
signal dialogue_finished

const CHARACTERS_PATH = "res://data/characters.json"
const DIALOGUES_DIR = "res://data/dialogues/"

var characters: Dictionary = {}
var _dialogues: Dictionary = {}
var _box: Node

func _ready() -> void:
	_load_characters()

func _load_characters() -> void:
	var file = FileAccess.open(CHARACTERS_PATH, FileAccess.READ)
	if file:
		characters = JSON.parse_string(file.get_as_text())

func _load_dialogue_file(file_name: String) -> void:
	if _dialogues.has(file_name):
		return
	var path = DIALOGUES_DIR + file_name + ".json"
	var file = FileAccess.open(path, FileAccess.READ)
	if not file:
		push_error("Dialogue file not found: " + path)
		return
	var list: Array = JSON.parse_string(file.get_as_text())
	for entry in list:
		_dialogues[entry["id"]] = entry

func start(dialogue_id: String, file_name: String = "", speaker: Node2D = null) -> void:
	if file_name != "":
		_load_dialogue_file(file_name)
	if not _dialogues.has(dialogue_id):
		push_error("Dialogue not found: " + dialogue_id)
		return
	if not _box:
		push_error("DialogueBox not registered. Call DialogueManager.register_box(node).")
		return
	dialogue_started.emit()
	_box.show_dialogue(_dialogues[dialogue_id], speaker)

func next(next_id: String) -> void:
	if not _dialogues.has(next_id):
		push_error("Next dialogue not found: " + next_id)
		return
	_box.show_dialogue(_dialogues[next_id])

func finish() -> void:
	dialogue_finished.emit()

func register_box(box: Node) -> void:
	_box = box

func get_character(id: String) -> Dictionary:
	return characters.get(id, {
		"name": id,
		"portrait": "",
		"murmur_pitch": 1.0,
		"murmur_speed": 0.05
	})
