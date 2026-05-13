extends Node
class_name StateMachine

var player: Player
var states: Dictionary = {}
var current_state: State = null
var current_state_name: String = ""
var prev_state: State = null
var prev_state_name: String = ""

@warning_ignore("unused_signal")
#signal is fired when the current state of this machine changed
signal STATE_CHANGED()

func _init(p_player: Player) -> void:
	self.player = p_player

func handle_input(input: PlayerInput) -> void:
	if current_state:
		current_state._handle_input(input)
		
func physics_process(delta: float) -> void:
	if current_state:
		current_state._physics_process(delta)
	
func add_state(state_name: String, new_state: State) -> void:
	if new_state:
		self.states[state_name.to_lower()] = new_state
		new_state.sm = self

func change_state(new_state_name: String) -> String:
	var new_state = states.get(new_state_name)
	if !new_state:
		push_warning("State not found: "+new_state_name)

	prev_state_name = current_state_name
	current_state_name = new_state_name.to_lower()
	
	if current_state:
		current_state._exit(new_state)
	
	prev_state = current_state
	current_state = new_state
	
	current_state._enter(prev_state)
	STATE_CHANGED.emit()
		
	return prev_state_name

func get_current_animation() -> String:
	if current_state:
		return current_state._get_animation()
	else:
		return ""

func get_play_current_animation() -> bool:
	if current_state:
		return current_state._get_play_animation()
	else:
		return true

func get_current_state_name() -> String:
	return current_state_name

func is_physics_process_enabled() -> bool:
	return current_state != null && current_state._is_physics_process_enabled()

func set_initial_state(state_name: String) -> void:
	change_state(state_name)
