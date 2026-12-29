class_name RoadLayer
extends Node2D

const CENTER := Vector2(2048, 2048)
const ROAD_DIR := "res://assets/worlds/road/main/"
const TERRITORY_SIZE := 4096
const ROAD_SIZE := 256
const ROAD_HALF_SIZE := 128
const MAIN_ROAD_HALF_WIDTH := 40.0

var connecting_road_segments: Array[PackedVector2Array] = []


func _ready() -> void:
	create_main_cross()
	create_zone_connections()


func create_main_cross() -> void:
	create_road("road_cross.png", CENTER)
	create_vertical_axis()
	create_horizontal_axis()


func create_vertical_axis() -> void:
	var start_cap := create_road(
		"road_vertical.png",
		Vector2(CENTER.x, ROAD_HALF_SIZE / 2.0)
	)
	start_cap.scale.y *= 0.5

	for y in range(ROAD_SIZE, TERRITORY_SIZE, ROAD_SIZE):
		if y == CENTER.y:
			continue
		create_road("road_vertical.png", Vector2(CENTER.x, y))

	var end_cap := create_road(
		"road_vertical.png",
		Vector2(CENTER.x, TERRITORY_SIZE - ROAD_HALF_SIZE / 2.0)
	)
	end_cap.scale.y *= 0.5


func create_horizontal_axis() -> void:
	var start_cap := create_road(
		"road_horizontal.png",
		Vector2(ROAD_HALF_SIZE / 2.0, CENTER.y)
	)
	start_cap.scale.x *= 0.5

	for x in range(ROAD_SIZE, TERRITORY_SIZE, ROAD_SIZE):
		if x == CENTER.x:
			continue
		create_road("road_horizontal.png", Vector2(x, CENTER.y))

	var end_cap := create_road(
		"road_horizontal.png",
		Vector2(TERRITORY_SIZE - ROAD_HALF_SIZE / 2.0, CENTER.y)
	)
	end_cap.scale.x *= 0.5


func create_zone_connections() -> void:
	var zone_layer := get_node("../ZoneLayer") as ZoneLayer
	var zone_radius := zone_layer.get_zone_radius()
	var main_west := CENTER.x - MAIN_ROAD_HALF_WIDTH
	var main_east := CENTER.x + MAIN_ROAD_HALF_WIDTH
	var main_north := CENTER.y - MAIN_ROAD_HALF_WIDTH
	var main_south := CENTER.y + MAIN_ROAD_HALF_WIDTH

	create_axis_path(
		ZoneLayer.AGRICULTURE_POS + Vector2(zone_radius, 0),
		Vector2(main_west, ZoneLayer.AGRICULTURE_POS.y)
	)

	create_axis_path(
		ZoneLayer.RESOURCE_POS + Vector2(zone_radius, 0),
		Vector2(main_west, ZoneLayer.RESOURCE_POS.y)
	)
	create_axis_path(
		ZoneLayer.RESOURCE_POS + Vector2(0, zone_radius),
		Vector2(ZoneLayer.RESOURCE_POS.x, main_north)
	)

	create_axis_path(
		Vector2(main_east, ZoneLayer.INDUSTRY_POS.y),
		ZoneLayer.INDUSTRY_POS - Vector2(zone_radius, 0)
	)
	create_axis_path(
		ZoneLayer.INDUSTRY_POS + Vector2(0, zone_radius),
		Vector2(ZoneLayer.INDUSTRY_POS.x, main_north)
	)

	create_axis_path(
		Vector2(ZoneLayer.CONSTRUCTION_POS.x, main_south),
		ZoneLayer.CONSTRUCTION_POS - Vector2(0, zone_radius)
	)
	create_axis_path(
		ZoneLayer.CONSTRUCTION_POS + Vector2(zone_radius, 0),
		Vector2(main_west, ZoneLayer.CONSTRUCTION_POS.y)
	)

	create_axis_path(
		Vector2(ZoneLayer.VILLAGE_POS.x, main_south),
		ZoneLayer.VILLAGE_POS - Vector2(0, zone_radius)
	)
	create_axis_path(
		ZoneLayer.CASTLE_POS + Vector2(0, ZoneLayer.CASTLE_RADIUS.y),
		Vector2(ZoneLayer.CASTLE_POS.x, ZoneLayer.VILLAGE_POS.y)
	)
	create_axis_path(
		Vector2(ZoneLayer.CASTLE_POS.x, ZoneLayer.VILLAGE_POS.y),
		ZoneLayer.VILLAGE_POS - Vector2(zone_radius, 0)
	)

	create_axis_path(
		Vector2(ZoneLayer.CASTLE_POS.x - ZoneLayer.CASTLE_RADIUS.x, ZoneLayer.CASTLE_POS.y),
		Vector2(main_east, ZoneLayer.CASTLE_POS.y)
	)

	create_axis_path(
		ZoneLayer.MILITARY_POS + Vector2(zone_radius, 0),
		Vector2(main_west, ZoneLayer.MILITARY_POS.y)
	)


func create_axis_path(start: Vector2, finish: Vector2) -> void:
	var horizontal := is_equal_approx(start.y, finish.y)
	if not horizontal and not is_equal_approx(start.x, finish.x):
		push_error("Les routes doivent être horizontales ou verticales.")
		return

	var distance := start.distance_to(finish)
	if distance <= 0.0:
		return

	connecting_road_segments.append(PackedVector2Array([start, finish]))
	var segment_count := int(ceil(distance / ROAD_SIZE))
	var segment_length := distance / segment_count
	var file_name := "road_horizontal.png" if horizontal else "road_vertical.png"

	for segment_index in range(segment_count):
		var segment_offset := (segment_index + 0.5) * segment_length
		var position := start.lerp(finish, segment_offset / distance)
		var road := create_road(file_name, position)
		var segment_scale := segment_length / ROAD_SIZE
		if horizontal:
			road.scale.x *= segment_scale
		else:
			road.scale.y *= segment_scale


func is_position_on_road(position: Vector2, clearance: float) -> bool:
	if (
		absf(position.x - CENTER.x) <= MAIN_ROAD_HALF_WIDTH + clearance
		or absf(position.y - CENTER.y) <= MAIN_ROAD_HALF_WIDTH + clearance
	):
		return true

	for segment in connecting_road_segments:
		var start := segment[0]
		var direction := segment[1] - start
		var projection := clampf(
			(position - start).dot(direction) / direction.length_squared(),
			0.0,
			1.0
		)
		if (
			position.distance_to(start + direction * projection)
			<= clearance + MAIN_ROAD_HALF_WIDTH
		):
			return true

	return false


func create_road(file_name: String, position: Vector2) -> Sprite2D:
	var texture_path := ROAD_DIR.path_join(file_name)
	var texture := load(texture_path) as Texture2D
	if texture == null:
		push_error("Texture de route introuvable : %s" % texture_path)
		return null

	var road := Sprite2D.new()
	road.texture = texture
	road.position = position
	road.z_index = 10
	add_child(road)
	return road
