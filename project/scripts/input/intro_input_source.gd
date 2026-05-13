extends InputSource
class_name IntroInputSource

var j = 0 # number of jumps so far
var level_selected = false # level selected?
var player: Player = null

func _init(p_player: Player) -> void:
	player = p_player

	MessageBus.LEVEL_SELECTED.connect(_on_level_selected)

func poll_input(input: PlayerInput, _delta: float) -> void:
	input.xaxis = 0.0
	if !level_selected:
		# jump one time for level slection
		if player.sm.get_current_state_name() == "idle" && j == 0:
			input.xaxis = 1.0
			input.jump_just_pressed = true
			j += 1
			MessageBus.WAITING_FOR_LEVEL_SELECTION.emit()
	else:
		# jump to rope after level selection
		if j == 1 && player.sm.get_current_state_name() == "idle":
			input.xaxis = 1.0
			input.jump_just_pressed = true
			j += 1
		elif j == 2 && player.sm.get_current_state_name() == "idle":
			input.xaxis = 1.0
			input.jump_just_pressed = true
			j += 1
		elif j == 3 && player.sm.get_current_state_name() == "idle":
			input.xaxis = 1.0
			input.jump_just_pressed = true
			j += 1
		elif j == 4 && player.sm.get_current_state_name() == "idle":
			input.yaxis = 1.0
			j += 1

func _on_level_selected(_lvl: int) -> void:
	level_selected = true
	MovingFloorTimer.start()
