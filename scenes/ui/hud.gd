extends CanvasLayer

func _ready() -> void:
	_update_lives_label(GameManager.current_lives)
	GameManager.lives_changed.connect(_update_lives_label)

func _update_lives_label(new_lives: int) -> void:
	$LivesLabel.text = "Vidas: " + str(new_lives)
