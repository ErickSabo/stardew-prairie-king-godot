extends StaticBody2D

@export var wall_size: Vector2 = Vector2(18, 18)

func _ready() -> void:
	var shape = RectangleShape2D.new()
	shape.size = wall_size
	$CollisionShape2D.shape = shape
	$CollisionShape2D.position = wall_size / 2

	$ColorRect.size = wall_size
	$ColorRect.position = Vector2.ZERO
