@tool
extends StaticBody2D

@export var rotate_left:bool = true:
	set(value):
		rotate_left = value
		_rotate_dir_changed()

@export var width_in_tiles: int = 2:
	set(value):
		width_in_tiles = value
		if is_node_ready():
			shape_node.shape.size.x = value*8

@onready var shape_node = $Shape

func _rotate_dir_changed() -> void:
	if rotate_left:
		constant_linear_velocity.x = -Consts.CONVEYOR_BELT_SPEED
	else:
		constant_linear_velocity.x = Consts.CONVEYOR_BELT_SPEED

func _init() -> void:
	_rotate_dir_changed()

func _ready() -> void:
	shape_node.shape.size.x = width_in_tiles*8
