extends Node2D

var facing: float = 1.0
var is_attacking := false
var base_color: Color = Color(0.2, 0.2, 0.2)

func update_state(new_facing: float, new_attacking: bool, new_color: Color) -> void:
	facing = new_facing
	is_attacking = new_attacking
	base_color = new_color
	queue_redraw()

func _draw() -> void:
	var stroke := 3.0
	var highlight := base_color.lightened(0.4)
	var attack_color := highlight if is_attacking else base_color

	var head_center := Vector2(0, -30)
	draw_circle(head_center, 9, attack_color)

	var neck := Vector2(0, -22)
	var torso_end := Vector2(0, 8)
	draw_line(neck, torso_end, base_color, stroke)

	var shoulder := Vector2(0, -16)
	var arm_offset := Vector2(16 * facing, -6 if is_attacking else 4)
	draw_line(shoulder, shoulder + arm_offset, attack_color, stroke)
	draw_line(shoulder, shoulder + Vector2(-12 * facing, 8), base_color, stroke)

	var hip := Vector2(0, 8)
	draw_line(hip, hip + Vector2(10 * facing, 22), base_color, stroke)
	draw_line(hip, hip + Vector2(-12 * facing, 20), base_color, stroke)
