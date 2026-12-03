extends Node2D

enum RoadType
{
	MAIN,
	SECONDARY
}

const CENTER := Vector2(2048, 2048)

const ROAD_DIR = "res://assets/worlds/road/"

const MAIN_ROAD_DIR = ROAD_DIR + "main/"
const SECONDARY_ROAD_DIR = ROAD_DIR + "secondary/"

const MAIN_SCALE := 1.0
const SECONDARY_SCALE := 1.0
const TERRITORY_SIZE := 4096
const ROAD_SIZE := 256

func _ready():

	create_main_cross()

func create_main_cross() -> void:

	create_road(
		RoadType.MAIN,
		"road_cross.png",
		CENTER
	)
	

	create_vertical_axis()

	create_horizontal_axis()

func create_vertical_axis() -> void:

	for y in range(0, TERRITORY_SIZE + ROAD_SIZE, ROAD_SIZE):

		if y == CENTER.y:
			continue

		create_road(
			RoadType.MAIN,
			"road_vertical.png",
			Vector2(CENTER.x, y)
		)

func create_horizontal_axis() -> void:

	for x in range(0, TERRITORY_SIZE + ROAD_SIZE, ROAD_SIZE):

		if x == CENTER.x:
			continue

		create_road(
			RoadType.MAIN,
			"road_horizontal.png",
			Vector2(x, CENTER.y)
		)

func create_road(
	road_type: RoadType,
	file_name: String,
	pos: Vector2
) -> Sprite2D:

	var road := Sprite2D.new()

	match road_type:

		RoadType.MAIN:

			road.texture = load(
				MAIN_ROAD_DIR + file_name
			)

			road.scale = Vector2.ONE * MAIN_SCALE

		RoadType.SECONDARY:

			road.texture = load(
				SECONDARY_ROAD_DIR + file_name
			)

			road.scale = Vector2.ONE * SECONDARY_SCALE

	road.position = pos

	road.z_index = 10

	add_child(road)

	return road
