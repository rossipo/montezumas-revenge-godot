@tool
extends Mob
class_name Snake

@export var flip_h: bool = false:
	set(value):
		flip_h  = value
		if !is_node_ready():
			return
		$Sprite.flip_h = flip_h
