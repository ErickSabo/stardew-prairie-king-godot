extends CanvasLayer

func _ready() -> void:
	hide()
	$MainMenuButton.pressed.connect(_on_main_menu_pressed)

func show_screen() -> void:
	show()
	get_tree().paused = true

func _on_main_menu_pressed() -> void:
	GameManager.reset_lives()
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main_menu/MainMenu.tscn")
