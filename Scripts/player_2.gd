extends CharacterBody2D


const Speed = 550.0

func _physics_process(delta: float) -> void:
	var VerticalDirection= Input.get_axis("UpPlayer2","DownPlayer2")
	if VerticalDirection:
		velocity.y = VerticalDirection*Speed
	else:
		velocity.y=move_toward(velocity.y,0,Speed)

	move_and_slide()
