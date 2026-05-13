@tool
extends Node
class_name Blinker

@export var active: bool = false:
	set(value):
		active = value
		if is_node_ready():
			_active_changed()

@export var target: CanvasItem = null:
	set(value):
		target = value

@export var frequency: float = 2.0:
	set(value):
		frequency = value
		if is_node_ready():
			_frequency_changed()

var timer: Timer = null

func _ready() -> void:
	timer = $Timer
	
	timer.one_shot = false
	timer.timeout.connect(_on_timeout)
	if active && frequency > 0.0:
		timer.start(1.0/frequency)

func _on_timeout() -> void:
	if target == null:
		return
	
	if target.visible:
		target.hide()
	else:
		target.show()

func _active_changed() -> void:
	if active && frequency > 0.0:
		timer.start(1.0/frequency)
	else:
		timer.stop()

func _frequency_changed() -> void:
	timer.stop()
	if frequency > 0.0:
		timer.start(1.0/frequency)
