extends CharacterBody2D

signal died

@export var speed: float = 60.0
@export var max_health: int = 1
@export var power_up_scene: PackedScene
@export var power_up_drop_chance: float = 0.3

var current_health: int
var player: Node2D = null
var is_stealth: bool = false

func _ready() -> void:
	current_health = max_health
	player = get_tree().get_first_node_in_group("player")
	add_to_group("enemies")
	$HurtArea.body_entered.connect(_on_hurt_area_body_entered)

func _physics_process(delta: float) -> void:
	if player == null:
		return

	if is_stealth:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	var direction = (player.global_position - global_position).normalized()

	if player.contact_kill:
		direction = -direction  # huye del jugador en modo zombi (Tumba)

	velocity = direction * speed
	move_and_slide()

func take_damage(amount: int) -> void:
	current_health -= amount
	if current_health <= 0:
		var death_position = global_position
		call_deferred("_drop_power_up", death_position)
		died.emit()
		queue_free()

func instant_kill_no_drop() -> void:
	# Usado por la Bomba atómica: muere sin soltar power-up
	died.emit()
	queue_free()

func set_stealth(enabled: bool) -> void:
	is_stealth = enabled
	$StealthIcon.visible = enabled

func _drop_power_up(spawn_position: Vector2) -> void:
	if power_up_scene == null:
		return
	if randf() > power_up_drop_chance:
		return

	var power_up = power_up_scene.instantiate()
	get_tree().current_scene.add_child(power_up)
	power_up.global_position = spawn_position
	power_up.power_up_type = _get_random_power_up_type()

func _get_random_power_up_type() -> int:
	var types = PowerUpManager.PowerUpType.values()
	types.erase(PowerUpManager.PowerUpType.NONE)
	return types[randi() % types.size()]

func _on_hurt_area_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return

	if body.contact_kill:
		take_damage(max_health)
	elif body.has_method("take_damage"):
		body.take_damage(1)
