extends State
class_name JumpState

var frame: int = 0 # current jumping frame
var player: Player = null
var floor_detected = false # floor detected below player?
var jump_dir: float = 0.0

# dy while jumping a given frame 
var jump_dy_table: Array = [-3.,-3.,-2.,-2.,-2.,-2.,-1.,-1.,-1.,-1.,-1.,0.,0.,0.,0.,1.,1.,1.,1.,1.,2.,2.,2.,2.]

func is_near_floor() -> bool:
	return floor_detected && frame >= 13
	
func _get_jump_dx() -> float:
	if is_near_floor():
		return 0.0
	else:
		return 2.0

func _get_jump_dy() -> float:
	if frame >= 24 || is_near_floor():
		return 4.0
	else:
		return jump_dy_table[frame]

func _enter(_prev_state: State) -> void:
	player = sm.player
	player.FLOOR_DETECTED.connect(_on_player_floor_detected)
	player.FLOOR_UNDETECTED.connect(_on_player_floor_undetected)

	floor_detected = false
	frame = 0
	
	jump_dir = player.input.xaxis
	player.dir = jump_dir
	player.fall_start_y = player.global_position.y
	
	player.platform_on_leave = CharacterBody2D.PLATFORM_ON_LEAVE_ADD_VELOCITY
	player.set_collision_mask_value(2, false)
	player.set_collision_mask_value(3, true)

func _exit(_next_state: State) -> void:
	player.FLOOR_DETECTED.disconnect(_on_player_floor_detected)
	player.FLOOR_UNDETECTED.disconnect(_on_player_floor_undetected)
	
func _get_animation() -> String:
	return "jump"

func _physics_process(_delta: float) -> void:	
	player.velocity.x = jump_dir*_get_jump_dx()*50.0
	player.velocity.y = _get_jump_dy()*50.0

	frame += 1
	
	player.move_and_slide()

	if player.is_on_floor():
		if player.fell_too_high():
			sm.change_state("dead")
		elif player.input.xaxis != 0.0:
			sm.change_state("walk")
		else: 
			sm.change_state("idle")
	elif jump_dir != 0.0 && player.climbable != null:
		if player.climbable is Rope:
			sm.change_state("on_rope")
		elif player.climbable is Pole:
			sm.change_state("on_pole")

func _on_player_floor_detected() -> void:
	floor_detected = true

func _on_player_floor_undetected() -> void:
	floor_detected = false
