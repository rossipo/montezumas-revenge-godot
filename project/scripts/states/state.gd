extends RefCounted
class_name State

var sm: StateMachine = null

func _enter(_prev_state: State) -> void:
	pass

func _exit(_next_state: State) -> void:
	pass
	
func _handle_input(_input: PlayerInput) -> void:
	pass

func _get_animation() -> String:
	return ""

func _get_play_animation() -> bool:
	return true
	
func _physics_process(_delta: float) -> void:
	pass

func _is_physics_process_enabled() -> bool:
	return true
