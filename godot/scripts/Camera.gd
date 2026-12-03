extends Camera2D

@export var zoom_speed := 0.05
@export var min_zoom := 0.1
@export var max_zoom := 2.0

func _unhandled_input(event):

	if event is InputEventMouseButton:

		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			var z := zoom.x - zoom_speed
			z = clamp(z, min_zoom, max_zoom)
			zoom = Vector2(z, z)

		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			var z := zoom.x + zoom_speed
			z = clamp(z, min_zoom, max_zoom)
			zoom = Vector2(z, z)
