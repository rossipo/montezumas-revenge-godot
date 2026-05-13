@tool
extends Mob
class_name Spider

# stores spider's starting x direction when moving on floors
# this is used to determine where to move after climbing
@export var initial_dir_x:float = -1.0
# speed of spider in px / sec
@export var speed:float = 50.0


# stores spider's direction
var dir := Vector2(0.0, 0.0)

# spider's last x-direction before climbing
var last_dir_x:float = 0.0

var climbable:Node2D = null
# climbing on ladder?
var climbing:bool = false
# last ladder x world position
var ladder_world_x:float = 0.0

func _ready() -> void:
	super._ready()
	dir.x = initial_dir_x
	last_dir_x = initial_dir_x
	
func _physics_process(_delta: float) -> void:	
	if Engine.is_editor_hint():
		velocity.x = 0.0
		velocity.y = 0.0
		return

	velocity = dir*speed;
	move_and_slide()

	# handle walls or room borders
	if (dir.x != 0.0 && is_on_wall()) || position.x <= 0.0 || position.x >= 308.0:
		dir.x = -dir.x
	if climbing && (position.y <= 0.0 || position.y >= 200.0):
		dir.y = -dir.y

func _on_ladder_sensor_down_area_entered(area: Area2D) -> void:
	if not (area is Ladder):
		return
	if climbing:
		return
	
	if randf() < Consts.SPIDER_CLIMB_PROB:
		climbing = true
		last_dir_x = dir.x
		dir.x = 0.0
		dir.y = 1.0
		
		self.set_collision_mask_value(2, false)
		self.set_collision_mask_value(5, false)
		self.set_collision_mask_value(16, false)
		climbable = area
		ladder_world_x = climbable.global_position.x
		# adjust spider to ladder (we should be off by max. 1.0 here)
		global_position.x = ladder_world_x

#		print("spider: down entered -> climbing down")

func _on_ladder_sensor_up_area_entered(area: Area2D) -> void:
	if not (area is Ladder):
		return
	if climbing:
		return

	if randf() < Consts.SPIDER_CLIMB_PROB:
		climbing = true
		last_dir_x = dir.x
		dir.x = 0.0
		dir.y = -1.0

		self.set_collision_mask_value(2, false)
		self.set_collision_mask_value(5, false)
		self.set_collision_mask_value(16, false)

		climbable = area
		ladder_world_x = climbable.global_position.x
		global_position.x = ladder_world_x

func _on_ladder_sensor_up_area_exited(_area: Area2D) -> void:
	if climbing && dir.y < 0.0:
		climbing = false
		climbable = null
		self.set_collision_mask_value(2, true)
		self.set_collision_mask_value(5, true)
		self.set_collision_mask_value(16, true)
		dir.x = last_dir_x
		dir.y = 0.0

func _on_ladder_sensor_down_area_exited(_area: Area2D) -> void:
	if climbing && dir.y > 0.0:
		climbing = false
		climbable = null
		self.set_collision_mask_value(2, true)
		self.set_collision_mask_value(5, true)
		self.set_collision_mask_value(16, true)
		dir.x = last_dir_x
		dir.y = 0.0

func reset() -> void:
	super.reset()
	self.dir.x = self.initial_dir_x
	self.last_dir_x = self.initial_dir_x
	self.climbable = null
	self.climbing = false
	self.set_collision_mask_value(2, true)
	self.set_collision_mask_value(5, true)
	self.set_collision_mask_value(16, true)
