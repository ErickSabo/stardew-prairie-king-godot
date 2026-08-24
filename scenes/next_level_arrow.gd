extends Area2D

signal entered_by_player

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		entered_by_player.emit()
		queue_free()
