@tool
extends StaticBody2D
class_name MovingFloor

@export_range(1, 100, 1, "or_greater") var length: int = 2:
	set(value):
		length = value
		_length_changed()

@export_group("Internal")
@export var map: TileMapLayer
@export var collider: CollisionShape2D

@export_group("Debug")
@export var moved_away:bool = false:
	set(value):
		moved_away = value
		_moved_away_changed()

func _enter_tree() -> void:
	if !Engine.is_editor_hint():
		moved_away = MovingFloorTimer.floor_moved_away

func _length_changed() -> void:
	if map == null || collider == null:
		return
		
	# clear out old cells
	var coords = Vector2i(0, 0)
	while map.get_cell_source_id(coords) != -1:
		map.set_cell(coords, -1)
		coords.x += 1
	# set cells
	for i in length:
		map.set_cell(Vector2i(i,0), 2, Vector2i(21,0))
	# update collider
	collider.shape.size.x = 8.0*length
	collider.position.x = 8.0*length/2
	
func _moved_away_changed():
	if collider == null || map == null:
		return
	
	# enable/disable collision detection with player
	set_collision_mask_value(1, !moved_away) # disable player collision
	set_collision_layer_value(2, !moved_away) # remove from wall layers
	set_collision_layer_value(3, !moved_away)
	collider.disabled = moved_away
	
	# hide or show tiles
	map.visible = !moved_away
