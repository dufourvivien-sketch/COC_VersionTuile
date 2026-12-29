extends Camera2D

@export var zoom_speed := 0.05
@export var min_zoom := 0.10
@export var max_zoom := 2.0

@export var edge_scroll_speed := 1200.0
@export var edge_size := 20

@export var drag_speed := 1.0

const MAP_SIZE := 4096

var dragging := false

func _process(delta):
	if get_viewport().gui_get_hovered_control() != null:
		return

	var mouse_pos = get_viewport().get_mouse_position()
	var viewport_size = get_viewport_rect().size

	var direction := Vector2.ZERO

	# Déplacement bord gauche
	if mouse_pos.x <= edge_size:
		direction.x -= 1

	# Déplacement bord droit
	elif mouse_pos.x >= viewport_size.x - edge_size:
		direction.x += 1

	# Déplacement bord haut
	if mouse_pos.y <= edge_size:
		direction.y -= 1

	# Déplacement bord bas
	elif mouse_pos.y >= viewport_size.y - edge_size:
		direction.y += 1

	if direction != Vector2.ZERO:
		position += direction.normalized() * edge_scroll_speed * delta

	clamp_camera()

func _input(event):

	# =========================
	# Zoom molette
	# =========================

	if event is InputEventMouseButton:

		if event.button_index == MOUSE_BUTTON_WHEEL_UP:

			var z = zoom.x - zoom_speed

			z = clamp(
				z,
				min_zoom,
				max_zoom
			)

			zoom = Vector2(z, z)

		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:

			var z = zoom.x + zoom_speed

			z = clamp(
				z,
				min_zoom,
				max_zoom
			)

			zoom = Vector2(z, z)

	# =========================
	# Début / fin drag
	# =========================

	if event is InputEventMouseButton:

		if event.button_index == MOUSE_BUTTON_LEFT:

			dragging = event.pressed

	# =========================
	# Déplacement souris
	# =========================

	if event is InputEventMouseMotion:

		if dragging:

			position -= (
				event.relative
				* drag_speed
				* zoom.x
			)

			clamp_camera()

# =========================
# Limites carte
# =========================

func clamp_camera():

	position.x = clamp(
		position.x,
		-offset.x,
		MAP_SIZE - offset.x
	)

	position.y = clamp(
		position.y,
		-offset.y,
		MAP_SIZE - offset.y
	)
