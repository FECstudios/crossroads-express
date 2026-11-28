extends Microgame

const LANES := [240.0, 400.0, 560.0]
const TRAIN_LIFT := 30.0
const COW_SPEED := 420.0

@onready var _train: Sprite2D = $Train
@onready var _cow_template: Sprite2D = $Cow
@onready var _smoke: CPUParticles2D = $Smoke

var _lane := 1
var _cows: Array[Sprite2D] = []
var _spawn_in := 0.8

func _init() -> void:
	prompt = "DODGE THE COWS!"
	duration = 10.0
	win_on_timeout = true
	
func _start() -> void:
	_train.position.y = LANES[_lane] - TRAIN_LIFT
	
func _process(delta: float) -> void:
	if is_over():
		return
	_spawn_in -= delta * speed
	if _spawn_in <= 0.0:
		_spawn_wave()
		_spawn_in = randf_range(1.0,1.3)
		
	for cow in _cows.duplicate():
		cow.position.x -= COW_SPEED * speed * delta
		if Kit.box(cow).intersects(Kit.box(_train)):
			_crash(cow)
			return
		if cow.position.x < -100.0:
			_cows.erase(cow)
			cow.queue_free()

func _unhandled_input(event: InputEvent) -> void:
	if is_over() or not is_click(event):
		return
	var up: bool = event.position.y < _train.position.y
	_lane = clampi(_lane + (-1 if up else 1), 0, LANES.size() - 1)
	create_tween().tween_property(_train, "position:y", LANES[_lane] - TRAIN_LIFT, 0.1)
	Sfx.play("click")
	
func _spawn_wave() -> void:
	var gap := randi() % LANES.size()
	for lane in LANES.size():
		if lane != gap:
			_spawn_cow(lane)
			
func _spawn_cow(lane: int) -> void:
	var cow := _cow_template.duplicate() as Sprite2D
	cow.position = Vector2(1400.0, LANES[lane] - 20.0)
	cow.visible = true
	add_child(cow)
	_cows.append(cow)
	
func _crash(cow: Sprite2D) -> void:
	_smoke.global_position = _train.global_position
	_smoke.restart()
	var tw := create_tween().set_parallel()
	tw.tween_property(cow, "position", cow.position + Vector2(400, -600), 0.6)
	tw.tween_property(cow, "rotation", TAU * 2, 0.6)
	end(false)
