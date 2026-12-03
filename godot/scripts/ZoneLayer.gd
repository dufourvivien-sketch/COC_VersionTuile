extends Node2D

const CENTER := Vector2(2048, 2048)
const ZONE_SIZE := 512
const TERRITORY_SIZE := 4096

const AGRICULTURE_POS := CENTER + Vector2(-650, -1500)

const RESOURCE_POS := CENTER + Vector2(-1450, -550)

const INDUSTRY_POS := CENTER + Vector2(950, -950)

const CONSTRUCTION_POS := CENTER + Vector2(-550, 550)

const VILLAGE_POS := CENTER + Vector2(1200, 1200)

const MILITARY_POS := CENTER + Vector2(-1400, 1400)

func _ready():

	create_zone(
		"res://assets/worlds/zones/agricole/spring.png",
		AGRICULTURE_POS
	)

	create_zone(
		"res://assets/worlds/zones/matierePremiere/spring.png",
		RESOURCE_POS
	)

	create_zone(
		"res://assets/worlds/zones/indus/spring.png",
		INDUSTRY_POS
	)

	create_zone(
		"res://assets/worlds/zones/construction/spring.png",
		CONSTRUCTION_POS
	)

	create_zone(
		"res://assets/worlds/zones/village/spring.png",
		VILLAGE_POS
	)

	create_zone(
		"res://assets/worlds/zones/arme/spring.png",
		MILITARY_POS
	)

func create_zone(
	texture_path: String,
	pos: Vector2
):

	var zone := Sprite2D.new()

	zone.texture = load(texture_path)

	zone.position = pos

	zone.z_index = 20

	add_child(zone)
