@tool
extends Climbable
class_name Pole

@export_range(1,100,1,"greater than") var length:int = 4:
	set(value):
		length = value
		_length_changed()

@export_group("Internal")
@export var collider:CollisionShape2D

func _length_changed() -> void:
	if collider == null:
		return
	collider.shape.size.y = 8.0*length
	collider.position.y = collider.shape.size.y/2.0
