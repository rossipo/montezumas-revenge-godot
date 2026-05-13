extends Node

var phase_time:float = Consts.MAGIC_CHAIN_PHASE_DUR
var elapsed_time:float = 0.0
var started: bool = false
var chains_moved_away: bool = true

func _process(delta: float) -> void:
	if !started:
		return
	
	elapsed_time += delta
	if elapsed_time >= phase_time:
		elapsed_time -= phase_time
		_invert_chains()

func is_running() -> bool:
	return started
	
func start() -> void:
	started = true
	elapsed_time = 0.0

func _invert_chains() -> void:
	chains_moved_away = !chains_moved_away
	for c:MagicChain in get_tree().get_nodes_in_group("magic_chain"):
		c.moved_away = chains_moved_away
