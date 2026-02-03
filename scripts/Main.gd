extends Node2D

@onready var player := $Player
@onready var enemy := $Enemy
@onready var hud_label: Label = $HUD/Label

const ARENA_SIZE := Vector2(960, 540)
const GROUND_Y := 480.0

func _ready() -> void:
	player.is_player = true
	player.display_name = "Shadow Warrior"
	player.base_color = Color(0.1, 0.1, 0.15)
	player.target = enemy

	enemy.is_player = false
	enemy.display_name = "Crimson Viper"
	enemy.base_color = Color(0.6, 0.1, 0.1)
	enemy.target = player

	player.hit_received.connect(_on_hit_received)
	enemy.hit_received.connect(_on_hit_received)
	queue_redraw()

func _process(_delta: float) -> void:
	hud_label.text = "%s HP: %d   |   %s HP: %d" % [
		player.display_name,
		player.health,
		enemy.display_name,
		enemy.health,
	]

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, ARENA_SIZE), Color(0.07, 0.07, 0.1))
	draw_rect(Rect2(Vector2(0, GROUND_Y), Vector2(ARENA_SIZE.x, 80)), Color(0.12, 0.12, 0.16))
	draw_line(Vector2(0, GROUND_Y), Vector2(ARENA_SIZE.x, GROUND_Y), Color(0.3, 0.3, 0.4), 2.0)

func _on_hit_received(attacker: Node) -> void:
	if attacker == player:
		hud_label.text = "Critical hit!"
