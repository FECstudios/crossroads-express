extends Microgame

const GROUND_Y := 562.0
const GRAVITY := 2600.0
const JUMP_SPEED := -1000.0
const RUN_SPEED := 330.0
const RUNNER_SCALE := Vector2(6, 6)

@onready var _runner: Sprite2D = $Runner
@onready var _door: Sprite2D = $Door
@onready var _bags: Node2D = $Bags
@onready var _dust: CPUParticles2D = $Dust

var _vel_y := 0.0
var _anim := 0.0

func _init() -> void:
	prompt = "CATCH THE TRAIN!"
	duration = 4.0


func _start() -> void:
	# put the bags in random spots, but never too close together
	var x := 420.0
	for bag: Sprite2D in _bags.get_children():
		bag.position.x = x + randf_range(0.0, 80.0)
		x += 360.0
	
func _process(delta: float) -> void:
	if is_over():
		return
	var d := delta * speed
	
	_runner.position.x += RUN_SPEED * d
	_vel_y += GRAVITY * d
	_runner.position.y += _vel_y * d
	if _runner.position.y >= GROUND_Y:
		_runner.position.y = GROUND_Y
		_vel_y = 0.0
	
	_anim += d * 10.0
	_runner.frame = int(_anim) % 2 if _on_ground() else 1
	
	var hurry := time_left_ratio() < 0.3 and int(_anim) % 2 == 0
	_door.modulate = Color(1, 0.4, 0.4) if hurry else Color.WHITE
	
	for bag: Sprite2D in _bags.get_children():
		if Kit.box(_runner).intersects(Kit.box(bag)):
			_trip()
			return
			
	if _runner.position.x >= _door.position.x:
		_board()
		
func _unhandled_input(event: InputEvent) -> void:
	if is_over() or not is_click(event) or not _on_ground():
		return
	_vel_y = JUMP_SPEED
	_runner.scale = RUNNER_SCALE * Vector2(0.8, 1.2)
	create_tween().tween_property(_runner, "scale", RUNNER_SCALE, 0.15)
	_dust.global_position = _runner.global_position + Vector2(0, 48)
	_dust.restart()
	Sfx.play("click")
	
func _on_ground() -> bool:
	return _runner.position.y >= GROUND_Y
	
func _trip() -> void:
	var tw := create_tween().set_parallel()
	tw.tween_property(_runner, "rotation", PI / 2, 0.2)
	tw.tween_property(_runner, "position:y", GROUND_Y + 20.0, 0.2)
	end(false)
	
func _board() -> void:
	var tw := create_tween().set_parallel()
	tw.tween_property(_runner, "modulate:a", 0.0, 0.2)
	tw.tween_property(_runner, "scale", RUNNER_SCALE * 0.6, 0.2)
	Kit.hit_stop(self)
	end(true)
