extends Node2D

const STATIONS := ["Berlin", "Paris", "Brussels", "Milan"]
const GAME_FOLDERS := ["res://games/kuzey", "res://games/ozgur"]
const HUD_PATH := "res://ui/hud.tscn"
const GAME_OVER_PATH := "res://ui/game_over.tscn"
const BOSS_PATH := "res://games/kuzey/boss/cows.tscn"

const TRACK_Y := 380.0
const TRACK_X0 := 180.0
const TRACK_X1 := 1100.0

const HEART_FULL := preload("res://assets/shared/ui/heart.png")
const HEART_EMPTY := preload("res://assets/shared/ui/heart_empty.png")
@onready var _hearts: Node2D = $UI/Hearts
@onready var _score: Label = $UI/Score
@onready var _title: Node2D = $UI/Title
@onready var _start_label: Label = $UI/Title/Start
@onready var _last_score: Label = $UI/Title/LastScore

var _games: Array[PackedScene] = []
var _last_game: PackedScene
var _current: Microgame	
var _station := 0
var _train_x := TRACK_X0 - 140.0

var _time_bar := ProgressBar.new()
var _big_label := Label.new()
const TRAIN_LIFT := 34.0

@export var station_icons: Array[Texture2D] = []
@export var rail_texture: Texture2D

@onready var _train: Sprite2D = $Train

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
		
	_show_title()
	
func _process(_delta: float) -> void:
	queue_redraw()
	_time_bar.visible = _current != null
	if _current:
		_time_bar.value = _current.time_left_ratio()
	var bob := sin(Time.get_ticks_msec() / 90.0) * 2.0
	_train.position = Vector2(_train_x, TRACK_Y - TRAIN_LIFT + bob)
	var busy := _current != null or _title.visible
	_hearts.visible = not busy
	_score.visible = not busy
	if _title.visible:
		_start_label.visible = int(Time.get_ticks_msec() / 500.0) % 2 == 0
	
	
		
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
	
	# the last station (Milan) is always the boss
	var is_boss := _station == STATIONS.size() - 1 and ResourceLoader.exists(BOSS_PATH)
	var scene: PackedScene = load(BOSS_PATH) if is_boss else _pick_game()
	var game: Microgame = scene.instantiate()
	game.speed = GameState.speed
	if is_boss:
		Sfx.play("speed")
		_shake(10.0, 0.5)
		await _flash("BOSS!", 1.0, Color("ff004d"))
	await _flash(game.prompt, 0.8 / GameState.speed)

	
	_current = game
	add_child(game)
	var won: bool = await game.finished
	await get_tree().create_timer(0.6).timeout
	_current = null
	game.queue_free()

	var old_speed := GameState.speed
	GameState.record(won)
	_update_hud()
	if not won and GameState.lives < _hearts.get_child_count():
		_pop(_hearts.get_child(GameState.lives))
	Sfx.play("win" if won else "lose")
	if not won:
		_shake()
	if won:
		await _flash("BOSS DEFEATED!" if is_boss else "SUPER!", 0.8, Color("00e436"))
	else:
		await _flash("Womp Womp", 0.6, Color("ff004d"))
	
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
	_big_label.add_theme_font_size_override("font_size", 64)
	_big_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_big_label.add_theme_constant_override("outline_size", 16)
	_big_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_big_label.visible = false
	layer.add_child(_big_label)
	
	
func _flash(text: String, seconds: float, color := Color.WHITE) -> void:
	_big_label.text = text
	_big_label.modulate = color
	_big_label.visible = true
	_big_label.pivot_offset = _big_label.size / 2
	_big_label.scale = Vector2(1.3, 1.3)
	create_tween().tween_property(_big_label, "scale", Vector2.ONE, 0.15)
	await get_tree().create_timer(seconds).timeout
	_big_label.visible = false
	
# map drawing
func _draw() -> void:
	var font := ThemeDB.fallback_font
	if rail_texture:
		var h := float(rail_texture.get_height())
		draw_texture_rect(rail_texture, Rect2(0, TRACK_Y - h / 2, 1280, h), true)
	else:
		draw_line(Vector2(0, TRACK_Y), Vector2(1280, TRACK_Y), Color("c2c3c7"), 8)
		
	for i in STATIONS.size():
		var x := _station_x(i)
		var here := i == _station
		var col: Color = Color("ffec27") if here else Color.WHITE
		if i < station_icons.size() and station_icons[i]:
			var icon: Texture2D = station_icons[i]
			var tint := Color.WHITE if here else Color(1,1,1,0.55)
			draw_texture(icon, Vector2(x, TRACK_Y + 70) - icon.get_size() / 2,tint)
		else:
			draw_circle(Vector2(x, TRACK_Y), 18, col)
		draw_string(font, Vector2(x - 120, TRACK_Y + 150), STATIONS[i], HORIZONTAL_ALIGNMENT_CENTER, 240, 24, col)
			

func _shake(strength := 18.0, time := 0.3) -> void:
	var tw := create_tween()
	for _i in 6:
		var offset := Vector2(randf_range(-1, 1), randf_range(-1, 1)) * strength
		tw.tween_property(self, "position", offset, time / 6)
	tw.tween_property(self, "position", Vector2.ZERO, 0.05)
	
func _pop(node: Node2D) -> void:
	var normal := node.scale
	node.scale = normal * 1.8
	create_tween().tween_property(node, "scale", normal, 0.3) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		
func _update_hud() -> void:
	_score.text = "SCORE %d" % GameState.score
	for i in _hearts.get_child_count():
		var heart: Sprite2D = _hearts.get_child(i)
		heart.texture = HEART_FULL if i < GameState.lives else HEART_EMPTY

func _show_title() -> void:
	_title.visible = true
	_last_score.text = "LAST SCORE %d" % GameState.score if GameState.score > 0 else ""
	
func _unhandled_input(event: InputEvent) -> void:
	if not _title.visible:
		return
	var mb := event as InputEventMouseButton
	if mb and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
		_start_game()
	
func _start_game() -> void:
	_title.visible = false
	GameState.reset()
	_update_hud()
	Sfx.play("click")
	_next_round()
