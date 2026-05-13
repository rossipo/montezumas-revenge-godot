extends State
class_name FallState

var player: Player = null

func _enter(_prev_state: State) -> void:
	player = sm.player

	player.velocity.x = 0.0
	player.velocity.y = 1.0*Consts.PLAYER_FALL_SPEED
	player.fall_start_y = player.global_position.y

	player.set_collision_mask_value(2, true)
	player.set_collision_mask_value(3, false)

func _get_animation() -> String:
	return "fall"

func _physics_process(_delta: float) -> void:
	player.velocity.x = 0.0

	player.move_and_slide()

	if player.is_on_floor():
		if player.fell_too_high():
			sm.change_state("dead")
		else:
			sm.change_state("idle")

		# fell into pole or rope?
	elif player.climbable != null:
		if player.climbable is Rope:
			sm.change_state("on_rope")
		elif player.climbable is Pole:
			sm.change_state("on_pole")
