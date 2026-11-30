extends Node2D

func _ready():

	for i in range(15):

		create_road(
			"res://assets/worlds/road/road_horizontal.png",
			Vector2(
				500 + i * 64,
				1000
			)
		)

func create_road(
	texture_path: String,
	pos: Vector2
):

	var road := Sprite2D.new()

	road.texture = load(texture_path)

	road.position = pos

	road.scale = Vector2(8, 8)

	road.z_index = 100

	add_child(road)
