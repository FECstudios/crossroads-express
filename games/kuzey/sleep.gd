extends Microgame

const FALL := 0.65
const PUSH := 0.15
const HEAD_SCALE := Vector2(10, 10)

@onready var _head: Sprite2D = $Head
@onready var _lid: Sprite2D = $Head/Lid
@onready var _zzz: Label = $Zzz

var _sleepy := 0.1

func _init() -> void:
	prompt = "DON'T FALL ASLEEP!"
	duration = 4.0
	win_on_timeout = true
	
func _process(delta: float) -> void:
	if is_over():
		return
	_sleepy += FALL * speed * delta
	_lid.scale.y = clampf(_sleepy, 0.0, 1.0)
	_head.rotation = sin(Time.get_ticks_msec() / 300.0) * 0.15 * _sleepy
	_zzz.modulate.a = _sleepy
	if _sleepy >= 1.0:
		_zzz.text = "ZZZZZ..."
		end(false)

func _unhandled_input(event: InputEvent) -> void:
	if is_over() or not is_click(event):
		return
	_sleepy = maxf(_sleepy - PUSH, 0.0)
	_head.scale = HEAD_SCALE * 1.08
	create_tween().tween_property(_head, "scale", HEAD_SCALE, 0.08)
	Sfx.play("click")
