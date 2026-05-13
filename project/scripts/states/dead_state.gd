extends State
class_name DeadState

var player: Player = null

func _enter(_prev_state: State) -> void:
	player = sm.player

	player.velocity = Vector2.ZERO
	player.enable_detectors(false)
	player.alive_node.hide()
	player.alive_animations.stop()
	player.dead_node.show()

	if player.hit_by_fire:
		player.dead_animations.play("dead_by_fire")
	elif player.hit_by_chain:
		player.dead_animations.play("dead_by_chain")
	elif player.hit_by_mob:
		player.dead_animations.play("dead_by_mob")
	elif player.fell_too_high():
		player.dead_animations.play("dead_by_falling")

func _exit(_next_state: State) -> void:
	player.enable_detectors(true)
	player.dead_node.hide()
	player.alive_node.show()

func _is_physics_process_enabled() -> bool:
	return false

func _get_play_animation() -> bool:
	return false
