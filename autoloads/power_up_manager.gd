extends Node

signal power_up_stored(power_up_type)
signal power_up_used(power_up_type)
signal power_up_cleared

enum PowerUpType {
	NONE,
	COFFEE,
	EXTRA_LIFE,
	HEAVY_AMMO,
	NUKE,
	SHOTGUN,
	SMOKE_BOMB,
	SHERIFF_STAR,
	TOMBSTONE,
	WHEEL,
}

const EFFECT_DURATIONS := {
	PowerUpType.COFFEE: 16.0,
	PowerUpType.HEAVY_AMMO: 12.0,
	PowerUpType.SHOTGUN: 12.0,
	PowerUpType.SMOKE_BOMB: 4.0,
	PowerUpType.SHERIFF_STAR: 24.0,
	PowerUpType.TOMBSTONE: 8.0,
	PowerUpType.WHEEL: 12.0,
}

var stored_power_up: PowerUpType = PowerUpType.NONE
var current_active_effect: PowerUpType = PowerUpType.NONE

var effect_timer: Timer

func _ready() -> void:
	effect_timer = Timer.new()
	effect_timer.one_shot = true
	add_child(effect_timer)
	effect_timer.timeout.connect(_on_effect_timer_timeout)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("use_power_up"):
		use_stored_power_up()

func collect_power_up(power_up_type: PowerUpType) -> void:
	if power_up_type == PowerUpType.EXTRA_LIFE or power_up_type == PowerUpType.NUKE:
		_activate_effect(power_up_type)
		return

	if stored_power_up == PowerUpType.NONE:
		stored_power_up = power_up_type
		power_up_stored.emit(stored_power_up)
	else:
		_activate_effect(power_up_type)

func use_stored_power_up() -> void:
	if stored_power_up == PowerUpType.NONE:
		return
	var power_up_to_use = stored_power_up
	stored_power_up = PowerUpType.NONE
	power_up_cleared.emit()
	_activate_effect(power_up_to_use)

func _activate_effect(power_up_type: PowerUpType) -> void:
	power_up_used.emit(power_up_type)
	var player = get_tree().get_first_node_in_group("player")
	if player == null:
		return

	# Efectos instantáneos: no ocupan el slot de "efecto activo"
	if power_up_type == PowerUpType.EXTRA_LIFE:
		GameManager.add_life()
		return
	if power_up_type == PowerUpType.NUKE:
		_trigger_nuke()
		return

	# Si había un efecto temporal corriendo, lo revertimos antes de aplicar el nuevo
	if current_active_effect != PowerUpType.NONE:
		_revert_effect(current_active_effect, player)

	current_active_effect = power_up_type

	match power_up_type:
		PowerUpType.COFFEE:
			player.apply_speed_boost(1.6)
		PowerUpType.HEAVY_AMMO:
			player.apply_fire_rate_boost(0.4)
		PowerUpType.SHOTGUN:
			player.apply_shot_pattern(player.ShotPattern.SPREAD)
			player.apply_fire_rate_boost(1.2)
		PowerUpType.SMOKE_BOMB:
			player.teleport_random()
			_apply_stealth_to_enemies(true)
		PowerUpType.SHERIFF_STAR:
			player.apply_speed_boost(1.3)
			player.apply_fire_rate_boost(0.6)
			player.apply_shot_pattern(player.ShotPattern.SPREAD)
		PowerUpType.TOMBSTONE:
			player.enter_zombie_mode(true)
		PowerUpType.WHEEL:
			player.apply_shot_pattern(player.ShotPattern.EIGHT_DIRECTIONS)

	effect_timer.wait_time = EFFECT_DURATIONS[power_up_type]
	effect_timer.start()

func _on_effect_timer_timeout() -> void:
	var player = get_tree().get_first_node_in_group("player")
	if player != null:
		_revert_effect(current_active_effect, player)
	current_active_effect = PowerUpType.NONE

func _revert_effect(power_up_type: PowerUpType, player: Node2D) -> void:
	match power_up_type:
		PowerUpType.COFFEE:
			player.reset_speed()
		PowerUpType.HEAVY_AMMO:
			player.reset_fire_rate()
		PowerUpType.SHOTGUN:
			player.reset_shot_pattern()
			player.reset_fire_rate()
		PowerUpType.SMOKE_BOMB:
			_apply_stealth_to_enemies(false)
		PowerUpType.SHERIFF_STAR:
			player.reset_speed()
			player.reset_fire_rate()
			player.reset_shot_pattern()
		PowerUpType.TOMBSTONE:
			player.enter_zombie_mode(false)
		PowerUpType.WHEEL:
			player.reset_shot_pattern()

func _trigger_nuke() -> void:
	for enemy in get_tree().get_nodes_in_group("enemies"):
		enemy.instant_kill_no_drop()

func _apply_stealth_to_enemies(enabled: bool) -> void:
	for enemy in get_tree().get_nodes_in_group("enemies"):
		enemy.set_stealth(enabled)
