@tool
extends Item
class_name Torch

func _ready() -> void:
	$Animation.play("burning")

func _on_area_entered(_area: Area2D) -> void:
	MessageBus.PICKUP_TORCH.emit(self)
