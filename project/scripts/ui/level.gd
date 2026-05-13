extends TileMapLayer
class_name UILevel

@export var level:int = 1:
	set(value):
		if value != level:
			level = value
			_update_map()

@export var y_coord:int = 1:
	set(value):
		if y_coord != value:
			y_coord = value
			_update_map()

func _ready() -> void:
	if !Engine.is_editor_hint():
		MessageBus.ROOM_CHANGED.connect(_on_room_changed)

func _on_room_changed() -> void:
	_update_map()

func _update_map():
	# reset map 
	self.set_cell(Vector2i(0,0),0)

	# determine tile cell y-coord
	var y:int;
	if Engine.is_editor_hint():
		y = y_coord
	else:
		y = Globals.game.current_room.y
		if y == 9 && Globals.game.current_room.x >= -1:
			y = 10

	# cap level at 9 
	self.set_cell(Vector2i(0,0),0, Vector2i(min(self.level, 9), y))
