extends Control

@onready var btn_new_game = $MenuContainer/BtnNewGame
@onready var btn_load_game = $MenuContainer/BtnLoadGame
@onready var btn_options = $MenuContainer/BtnOptions
@onready var btn_quit = $MenuContainer/BtnQuit


func _ready() -> void:
	print("----VDU----")
	TranslationServer.set_locale("fr")
	update_texts()
	

func _on_btn_new_game_mouse_entered():
	print("SURVOL")
	
func _on_btn_new_game_pressed() -> void:
	get_tree().change_scene_to_file(
		"res://scenes/NewGame.tscn"
	)


func _on_btn_load_game_pressed() -> void:
	get_tree().change_scene_to_file(
		"res://scenes/LoadGame.tscn"
	)


func _on_btn_options_pressed() -> void:
	get_tree().change_scene_to_file(
		"res://scenes/Options.tscn"
	)


func _on_btn_quit_pressed() -> void:
	get_tree().quit()
	
func update_texts() -> void:
	btn_new_game.text = tr("MENU_NEW_GAME")
	btn_load_game.text = tr("MENU_LOAD_GAME")
	btn_options.text = tr("MENU_OPTIONS")
	btn_quit.text = tr("MENU_QUIT")
	
