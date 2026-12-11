extends Control

@onready var title_label: Label = $PanelContainer/MarginContainer/VBoxContainer/Title
@onready var world_name_label: Label = $PanelContainer/MarginContainer/VBoxContainer/WorldNameLabel
@onready var world_name_edit: LineEdit = $PanelContainer/MarginContainer/VBoxContainer/WorldNameEdit
@onready var start_button: Button = $PanelContainer/MarginContainer/VBoxContainer/StartButton
@onready var back_button: Button = $PanelContainer/MarginContainer/VBoxContainer/BackButton


func _ready() -> void:
	world_name_edit.placeholder_text = tr("NEW_WORLD_NAME_PLACEHOLDER")
	update_texts()


func update_texts() -> void:
	title_label.text = tr("SCREEN_NEW_GAME")
	world_name_label.text = tr("NEW_WORLD_NAME")
	start_button.text = tr("START_GAME")
	back_button.text = tr("BACK")


func _on_start_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/World.tscn")


func _on_back_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")
