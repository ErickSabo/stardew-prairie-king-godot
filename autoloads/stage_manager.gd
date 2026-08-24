extends Node

signal level_started(stage_index: int, level_index: int)

const ORCO = preload("res://scenes/enemies/ground_enemy.tscn")
const OGRO = preload("res://scenes/enemies/ogro.tscn")
const SETA = preload("res://scenes/enemies/seta.tscn")
const MOMIA = preload("res://scenes/enemies/momia.tscn")
const ARMADILLO = preload("res://scenes/enemies/Armadillo.tscn")
const DUENDECILLO = preload("res://scenes/enemies/Duendecillo.tscn")
const DEMONIO = preload("res://scenes/enemies/demonio.tscn")

var stages: Array = [
	# Etapa 1
	[
		[ORCO],
		[ORCO, ARMADILLO],
		[ORCO, ARMADILLO, OGRO],
		[ORCO, ARMADILLO, OGRO],
	],
	# Etapa 2
	[
		[SETA, DUENDECILLO],
		[SETA, DUENDECILLO],
		[SETA, DUENDECILLO],
	],
	# Etapa 3
	[
		[DEMONIO, MOMIA],
		[DEMONIO, MOMIA],
		[DEMONIO, MOMIA],
	],
]

var current_stage_index: int = 0
var current_level_index: int = 0

func get_current_level_enemies() -> Array:
	if current_stage_index >= stages.size():
		return []
	var stage = stages[current_stage_index]
	if current_level_index >= stage.size():
		return []
	return stage[current_level_index]

func is_last_level_of_stage() -> bool:
	if current_stage_index >= stages.size():
		return true
	var stage = stages[current_stage_index]
	return current_level_index >= stage.size() - 1

func advance_level() -> void:
	if is_last_level_of_stage():
		current_stage_index += 1
		current_level_index = 0
	else:
		current_level_index += 1

	level_started.emit(current_stage_index, current_level_index)

func reset_progress() -> void:
	current_stage_index = 0
	current_level_index = 0
