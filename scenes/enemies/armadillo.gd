extends CharacterBody2D

signal died

@export var speed: float = 50.0
@export var roam_health: int = 2
@export var deployed_health: int = 6
@export var deploy_distance_threshold: float = 12.0
@export var power_up_scene: PackedScene
@export var power_up_drop_chance: float = 0.15
@export var coin_scene: PackedScene
@export var coin_drop_chance: float = 0.4

var current_health: int
var is_deployed: bool = false
var is_stealth: bool = false
var has_entered_field: bool = false
var is_dead: bool = false
var deploy_target: Vector2

func _ready() -> void:
	current_health = roam_health
	add_to_group("enemies")
	$HurtArea.body_entered.connect(_on_hurt_area_body_entered)
	$ContactArea.body_entered.connect(_on_contact_area_body_entered)
	_choose_deploy_target()

func _choose_deploy_target() -> void:
	var r = Arena.play_field_rect
	var center = r.position + r.size / 2.0
	# Punto aleatorio entre el 20% y 45% de distancia del centro hacia el borde
	var angle = randf_range(0, TAU)
	var distance_factor = randf_range(0.2, 0.45)
	var max_radius = min(r.size.x, r.size.y) / 2.0
	deploy_target = center + Vector2(cos(angle), sin(angle)) * max_radius * distance_factor

func _physics_process(delta: float) -> void:
	if is_dead or is_deployed:
		velocity = Vector2.ZERO
		return

	if is_stealth:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	var offset = deploy_target - global_position

	if offset.length() <= deploy_distance_threshold:
		_deploy()
		return

	var direction = _resolve_direction(offset)
	velocity = direction * speed
	move_and_slide()

	if not has_entered_field:
		if Arena.is_inside_field(global_position):
			has_entered_field = true
	else:
		global_position = Arena.clamp_to_field(global_position)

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

func _deploy() -> void:
	is_deployed = true
	velocity = Vector2.ZERO
	current_health = deployed_health
	modulate = Color(0.6, 0.6, 0.7)  # placeholder visual: se ve más "acorazado"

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
		take_damage(current_health)  # el modo zombi también lo destruye
	elif body.has_method("take_damage"):
		body.take_damage(1)

func _on_contact_area_body_entered(body: Node2D) -> void:
	if is_dead:
		return
	if "can_destroy_armadillo" in body and body.can_destroy_armadillo:
		instant_kill_no_drop()
