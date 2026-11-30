extends Sprite2D

@export var style: String = "style1"
@export var season: GameEnums.Season = GameEnums.Season.SPRING

const BACKGROUND_PATH := "res://assets/worlds/background/%s/%s.png"

func _ready():
	load_background()

func load_background() -> void:

	var season_name := ""

	match season:

		GameEnums.Season.SPRING:
			season_name = "spring"

		GameEnums.Season.SUMMER:
			season_name = "summer"

		GameEnums.Season.AUTUMN:
			season_name = "autumn"

		GameEnums.Season.WINTER:
			season_name = "winter"

	var path := BACKGROUND_PATH % [style, season_name]

	if ResourceLoader.exists(path):

		texture = load(path)

	else:

		push_error(
			"Background introuvable : %s" % path
		)

# =====================================================
# API PUBLIQUE
# =====================================================

func set_season(new_season: GameEnums.Season) -> void:

	season = new_season
	load_background()

func set_style(new_style: String) -> void:

	style = new_style
	load_background()
