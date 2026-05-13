@tool
extends Climbable
class_name Ladder

@export_range(2,100,1) var height_in_tiles: int = 2:
	set(value):
		height_in_tiles = value
		if is_node_ready():
			_update_ladder_tiles()

func _update_ladder_tiles() -> void:
	var collider = $Collider
	
	collider.shape.size.y = height_in_tiles*8.0-1.0
	collider.position.y = collider.shape.size.y*0.5
	
	# update tiles
	# clear old
	var coords0 = Vector2i(0, 0)
	var coords1 = Vector2i(1, 0)
	var map = $Tiles
	while map.get_cell_source_id(coords0) != -1:
		map.set_cell(coords0, -1)
		map.set_cell(coords1, -1)
		coords0.y += 1
		coords1.y += 1
	# set new
	coords0 = Vector2i(0, 0)
	coords1 = Vector2i(1, 0)
	map.set_cell(coords0, 2, Vector2i(0, 1))
	map.set_cell(coords1, 2, Vector2i(1, 1))
	var i = 1
	while i < height_in_tiles:
		coords0.y = i
		coords1.y = i
		map.set_cell(coords0, 2, Vector2i(2, 1))
		map.set_cell(coords1, 2, Vector2i(3, 1))
		i += 1

func _ready() -> void:
	_update_ladder_tiles()

func _on_area_entered(area: Area2D) -> void:
	MessageBus.CLIMBABLE_DETECTED.emit(self, area)

func _on_area_exited(area: Area2D) -> void:
	MessageBus.CLIMBABLE_LOST.emit(self, area)
