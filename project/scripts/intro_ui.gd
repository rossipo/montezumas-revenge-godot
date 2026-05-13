extends Node2D

var selected_level: int = 0
var wait_for_selection = false

func _ready() -> void:
	MessageBus.WAITING_FOR_LEVEL_SELECTION.connect(_on_waiting_for_lvl_selection)

func _unhandled_input(event: InputEvent) -> void:
	if wait_for_selection && event is InputEventKey:
		if event.pressed and event.keycode == KEY_1:
			wait_for_selection = false
			$SelectLevel.hide()
			$SelectLevelBlinker.active = false
			MessageBus.LEVEL_SELECTED.emit(1)

func _on_waiting_for_lvl_selection() -> void:
	$SelectLevelBlinker.active = true
	wait_for_selection = true
