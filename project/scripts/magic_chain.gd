@tool
extends Node2D
class_name MagicChain

@export_range(1,100) var height:int = 4:
	set(value):
		_clear_tiles()
		height = value
		_update_tiles()

@export_group("Debug")
@export var moved_away:bool = false:
	set(value):
		moved_away = value
		_moved_away_changed()

func _enter_tree() -> void:
	if !Engine.is_editor_hint():
		moved_away = MagicChainTimer.chains_moved_away

func _clear_tiles() -> void:
	if !is_node_ready():
		return
		
	var tile_map:TileMapLayer = $Tilemap
	for y in range(0, height):
		tile_map.set_cell(Vector2i(0,-y-1),0)

func _update_tiles() -> void:
	if !is_node_ready():
		return

	var tile_map:TileMapLayer = $Tilemap
	# set chain tiles into map
	for y in range(0, height):
		tile_map.set_cell(Vector2i(0, -y-1), 2, Vector2i(8,1))
	#update collider
	$Area/Collider.shape.size.y = 8.0*height
	$Area/Collider.position.y = -(4.0*height)

func _moved_away_changed() -> void:
	if !is_node_ready():
		return

	# enable/disable collision detection with player
	$Area/Collider.disabled = moved_away
	# hide or show tiles
	$Tilemap.visible = !moved_away
