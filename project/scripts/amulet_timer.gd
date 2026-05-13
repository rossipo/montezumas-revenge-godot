extends Node

var target_time:float = Consts.AMULET_DURATION
var elapsed_time:float = 0.0
var started: bool = false

# signal is fired when timer finished
signal FINISHED()

func _process(delta: float) -> void:
	if !started:
		return
	
	elapsed_time += delta
	if elapsed_time >= target_time:
		FINISHED.emit()
		started = false

func is_running() -> bool:
	return started
	
func start() -> void:
	started = true
	elapsed_time = 0.0
