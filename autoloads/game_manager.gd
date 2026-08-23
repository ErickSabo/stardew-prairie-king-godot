extends Node

signal lives_changed(new_lives: int)
signal player_died

@export var max_lives: int = 3
var current_lives: int

func _ready() -> void:
	current_lives = max_lives

func lose_life() -> void:
	current_lives -= 1
	lives_changed.emit(current_lives)
	print("Vidas restantes: ", current_lives)

	if current_lives <= 0:
		player_died.emit()
		print("GAME OVER")

func reset_lives() -> void:
	current_lives = max_lives
	lives_changed.emit(current_lives)

func add_life() -> void:
	current_lives += 1
	lives_changed.emit(current_lives)
