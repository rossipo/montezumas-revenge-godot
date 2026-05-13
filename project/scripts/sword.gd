extends Sprite2D
class_name Sword

func _on_area_2d_area_entered(area: Area2D) -> void:
	MessageBus.PICKUP_SWORD.emit(self, area)
