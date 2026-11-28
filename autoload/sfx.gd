extends Node
## Sfx autoload: Sfx.play("click"). Looks for res://assets/sfx/<name>.wav, .ogg or .mp3.
## A missing sound is skipped quietly, so the game never crashes because of audio.

const FOLDER := "res://assets/sfx/"
const EXTENSIONS := ["wav", "ogg", "mp3"]
const CHANNELS := 6  # how many sounds can play at the same time

var _players: Array[AudioStreamPlayer] = []
var _cache := {}  # name -> AudioStream (or null if there is no file)
var _next := 0


func _ready() -> void:
	for i in CHANNELS:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)


func play(sound: String, pitch := 1.0) -> void:
	var stream := _load(sound)
	if stream == null:
		return
	# take turns between players so sounds don't cut each other off
	var p := _players[_next]
	_next = (_next + 1) % CHANNELS
	p.stream = stream
	p.pitch_scale = pitch
	p.play()


func _load(sound: String) -> AudioStream:
	if _cache.has(sound):
		return _cache[sound]
	var stream: AudioStream = null
	for ext: String in EXTENSIONS:
		var path := FOLDER + sound + "." + ext
		if ResourceLoader.exists(path):
			stream = load(path)
			break
	_cache[sound] = stream
	return stream
