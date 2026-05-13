@tool
extends Sprite2D
class_name Key

@export var color: Types.KeyColor:
	set(value):
		color = value
		_color_changed()

func _color_changed() -> void:
	region_rect.position.y = 63.0
	match color:
		Types.KeyColor.CYAN:
			region_rect.position.x = 48.0
		Types.KeyColor.RED:
			region_rect.position.x = 72.0
		Types.KeyColor.BLUE:
			region_rect.position.x = 96.0
	pass

func _on_area_2d_area_entered(area: Area2D) -> void:
	MessageBus.PICKUP_KEY.emit(self, area)
