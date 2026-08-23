extends Area2D

@export var power_up_type: PowerUpManager.PowerUpType = PowerUpManager.PowerUpType.NONE

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		PowerUpManager.collect_power_up(power_up_type)
		queue_free()
