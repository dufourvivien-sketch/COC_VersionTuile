class_name ZoneLayer
extends Node2D

const CENTER := Vector2(2048, 2048)
const ZONE_SIZE := 512
const TERRITORY_SIZE := 4096

const ZONE_SHADER := """
shader_type canvas_item;

uniform float opacity : hint_range(0.0, 1.0) = 0.78;
uniform float edge_fade : hint_range(0.0, 0.5) = 0.14;

void fragment() {
	vec4 zone_color = texture(TEXTURE, UV) * COLOR;
	float edge_distance = min(
		min(UV.x, 1.0 - UV.x),
		min(UV.y, 1.0 - UV.y)
	);
	float fade = smoothstep(0.0, max(edge_fade, 0.001), edge_distance);
	COLOR = vec4(zone_color.rgb, zone_color.a * opacity * fade);
}
"""

@export_range(0.0, 1.0) var zone_opacity := 0.78
@export_range(0.0, 0.5) var edge_fade := 0.14
@export_range(0.5, 2.0) var zone_scale := 1.2

var zone_material: ShaderMaterial


const AGRICULTURE_POS := CENTER + Vector2(-650, -1500)

const RESOURCE_POS := CENTER + Vector2(-1450, -550)

const INDUSTRY_POS := CENTER + Vector2(950, -950)

const CONSTRUCTION_POS := CENTER + Vector2(-550, 550)

const VILLAGE_POS := CENTER + Vector2(1440, 1100)

const MILITARY_POS := CENTER + Vector2(-1400, 1400)

const CASTLE_POS := CENTER + Vector2(842, 582)
const CASTLE_RADIUS := Vector2(330, 250)


func get_zone_radius() -> float:
	return ZONE_SIZE * zone_scale * 0.5


func _ready():
	var shader := Shader.new()
	shader.code = ZONE_SHADER
	zone_material = ShaderMaterial.new()
	zone_material.shader = shader
	zone_material.set_shader_parameter("opacity", zone_opacity)
	zone_material.set_shader_parameter("edge_fade", edge_fade)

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

	queue_redraw()


func _draw() -> void:
	var ellipse := PackedVector2Array()
	for index in range(65):
		var angle := TAU * float(index) / 64.0
		ellipse.append(
			CASTLE_POS
			+ Vector2(
				cos(angle) * CASTLE_RADIUS.x,
				sin(angle) * CASTLE_RADIUS.y
			)
		)

	draw_colored_polygon(ellipse, Color(0.18, 0.14, 0.08, 0.3))
	draw_polyline(ellipse, Color(0.9, 0.82, 0.58, 0.95), 8.0, true)
	draw_string(
		ThemeDB.fallback_font,
		CASTLE_POS + Vector2(-140, 20),
		"Château",
		HORIZONTAL_ALIGNMENT_CENTER,
		280,
		64,
		Color(1.0, 0.96, 0.84)
	)


func create_zone(
	texture_path: String,
	pos: Vector2
):
	var texture := load(texture_path) as Texture2D
	if texture == null:
		push_error("Texture de zone introuvable : %s" % texture_path)
		return

	var zone := Sprite2D.new()
	zone.texture = texture
	zone.position = pos
	zone.scale = Vector2.ONE * zone_scale
	zone.material = zone_material
	zone.z_index = 2

	add_child(zone)
