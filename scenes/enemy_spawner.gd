extends Node2D

@export var enemy_scene: PackedScene
@export var enemies_per_wave: int = 5
@export var spawn_margin: float = 32.0  # qué tan afuera de la pantalla aparecen

var enemies_spawned_this_wave: int = 0
var viewport_size: Vector2

func _ready() -> void:
	viewport_size = get_viewport_rect().size
	$SpawnTimer.timeout.connect(_on_spawn_timer_timeout)
	$SpawnTimer.start()

func _on_spawn_timer_timeout() -> void:
	if enemies_spawned_this_wave >= enemies_per_wave:
		$SpawnTimer.stop()
		print("Oleada completa")
		return

	spawn_enemy()
	enemies_spawned_this_wave += 1

func spawn_enemy() -> void:
	if enemy_scene == null:
		return

	var enemy = enemy_scene.instantiate()
	get_tree().current_scene.add_child(enemy)
	enemy.global_position = _get_random_edge_position()

func _get_random_edge_position() -> Vector2:
	# Elige aleatoriamente uno de los 4 bordes de la pantalla
	var side = randi() % 4
	var pos := Vector2.ZERO

	match side:
		0:  # arriba
			pos = Vector2(randf_range(0, viewport_size.x), -spawn_margin)
		1:  # abajo
			pos = Vector2(randf_range(0, viewport_size.x), viewport_size.y + spawn_margin)
		2:  # izquierda
			pos = Vector2(-spawn_margin, randf_range(0, viewport_size.y))
		3:  # derecha
			pos = Vector2(viewport_size.x + spawn_margin, randf_range(0, viewport_size.y))

	return pos
