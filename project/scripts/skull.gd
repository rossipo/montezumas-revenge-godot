@tool
extends Mob
class_name Skull

@export var is_jumping:bool:
	set(value):
		if value == is_jumping:
			return
		is_jumping = value
		
		if!is_node_ready():
			return

		_is_jumping_changed()

@export_range(0.0, 1.0, 0.01) var initial_anim_pos: float = 0.0:
	set(value):
		initial_anim_pos = value

		if !is_node_ready():
			return

		$Animations.seek(value, true, true)
		if Engine.is_editor_hint():
			$Animations.pause()
		 
@export var initial_dir:float = 1.0:
	set(value):
		initial_dir = value
		dir = value

@export var speed_x:float = 50.0

enum JumpPattern { NORMAL, FAST }
@export var jump_pattern:JumpPattern = JumpPattern.NORMAL
var dir:float

var jump_dy_table_normal: Array = [
   -2.,-2.,-2.,-2.,-2.,-2.,-2.,-2.,-1.,-1.,-1.,-1.,
   -1.,-1.,-1.,-1., 0.,-1., 0.,-1., 0.,-1., 0.,-1.,
	0.,-1., 0.,-1., 0.,-1., 0.,-1., 0., 0., 0., 0.,
	0., 0., 0., 0., 1., 0., 1., 0., 1., 0., 1., 0.,
	1., 0., 1., 0., 1., 0., 1., 0., 1., 1., 1., 1.,
	1., 1., 1., 1., 2., 2., 2., 2., 2., 2., 2., 2.
]

var jump_dy_table_fast: Array = [
   -5., -4., -4., -4., -2., -2., -2., -2., -1., -1., -1., -1., -1., -1., -1., -1., 0., 0., 
	0.,  0.,  1.,  1.,  1.,  1.,  1.,  1.,  1.,  1.,  2.,  2.,  2.,  2.,  4.,  4., 5., 5.,
]

var jump_time:float = 0.0

func _ready() -> void:
	super._ready()
	_init_anim()

func _get_jump_dx() -> float:
	return 1.0

func _get_jump_dy(delta: float) -> float:
	jump_time += delta
	var frame = int(floorf(jump_time/0.02))
	if jump_pattern == JumpPattern.NORMAL:
		if frame >= 72:
			jump_time = 0.0
		return jump_dy_table_normal[frame%72]
	else:
		if frame >= 36:
			jump_time = 0.0
		return jump_dy_table_fast[frame%36]

func _init_anim() -> void:
	if is_jumping:
		$Animations.seek(0.5, true, true)
	else:
		$Animations.seek(initial_anim_pos, true, true)

	if is_jumping or Engine.is_editor_hint():
		$Animations.pause()

func _is_jumping_changed() -> void:
	if is_jumping:
		$Animations.play("skull/roll")
		$Animations.seek(0.5, true, false)
	else:
		$Animations.play("skull/roll")
		$Animations.seek(initial_anim_pos, true, false)

	if is_jumping or Engine.is_editor_hint():
		$Animations.pause()

#	$Shape.disabled = is_jumping

func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		velocity.x = 0.0
		return

	if is_jumping:
		velocity.x = dir*_get_jump_dx()*speed_x
		velocity.y = _get_jump_dy(delta)*50.0
	else:
		velocity.x = dir*speed_x

	move_and_slide()

	if position.x < 8.0 || position.x >= 312.0:
		dir = -dir

	if self.is_on_wall():
		dir = -dir

	if !is_jumping:
		if dir < 0.0:
			$Animations.play_backwards()
		else:
			$Animations.play()

func reset() -> void:
	super.reset()
	self.dir = self.initial_dir
	self.jump_time = 0.0
	_init_anim()
