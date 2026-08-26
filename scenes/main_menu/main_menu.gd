extends Control

func _ready() -> void:
	$PlayButton.pressed.connect(_on_play_pressed)
	$PlayButton.grab_focus()  # para que se pueda navegar con teclado/mando desde el inicio

func _on_play_pressed() -> void:
	GameManager.reset_lives()
	StageManager.reset_progress()
	StageManager.current_stage_index = 2  # Etapa
	StageManager.current_level_index = 3  # Nivel
	get_tree().change_scene_to_file("res://scenes/game.tscn")
