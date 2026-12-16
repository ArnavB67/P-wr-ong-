extends CharacterBody2D


const Speed = 550.0
var SmashWindow = 0.20
var MissedSmashDuration = 0.35
var SmashCooldown = 1
var CanSmash = true
var IsSmashing = false
var BallSmashed = false

func _physics_process(delta: float) -> void:
	if CanSmash and Input.is_action_just_pressed("SmashPlayer2"):
		Smash()
	var VerticalDirection= Input.get_axis("UpPlayer2","DownPlayer2")
	if VerticalDirection:
		velocity.y = VerticalDirection*Speed
	else:
		velocity.y=move_toward(velocity.y,0,Speed)

	move_and_slide()

func Smash():
	CanSmash = false
	IsSmashing= true
	BallSmashed =false
	var InitialColor = modulate
	modulate= Color(2,2,2,1)
	await get_tree().create_timer(SmashWindow).timeout
	IsSmashing = false
	if BallSmashed:
		await get_tree().create_timer(SmashCooldown).timeout
	else:
		var InitialPhysicsLayer = collision_layer
		collision_layer= 0
		modulate= InitialColor
		modulate.a= 0.25
		await get_tree().create_timer(MissedSmashDuration).timeout
		collision_layer=InitialPhysicsLayer
	modulate = InitialColor
	CanSmash = true

func SmashSuccess():
	IsSmashing = false
	BallSmashed= true
	modulate = Color(1.0, 0.311, 0.546, 1.0)
	if Engine.time_scale ==1:
		Engine.time_scale == 0.05
		await get_tree().create_timer(0.05,true,false,true).timeout
		Engine.time_scale =1
		
