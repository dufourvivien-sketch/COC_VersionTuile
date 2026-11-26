extends Node2D

@export var map_width := 1280
@export var map_height := 1280

@export var border_color := Color.WHITE
@export var border_width := 3.0

@export var dash_length := 20.0
@export var gap_length := 10.0

func _ready() -> void:
	queue_redraw()

func _draw() -> void:
	var mid_x = map_width / 2.0
	var mid_y = map_height / 2.0

	# Frontière verticale
	draw_dashed_line_custom(
		Vector2(mid_x, 0),
		Vector2(mid_x, map_height)
	)

	# Frontière horizontale
	draw_dashed_line_custom(
		Vector2(0, mid_y),
		Vector2(map_width, mid_y)
	)

func draw_dashed_line_custom(from: Vector2, to: Vector2) -> void:
	var direction = (to - from).normalized()
	var total_length = from.distance_to(to)

	var current_length = 0.0

	while current_length < total_length:
		var start_point = from + direction * current_length

		var end_length = min(
			current_length + dash_length,
			total_length
		)

		var end_point = from + direction * end_length

		draw_line(
			start_point,
			end_point,
			border_color,
			border_width
		)

		current_length += dash_length + gap_length
