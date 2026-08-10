extends Node2D
class_name BattleUnit

const INVALID_CELL := Vector2i(-1, -1)

var current_cell: Vector2i = INVALID_CELL

enum Team {
	PLAYER,
	ENEMY,
}

@export_range(1, 10) var movement_points: int = 3
@export var unit_texture: Texture2D
@export var team: Team = Team.PLAYER

@onready var sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	if unit_texture != null:
		sprite.texture = unit_texture


func set_new_cell(new_cell: Vector2i, new_position: Vector2) -> void:
	current_cell = new_cell
	position = new_position
