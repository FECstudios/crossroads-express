extends Microgame

const BLUE := Color("29adff")
const ORANGE := Color("ffa300")
const JUNCTION_X := 700.0
const LEVER_SCALE := Vector2(5, 5)

@onready var _cow: Sprite2D = $cOW
@onready var _smoke: CPUParticles2D = $Smoke
@onready var _confetti: CPUParticles2D = $Confetti
@onready var _rail_up: Line2D = $RailUp
@onready var _rail_down: Line2D = $RailDown
@onready var _station_up: Sprite2D = $StationUp
@onready var _station_down: Sprite2D = $StationDown
@onready var _lever: Sprite2D = $Lever
@onready var _train: Sprite2D = $Train
@onready var _hint: Label = $Hint

var _cow_mode := false
var _rolling := true
var _switch_up := true
var _target_up := true

func _init() -> void:
	prompt = "SWITCH TRACKS!"
	duration = 5
	
func _start() -> void:
	_target_up = randf() < 0.5
	_switch_up = randf() < 0.5
	_cow_mode = speed > 1.0 and randf() < 0.5
	_station_up.modulate = BLUE
	_station_down.modulate = ORANGE
	
	if _cow_mode:
		var bad_rail := _rail_down if _target_up else _rail_up
		_cow.position= (bad_rail.points[0] + bad_rail.points[1]) / 2
		_cow.visible = true
		_hint.text = "Watch out for the cow!"
	else:
		_hint.text = "To the BLUE station!" if _target_up else "To the ORANGE station!"
		_hint.add_theme_color_override("font_color",BLUE if _target_up else ORANGE)
	_update_switch()
	
	_hint.text = "To the BLUE station!" if _target_up else "To the ORANGE station!"
	_hint.add_theme_color_override("font_color", BLUE if _target_up else ORANGE)
	_update_switch()
	
func _process(delta: float) -> void:
	if is_over() or not _rolling:
		return
	_train.position.x += 260.0 * speed * delta
	if _train.position.x + 128.0 >= JUNCTION_X:
		_rolling = false
		_drive_out()
		
func _unhandled_input(event: InputEvent) -> void:
	if is_over() or not is_click(event):
		return
	_switch_up = not _switch_up
	_update_switch()
	Sfx.play("click")
	
func _update_switch() -> void:
	_rail_up.modulate.a = 1.0 if _switch_up else 0.25
	_rail_down.modulate.a = 0.25 if _switch_up else 1.0
	
	_lever.flip_v = not _switch_up
	_lever.scale = LEVER_SCALE * 1.3
	create_tween().tween_property(_lever, "scale", LEVER_SCALE, 0.12)
	
func _drive_out() -> void:
	var rail := _rail_up if _switch_up else _rail_down
	var start := rail.points[0]
	var finish := rail.points[1]
	var dir := (finish - start).normalized()
	var won := _switch_up == _target_up
	var t := 0.5 / speed
	
	var tw := create_tween().set_parallel()
	tw.tween_property(_train, "rotation", dir.angle(), t * 0.3)
	if won:
		tw.tween_property(_train, "position", finish - dir * 150.0 + Vector2(0,-30), t)
		await tw.finished
		_confetti.global_position = _station_up.global_position if _switch_up else _station_down.global_position
		_confetti.restart()
		end(true)
		return
	
	tw.tween_property(_train, "position", (start + finish) / 2 + Vector2(0, -30), t * 0.6)
	await tw.finished
	_smoke.global_position = _train.global_position
	_smoke.restart()
	var fly := create_tween().set_parallel()
	fly.tween_property(_train, "rotation", _train.rotation + TAU, 0.5)
	fly.tween_property(_train, "position", _train.position + Vector2(250, -400), 0.5)
	if _cow_mode:
		fly.tween_property(_cow, "position", _cow.position + Vector2(400, -600), 0.5)
	end(false)
