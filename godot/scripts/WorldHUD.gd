extends CanvasLayer

const SAVE_PATH := "user://crown_of_conquest_save.cfg"
const SETTINGS_PATH := "user://crown_of_conquest_settings.cfg"
const SAVE_VERSION := 1

const FILE_ACTION_SAVE := 0
const FILE_ACTION_LOAD := 1
const FILE_ACTION_QUIT := 2
const OPTION_ACTION_SOUND := 0
const HELP_ACTION_OPEN := 0

@export_range(1300, 9999, 1) var current_year := 1300
@export_range(0, 1000000, 1) var kingdom_gold := 0

@onready var file_menu_button: MenuButton = $TopBar/MarginContainer/HBoxContainer/FileMenu
@onready var options_menu_button: MenuButton = $TopBar/MarginContainer/HBoxContainer/OptionsMenu
@onready var help_menu_button: MenuButton = $TopBar/MarginContainer/HBoxContainer/HelpMenu
@onready var year_label: Label = $TopBar/MarginContainer/HBoxContainer/YearLabel
@onready var season_label: Label = $TopBar/MarginContainer/HBoxContainer/SeasonLabel
@onready var gold_value_label: Label = $TopBar/MarginContainer/HBoxContainer/GoldContainer/GoldValueLabel
@onready var gold_title_label: Label = $TopBar/MarginContainer/HBoxContainer/GoldContainer/GoldTitleLabel
@onready var volume_dialog: Window = $VolumeDialog
@onready var volume_label: Label = $VolumeDialog/MarginContainer/VBoxContainer/VolumeLabel
@onready var volume_slider: HSlider = $VolumeDialog/MarginContainer/VBoxContainer/VolumeSlider
@onready var volume_close_button: Button = $VolumeDialog/MarginContainer/VBoxContainer/ButtonRow/CloseButton
@onready var info_dialog: AcceptDialog = $InfoDialog

var background: WorldBackground
var camera: Camera2D
var flora_layer: Node
var speed_popup: PopupMenu
var master_bus_index := -1


func _ready() -> void:
	background = get_parent().get_node("Background") as WorldBackground
	camera = get_parent().get_node("Camera2D") as Camera2D
	flora_layer = get_parent().get_node("FloraLayer")

	_setup_menus()

	background.season_changed.connect(_on_season_changed)
	_on_season_changed(background.season)

	year_label.text = str(current_year)
	year_label.tooltip_text = tr("HUD_YEAR")
	season_label.tooltip_text = tr("HUD_SEASON")
	gold_value_label.text = str(kingdom_gold)
	gold_title_label.text = tr("HUD_GOLD")

	volume_slider.value_changed.connect(_on_volume_changed)
	volume_slider.drag_ended.connect(_on_volume_drag_ended)
	volume_close_button.pressed.connect(_close_volume_dialog)
	volume_dialog.close_requested.connect(_close_volume_dialog)
	info_dialog.get_ok_button().text = tr("DIALOG_OK")
	_load_audio_settings()


func _setup_menus() -> void:
	file_menu_button.text = tr("MENU_FILE")
	options_menu_button.text = tr("MENU_OPTIONS")
	help_menu_button.text = tr("MENU_HELP")

	var file_popup := file_menu_button.get_popup()
	_style_popup(file_popup)
	file_popup.add_item(tr("FILE_SAVE"), FILE_ACTION_SAVE)
	file_popup.add_item(tr("FILE_LOAD"), FILE_ACTION_LOAD)
	file_popup.add_separator()
	file_popup.add_item(tr("FILE_QUIT"), FILE_ACTION_QUIT)
	file_popup.id_pressed.connect(_on_file_action_pressed)

	var options_popup := options_menu_button.get_popup()
	_style_popup(options_popup)
	options_popup.add_item(tr("OPTION_SOUND"), OPTION_ACTION_SOUND)
	options_popup.id_pressed.connect(_on_option_action_pressed)

	speed_popup = PopupMenu.new()
	speed_popup.name = "SpeedPopup"
	options_popup.add_child(speed_popup)
	_style_popup(speed_popup)
	speed_popup.add_radio_check_item(tr("SPEED_1X"), 1)
	speed_popup.add_radio_check_item(tr("SPEED_2X"), 2)
	speed_popup.add_radio_check_item(tr("SPEED_4X"), 4)
	speed_popup.id_pressed.connect(_on_speed_selected)
	options_popup.add_submenu_item(tr("OPTION_SPEED"), speed_popup.name)
	_update_speed_checks()

	var help_popup := help_menu_button.get_popup()
	_style_popup(help_popup)
	help_popup.add_item(tr("HELP_OPEN"), HELP_ACTION_OPEN)
	help_popup.id_pressed.connect(_on_help_action_pressed)


