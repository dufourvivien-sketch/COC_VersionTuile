class_name ZoneLayer
extends Node2D

const CENTER := Vector2(2048, 2048)
const ZONE_SIZE := 512
const TERRITORY_SIZE := 4096
const OVERLAY_SCALE_FACTOR := 1.2

const ZONE_SHADER := """
shader_type canvas_item;

uniform float opacity : hint_range(0.0, 1.0) = 0.78;

void fragment() {
	vec4 zone_color = texture(TEXTURE, UV) * COLOR;
	COLOR = vec4(zone_color.rgb, zone_color.a * opacity);
}
"""

const OVERLAY_SHADER := """
shader_type canvas_item;

uniform sampler2D zone_mask;
uniform float overlay_scale_factor = 1.2;

void fragment() {
	vec2 zone_uv = (UV - vec2(0.5)) * overlay_scale_factor + vec2(0.5);
	float zone_alpha = 0.0;

	if (
		all(greaterThanEqual(zone_uv, vec2(0.0)))
		&& all(lessThanEqual(zone_uv, vec2(1.0)))
	) {
		zone_alpha = texture(zone_mask, zone_uv).a;
	}

	vec4 overlay_color = texture(TEXTURE, UV) * COLOR;
	overlay_color.a *= 1.0 - step(0.01, zone_alpha);
	COLOR = overlay_color;
}
"""

const CASTLE_SHADER := """
shader_type canvas_item;

uniform float opacity : hint_range(0.0, 1.0) = 0.78;

void fragment() {
	vec4 castle_color = texture(TEXTURE, UV) * COLOR;
	float white_background = smoothstep(
		0.94,
		0.99,
		min(min(castle_color.r, castle_color.g), castle_color.b)
	);
	float alpha = 1.0 - white_background;
	vec3 color = clamp(
		(castle_color.rgb - vec3(white_background)) / max(alpha, 0.001),
		vec3(0.0),
		vec3(1.0)
	);
	COLOR = vec4(color, castle_color.a * alpha * opacity);
}
"""

@export_range(0.0, 1.0) var zone_opacity := 0.78
@export_range(0.5, 2.0) var zone_scale := 1.2
@export_range(1, 7, 1) var castle_level := 1

var zone_material: ShaderMaterial
var overlay_shader: Shader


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

	overlay_shader = Shader.new()
	overlay_shader.code = OVERLAY_SHADER

	var castle_shader := Shader.new()
	castle_shader.code = CASTLE_SHADER
	var castle_material := ShaderMaterial.new()
	castle_material.shader = castle_shader
	castle_material.set_shader_parameter("opacity", zone_opacity)

	create_zone(
		"res://assets/worlds/zones/agricole/spring.png",
		"bosquet",
		AGRICULTURE_POS
	)

	create_zone(
		"res://assets/worlds/zones/matierePremiere/spring.png",
		"barriere",
		RESOURCE_POS
	)

	create_zone(
		"res://assets/worlds/zones/indus/spring.png",
		"herbe",
		INDUSTRY_POS
	)

	create_zone(
		"res://assets/worlds/zones/construction/spring.png",
		"rondin",
		CONSTRUCTION_POS
	)

	create_zone(
		"res://assets/worlds/zones/village/spring.png",
		"chemin",
		VILLAGE_POS
	)

	create_zone(
		"res://assets/worlds/zones/arme/spring.png",
		"muret",
		MILITARY_POS
	)

	create_castle(castle_material)


func create_castle(material: ShaderMaterial) -> void:
	var texture_path := (
		"res://assets/worlds/zones/chateau/Chateau%d.png" % castle_level
	)
	var texture := load(texture_path) as Texture2D
	if texture == null:
		push_error("Texture de château introuvable : %s" % texture_path)
		return

	var castle := Sprite2D.new()
	castle.texture = texture
	castle.position = CASTLE_POS
	castle.scale = Vector2.ONE * zone_scale
	castle.material = material
	castle.z_index = 2
	add_child(castle)


func create_zone(
	texture_path: String,
	overlay_name: String,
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

	var overlay_path := (
		"res://assets/worlds/overlay/%s_1.png" % overlay_name
	)
	var overlay_texture := load(overlay_path) as Texture2D
	if overlay_texture == null:
		push_error("Texture d'overlay introuvable : %s" % overlay_path)
		return

	var overlay := Sprite2D.new()
	overlay.texture = overlay_texture
	overlay.position = pos
	overlay.scale = Vector2.ONE * zone_scale * OVERLAY_SCALE_FACTOR
	overlay.z_index = 1

	var overlay_material := ShaderMaterial.new()
	overlay_material.shader = overlay_shader
	overlay_material.set_shader_parameter("zone_mask", texture)
	overlay_material.set_shader_parameter(
		"overlay_scale_factor",
		OVERLAY_SCALE_FACTOR
	)
	overlay.material = overlay_material

	add_child(overlay)
