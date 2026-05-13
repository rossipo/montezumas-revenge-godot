extends Node

var vis_time:float = Consts.MOVING_FLOOR_VIS_DUR
var moved_away_time:float = Consts.MOVING_FLOOR_INVIS_DUR
var floor_moved_away:bool = false
var elapsed_time:float = 0.0
var started: bool = false

func _physics_process(delta: float) -> void:
	if !started:
		return
	
	elapsed_time += delta
	if !floor_moved_away && elapsed_time >= vis_time:
		elapsed_time -= vis_time
		floor_moved_away = true
		_update_floors()
	elif floor_moved_away && elapsed_time >= moved_away_time:
		elapsed_time -= moved_away_time
		floor_moved_away = false
		_update_floors()

func is_running() -> bool:
	return started
	
func start() -> void:
	started = true
	elapsed_time = 0.0
	floor_moved_away = true
	_update_floors()

func _update_floors() -> void:
	for f:MovingFloor in get_tree().get_nodes_in_group("moving_floor"):
		f.moved_away = floor_moved_away
