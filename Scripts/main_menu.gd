extends CanvasLayer

@onready var options_menu: Panel = $OptionsMenu

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	get_tree().paused = false
	Engine.time_scale=1

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_start_button_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/pong_table.tscn")

func _on_option_button_pressed() -> void:
	options_menu.visible= true

func _on_quit_button_pressed() -> void:
	get_tree().quit()


func _on_back_button_pressed() -> void:
	options_menu.visible =false
