extends CharacterBody2D

var Speed = 450

# Called when the node enters the scene tree for the first time.
var Direction = Vector2.ZERO
const PongBall = preload("uid://dyrlqt57hx1x1")
signal Scored
var ActiveEffects = ["Mitosis"]
var BounceCount = 0


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _ready() -> void:
	var RandomDirection = Vector2([-1,1].pick_random(),randf_range(-0.6,0.6)).normalized()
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
		var Collider = Collision.get_collider()
		ModerateAngle()
		if Collider.get("IsSmashing"):
			Collider.SmashSuccess()
			Speed = min(Speed*1.4,1500)
			modulate = Color.RED
		elif Collider.has_method("Smash"):
			Speed = min(Speed+10,1000)
			modulate = Color.WHITE
		
		if "Mitosis" in ActiveEffects and Collider.has_method("Smash"):
			BounceCount+=1
			if BounceCount>=3:
				BounceCount = 0
				if get_parent().has_method("SpawnClone"):
					get_parent().SpawnClone(global_position,Direction+Vector2(sign(Direction.x),randf_range(-0.3,0.3)),Speed)
		

func ModerateAngle():
	var Xminimum= 0.5
	if abs(Direction.x)<Xminimum:
		var Xdirection= sign(Direction.x)
		if Xdirection==0:
			Xdirection= [-1,1].pick_random()
		var Ydirection = sign(Direction.y)
		Direction= Vector2(Xdirection*Xminimum,Ydirection*sqrt(1-Xminimum*Xminimum)).normalized()
		
