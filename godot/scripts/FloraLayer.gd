extends Node2D

const MEDIUM_FLORA_DIR := "res://assets/worlds/flora/medium"
const TERRITORY_SIZE := 4096
const EDGE_MARGIN := 140.0
const FLORA_MIN_DISTANCE := 160.0
const MAX_FLORA_RADIUS := 130.0
const FLORA_SIZE_FACTOR := 0.8

@export_range(0, 200) var medium_flora_count := 60
@export_range(0.0, 1.0) var flora_opacity := 0.82
@export_range(0.5, 2.0) var min_scale := 0.8
@export_range(0.5, 2.0) var max_scale := 1.15
@export var random_seed := 0

var zone_layer: ZoneLayer
var road_layer: RoadLayer


func _ready() -> void:
	if random_seed == 0:
		var seed_rng := RandomNumberGenerator.new()
		seed_rng.randomize()
		random_seed = seed_rng.seed

	zone_layer = get_node("../ZoneLayer") as ZoneLayer
	road_layer = get_node("../RoadLayer") as RoadLayer

	var background := get_node("../Background") as WorldBackground
	background.season_changed.connect(set_season)

	call_deferred("set_season", background.season)


func set_season(season: GameEnums.Season) -> void:
	for child in get_children():
		child.queue_free()

	var medium_textures := load_season_textures(
		MEDIUM_FLORA_DIR,
		season
	)

	if medium_textures.is_empty():
		return

	var occupied_positions: Array[Vector2] = []

	var medium_positions := generate_positions(
		season,
		medium_flora_count,
		occupied_positions,
		1
	)

	var medium_rng := RandomNumberGenerator.new()
	medium_rng.seed = random_seed + int(season) * 7919 + 1_000_003

	add_flora(
		medium_textures,
		medium_positions,
		medium_rng
	)


func add_flora(
	textures: Array[Texture2D],
	positions: Array[Vector2],
	appearance_rng: RandomNumberGenerator
) -> void:

	for flora_position in positions:
		var sprite := Sprite2D.new()

		sprite.texture = textures[
			appearance_rng.randi_range(0, textures.size() - 1)
		]

		sprite.position = flora_position

		var scale_value := appearance_rng.randf_range(
			minf(min_scale, max_scale),
			maxf(min_scale, max_scale)
		)

		sprite.scale = Vector2.ONE * scale_value * FLORA_SIZE_FACTOR
		sprite.modulate = Color(1.0, 1.0, 1.0, flora_opacity)
		sprite.z_index = 3

		add_child(sprite)


func load_season_textures(
	flora_dir: String,
	season: GameEnums.Season
) -> Array[Texture2D]:

	var season_folder := ""

	match season:
		GameEnums.Season.SPRING:
			season_folder = "spring"

		GameEnums.Season.SUMMER:
			season_folder = "summer"

		GameEnums.Season.AUTUMN:
			season_folder = "automne"

		GameEnums.Season.WINTER:
			season_folder = "winter"

	var folder_path := flora_dir.path_join(season_folder)

	var files := DirAccess.get_files_at(folder_path)
	files.sort()

	var textures: Array[Texture2D] = []

	for file_name in files:
		if file_name.get_extension().to_lower() != "png":
			continue

		var texture_path := folder_path.path_join(file_name)
		var texture := load(texture_path) as Texture2D

		if texture == null:
			push_error(
				"Asset de flore introuvable : %s" % texture_path
			)
			continue

		textures.append(texture)

	return textures


func generate_positions(
	season: GameEnums.Season,
	requested_count: int,
	occupied_positions: Array[Vector2],
	seed_offset: int = 0
) -> Array[Vector2]:

	var placement_rng := RandomNumberGenerator.new()

	placement_rng.seed = (
		random_seed
		+ (int(season) + 1) * 104729
		+ seed_offset * 15485863
	)

	var positions: Array[Vector2] = []
	var blocked_positions: Array[Vector2] = occupied_positions.duplicate()

	var attempts := 0
	var max_attempts := requested_count * 100

	var zone_radius := zone_layer.get_zone_radius()

	var zone_centers := [
		ZoneLayer.AGRICULTURE_POS,
		ZoneLayer.RESOURCE_POS,
		ZoneLayer.INDUSTRY_POS,
		ZoneLayer.CONSTRUCTION_POS,
		ZoneLayer.VILLAGE_POS,
		ZoneLayer.MILITARY_POS
	]

	while positions.size() < requested_count and attempts < max_attempts:
		attempts += 1

		var candidate := Vector2(
			placement_rng.randf_range(
				EDGE_MARGIN,
				TERRITORY_SIZE - EDGE_MARGIN
			),
			placement_rng.randf_range(
				EDGE_MARGIN,
				TERRITORY_SIZE - EDGE_MARGIN
			)
		)

		if is_reserved_position(
			candidate,
			zone_centers,
			zone_radius
		):
			continue

		var too_close := false

		for placed_position in blocked_positions:
			if candidate.distance_to(placed_position) < FLORA_MIN_DISTANCE:
				too_close = true
				break

		if not too_close:
			positions.append(candidate)
			blocked_positions.append(candidate)

	if positions.size() < requested_count:
		push_warning(
			"Seulement %d assets de flore placés sur %d demandés."
			% [positions.size(), requested_count]
		)

	return positions


func is_reserved_position(
	position: Vector2,
	zone_centers: Array,
	zone_radius: float
) -> bool:

	if road_layer.is_position_on_road(
		position,
		MAX_FLORA_RADIUS
	):
		return true

	var zone_clearance := zone_radius + MAX_FLORA_RADIUS

	for zone_center in zone_centers:
		if (
			absf(position.x - zone_center.x) < zone_clearance
			and absf(position.y - zone_center.y) < zone_clearance
		):
			return true

	return (
		absf(position.x - ZoneLayer.CASTLE_POS.x)
			< ZoneLayer.CASTLE_RADIUS.x + MAX_FLORA_RADIUS
		and absf(position.y - ZoneLayer.CASTLE_POS.y)
			< ZoneLayer.CASTLE_RADIUS.y + MAX_FLORA_RADIUS
	)
