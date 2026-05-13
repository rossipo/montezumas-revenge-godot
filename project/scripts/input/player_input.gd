extends RefCounted
class_name PlayerInput

var left_just_pressed: bool = false
var left_just_released: bool = false
var right_just_pressed: bool = false
var right_just_released: bool = false
var xaxis: float = 0.0

var up_just_pressed: bool = false
var up_just_released: bool = false
var down_just_pressed: bool = false
var down_just_released: bool = false
var yaxis: float = 0.0

var jump_just_pressed: float = false

func next_frame() -> void:
	left_just_pressed = false
	left_just_released = false
	right_just_pressed = false
	right_just_released = false

	up_just_pressed = false
	up_just_released = false
	down_just_pressed = false
	down_just_released = false

	jump_just_pressed = false
