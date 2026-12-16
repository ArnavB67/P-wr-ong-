extends CanvasLayer

@onready var p_1_score: Label = $P1Score
@onready var p_2_score: Label = $P2Score

const PongBall:PackedScene = preload("res://Scenes/pong_ball.tscn")

var P1Score = 0
var P2Score = 0

func SpawnBall():
	var Ball = PongBall.instantiate()
	Ball.global_position = Vector2(576,randi_range(50,600))
	Ball.Scored.connect(OnScored)
	add_child(Ball)
	
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	SpawnBall()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func OnScored(SideScored):
	if SideScored == "Left":
		P2Score+=1
	else:
		P1Score+=1
	UpdateScoreBoard()
	SpawnBall()

func UpdateScoreBoard():
	p_1_score.text = str(P1Score)
	p_2_score.text = str(P2Score)
