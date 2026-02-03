extends CharacterBody2D

signal hit_received(attacker: Node)

@export var is_player: bool = false
@export var display_name: String = "Fighter"
@export var base_color: Color = Color(0.2, 0.2, 0.2)

var target: Node2D
var health: int = 100

const SPEED := 220.0
const JUMP_VELOCITY := -360.0
const GRAVITY := 900.0
const ATTACK_RANGE := 70.0
const ATTACK_DAMAGE := 12
const ATTACK_ACTIVE_TIME := 0.18
const ATTACK_COOLDOWN := 0.55

var facing: float = 1.0
var attack_time_left := 0.0
var attack_cooldown_left := 0.0
var did_hit_this_attack := false

@onready var visual: Node2D = $Visual

func _physics_process(delta: float) -> void:
	var move_direction := _get_move_direction()
	if move_direction != 0:
		facing = sign(move_direction)

	if not is_on_floor():
		velocity.y += GRAVITY * delta
	else:
		if _wants_jump():
			velocity.y = JUMP_VELOCITY

	velocity.x = move_direction * SPEED
	_move_attack_timers(delta)
	_move_and_slide()
	_update_visual()

func _get_move_direction() -> float:
	if is_player:
		return Input.get_action_strength("move_right") - Input.get_action_strength("move_left")

	if target == null or health <= 0:
		return 0.0

	var distance := target.global_position.x - global_position.x
	if abs(distance) > ATTACK_RANGE:
		return sign(distance)

	if _can_attack():
		_start_attack()
	return 0.0

func _wants_jump() -> bool:
	if not is_player:
		return false
	return Input.is_action_just_pressed("jump")

func _move_attack_timers(delta: float) -> void:
	if attack_cooldown_left > 0.0:
		attack_cooldown_left = max(attack_cooldown_left - delta, 0.0)

	if attack_time_left > 0.0:
		attack_time_left = max(attack_time_left - delta, 0.0)
		_try_hit_target()

	if is_player and Input.is_action_just_pressed("attack"):
		_start_attack()

func _can_attack() -> bool:
	return attack_cooldown_left == 0.0 and attack_time_left == 0.0

func _start_attack() -> void:
	if not _can_attack():
		return
	attack_time_left = ATTACK_ACTIVE_TIME
	attack_cooldown_left = ATTACK_COOLDOWN
	did_hit_this_attack = false

func _try_hit_target() -> void:
	if did_hit_this_attack or target == null:
		return
	var distance := target.global_position.distance_to(global_position)
	if distance > ATTACK_RANGE:
		return
	if target.has_method("take_hit"):
		target.take_hit(ATTACK_DAMAGE, self)
		did_hit_this_attack = true

func take_hit(damage: int, attacker: Node) -> void:
	health = max(health - damage, 0)
	hit_received.emit(attacker)
	if health == 0:
		velocity.x = 0.0
		attack_time_left = 0.0

func _update_visual() -> void:
	if visual.has_method("update_state"):
		visual.update_state(facing, attack_time_left > 0.0, base_color)
