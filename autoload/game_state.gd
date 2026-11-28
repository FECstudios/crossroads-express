extends Node
## First day stub

var lives := 3
var score := 0
var speed := 1.0

# Called when the node enters the scene tree for the first time.
func reset() -> void:
	lives = 3
	score = 0
	speed = 1.0
	
func record(won: bool) -> void:
	if won:
		score += 1
	else:
		lives -= 1
