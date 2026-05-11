extends Control

func _ready() -> void:
	self.hide()
	SignalBus.show_settings.connect(show_settings)

func show_settings() -> void:
	self.show()
	set_mouse_filter(Control.MOUSE_FILTER_STOP)
	Input.set_mouse_mode(Input.MOUSE_MODE_CONFINED)


func _on_close_button_pressed() -> void:
	hide()
	set_mouse_filter(Control.MOUSE_FILTER_PASS)
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
