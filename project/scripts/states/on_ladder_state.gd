extends State
class_name OnLadderState

var climb_dir: float = 0.0
var player: Player = null

func _enter(_prev_state: State) -> void:
	player = sm.player
	
	if player.climbable != null:
		player.position.x = player.climbable.position.x
	climb_dir = 0.0
	
	player.detect_walls(false)
	
func _handle_input(input: PlayerInput) -> void:
	# change direction?
	climb_dir = input.yaxis

func _physics_process(_delta: float) -> void:
		player.velocity.x = 0.0
		player.velocity.y = climb_dir*Consts.PLAYER_LADDER_SPEED

		player.move_and_slide()
		
		if player.climbable != null:
			player.global_position.x = player.climbable.global_position.x
		
		if climb_dir > 0.0 && !player.may_climb_down:
			if player.is_on_floor():
				sm.change_state("idle")
			else:
				sm.change_state("fall")
		elif climb_dir < 0.0 && !player.may_climb_up:
			sm.change_state("idle")

func _get_animation() -> String:
		if player.climbable != null && (player.global_position.y-player.climbable.global_position.y) <= 14.0:
			return "on_ladder_top"
		else:
			return "on_ladder"

func _get_play_animation() -> bool:
	return player.velocity.y != 0
