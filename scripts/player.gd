extends CharacterBody2D

const SPEED = 150.0

@onready var nav_agent: NavigationAgent2D = $NavigationAgent2D
@onready var sprite: AnimatedSprite2D = get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D \
	if has_node("AnimatedSprite2D") else get_node_or_null("AnimatedSprite2D2") as AnimatedSprite2D

var is_moving := false
var click_indicator: Node2D

func _ready() -> void:
	nav_agent.velocity_computed.connect(_on_velocity_computed)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var target = get_global_mouse_position()
		nav_agent.target_position = target
		is_moving = true
		if click_indicator:
			click_indicator.show_at(target)

func _physics_process(_delta: float) -> void:
	if not is_moving:
		return

	if nav_agent.is_navigation_finished():
		is_moving = false
		_play_animation("idle")
		return

	var next_pos = nav_agent.get_next_path_position()
	var direction = (next_pos - global_position).normalized()
	nav_agent.velocity = direction * SPEED

func _on_velocity_computed(safe_velocity: Vector2) -> void:
	velocity = safe_velocity
	move_and_slide()
	_update_animation(safe_velocity)

func _update_animation(vel: Vector2) -> void:
	if not sprite:
		return
	if vel.length() < 1.0:
		_play_animation("idle")
		return
	if vel.x != 0:
		sprite.flip_h = vel.x < 0
	if abs(vel.y) > abs(vel.x):
		_play_animation("walk_up" if vel.y < 0 else "walk_down")
	else:
		_play_animation("walk_side")

func _play_animation(anim: String) -> void:
	if not sprite or not sprite.sprite_frames:
		return
	if sprite.sprite_frames.has_animation(anim) and sprite.animation != anim:
		sprite.play(anim)
