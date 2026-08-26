extends CharacterBody2D

signal died

@export var speed: float = 60.0
@export var max_health: int = 1
@export var can_destroy_armadillo: bool = false
@export var power_up_scene: PackedScene
@export var power_up_drop_chance: float = 0.15
@export var coin_scene: PackedScene
@export var coin_drop_chance: float = 0.4

var current_health: int
var player: Node2D = null
var is_stealth: bool = false
var has_entered_field: bool = false
var is_dead: bool = false

func _ready() -> void:
	current_health = max_health
	player = get_tree().get_first_node_in_group("player")
	add_to_group("enemies")
	$HurtArea.body_entered.connect(_on_hurt_area_body_entered)

func _physics_process(delta: float) -> void:
	if player == null or is_dead:
		return

	if is_stealth:
		velocity = Vector2.ZERO
		move_and_slide()
	else:
		var direction = _get_movement_direction()
		velocity = direction * speed
		move_and_slide()

	if not has_entered_field:
		if Arena.is_inside_field(global_position):
			has_entered_field = true
	else:
		global_position = Arena.clamp_to_field(global_position)

func _get_movement_direction() -> Vector2:
	var offset = player.global_position - global_position
	if player.contact_kill:
		offset = -offset
	return _resolve_direction(offset)

func _resolve_direction(offset: Vector2) -> Vector2:
	var primary: Vector2
	var secondary: Vector2

	if abs(offset.x) >= abs(offset.y):
		primary = Vector2(sign(offset.x), 0) if offset.x != 0 else Vector2(0, sign(offset.y))
		secondary = Vector2(0, sign(offset.y)) if offset.y != 0 else Vector2(sign(offset.x), 0)
	else:
		primary = Vector2(0, sign(offset.y)) if offset.y != 0 else Vector2(sign(offset.x), 0)
		secondary = Vector2(sign(offset.x), 0) if offset.x != 0 else Vector2(0, sign(offset.y))

	if not _is_direction_blocked(primary):
		return primary
	if secondary != Vector2.ZERO and not _is_direction_blocked(secondary):
		return secondary
	if not _is_direction_blocked(-primary):
		return -primary
	return Vector2.ZERO

func _is_direction_blocked(direction: Vector2) -> bool:
	if direction == Vector2.ZERO:
		return false
	return test_move(global_transform, direction * 6.0)

func take_damage(amount: int) -> void:
	if is_dead:
		return
	current_health -= amount
	if current_health <= 0:
		is_dead = true
		var death_position = global_position
		call_deferred("_drop_loot", death_position)
		died.emit()
		queue_free()

func instant_kill_no_drop() -> void:
	if is_dead:
		return
	is_dead = true
	died.emit()
	queue_free()

func set_stealth(enabled: bool) -> void:
	is_stealth = enabled
	$StealthIcon.visible = enabled

func _drop_loot(spawn_position: Vector2) -> void:
	var clamped_position = Arena.clamp_to_field(spawn_position)
	var roll = randf()
	if roll < power_up_drop_chance:
		_drop_power_up(clamped_position)
	elif roll < power_up_drop_chance + coin_drop_chance:
		_drop_coin(clamped_position)

func _drop_power_up(spawn_position: Vector2) -> void:
	if power_up_scene == null:
		return
	var power_up = power_up_scene.instantiate()
	get_tree().current_scene.add_child(power_up)
	power_up.global_position = spawn_position
	power_up.power_up_type = _get_random_power_up_type()

func _drop_coin(spawn_position: Vector2) -> void:
	if coin_scene == null:
		return
	var coin = coin_scene.instantiate()
	get_tree().current_scene.add_child(coin)
	coin.global_position = spawn_position

func _get_random_power_up_type() -> int:
	var types = PowerUpManager.PowerUpType.values()
	types.erase(PowerUpManager.PowerUpType.NONE)
	return types[randi() % types.size()]

func _on_hurt_area_body_entered(body: Node2D) -> void:
	if is_dead:
		return
	if not body.is_in_group("player"):
		return
	if body.contact_kill:
		take_damage(max_health)
	elif body.has_method("take_damage"):
		body.take_damage(1)
