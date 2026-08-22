extends CharacterBody2D

@export var speed: float = 60.0
@export var max_health: int = 1

var current_health: int
var player: Node2D = null

func _ready() -> void:
	current_health = max_health
	# Busca al jugador en la escena por su grupo (lo configuramos en el paso 10.4)
	player = get_tree().get_first_node_in_group("player")

	$HurtArea.body_entered.connect(_on_hurt_area_body_entered)

func _physics_process(delta: float) -> void:
	if player == null:
		return

	var direction = (player.global_position - global_position).normalized()
	velocity = direction * speed
	move_and_slide()

func take_damage(amount: int) -> void:
	current_health -= amount
	if current_health <= 0:
		queue_free()

func _on_hurt_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		if body.has_method("take_damage"):
			body.take_damage(1)
