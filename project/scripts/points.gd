@tool
extends TileMapLayer
class_name Points

@export var points:int = 0:
	set(value):
		if value != points:
			points = value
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
	if !is_node_ready():
		return
	
	# reset map 
	for i in range(0, 6):
		self.set_cell(Vector2i(i,0),0)

	# determine tile cell y-coord
	var y:int;
	if Engine.is_editor_hint():
		y = y_coord
	else:
		y = Globals.game.current_room.y
		if y == 9 && Globals.game.current_room.x >= -1:
			y = 10

	# handle special cases
	if self.points == 0:
		self.set_cell(Vector2i(5,0), 0, Vector2i(0,y))
		return

	# calculate and set digits into map
	# cap points at 999999 since there is no more space as for 6 digits
	var tmp_points:int = min(999999, self.points)
	for i in range(0, Utils.num_digits(tmp_points)):
		self.set_cell(Vector2i(5-i,0),0, Vector2i(tmp_points%10,y))
		tmp_points /= 10
