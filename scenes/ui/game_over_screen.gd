extends CanvasLayer

func _ready() -> void:
	hide()  # empieza oculta
	GameManager.player_died.connect(_on_player_died)
	$RestartButton.pressed.connect(_on_restart_pressed)

func _on_player_died() -> void:
	show()
	get_tree().paused = true

func _on_restart_pressed() -> void:
	get_tree().paused = false
	GameManager.reset_lives()
	get_tree().reload_current_scene()
