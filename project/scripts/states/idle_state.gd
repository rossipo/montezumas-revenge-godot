extends State
class_name IdleState

var player: Player = null

func _enter(_prev_state: State) -> void:
	player = sm.player
	
	player.set_collision_mask_value(2, true)
	player.set_collision_mask_value(3, false)

func _get_animation() -> String:
	return "idle"

func _handle_input(input: PlayerInput) -> void:
	if input.jump_just_pressed:
		sm.change_state("jump")
	elif input.xaxis != 0.0:
		sm.change_state("walk")
	elif input.yaxis > 0.0 && player.may_climb_down:
		if player.climbable is Rope:
			sm.change_state("on_rope")
		elif player.climbable is Ladder:
			sm.change_state("on_ladder")
	elif input.yaxis < 0.0 && player.may_climb_up:
		if player.climbable is Ladder:
			sm.change_state("on_ladder")

func _physics_process(_delta: float) -> void:
	player.velocity = Vector2.ZERO
	player.move_and_slide()

	if not player.is_on_floor():
		sm.change_state("fall")
