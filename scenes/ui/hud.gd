extends CanvasLayer

const POWER_UP_NAMES := {
	PowerUpManager.PowerUpType.NONE: "",
	PowerUpManager.PowerUpType.COFFEE: "Café",
	PowerUpManager.PowerUpType.EXTRA_LIFE: "Vida extra",
	PowerUpManager.PowerUpType.HEAVY_AMMO: "Munición pesada",
	PowerUpManager.PowerUpType.NUKE: "Bomba atómica",
	PowerUpManager.PowerUpType.SHOTGUN: "Escopeta",
	PowerUpManager.PowerUpType.SMOKE_BOMB: "Bomba de humo",
	PowerUpManager.PowerUpType.SHERIFF_STAR: "Placa de Sheriff",
	PowerUpManager.PowerUpType.TOMBSTONE: "Tumba",
	PowerUpManager.PowerUpType.WHEEL: "Rueda",
}

func _ready() -> void:
	_update_lives_label(GameManager.current_lives)
	GameManager.lives_changed.connect(_update_lives_label)

	_update_coins_label(GameManager.current_coins)
	GameManager.coins_changed.connect(_update_coins_label)

	PowerUpManager.power_up_stored.connect(_on_power_up_stored)
	PowerUpManager.power_up_cleared.connect(_on_power_up_cleared)

func _update_lives_label(new_lives: int) -> void:
	$LivesLabel.text = "Vidas: " + str(new_lives)

func _update_coins_label(new_coins: int) -> void:
	$CoinsLabel.text = "Monedas: " + str(new_coins)

func _on_power_up_stored(power_up_type) -> void:
	$PowerUpLabel.text = "Power-up: " + POWER_UP_NAMES[power_up_type]

func _on_power_up_cleared() -> void:
	$PowerUpLabel.text = ""

func update_time_bar(remaining: float, total: float) -> void:
	$TimeBar.max_value = total
	$TimeBar.value = remaining
