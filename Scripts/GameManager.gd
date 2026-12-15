extends CanvasLayer

const PongBall:PackedScene = preload("res://Scenes/pong_ball.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var Ball = PongBall.instantiate()
	Ball.global_position = Vector2(576,randi_range(50,600))
	add_child(Ball)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
