extends Control

@onready var title_label: Label = $PanelContainer/MarginContainer/VBoxContainer/Title
@onready var language_label: Label = $PanelContainer/MarginContainer/VBoxContainer/LanguageLabel
@onready var language_option: OptionButton = $PanelContainer/MarginContainer/VBoxContainer/LanguageOption
@onready var back_button: Button = $PanelContainer/MarginContainer/VBoxContainer/BackButton

const LOCALE_CODES := ["fr", "en", "de", "es"]


func _ready() -> void:
	language_option.clear()
	language_option.add_item("Français")
	language_option.add_item("English")
	language_option.add_item("Deutsch")
	language_option.add_item("Español")

	var current_locale := TranslationServer.get_locale()
	var locale_index := LOCALE_CODES.find(current_locale)
	if locale_index >= 0:
		language_option.select(locale_index)

	update_texts()


func update_texts() -> void:
	title_label.text = tr("SCREEN_OPTIONS")
	language_label.text = tr("LANGUAGE_LANGUE")
	back_button.text = tr("BACK")


func _on_language_option_item_selected(index: int) -> void:
	LocalizationManager.set_language(LOCALE_CODES[index])
	update_texts()


func _on_back_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")
