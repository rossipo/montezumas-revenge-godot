@tool
extends Node2D
class_name Level

var dark_rooms:Array = ["R9,-1","R9,-2","R9,-3","R9,-4","R9,-5","R9,-6","R9,-7","R9,-8","R9,-9"]
var active_room:Node2D = null

@onready var rooms_node = $Rooms

func set_active_room(room_coords: Vector2i) -> void:
	# stop mobs in all active rooms
	var rooms_to_deactivate = [active_room] 
	if active_room == null:
		rooms_to_deactivate = rooms_node.get_children()

	for room:Node2D in rooms_to_deactivate:
		_freeze_room(room, true)

		if dark_rooms.has(room.name):
			_turn_lights_off(room, true)

	# activate given room
	var node_name = "R"+str(room_coords.y)+","+str(room_coords.x)
	active_room = rooms_node.find_child(node_name)
	if active_room == null:
		print("WARNING: unable to set active room to: "+node_name+". Does room exist?")
		return
	
	reset_mobs()
	_freeze_room(active_room, false)
	
	# enlighen room?
	_turn_lights_off(active_room, dark_rooms.has(active_room.name) && !Globals.game.inventory.has_torch())

func make_mobs_transparent(make:bool) -> void:
	get_tree().set_group("mobs", "is_transparent", make)

func _freeze_room(room: Node2D, freeze: bool) -> void:	
	var mobs = room.find_child("Mobs")
	if mobs == null:
		return

	if freeze:
		mobs.process_mode = Node.PROCESS_MODE_DISABLED
	else:
		mobs.process_mode = Node.PROCESS_MODE_INHERIT

# reset mob positions and states to their initial positions in current room
func reset_mobs() -> void:
	if active_room == null:
		return
		
	var mobs = active_room.find_child("Mobs")
	if mobs == null:
		return

	for mob in mobs.get_children():
		if mob is Mob:
			mob.reset()
	
func _get_room_coords(room: Node2D) -> Vector2i:
	var scoords = room.name.substr(1).split(",")
	if scoords.size() == 2:
		return Vector2i(int(scoords[1]), int(scoords[0]))
	else:
		return Vector2i(-1, -1)

func _turn_lights_off(room: Node2D, turn_off: bool, include_room_above:bool = true) -> void:
	var backlayer = room.find_child("BackLayer")
	var ladders = room.find_child("Ladders")
	var items = room.find_child("Items")
	if backlayer != null:
		backlayer.visible = !turn_off
	if ladders != null:
		ladders.visible = !turn_off
	if items != null:
		items.visible = !turn_off

	# we also need to consider ladders from the room "above" since they may lead into
	# this room
	if !include_room_above:
		return
		
	var parent = room.get_parent()
	if parent == null:
		return

	var coords = _get_room_coords(room)
	var room_above = parent.find_child("R"+str(coords.y-1)+","+str(coords.x))
	if room_above == null:
		return

	ladders = room_above.find_child("Ladders")
	if ladders != null:
		ladders.visible = !turn_off
