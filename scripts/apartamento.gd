extends Node2D

# Posição X aproximada que divide interior (esquerda) e exterior (direita) na imagem
const SPLIT_X := 670.0

# Posições de spawn ao entrar/sair
const SPAWN_OUTSIDE := Vector2(850, 700)
const SPAWN_INSIDE  := Vector2(350, 650)

@onready var dark_interior: ColorRect = $DarkInterior
@onready var dark_exterior: ColorRect = $DarkExterior
@onready var player: CharacterBody2D = $Player
@onready var nav_interior: NavigationRegion2D = $NavInterior
@onready var nav_exterior: NavigationRegion2D = $NavExterior

var _inside := true

func _ready() -> void:
	add_to_group("world_transition")
	_apply_state(false)

func go_outside() -> void:
	if not _inside:
		return
	_inside = false
	nav_interior.enabled = false
	nav_exterior.enabled = true
	player.global_position = SPAWN_OUTSIDE
	_tween_overlays(1.0, 0.0)

func go_inside() -> void:
	if _inside:
		return
	_inside = true
	nav_exterior.enabled = false
	nav_interior.enabled = true
	player.global_position = SPAWN_INSIDE
	_tween_overlays(0.0, 1.0)

# interior_alpha: 0=visível, 1=escuro | exterior_alpha: 0=visível, 1=escuro
func _tween_overlays(interior_target: float, exterior_target: float) -> void:
	var t := create_tween().set_parallel(true)
	t.tween_property(dark_interior, "color:a", interior_target, 0.6)
	t.tween_property(dark_exterior, "color:a", exterior_target, 0.6)

func _apply_state(animated: bool) -> void:
	var interior_a := 0.0 if _inside else 0.85
	var exterior_a := 0.85 if _inside else 0.0
	if animated:
		_tween_overlays(interior_a, exterior_a)
	else:
		dark_interior.color.a = interior_a
		dark_exterior.color.a = exterior_a
	nav_interior.enabled = _inside
	nav_exterior.enabled = not _inside
