extends Node2D

@onready var background = $Background

var current_style := "style2"
var current_season := "spring"

func _ready():
	load_background()

func load_background():

	var texture_path = (
		"res://assets/worlds/background/%s/%s.png"
		% [current_style, current_season]
	)

	background.texture = load(texture_path)

	background.position = Vector2(2048, 2048)

	print("Loaded: ", texture_path)