func _style_popup(popup: PopupMenu) -> void:
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.78, 0.7, 0.53, 1)
	panel_style.border_color = Color(0.32, 0.23, 0.13, 1)
	panel_style.border_width_left = 1
	panel_style.border_width_top = 1
	panel_style.border_width_right = 1
	panel_style.border_width_bottom = 2
	popup.add_theme_stylebox_override("panel", panel_style)

	var hover_style := StyleBoxFlat.new()
	hover_style.bg_color = Color(0.9, 0.81, 0.61, 1)
	hover_style.corner_radius_top_left = 3
	hover_style.corner_radius_top_right = 3
	hover_style.corner_radius_bottom_right = 3
	hover_style.corner_radius_bottom_left = 3
	popup.add_theme_stylebox_override("hover", hover_style)
	popup.add_theme_font_override("font", year_label.get_theme_font("font"))
	popup.add_theme_font_size_override("font_size", 17)
	popup.add_theme_color_override("font_color", Color(0.22, 0.17, 0.12, 1))
	popup.add_theme_color_override(
		"font_hover_color",
		Color(0.35, 0.16, 0.11, 1)
	)


func _on_file_action_pressed(action: int) -> void:
	match action:
		FILE_ACTION_SAVE:
			_save_game()
		FILE_ACTION_LOAD:
			_load_game()
		FILE_ACTION_QUIT:
			get_tree().quit()


func _on_option_action_pressed(action: int) -> void:
	if action == OPTION_ACTION_SOUND:
		volume_dialog.title = tr("OPTION_SOUND")
		_update_volume_label(volume_slider.value)
		volume_dialog.popup_centered()


func _on_help_action_pressed(action: int) -> void:
	if action == HELP_ACTION_OPEN:
		_show_info(tr("MENU_HELP"), tr("HELP_TEXT"))


func _on_speed_selected(speed: int) -> void:
	Engine.time_scale = float(speed)
	_update_speed_checks()


func _update_speed_checks() -> void:
	if speed_popup == null:
		return

	for index in range(speed_popup.item_count):
		var item_speed := speed_popup.get_item_id(index)
		speed_popup.set_item_checked(
			index,
			is_equal_approx(Engine.time_scale, float(item_speed))
		)


func _on_season_changed(season: GameEnums.Season) -> void:
	var season_translation := ""

	match season:
		GameEnums.Season.SPRING:
			season_translation = "SEASON_SPRING"
		GameEnums.Season.SUMMER:
			season_translation = "SEASON_SUMMER"
		GameEnums.Season.AUTUMN:
			season_translation = "SEASON_AUTUMN"
		GameEnums.Season.WINTER:
			season_translation = "SEASON_WINTER"

	season_label.text = tr(season_translation)


func _save_game() -> void:
	var save_data := ConfigFile.new()
	save_data.set_value("meta", "version", SAVE_VERSION)
	save_data.set_value("world", "season", int(background.season))
	save_data.set_value("world", "year", current_year)
	save_data.set_value("world", "gold", kingdom_gold)
	save_data.set_value("camera", "position", camera.position)
	save_data.set_value("camera", "zoom", camera.zoom)
	save_data.set_value("flora", "random_seed", int(flora_layer.get("random_seed")))

	var error := save_data.save(SAVE_PATH)
	if error != OK:
		push_error("Échec de la sauvegarde : %s" % error_string(error))
		_show_info(tr("DIALOG_ERROR"), tr("SAVE_FAILED"))
		return

	_show_info(tr("DIALOG_SAVE"), tr("SAVE_SUCCESS"))


