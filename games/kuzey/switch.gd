extends Microgame

const BLUE := Color("29adff")
const ORANGE := Color("ffa300")
const JUNCTION_X := 700.0
const LEVER_SCALE := Vector2(5, 5)

@onready var _rail_up: Line2D = $RailUp
@onready var _rail_down: Line2D = $RailDown
@onready var _station_up: Sprite2D = $StationUp
@onready var _station_down: Sprite2D = $StationDown
@onready var _lever: Sprite2D = $Lever
@onready var _train: Sprite2D = $Train
@onready var _hint: Label = $Hint

var _switch_up := true
var _target_up := true

func _init() -> void:
	prompt = "SWITCH TRACKS!"
	duration = 5
	
func _start() -> void:
	_target_up = randf() < 0.5
	_switch_up = randf() < 0.5
	_station_up.modulate = BLUE
	_station_down.modulate = ORANGE
	_hint.text = "To the BLUE station!" if _target_up else "To the ORANGE station!"
	_hint.add_theme_color_override("font_color", BLUE if _target_up else ORANGE)
	_update_switch()
	
func _process(delta: float) -> void:
	if is_over():
		return
	_train.position.x += 260.0 * speed * delta
	if _train.position.x + 128.0 >= JUNCTION_X:
		end(_switch_up == _target_up)
		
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
	
