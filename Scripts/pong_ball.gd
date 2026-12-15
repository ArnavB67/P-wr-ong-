extends CharacterBody2D

var Speed = 450
# Called when the node enters the scene tree for the first time.
var Direction = Vector2.ZERO
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _ready() -> void:
	var RandomDirection = Vector2(randf(),randf()).normalized()
	Direction = RandomDirection

func _process(delta: float) -> void:
	var Collision = move_and_collide(Direction*Speed*delta)
	if Collision:
		Direction= Direction.bounce(Collision.get_normal()).normalized()
		Speed = min(Speed+10,1000)
