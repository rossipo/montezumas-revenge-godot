@tool
extends Item
class_name Amulet

# duration in sec of player invincibility when picking up amulet
@export var invincibility_duration:float = 5.0

func _on_area_entered(area: Area2D) -> void:
	MessageBus.PICKUP_AMULET.emit(self, area)
