extends Node2D

signal level_completed
signal time_updated(remaining: float, total: float)

@export var level_duration: float = 60.0
@export var min_spawn_interval: float = 0.5
@export var max_spawn_interval: float = 1.5

var enemy_scenes: Array = []
var all_spawn_points: Dictionary = {}
var active_spawn_points: Array = []
var time_remaining: float
var enemies_alive: int = 0
var spawning_active: bool = false

func _ready() -> void:
	all_spawn_points = {
		"SpawnTop": $SpawnTop, "SpawnBottom": $SpawnBottom,
		"SpawnLeft": $SpawnLeft, "SpawnRight": $SpawnRight,
		"SpawnLeftTop": $SpawnLeftTop, "SpawnLeftBottom": $SpawnLeftBottom,
		"SpawnRightTop": $SpawnRightTop, "SpawnRightBottom": $SpawnRightBottom,
		"SpawnTopLeft": $SpawnTopLeft, "SpawnTopRight": $SpawnTopRight,
		"SpawnBottomLeft": $SpawnBottomLeft, "SpawnBottomRight": $SpawnBottomRight,
	}
	$SpawnTimer.timeout.connect(_on_spawn_timer_timeout)
	start_level()

func start_level() -> void:
	enemy_scenes = StageManager.get_current_level_enemies()
	_update_active_spawn_points()
	time_remaining = level_duration
	enemies_alive = 0
	spawning_active = true
	time_updated.emit(time_remaining, level_duration)
	_schedule_next_spawn()

func _update_active_spawn_points() -> void:
	var allowed_names = StageManager.get_current_level_spawn_points()

	if allowed_names.is_empty():
		active_spawn_points = all_spawn_points.values()
	else:
		active_spawn_points = []
		for point_name in allowed_names:
			if all_spawn_points.has(point_name):
				active_spawn_points.append(all_spawn_points[point_name])

func _process(delta: float) -> void:
	if not spawning_active:
		return
	time_remaining -= delta
	time_updated.emit(max(time_remaining, 0.0), level_duration)
	if time_remaining <= 0.0:
		_stop_spawning()

func _schedule_next_spawn() -> void:
	if not spawning_active:
		return
	$SpawnTimer.wait_time = randf_range(min_spawn_interval, max_spawn_interval)
	$SpawnTimer.start()

func _on_spawn_timer_timeout() -> void:
	if not spawning_active:
		return
	spawn_enemy()
	_schedule_next_spawn()

func _stop_spawning() -> void:
	spawning_active = false
	$SpawnTimer.stop()
	_check_level_complete()

func spawn_enemy() -> void:
	if enemy_scenes.is_empty():
		return

	var chosen_scene = enemy_scenes[randi() % enemy_scenes.size()]
	var enemy = chosen_scene.instantiate()
	enemy.died.connect(_on_enemy_died)
	get_tree().current_scene.add_child(enemy)

	if "is_flying" in enemy and enemy.is_flying:
		enemy.global_position = Arena.get_random_edge_spawn_position(0.0)
		if "has_entered_field" in enemy:
			enemy.has_entered_field = true
	else:
		if active_spawn_points.is_empty():
			enemy.queue_free()
			enemies_alive -= 0
			return
		var chosen_point = active_spawn_points[randi() % active_spawn_points.size()]
		enemy.global_position = chosen_point.global_position

	enemies_alive += 1

func _on_enemy_died() -> void:
	enemies_alive -= 1
	_check_level_complete()

func _check_level_complete() -> void:
	if not spawning_active and enemies_alive <= 0:
		level_completed.emit()
