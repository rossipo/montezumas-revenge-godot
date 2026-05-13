@tool
extends Item
class_name Emerald

func _on_area_entered(area: Area2D) -> void:
	MessageBus.PICKUP_EMERALD.emit(self, area)
