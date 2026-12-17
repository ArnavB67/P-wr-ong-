extends CharacterBody2D

var Speed = 450
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D

# Called when the node enters the scene tree for the first time.
var Direction = Vector2.ZERO
const PongBall = preload("uid://dyrlqt57hx1x1")
signal Scored
var ActiveEffects = []
var BounceCount = 0
var DrunkTime = 0
var MitosisHitCooldown = 0
var BallUnderFire = false
@onready var collision: AudioStreamPlayer2D = $Collision
@onready var smash: AudioStreamPlayer2D = $Smash
@onready var smash_fire: AudioStreamPlayer2D = $SmashFire

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _ready() -> void:
	var RandomDirection = Vector2([-1,1].pick_random(),randf_range(-0.6,0.6)).normalized()
	Direction = RandomDirection
	if "Micro Ball" in ActiveEffects:
		scale= Vector2(0.5,0.5)

func _process(delta: float) -> void:
	if BallUnderFire and smash_fire.playing ==false:
		smash_fire.play()
	
	if MitosisHitCooldown>0:
		MitosisHitCooldown =max(0,MitosisHitCooldown-delta)
	if global_position.x-collision_shape_2d.shape.radius*abs(scale.x)<=20:
		Scored.emit("Left")
		queue_free()
	elif global_position.x+collision_shape_2d.shape.radius*abs(scale.x)>=1130:
		Scored.emit("Right")
		queue_free()
	
	if "Micro Ball" in ActiveEffects:
		scale= Vector2(0.5,0.5)
	
	if "Drunk Ball" in ActiveEffects:
		DrunkTime +=delta
		Direction.y+=(sin(DrunkTime*8)+cos(DrunkTime*8))*1.8*delta
		Direction=Direction.normalized()
		ModerateAngle()
		
	var Collision = move_and_collide(Direction*Speed*delta)
	if Collision:
		Direction= Direction.bounce(Collision.get_normal()).normalized()
		var Collider = Collision.get_collider()
		ModerateAngle()
		if "Unpredictable Bounce" in ActiveEffects:
			var RandomAngle = randf_range(0.5,1)*[-1,1,1,1].pick_random()
			var NewDirection = Direction.rotated(RandomAngle).normalized()
			Direction = NewDirection
			ModerateAngle()
		if Collider.get("IsSmashing"):
			Collider.SmashSuccess()
			Speed = min(Speed*1.4,1500)
			$MeshInstance2D.modulate = Color.RED
			$SmashEffect.emitting = true
			smash.play()
			BallUnderFire = true
			
		elif Collider.has_method("Smash"):
			Speed = min(Speed+10,1000)
			$MeshInstance2D.modulate = Color.WHITE
			$SmashEffect.emitting = false
			collision.play()
			BallUnderFire= false
			if smash_fire.playing:
				smash_fire.playing = false
		else:
			collision.play()
		
		if "Inflation" in ActiveEffects:
			if scale.x<3:
				scale*=1.1
				global_position+=Collision.get_normal()*3
		
		if "Mitosis" in ActiveEffects and Collider.has_method("Smash") and MitosisHitCooldown<=0:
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
		
