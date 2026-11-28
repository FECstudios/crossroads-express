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
	
const SPEED_STEP := 0.15  # faster after every few wins
const WINS_PER_STEP := 4
const MAX_SPEED := 2.5


func record(won: bool) -> void:
	if won:
		score += 1
		if score % WINS_PER_STEP == 0:
			speed = minf(speed + SPEED_STEP, MAX_SPEED)
	else:
		lives -= 1
