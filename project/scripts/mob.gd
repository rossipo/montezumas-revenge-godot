@tool
extends CharacterBody2D
class_name Mob

@export var default_modulation:Color = Color.WHITE

@export var is_transparent:bool:
	set(value):
		is_transparent = value
		_transparency_changed()

var initial_pos: Vector2
var initial_vel: Vector2

# overridable: when called, this mob is restored to its spawn pos and state
func reset() -> void:
	position = initial_pos
	velocity = initial_vel

func _ready() -> void:
	
	initial_pos = position
	initial_vel = velocity
	
func _transparency_changed() -> void:
	if not is_node_ready():
		return

	if is_transparent:
		$Sprite.self_modulate = Consts.COLOR_TRANSPARENT_MOB
	else:
		$Sprite.self_modulate = default_modulation
