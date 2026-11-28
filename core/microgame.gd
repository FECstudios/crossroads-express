class_name Microgame
extends Node2D

signal finished(won: bool)

@export var prompt := "Get ready!"
@export var duration := 5.0
@export var win_on_timeout := false

var speed := 1.0

var _done := false
var _timer  := Timer.new()

func _ready() -> void:
	_timer.one_shot = true
	_timer.wait_time = duration / speed
	_timer.timeout.connect(func() -> void: end(win_on_timeout))
	add_child(_timer)
	_timer.start()
	_start()
	
func _start() -> void:
	pass
	
func end(won: bool) -> void:
	if _done:
		return	
	_done = true
	_timer.stop()
	finished.emit(won)
	
	if get_tree().current_scene == self:
		print("Result: ", "YOU WIN!" if won else "YOU LOSE")
		await get_tree().create_timer(1.0).timeout
		get_tree().reload_current_scene()
		
func is_over() -> bool:
	return _done
func time_left_ratio() -> float:
	return _timer.time_left / _timer.wait_time	
func is_click(event: InputEvent) -> bool:
	var mb := event as InputEventMouseButton
	return mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT	
