extends CharacterBody2D

@export var speed: float = 120.0
@export var bullet_scene: PackedScene
@export var fire_rate: float = 0.2
@export var invulnerability_time: float = 1.0

var last_direction: Vector2 = Vector2.DOWN
var time_since_last_shot: float = 0.0
var is_invulnerable: bool = false

func _physics_process(delta: float) -> void:
	var input_direction := Vector2.ZERO
	input_direction.x = Input.get_axis("mover_izquierda", "mover_derecha")
	input_direction.y = Input.get_axis("mover_arriba", "mover_abajo")
	input_direction = input_direction.normalized()

	velocity = input_direction * speed
	move_and_slide()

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
	var bullet = bullet_scene.instantiate()
	get_tree().current_scene.add_child(bullet)
	bullet.global_position = $Muzzle.global_position
	bullet.direction = last_direction

func take_damage(amount: int) -> void:
	if is_invulnerable:
		return

	GameManager.lose_life()
	is_invulnerable = true
	modulate.a = 0.5  # se pone semi-transparente para dar feedback visual
	await get_tree().create_timer(invulnerability_time).timeout
	is_invulnerable = false
	modulate.a = 1.0
