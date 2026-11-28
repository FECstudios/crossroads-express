extends Microgame

@onready var _suitcase: Sprite2D = $Suitcase
@onready var _items: Node2D = $Items
@onready var _confetti: CPUParticles2D = $Confetti

var _held: Sprite2D = null
var _grab_offset := Vector2.ZERO

func _init() -> void:
	prompt = "PACK!"
	duration = 5.0

func _start() -> void:
	for item: Sprite2D in _items.get_children():
		item.position = Vector2(randf_range(120.0, 520.0), randf_range(200.0, 620.0))
		item.rotation = randf_range(-0.5, 0.5)
		
func _unhandled_input(event: InputEvent) -> void:
	if is_over() or not event is InputEventMouse:
		return
	var mouse: Vector2 = event.position
	if is_click(event):
		_held = _item_at(mouse)
		if _held:
			_grab_offset = _held.global_position - mouse
			_held.z_index = 1
	elif event is InputEventMouseMotion and _held:
		_held.global_position = mouse + _grab_offset
	elif event is InputEventMouseButton and not event.pressed and _held:
		_drop()


func _item_at(point: Vector2) -> Sprite2D:
	for item: Sprite2D in _items.get_children():
		if item.get_rect().has_point(item.to_local(point)):
			return item
	return null


func _drop() -> void:
	var item := _held
	_held = null
	item.z_index = 0
	if not _suitcase.get_rect().has_point(_suitcase.to_local(item.global_position)):
		return
	item.reparent(_suitcase)
	var slot := Vector2(-12+ (_suitcase.get_child_count() -1) *12, 2)
	var tw := create_tween().set_parallel()
	tw.tween_property(item, "position", slot, 0.1)
	tw.tween_property(item, "rotation", 0.0, 0.1)
	Sfx.play("click")
	
	if _items.get_child_count() == 0:
		_confetti.global_position = _suitcase.global_position
		_confetti.restart()
		Kit.hit_stop(self)
		end(true)
