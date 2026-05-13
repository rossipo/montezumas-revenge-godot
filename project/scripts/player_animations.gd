extends AnimatedSprite2D
class_name PlayerAnimations

@export var player: Player

func _physics_process(_delta: float) -> void:
	var anim_name = player.sm.get_current_animation()
	var should_play = player.sm.get_play_current_animation()

	if animation != anim_name && anim_name != "":
		animation = anim_name
		
	if should_play:
		play(anim_name)
	else:
		pause()
