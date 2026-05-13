@tool
extends Node2D
class_name Door

@export var key_color: Types.KeyColor = Types.KeyColor.CYAN:
	set(value):
		key_color = value
		_key_color_changed()

@export var opens_to_left: bool = false
@export var is_open:bool = false:
	set(value):
		is_open = value
		_open_state_changed()

func _open_state_changed() -> void:
	if is_open:
		$Closed.hide()
		$Closed/ClosedColliderShape.set_deferred("disabled", true)
		$Closed/AreaL.set_deferred("monitoring", false)
		$Closed/AreaR.set_deferred("monitoring", false)
		
		if opens_to_left:
			$OpenLeft.show()
		else:
			$OpenRight.show()
	else	:
		$OpenLeft.hide()
		$OpenRight.hide()
		$Closed.show()
		$Closed/ClosedColliderShape.set_deferred("disabled", false)
		$Closed/AreaL.set_deferred("monitoring", true)
		$Closed/AreaR.set_deferred("monitoring", true)

func _key_color_changed() -> void:
	$Closed/Cyan.visible = key_color == Types.KeyColor.CYAN
	$OpenLeft/Cyan.visible = key_color == Types.KeyColor.CYAN
	$OpenRight/Cyan.visible = key_color == Types.KeyColor.CYAN
	$Closed/Red.visible = key_color == Types.KeyColor.RED
	$OpenLeft/Red.visible = key_color == Types.KeyColor.RED
	$OpenRight/Red.visible = key_color == Types.KeyColor.RED
	$Closed/Blue.visible = key_color == Types.KeyColor.BLUE
	$OpenLeft/Blue.visible = key_color == Types.KeyColor.BLUE
	$OpenRight/Blue.visible = key_color == Types.KeyColor.BLUE

# something entered the door from the left
func _on_area_l_body_entered(body: Node2D) -> void:
	MessageBus.ENTER_DOOR.emit(self, body, true)
	
# something entered the door from the right
func _on_area_r_body_entered(body: Node2D) -> void:
	MessageBus.ENTER_DOOR.emit(self, body, false)
