extends Area2D

@export var power_up_type: PowerUpManager.PowerUpType = PowerUpManager.PowerUpType.NONE

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	$DespawnTimer.timeout.connect(_on_despawn_timer_timeout)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		PowerUpManager.collect_power_up(power_up_type)
		queue_free()

func _on_despawn_timer_timeout() -> void:
	queue_free()
