extends CharacterBody2D

enum ShotPattern { NORMAL, SPREAD, EIGHT_DIRECTIONS }

@export var base_speed: float = 120.0
@export var base_fire_rate: float = 0.2
@export var bullet_scene: PackedScene
@export var invulnerability_time: float = 1.0

var speed: float
var fire_rate: float
var shot_pattern: ShotPattern = ShotPattern.NORMAL
var can_shoot: bool = true
var contact_kill: bool = false  # true durante el modo zombi (Tumba)

var last_direction: Vector2 = Vector2.DOWN
var time_since_last_shot: float = 0.0
var is_invulnerable: bool = false

func _ready() -> void:
	speed = base_speed
	fire_rate = base_fire_rate

func _physics_process(delta: float) -> void:
	var input_direction := Vector2.ZERO
	input_direction.x = Input.get_axis("mover_izquierda", "mover_derecha")
	input_direction.y = Input.get_axis("mover_arriba", "mover_abajo")
	input_direction = input_direction.normalized()

	velocity = input_direction * speed
	move_and_slide()
	global_position = Arena.clamp_to_field(global_position)

	if not can_shoot:
		return

	var aim_direction := Vector2.ZERO
	aim_direction.x = Input.get_axis("disparar_izquierda", "disparar_derecha")
	aim_direction.y = Input.get_axis("disparar_arriba", "disparar_abajo")
	aim_direction = aim_direction.normalized()

	time_since_last_shot += delta

	if aim_direction != Vector2.ZERO:
		last_direction = aim_direction
		if time_since_last_shot >= fire_rate:
			shoot()
			time_since_last_shot = 0.0

func shoot() -> void:
	if bullet_scene == null:
		return

	match shot_pattern:
		ShotPattern.NORMAL:
			_spawn_bullet(last_direction)
		ShotPattern.SPREAD:
			var spread_angle = deg_to_rad(15)
			_spawn_bullet(last_direction.rotated(-spread_angle))
			_spawn_bullet(last_direction)
			_spawn_bullet(last_direction.rotated(spread_angle))
		ShotPattern.EIGHT_DIRECTIONS:
			for i in range(8):
				var angle = i * (TAU / 8)
				_spawn_bullet(Vector2.RIGHT.rotated(angle))

func _spawn_bullet(direction: Vector2) -> void:
	var bullet = bullet_scene.instantiate()
	get_tree().current_scene.add_child(bullet)
	bullet.global_position = $Muzzle.global_position
	bullet.direction = direction

func take_damage(amount: int) -> void:
	if is_invulnerable:
		return

	GameManager.lose_life()
	is_invulnerable = true
	modulate.a = 0.5
	await get_tree().create_timer(invulnerability_time).timeout
	is_invulnerable = false
	modulate.a = 1.0

# --- Funciones que usa PowerUpManager ---

func apply_speed_boost(multiplier: float) -> void:
	speed = base_speed * multiplier

func reset_speed() -> void:
	speed = base_speed

func apply_fire_rate_boost(multiplier: float) -> void:
	fire_rate = base_fire_rate * multiplier

func reset_fire_rate() -> void:
	fire_rate = base_fire_rate

func apply_shot_pattern(pattern: ShotPattern) -> void:
	shot_pattern = pattern

func reset_shot_pattern() -> void:
	shot_pattern = ShotPattern.NORMAL

func teleport_random() -> void:
	var viewport_size = get_viewport_rect().size
	global_position = Vector2(
		randf_range(32, viewport_size.x - 32),
		randf_range(32, viewport_size.y - 32)
	)

func enter_zombie_mode(enabled: bool) -> void:
	contact_kill = enabled
	can_shoot = not enabled
	if enabled:
		modulate = Color(0.4, 1.0, 0.4)  # verde placeholder, luego reemplazas con sprite/animación
	else:
		modulate = Color(1, 1, 1)
