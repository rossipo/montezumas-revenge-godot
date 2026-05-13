@tool
extends Node2D
class_name Game

@export var player: Player
@export var startup_lifes:int = 8

@export var start_with_intro: bool = true
@export var intro_spawn_pos = Vector2(11.0, 48.0)

@export var startup_state_name = "idle"
@export var startup_pos = Vector2(159.0, 79.0)
@export var startup_points:int = 0

@export var lifes_map: TileMapLayer
@export var inventory: Inventory

var is_first_start = true

@export var startup_room = Vector2i(0, 1):
	set(value):
		startup_room = value
		if Engine.is_editor_hint():
			current_room = value

@export var current_room = Vector2i(0, 0):
	set(value):
		current_room = value
		if not is_node_ready():
			return

		_current_room_changed()

var current_level: int = 1

var player_lifes:int:
	set(value):
		if player_lifes != value:
			player_lifes = max(0, value)
			_on_lifes_changed()

@onready var gameover = $GameOver
@onready var level = $LevelContainer/Level
@onready var level_ui = $LevelContainer/UI
@onready var level_ui_level = $LevelContainer/UI/Level
@onready var level_ui_points = $LevelContainer/UI/Points

func _ready() -> void:
	# register some globals
	if !Engine.is_editor_hint():
		Globals.game = self
	
		# register with some messages
		MessageBus.LEVEL_SELECTED.connect(_on_level_selected)
		MessageBus.LEAVE_ROOM.connect(_on_leave_room, ConnectFlags.CONNECT_DEFERRED)
		MessageBus.PICKUP_AMULET.connect(_on_pickup_amulet)
		MessageBus.PICKUP_EMERALD.connect(_on_pickup_emerald)
		MessageBus.PICKUP_KEY.connect(_on_pickup_key)
		MessageBus.PICKUP_SWORD.connect(_on_pickup_sword)
		MessageBus.PICKUP_TORCH.connect(_on_pickup_torch)
		MessageBus.ENTER_DOOR.connect(_on_door_entered)
		MessageBus.PLAYER_HIT_MOB.connect(_on_player_hit_mob)
		MessageBus.PLAYER_DIED.connect(_on_player_died)
		AmuletTimer.FINISHED.connect(_on_amulet_timer_finished)
		
		# go
		self.call_deferred("_start_game", self.start_with_intro)

# start game signal handler.
# resets the game and either displays intro or starts new game directly from startup room
func _start_game(start_at_intro: bool) -> void:
	# restart global timers
	MovingFloorTimer.start()
	MagicChainTimer.start()

	# for debugging purposes do not clear inventory on first start
	if !is_first_start:
		inventory.clear()

	if start_at_intro:
		_start_intro()
	else:
		_start_new_game()

# starts intro room
func _start_intro() -> void:
	level_ui.visible = false

	# we start intro on top of left pole
	if current_level == 1:
		player.input_source = IntroInputSource.new(player)

	current_room = Vector2i(0, 0)
	player.set_startup_spawn_state("fall", intro_spawn_pos)
	player.respawn()

# starts a new game directly at startup room (is called after intro)
func _start_new_game() -> void:
	current_level = 1
		
	player_lifes = startup_lifes

	level_ui.visible = true
	level_ui_points.points = startup_points
	level_ui_level.level = current_level
	
	current_room = startup_room

	player.input_source = PlayerInputSource.new()
	player.set_startup_spawn_state(startup_state_name, startup_pos)
	player.respawn()

	set_deferred("is_first_start", false)

func _current_room_changed() -> void:
	level.position.x = -current_room.x*320.0
	level.position.y = -current_room.y*200.0
	level.set_active_room(current_room)

	level_ui.visible = current_room.y > 0
	
	if !Engine.is_editor_hint():
		MessageBus.ROOM_CHANGED.emit();

func _on_door_entered(door: Door, entree: Node2D, entered_on_left: bool) -> void:
	if entree != player:
		return
		
	if !inventory.has_key(door.key_color):
		return
		
	door.opens_to_left = entered_on_left == false
	door.is_open = true
	inventory.remove_last_key(door.key_color)
	level_ui_points.points += 300
	
