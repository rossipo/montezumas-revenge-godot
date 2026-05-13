extends State
class_name OnPoleState

var player: Player = null

func _enter(_prev_state: State) -> void:
	player = sm.player
	
	if player.climbable != null:
		player.position.x = player.climbable.position.x
	
	player.detect_walls(false)

func _exit(_next_state: State) -> void:
	player.detect_walls(true)
	
func _get_animation() -> String:
	return "on_pole"

func _physics_process(_delta: float) -> void:	
		player.velocity.x = 0.0
		player.velocity.y = Consts.PLAYER_FALL_SPEED
			
		player.move_and_slide()
		
		if player.climbable != null:
			player.position.x = player.climbable.position.x
		
		if !player.may_climb_down:
			if player.is_on_floor():
				sm.change_state("idle")
			else:
				sm.change_state("fall")
