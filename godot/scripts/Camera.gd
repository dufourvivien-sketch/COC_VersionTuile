extends Camera2D

@export var zoom_speed := 0.05
@export var min_zoom := 0.1
@export var max_zoom := 2.0

var dragging := false
			
func _unhandled_input(event):

	# Zoom
	if event is InputEventMouseButton:

		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			var z := zoom.x - zoom_speed
			z = clamp(z, min_zoom, max_zoom)
			zoom = Vector2(z, z)

		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			var z := zoom.x + zoom_speed
			z = clamp(z, min_zoom, max_zoom)
			zoom = Vector2(z, z)

		# Début / fin du drag
		elif event.button_index == MOUSE_BUTTON_MIDDLE:
			dragging = event.pressed

	# Déplacement caméra
	if dragging and event is InputEventMouseMotion:
		position -= event.relative / zoom.x
