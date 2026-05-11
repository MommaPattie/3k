extends Node


var mouse_sensitivity : float = 0.3

enum SettingType {Sensitivity}


# ----
func adjust_setting(setting: SettingType, value : float) -> void:
	match setting:
		SettingType.Sensitivity:
			mouse_sensitivity = value

func _unhandled_input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("escape"):
		SignalBus.show_settings.emit()
