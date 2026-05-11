class_name SettingSlider extends Control

@export var setting_name : String
@export var setting_type : Settings.SettingType

@onready var label: Label = $VBoxContainer/Label
@onready var h_slider: HSlider = $VBoxContainer/HSlider

func _ready() -> void:
	label.text = setting_name
	Settings.adjust_setting(setting_type, h_slider.value)

func _on_h_slider_value_changed(value: float) -> void:
	Settings.adjust_setting(setting_type, value)
