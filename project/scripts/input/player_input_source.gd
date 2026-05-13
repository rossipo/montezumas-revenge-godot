extends InputSource
class_name PlayerInputSource
 
func poll_input(input: PlayerInput, _delta: float) -> void:
	input.left_just_pressed = Input.is_action_just_pressed("move_left")
	input.left_just_released = Input.is_action_just_released("move_left")
	input.right_just_pressed = Input.is_action_just_pressed("move_right")
	input.right_just_released = Input.is_action_just_released("move_right")
	input.xaxis = Input.get_axis("move_left", "move_right")

	input.up_just_pressed = Input.is_action_just_pressed("move_up")
	input.up_just_released = Input.is_action_just_released("move_up")
	input.down_just_pressed = Input.is_action_just_pressed("move_down")
	input.down_just_released = Input.is_action_just_released("move_down")
	input.yaxis = Input.get_axis("move_up", "move_down")
	
	input.jump_just_pressed = Input.is_action_just_pressed("jump")