func _on_leave_room(side: Types.Side):
	# whenever we are leaving intro room we start a new game
	if current_room.x == 0 && current_room.y == 0:
		_start_new_game()
		return
	
	# calculate new room and player-pos
	var new_room_coords = Vector2i(current_room)
	
	if side == Types.Side.LEFT:
		new_room_coords.x -= 1
		player.position.x = 310.5
	elif side == Types.Side.RIGHT:
		new_room_coords.x += 1
		player.position.x = 9.5
	elif side == Types.Side.TOP:
		new_room_coords.y -= 1
		player.position.y = 202.0
	elif side == Types.Side.BOTTOM:
		new_room_coords.y += 1
		player.position.y = 20.0

	player.update_spawn_state()

	# set new room
	self.current_room = Vector2i(new_room_coords)

func _add_points(points: int):
	var last_points = level_ui_points.points
	level_ui_points.points += points
	# add player life every 10000 points
	if last_points/10000 != (last_points+points)/10000:
		player_lifes += 1

func _on_pickup_amulet(amulet: Amulet, _pickup_node: Node):
	if inventory.is_full():
		return

	# put amulet into inventory and add points
	inventory.append(amulet)
	_add_points(Consts.POINTS_FOR_AMULET)
	
	# mark all enemies in tree as "transparent"
	level.make_mobs_transparent(true)
	if !player.ignore_mobs:
		player.detect_mobs(false)
	# start amulet timer
	AmuletTimer.start()

func _on_player_hit_mob(mob: Mob) -> void:
	mob.queue_free()
	if inventory.has_sword() and (mob is Skull or mob is Spider):
		inventory.remove_first_with_cls("Sword")
		if mob is Spider:
			_add_points(Consts.POINTS_FOR_SPIDER)
		else:
			_add_points(Consts.POINTS_FOR_SKULL)
	else:
		player.sm.change_state("dead")
	
func _on_amulet_timer_finished() -> void:
	level.make_mobs_transparent(false)
	if !player.ignore_mobs:
		player.detect_mobs(true)
	inventory.remove_first_with_cls("Amulet")

func _on_pickup_emerald(emerald: Emerald, _pickup_node: Node):
	if inventory.is_full():
		return

	_add_points(Consts.POINTS_FOR_EMERALD)
	emerald.queue_free()

func _on_pickup_key(key: Key, _pickup_node: Node):
	if inventory.is_full():
		return

	inventory.append(key)
	_add_points(Consts.POINTS_FOR_KEY)

func _on_pickup_sword(sword: Sword, _pickup_body: Node):
	if inventory.is_full():
		return
	
	if !player.ignore_mobs:
		inventory.append(sword)
	_add_points(Consts.POINTS_FOR_SWORD)

func _on_pickup_torch(torch: Torch):
	if inventory.is_full():
		return

	inventory.append(torch)
	_add_points(Consts.POINTS_FOR_TORCH)

func _on_lifes_changed() -> void:
	#reset lifes map
	for i in range(0, 6):
		lifes_map.set_cell(Vector2i(i,0),0)
		lifes_map.set_cell(Vector2i(13+i,0),0)
	
	# set life tiles according to player points (only 1 lifes at are displayed at max)
	for i in range(0, min(player_lifes,5)):
		lifes_map.set_cell(Vector2i(i,0), 0, Vector2i(0,0))
	for i in range(0, min(player_lifes-5,6)):
		lifes_map.set_cell(Vector2i(13+i,0), 0, Vector2i(0,0))

func _on_player_died() -> void:
	player.hide()
	if self.player_lifes == 0:
		get_tree().paused = true
		gameover.y_coord = self.current_room.y
		gameover.process_mode = Node.PROCESS_MODE_ALWAYS
		gameover.show()
	else:
		get_tree().paused = true
		await get_tree().create_timer(1.44).timeout
		get_tree().paused = false
		# remove life and respawn
		player_lifes -= 1
		level.reset_mobs()
		player.respawn()

func _on_level_selected(lvl: int) -> void:
	assert(lvl == 1) # only level 1 supported
	self.current_level = lvl
