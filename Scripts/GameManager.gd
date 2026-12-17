extends CanvasLayer

@onready var p_1_score: Label = $P1Score
@onready var p_2_score: Label = $P2Score
@onready var mystery: Panel = $Mystery
@onready var label: Label = $Mystery/Label
@onready var point_scored: AudioStreamPlayer2D = $PointScored
@onready var wheel_tick: AudioStreamPlayer2D = $WheelTick
@onready var wheel_win: AudioStreamPlayer2D = $WheelWin
@onready var pause_menu: Panel = $PauseMenu
@onready var winner: Label = $GameOverMenu/Winner
@onready var game_over_menu: Panel = $GameOverMenu

const PongBall:PackedScene = preload("res://Scenes/pong_ball.tscn")

var P1Score = 0
var P2Score = 0
var Effects = ["Mitosis","Drunk Ball","Unpredictable Bounce","Micro Ball","Inflation"]
var ActiveEffects =[]
var MileStones = [4,9,15,19]
var MileStoneIndex = 0
var BallCount = 0
var MaxBalls= 5
var Paused = false
func CheckThreshold():
	var HigherScore = max(P1Score,P2Score)
	if HigherScore==21:
		Engine.time_scale = 0
		game_over_menu.visible = true
		winner.text = "Player 1 wins" if P1Score>P2Score else "Player 2 wins"
	elif MileStoneIndex<MileStones.size() and HigherScore>=MileStones[MileStoneIndex]:
		MileStoneIndex+=1
		ClearBalls()
		MysteryEffect()
		
	else:
		if BallCount==0:
			SpawnBall()

func MysteryEffect():
	var AvailableEffects = []
	for Effect in Effects:
		if Effect not in ActiveEffects:
			AvailableEffects.append(Effect)
	if AvailableEffects.is_empty():
		SpawnBall()
		return
	get_tree().paused =true
	mystery.show()
	var Index = randi_range(0,AvailableEffects.size()-1)
	if AvailableEffects.size()>1:
		var Delay = 0.04
		for i in range(30):
			Index = (Index+1)%AvailableEffects.size()
			label.text = AvailableEffects[Index]
			wheel_tick.pitch_scale= randf_range(0.95,1.05)
			wheel_tick.play()
			await get_tree().create_timer(Delay,true).timeout
			Delay*=1.12
	var ChosenEffect = AvailableEffects.pick_random()
	ActiveEffects.append(ChosenEffect)
	label.text = "!! "+ChosenEffect+" !!"
	label.modulate = Color(1.0, 0.753, 0.259, 1.0)
	wheel_win.play()
	await get_tree().create_timer(1.1,true).timeout
	mystery.hide()
	get_tree().paused = false
	SpawnBall()
	label.modulate = Color.WHITE
	
func SpawnBall():
	BallCount+=1
	var Ball = PongBall.instantiate()
	Ball.ActiveEffects = ActiveEffects
	Ball.global_position = Vector2(576,randi_range(50,600))
	Ball.Scored.connect(OnScored)
	add_child(Ball)

func SpawnClone(Position,Direction,StartSpeed):
	if BallCount>=MaxBalls:
		return
	BallCount+=1
	var NewBall= PongBall.instantiate()
	NewBall.ActiveEffects = ActiveEffects
	NewBall.global_position = Position+Direction*20
	NewBall.Scored.connect(OnScored)
	add_child(NewBall)
	NewBall.Direction= Direction.normalized()
	NewBall.Speed = StartSpeed

func ClearBalls():
	for Child in get_children():
		if Child.has_signal("Scored"):
			Child.queue_free()
	BallCount = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pause_menu.visible = false
	game_over_menu.visible =false
	Engine.time_scale =1 
	SpawnBall()
	mystery.hide()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Paused:
		Engine.time_scale = 0
	else:
		Engine.time_scale = 1
	if Input.is_action_just_pressed("Pause"):
		Paused = not Paused
		pause_menu.visible = not pause_menu.visible

func OnScored(SideScored):
	BallCount = max(BallCount-1,0)
	if SideScored == "Left":
		P2Score+=1
	else:
		P1Score+=1
	UpdateScoreBoard()
	CheckThreshold()
	point_scored.play()

func UpdateScoreBoard():
	p_1_score.text = str(P1Score)
	p_2_score.text = str(P2Score)


func _on_resume_button_pressed() -> void:
	pause_menu.visible = false
	Engine.time_scale =1
	Paused = false

func _on_main_menu_button_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")


func _on_play_again_button_pressed() -> void:
	get_tree().reload_current_scene()
