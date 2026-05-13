extends CharacterBody2D
class_name Player

@export var walk_speed:float = Consts.PLAYER_WALK_SPEED

@export_group("Debug")
@export var debug_message:Label


@warning_ignore("unused_signal")
#signal is fired by player when it detects a floor below itself
signal FLOOR_DETECTED()

@warning_ignore("unused_signal")
#signal is fired by player's floor detector when it leaves a floor below itself
signal FLOOR_UNDETECTED()

# when true, player ignores mob collision layer
@export var ignore_mobs:bool = false:
	set(value):
		ignore_mobs = value
		detect_mobs(!ignore_mobs)

@export var ignore_height:bool = false
@export var ignore_chains:bool = false
@export var ignore_fire:bool = false

# current dir (left or right) we are facing (changes animation)
@export var dir:float = Consts.DIR_RIGHT:
	set(value):
		dir = value
		_update_colliders()

# climbing data
var climbable: Climbable = null
var may_climb_up = false
var may_climb_down = false

# respawn state
var spawn_pos: Vector2 = Vector2.ZERO
var spawn_state_name: String = ""
var spawn_climbable: Climbable = null
var spawn_may_climb_up: bool = false
var spawn_may_climb_down: bool = false
var spawn_dir = Consts.DIR_RIGHT

# last player y coord when started jumping or falling
var fall_start_y: float = 0.0

var hit_by_fire: bool = false
var hit_by_mob: bool = false
var hit_by_chain: bool = false

var input_source: InputSource = null
var input: PlayerInput = PlayerInput.new()

var sm: StateMachine = null

@onready var climb_up_detector = $ClimbingDetectorUp
@onready var climb_down_detector = $ClimbingDetectorDown
@onready var floor_detector = $FloorDetector
@onready var chain_detector = $ChainDetector
@onready var fire_detector = $FireDetector
@onready var mob_detector = $MobDetector
@onready var wall_collider = $WallCollider
@onready var dead_node = $Dead
@onready var dead_animations = $Dead/DeathAnimationPlayer
@onready var alive_node = $Alive
@onready var alive_animations = $Alive/Animations

# ---------------------------------------------------------------------------------------------

func enable_detectors(enable: bool) -> void:
	floor_detector.set_deferred("monitoring", enable)
	chain_detector.set_deferred("monitoring", enable) 
	fire_detector.set_deferred("monitoring", enable)
	mob_detector.set_deferred("monitoring", enable) 
	climb_down_detector.set_deferred("monitoring", enable)
	climb_up_detector.set_deferred("monitoring", enable)

func detect_walls(detect: bool) -> void:
	set_collision_mask_value(2, detect)
	set_collision_mask_value(3, detect)
	
func detect_mobs(detect: bool) -> void:
	mob_detector.monitoring = detect

# ---------------------------------------------------------------------------------------------

func fell_too_high() -> bool:
	if !ignore_height and global_position.y - fall_start_y > Consts.PLAYER_MAX_FALL_HEIGHT:
#		print("Fell from too high. Fall height was: "+str(global_position.y - fall_start_y))
		return true
	return false

# ---------------------------------------------------------------------------------------------

func set_startup_spawn_state(start_state_name: String, start_pos: Vector2) -> void:
	spawn_state_name = start_state_name
	spawn_pos = start_pos
	spawn_climbable = null
	spawn_may_climb_down = false
	spawn_may_climb_up = false
	spawn_dir = Consts.DIR_RIGHT

func update_spawn_state() -> void:
	spawn_state_name = sm.get_current_state_name()
	spawn_dir = dir
	spawn_pos = position
	spawn_climbable = climbable
	spawn_may_climb_down = may_climb_down
	spawn_may_climb_up = may_climb_up
	# never respawn in walking or jumping state
	if spawn_state_name == "walk" || spawn_state_name == "jump":
		spawn_state_name = "idle"

func respawn() -> void:
	if !visible:
		show()
	dir = spawn_dir
	position = spawn_pos
	climbable = spawn_climbable
	may_climb_down = spawn_may_climb_down
	may_climb_up = spawn_may_climb_up
	hit_by_fire = false
	hit_by_mob = false
	hit_by_chain = false
	fall_start_y = global_position.y
	
	if sm.get_current_state_name() != spawn_state_name:
		sm.change_state(spawn_state_name)
	
	if not visible:
		show()

# ---------------------------------------------------------------------------------------------

