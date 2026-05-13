@tool
extends Node2D

# determines color of game over sprite
@export var y_coord:int = 0:
	set(value):
		y_coord = value
		_update_child_vis()

func _ready() -> void:
	if !Engine.is_editor_hint():
		MessageBus.ROOM_CHANGED.connect(_on_room_changed)

func _on_room_changed() -> void:
	_update_child_vis()

func _update_child_vis():
	for child in self.get_children():
		child.call("set_visible", false)

	var y:int
	if Engine.is_editor_hint():
		y = y_coord
	else:
		y = Globals.game.current_room.y
		if y == 9 && Globals.game.current_room.x >= -1:
			y = 10
	
	var child_count = self.get_children().size()        
	var y_child = self.get_node(str(y%child_count))

	if y_child != null:
		y_child.call("set_visible", true)

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("jump"):
		# reset game
		get_tree().paused = false
		get_tree().reload_current_scene()
