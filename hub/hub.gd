extends Node2D

const STATIONS := ["Berlin", "Paris", "Brussels", "Milan"]
const GAME_FOLDERS := ["res://games/kuzey", "res://games/ozgur"]
const HUD_PATH := "res://ui/hud.tscn"
const GAME_OVER_PATH := "res://ui/game_over.tscn"

const TRACK_Y := 380.0
const TRACK_X0 := 180.0
const TRACK_X1 := 1100.0

var _games: Array[PackedScene] = []
var _last_game: PackedScene
var _current: Microgame	
var _station := 0
var _train_x := TRACK_X0 - 140.0

var _time_bar := ProgressBar.new()
var _big_label := Label.new()

func _ready() -> void:
	_build_ui()
	if ResourceLoader.exists(HUD_PATH):
		var hud_scene: PackedScene = load(HUD_PATH)
		add_child(hud_scene.instantiate())
		
	_games = _find_games()
	
	if _games.is_empty():
		_big_label.text = "games/ folder is empty"
		_big_label.visible = true
		return
		
	GameState.reset()
	_next_round()
	
func _process(_delta: float) -> void:
	queue_redraw()
	_time_bar.visible = _current != null
	if _current:
		_time_bar.value = _current.time_left_ratio()
		
		
# k2 microgame loader
func _find_games() -> Array[PackedScene]:
	var found: Array[PackedScene] = []
	for folder: String in  GAME_FOLDERS:
		for file: String in DirAccess.get_files_at(folder):
			var fname := file.trim_suffix(".remap")
			if fname.ends_with(".tscn"):
				found.append(load(folder + "/" + fname))
	print("Found microgames: ", found.size())
	return found
	
func _pick_game() -> PackedScene:
	var scene: PackedScene = _games.pick_random()
	if _games.size() > 1:
		while scene == _last_game:
			scene = _games.pick_random()
	_last_game = scene
	return scene

# k3 game loop

func _next_round() -> void:
	await _move_train_to(_station)
	
	var game: Microgame = _pick_game().instantiate()
	game.speed = GameState.speed
	await _flash(game.prompt, 0.8 / GameState.speed)
	
	_current = game
	add_child(game)
	var won: bool = await game.finished
	_current = null
	game.queue_free()
	
	var old_speed := GameState.speed
	GameState.record(won)
	Sfx.play("win" if won else "lose")
	await _flash("SUPER!" if won else "Womp Womp", 0.6)
	
	if GameState.lives <= 0:
		await _flash("Game Finished", 1.2)
		if ResourceLoader.exists(GAME_OVER_PATH):
			get_tree().change_scene_to_file(GAME_OVER_PATH)
		else:
			get_tree().reload_current_scene()
		return
		
	if GameState.speed > old_speed:
		Sfx.play("speed")
		await _flash("Speeding up!", 1.0)
	_station = (_station + 1) % STATIONS.size()
	_next_round()
	
func _station_x(i: int) -> float:
	return lerpf(TRACK_X0, TRACK_X1, float(i) / (STATIONS.size() - 1))

func _move_train_to(i: int) -> void:
	if i == 0:
		_train_x = TRACK_X0 - 140.0
	var tw := create_tween()
	tw.tween_property(self, "_train_x", _station_x(i), 1.0 / GameState.speed) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw.finished
	
	
# k4 timer + big test

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	
	_time_bar.position = Vector2(340, 670)
	_time_bar.size = Vector2(600, 28)
	_time_bar.max_value = 1.0
	_time_bar.step = 0.0
	_time_bar.show_percentage = false
	_time_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_time_bar.visible = false
	layer.add_child(_time_bar)
	
	_big_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_big_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_big_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_big_label.add_theme_font_size_override("font_size", 96)
	_big_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_big_label.add_theme_constant_override("outline_size", 16)
	_big_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_big_label.visible = false
	layer.add_child(_big_label)
	
	
func _flash(text: String, seconds: float) -> void:
	_big_label.text = text
	_big_label.visible = true
	_big_label.pivot_offset = _big_label.size / 2
	_big_label.scale = Vector2(1.3, 1.3)
	create_tween().tween_property(_big_label, "scale", Vector2.ONE, 0.15)
	await get_tree().create_timer(seconds).timeout
	_big_label.visible = false
	
# map drawing

func _draw() -> void:
	var font := ThemeDB.fallback_font
	draw_rect(Rect2(0, 0, 1280, 720), Color("1d2b53"))
	draw_line(Vector2(0, TRACK_Y), Vector2(1280, TRACK_Y), Color("c2c3c7"), 8)
	
	for i in STATIONS.size():
		var x := _station_x(i)
		var col: Color = Color("ffec27") if i == _station else Color.WHITE
		draw_circle(Vector2(x, TRACK_Y),18, col)
		draw_string(font, Vector2(x - 120, TRACK_Y + 70), STATIONS[i],
			HORIZONTAL_ALIGNMENT_CENTER, 240, 32, col)
	draw_rect(Rect2(_train_x - 60, TRACK_Y - 72, 120, 52), Color("ff004d"))
	draw_rect(Rect2(_train_x + 18, TRACK_Y - 62, 30, 20), Color("29adff"))
	draw_circle(Vector2(_train_x - 34, TRACK_Y - 16), 11, Color.BLACK)
	draw_circle(Vector2(_train_x + 34, TRACK_Y - 16), 11, Color.BLACK)
