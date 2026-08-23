extends Node2D

signal all_waves_completed

@export var enemy_scene: PackedScene
@export var spawn_margin: float = 32.0
@export var time_between_waves: float = 3.0

# Cada elemento define una oleada: [cantidad_de_enemigos, segundos_entre_spawns]
var waves: Array = [
	[5, 1.5],
	[8, 1.2],
	[12, 0.9],
]

var current_wave_index: int = -1
var enemies_spawned_this_wave: int = 0
var enemies_alive: int = 0
var viewport_size: Vector2

func _ready() -> void:
	viewport_size = get_viewport_rect().size
	$SpawnTimer.timeout.connect(_on_spawn_timer_timeout)
	start_next_wave()

func start_next_wave() -> void:
	current_wave_index += 1

	if current_wave_index >= waves.size():
		print("¡Todas las oleadas completadas!")
		all_waves_completed.emit()
		return

	enemies_spawned_this_wave = 0
	print("Iniciando oleada ", current_wave_index + 1, " de ", waves.size())

	var wave_data = waves[current_wave_index]
	$SpawnTimer.wait_time = wave_data[1]
	$SpawnTimer.start()

func _on_spawn_timer_timeout() -> void:
	var wave_data = waves[current_wave_index]
	var enemies_this_wave = wave_data[0]

	if enemies_spawned_this_wave >= enemies_this_wave:
		$SpawnTimer.stop()
		return

	spawn_enemy()
	enemies_spawned_this_wave += 1

func spawn_enemy() -> void:
	if enemy_scene == null:
		return

	var enemy = enemy_scene.instantiate()
	enemy.died.connect(_on_enemy_died)
	get_tree().current_scene.add_child(enemy)
	enemy.global_position = _get_random_edge_position()
	enemies_alive += 1

func _on_enemy_died() -> void:
	enemies_alive -= 1

	var wave_data = waves[current_wave_index]
	var enemies_this_wave = wave_data[0]

	if enemies_alive <= 0 and enemies_spawned_this_wave >= enemies_this_wave:
		print("Oleada ", current_wave_index + 1, " completada")
		await get_tree().create_timer(time_between_waves).timeout
		start_next_wave()

func _get_random_edge_position() -> Vector2:
	var side = randi() % 4
	var pos := Vector2.ZERO

	match side:
		0:
			pos = Vector2(randf_range(0, viewport_size.x), -spawn_margin)
		1:
			pos = Vector2(randf_range(0, viewport_size.x), viewport_size.y + spawn_margin)
		2:
			pos = Vector2(-spawn_margin, randf_range(0, viewport_size.y))
		3:
			pos = Vector2(viewport_size.x + spawn_margin, randf_range(0, viewport_size.y))

	return pos
