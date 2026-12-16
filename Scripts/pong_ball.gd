extends CharacterBody2D

var Speed = 450
# Called when the node enters the scene tree for the first time.
var Direction = Vector2.ZERO
const PongBall = preload("uid://dyrlqt57hx1x1")
signal Scored


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _ready() -> void:
	var RandomDirection = Vector2(randf_range(-0.5,0.5),randf_range(-0.5,0.5)).normalized()
	Direction = RandomDirection

func _process(delta: float) -> void:
	if global_position.x<=28:
		Scored.emit("Left")
		queue_free()
	elif global_position.x>=1122:
		Scored.emit("Right")
		queue_free()
		
	var Collision = move_and_collide(Direction*Speed*delta)
	if Collision:
		Direction= Direction.bounce(Collision.get_normal()).normalized()
		Speed = min(Speed+10,1000)