func _ready() -> void:	
	input_source = PlayerInputSource.new()
	
	sm = StateMachine.new(self)
	sm.STATE_CHANGED.connect(_on_state_changed)
	
	sm.add_state("idle", IdleState.new())
	sm.add_state("walk", WalkState.new())
	sm.add_state("jump", JumpState.new())
	sm.add_state("fall", FallState.new())
	sm.add_state("dead", DeadState.new())
	sm.add_state("on_ladder", OnLadderState.new())
	sm.add_state("on_rope", OnRopeState.new())
	sm.add_state("on_pole", OnPoleState.new())

func _process(delta: float) -> void:
	if input_source != null:
		input.next_frame()
		input_source.poll_input(input, delta)
		sm.handle_input(input)
	
func _physics_process(delta: float) -> void:
	if sm.is_physics_process_enabled():
		sm.physics_process(delta)

	_update_colliders()

	if dir != 0.0:
		alive_animations.flip_h = dir < 0.0
		
	if position.x < 9.5:
		MessageBus.LEAVE_ROOM.emit(Types.Side.LEFT)
	if position.x > 310.5:
		MessageBus.LEAVE_ROOM.emit(Types.Side.RIGHT)
	if position.y < 4.0:
		MessageBus.LEAVE_ROOM.emit(Types.Side.TOP)
	if position.y >= 210.0:
		MessageBus.LEAVE_ROOM.emit(Types.Side.BOTTOM)

func _update_colliders() -> void:
	if Engine.is_editor_hint() || !is_node_ready():
		return
	
	# update mob collider positions depending on state
	var mob_collider = mob_detector.get_node("Collider")
	if sm.current_state_name == "on_rope" || sm.current_state_name == "on_ladder" || sm.current_state_name == "on_pole":
		mob_collider.position.x = 0.0
	elif sm.current_state_name == "jump":
		if dir < 0.0:
			mob_collider.position.x = -0.5
		elif dir > 0.0:
			mob_collider.position.x = -2.5
	else:
		mob_collider.position.x = dir*1.5

		
	# wall/floor detector
	if dir < 0.0:
		wall_collider.position.x = -5.0
		floor_detector.position.x = -2.0
	elif dir > 0.0:
		wall_collider.position.x = 6.0
		floor_detector.position.x = 3.0


func _on_state_changed() -> void:
	_update_colliders()

func _on_death_animation_finished(_anim_name: StringName) -> void:
	dead_node.hide()
	MessageBus.PLAYER_DIED.emit()

func _on_chain_detector_area_entered(_area: Area2D) -> void:
	if !self.ignore_chains:
		self.hit_by_chain = true
		self.sm.change_state("dead")

func _on_fire_detector_area_entered(_area: Area2D) -> void:
	if !self.ignore_fire:
		hit_by_fire = true
		sm.change_state("dead")

func _on_mob_detector_body_entered(body: Node2D) -> void:
	if !self.ignore_mobs:
		hit_by_mob = true
		MessageBus.PLAYER_HIT_MOB.emit(body as Mob)

func _on_floor_detector_body_shape_entered(_body_rid: RID, _body: Node2D, _body_shape_index: int, local_shape_index: int) -> void:
	var local_shape_owner = floor_detector.shape_find_owner(local_shape_index)
	var local_shape_node = floor_detector.shape_owner_get_owner(local_shape_owner)

	if local_shape_node == floor_detector.get_node("Shape"):
		FLOOR_DETECTED.emit()

func _on_floor_detector_body_shape_exited(_body_rid: RID, _body: Node2D, _body_shape_index: int, local_shape_index: int) -> void:
	var local_shape_owner = floor_detector.shape_find_owner(local_shape_index)
	var local_shape_node = floor_detector.shape_owner_get_owner(local_shape_owner)

	if local_shape_node == floor_detector.get_node("Shape"):
		FLOOR_UNDETECTED.emit()


func _on_climbing_detector_up_area_entered(area: Area2D) -> void:
	self.may_climb_up = true
	self.climbable = area


func _on_climbing_detector_down_area_entered(area: Area2D) -> void:
	self.may_climb_down = true
	self.climbable = area


func _on_climbing_detector_up_area_exited(area: Area2D) -> void:
	if area == climbable:
		may_climb_up = false
	
	if !may_climb_up && !may_climb_down:
		self.climbable = null


func _on_climbing_detector_down_area_exited(area: Area2D) -> void:
	if area == climbable:
		may_climb_down = false
	
	if !may_climb_up && !may_climb_down:
		self.climbable = null