func _load_game() -> void:
	var save_data := ConfigFile.new()
	var error := save_data.load(SAVE_PATH)
	if error == ERR_FILE_NOT_FOUND:
		_show_info(tr("DIALOG_LOAD"), tr("SAVE_NOT_FOUND"))
		return
	if error != OK:
		push_error("Échec du chargement : %s" % error_string(error))
		_show_info(tr("DIALOG_ERROR"), tr("LOAD_FAILED"))
		return

	var saved_version: Variant = save_data.get_value("meta", "version", null)
	var saved_season: Variant = save_data.get_value("world", "season", null)
	var saved_year: Variant = save_data.get_value("world", "year", null)
	var saved_gold: Variant = save_data.get_value("world", "gold", null)
	var saved_position: Variant = save_data.get_value("camera", "position", null)
	var saved_zoom: Variant = save_data.get_value("camera", "zoom", null)
	var saved_seed: Variant = save_data.get_value("flora", "random_seed", null)

	if (
		typeof(saved_version) != TYPE_INT
		or saved_version != SAVE_VERSION
		or typeof(saved_season) != TYPE_INT
		or saved_season < GameEnums.Season.SPRING
		or saved_season > GameEnums.Season.WINTER
		or typeof(saved_year) != TYPE_INT
		or saved_year < 1300
		or saved_year > 9999
		or typeof(saved_gold) != TYPE_INT
		or saved_gold < 0
		or saved_gold > 1000000
		or typeof(saved_position) != TYPE_VECTOR2
		or typeof(saved_zoom) != TYPE_VECTOR2
		or typeof(saved_seed) != TYPE_INT
		or saved_zoom.x <= 0.0
		or saved_zoom.y <= 0.0
	):
		push_error("La sauvegarde est invalide ou incompatible.")
		_show_info(tr("DIALOG_ERROR"), tr("LOAD_FAILED"))
		return

	var season_was_unchanged: bool = int(background.season) == saved_season
	flora_layer.set("random_seed", saved_seed)
	current_year = saved_year
	kingdom_gold = saved_gold
	year_label.text = str(current_year)
	gold_value_label.text = str(kingdom_gold)
	background.set_season(saved_season)

	if season_was_unchanged:
		flora_layer.call_deferred("set_season", saved_season)

	camera.position = saved_position
	camera.zoom = Vector2(
		clampf(saved_zoom.x, camera.min_zoom, camera.max_zoom),
		clampf(saved_zoom.y, camera.min_zoom, camera.max_zoom)
	)
	camera.clamp_camera()
	_show_info(tr("DIALOG_LOAD"), tr("LOAD_SUCCESS"))


func _load_audio_settings() -> void:
	master_bus_index = AudioServer.get_bus_index("Master")
	if master_bus_index < 0:
		push_error("Bus audio Master introuvable.")
		volume_slider.editable = false
		return

	var settings := ConfigFile.new()
	var error := settings.load(SETTINGS_PATH)
	if error != OK and error != ERR_FILE_NOT_FOUND:
		push_error("Impossible de lire les options audio : %s" % error_string(error))
		return

	var volume: Variant = settings.get_value("audio", "master_volume", 100.0)
	if (
		typeof(volume) != TYPE_FLOAT
		and typeof(volume) != TYPE_INT
	):
		push_error("Le volume sauvegardé est invalide.")
		return
	if volume < 0.0 or volume > 100.0:
		push_error("Le volume sauvegardé doit être compris entre 0 et 100.")
		return

	volume_slider.set_value_no_signal(float(volume))
	_apply_master_volume(float(volume))
	_update_volume_label(float(volume))


func _on_volume_changed(volume: float) -> void:
	_apply_master_volume(volume)
	_update_volume_label(volume)


func _on_volume_drag_ended(value_changed: bool) -> void:
	if value_changed:
		_save_audio_settings()


func _apply_master_volume(volume: float) -> void:
	if master_bus_index < 0:
		return

	AudioServer.set_bus_mute(master_bus_index, volume <= 0.0)
	if volume > 0.0:
		AudioServer.set_bus_volume_db(
			master_bus_index,
			linear_to_db(volume / 100.0)
		)


func _update_volume_label(volume: float) -> void:
	volume_label.text = "%s : %d%%" % [
		tr("VOLUME_LABEL"),
		roundi(volume)
	]


func _save_audio_settings() -> void:
	var settings := ConfigFile.new()
	var error := settings.load(SETTINGS_PATH)
	if error != OK and error != ERR_FILE_NOT_FOUND:
		push_error("Impossible de lire les options audio : %s" % error_string(error))
		return

	settings.set_value("audio", "master_volume", volume_slider.value)
	error = settings.save(SETTINGS_PATH)
	if error != OK:
		push_error("Impossible d'enregistrer les options audio : %s" % error_string(error))


func _close_volume_dialog() -> void:
	_save_audio_settings()
	volume_dialog.hide()


func _show_info(title: String, message: String) -> void:
	info_dialog.title = title
	info_dialog.dialog_text = message
	info_dialog.popup_centered()
