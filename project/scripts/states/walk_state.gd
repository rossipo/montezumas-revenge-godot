extends State
class_name WalkState

var player: Player = null
var walk_dir: float = 0.0

func _enter(prev_state: State) -> void:
	player = sm.player
	
	if prev_state is IdleState or prev_state is JumpState:
		if player.input.xaxis != 0.0:
			player.dir = player.input.xaxis
	walk_dir = player.dir

	player.set_collision_mask_value(2, true)
	player.set_collision_mask_value(3, false)

func _get_animation() -> String:
	return "walk"

func _handle_input(input: PlayerInput) -> void:
	# we are walking to the left?
	if walk_dir == -1.0:
		# turn right?
		if input.right_just_pressed:
			walk_dir = 1.0
		elif input.left_just_released:
			walk_dir = 0.0
			
	# we are walking to the right?
	elif walk_dir == 1.0:
		# turn left?
		if input.left_just_pressed:
			walk_dir = -1.0
		elif input.right_just_released:
			walk_dir = 0.0

	# we are stopping?
	if walk_dir == 0.0:
		sm.change_state("idle")
		return

	player.dir = walk_dir

	if input.yaxis > 0.0 && player.may_climb_down:
		if player.climbable is Rope:
			sm.change_state("on_rope")
		elif player.climbable is Ladder:
			sm.change_state("on_ladder")
	elif input.yaxis < 0.0 && player.may_climb_up:
		if player.climbable is Ladder:
			sm.change_state("on_ladder")
	elif input.jump_just_pressed:
		sm.change_state("jump")

func _physics_process(_delta: float) -> void:
	player.velocity.x = walk_dir*player.walk_speed
	player.velocity.y = 0.0
	
	player.move_and_slide()
	
	if !player.is_on_floor():
		sm.change_state("fall")
