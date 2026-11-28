extends Microgame

const ZONE_WIDTH := 0.18
const PUNCHER_SCALE := Vector2(6, 6)

@onready var _ticket: Sprite2D = $Ticket
@onready var _zone: Sprite2D = $Ticket/Zone
@onready var _hole: Sprite2D = $Hole
@onready var _puncher: Sprite2D = $Puncher

var _needle := 0.0
var _dir := 1.0
var _zone_start := 0.0

func _init() -> void:
	prompt = "PUNCH!"
	duration = 4.0
	
func _start() -> void:
	_zone_start = randf_range(0.15, 0.85 - ZONE_WIDTH)
	var r := _ticket.get_rect()
	_zone.position = Vector2(r.position.x  + (_zone_start + ZONE_WIDTH / 2) * r.size.x, r.get_center().y)
	_zone.scale = Vector2(ZONE_WIDTH 
	
	* r.size.x, r.size.y) / _zone.texture.get_size()
	
func _process(delta: float) -> void:
	if is_over():
		return
	_needle += _dir * 0.9 * speed * delta
	if _needle > 1.0 or _needle < 0:
		_dir = -_dir
		_needle = clampf(_needle, 0.0, 1.0)
	_puncher.global_position.x = _needle_global_x()

func _unhandled_input(event: InputEvent) -> void:
	if is_over() or not is_click(event):
		return
	var hit := _needle >= _zone_start and _needle <= _zone_start + ZONE_WIDTH
	_hole.global_position = Vector2(_needle_global_x(), _ticket.global_position.y)
	_hole.modulate = Color.WHITE if hit else Color(1, 0.3, 0.3)
	_hole.visible = true
	
	_puncher.scale = PUNCHER_SCALE * Vector2(1.3, 0.7)
	create_tween().tween_property(_puncher, "scale", PUNCHER_SCALE, 0.15)
	Sfx.play("click")
	end(hit)
	
func _needle_global_x() -> float:
	var r := _ticket.get_rect()
	return _ticket.to_global(Vector2(r.position.x + _needle * r.size.x, 0)).x
