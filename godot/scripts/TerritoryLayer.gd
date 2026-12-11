extends Node2D

const GRID_SIZE := 4
const MAP_SIZE := 4096
const TERRITORY_SIZE := MAP_SIZE / GRID_SIZE

@export var border_color := Color(1.0, 1.0, 1.0, 0.75)
@export var border_width := 3.0
@export var show_coordinates := true

var territories: Dictionary = {}


class Territory:
	var id: String
	var name: String
	var grid_position: Vector2i
	var biome: int

	func _init(
		p_id: String,
		p_name: String,
		p_grid_position: Vector2i,
		p_biome: int
	) -> void:
		id = p_id
		name = p_name
		grid_position = p_grid_position
		biome = p_biome


func _ready() -> void:
	build_territories()
	queue_redraw()


func build_territories() -> void:
	territories.clear()

	var biome_names := [
		"plains",
		"forest",
		"mountains",
		"marsh"
	]

	for y in range(GRID_SIZE):
		for x in range(GRID_SIZE):
			var grid_position := Vector2i(x, y)
			var biome_index := (x + y * 2) % biome_names.size()
			var territory_id := "T_%02d_%02d" % [x + 1, y + 1]
			var territory_name := "Territoire %d-%d" % [x + 1, y + 1]

			territories[grid_position] = Territory.new(
				territory_id,
				territory_name,
				grid_position,
				biome_index
			)


func get_territory(grid_position: Vector2i) -> Territory:
	return territories.get(grid_position)


func get_territory_at_world_position(world_position: Vector2) -> Territory:
	if (
		world_position.x < 0
		or world_position.y < 0
		or world_position.x >= MAP_SIZE
		or world_position.y >= MAP_SIZE
	):
		return null

	var grid_position := Vector2i(
		int(world_position.x / TERRITORY_SIZE),
		int(world_position.y / TERRITORY_SIZE)
	)

	return get_territory(grid_position)


func get_territory_rect(grid_position: Vector2i) -> Rect2:
	return Rect2(
		Vector2(
			grid_position.x * TERRITORY_SIZE,
			grid_position.y * TERRITORY_SIZE
		),
		Vector2(TERRITORY_SIZE, TERRITORY_SIZE)
	)


func _draw() -> void:
	for y in range(GRID_SIZE):
		for x in range(GRID_SIZE):
			var grid_position := Vector2i(x, y)
			var rect := get_territory_rect(grid_position)
			var territory: Territory = territories[grid_position]

			draw_rect(rect, border_color, false, border_width)

			if show_coordinates:
				draw_string(
					ThemeDB.fallback_font,
					rect.position + Vector2(24, 48),
					territory.id,
					HORIZONTAL_ALIGNMENT_LEFT,
					-1,
					24,
					border_color
				)
