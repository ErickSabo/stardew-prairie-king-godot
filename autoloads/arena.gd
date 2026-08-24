extends Node

# Rectángulo del área cuadrada de gameplay (en píxeles, coordenadas globales)
var play_field_rect: Rect2 = Rect2(153, 26, 450, 450)

func get_random_edge_spawn_position(margin: float = 32.0) -> Vector2:
	var side = randi() % 4
	var pos := Vector2.ZERO
	var r = play_field_rect

	match side:
		0: # arriba
			pos = Vector2(randf_range(r.position.x, r.position.x + r.size.x), r.position.y - margin)
		1: # abajo
			pos = Vector2(randf_range(r.position.x, r.position.x + r.size.x), r.position.y + r.size.y + margin)
		2: # izquierda
			pos = Vector2(r.position.x - margin, randf_range(r.position.y, r.position.y + r.size.y))
		3: # derecha
			pos = Vector2(r.position.x + r.size.x + margin, randf_range(r.position.y, r.position.y + r.size.y))

	return pos

func clamp_to_field(pos: Vector2) -> Vector2:
	var r = play_field_rect
	return Vector2(
		clamp(pos.x, r.position.x, r.position.x + r.size.x),
		clamp(pos.y, r.position.y, r.position.y + r.size.y)
	)

func is_inside_field(pos: Vector2) -> bool:
	return play_field_rect.has_point(pos)

func get_random_position_inside_field(margin: float = 16.0) -> Vector2:
	var r = play_field_rect
	return Vector2(
		randf_range(r.position.x + margin, r.position.x + r.size.x - margin),
		randf_range(r.position.y + margin, r.position.y + r.size.y - margin)
	)
