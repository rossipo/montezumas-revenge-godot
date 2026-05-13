extends State
class_name OnRopeState

var climb_dir: float = 0.0
var player: Player = null

func _enter(_prev_state: State) -> void:
	player = sm.player
	
	if player.climbable != null:
		player.position.x = player.climbable.position.x

	climb_dir = 0.0
	
	player.detect_walls(false)

func _get_animation() -> String:
	return "on_rope"

func _handle_input(input: PlayerInput) -> void:
	# change direction?
	climb_dir = input.yaxis
	# jump from rope?
	if input.jump_just_pressed && input.xaxis != 0.0:
		player.may_climb_up = false 
		player.may_climb_down = false
		player.climbable = null
		sm.change_state("jump")

func _physics_process(_delta: float) -> void:	
		player.velocity.x = 0.0
		if climb_dir > 0.0:
			player.velocity.y = climb_dir*Consts.PLAYER_ROPE_DOWN_SPEED
		else:
			player.velocity.y = climb_dir*Consts.PLAYER_ROPE_UP_SPEED
			
		player.move_and_slide()
		
		if player.climbable != null:
			player.position.x = player.climbable.position.x
		
		if climb_dir > 0.0 && !player.may_climb_down:
			if player.is_on_floor():
				sm.change_state("idle")
			else:
				sm.change_state("fall")
		elif climb_dir < 0.0 && !player.may_climb_up:
			sm.change_state("idle")

func _get_play_animation() -> bool:
	return player.velocity.y != 0
