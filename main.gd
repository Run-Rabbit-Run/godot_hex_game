extends Node2D

@onready var hex_board: HexBoard = %HexBoard
@onready var battle_unit: BattleUnit = %BattleUnit
@onready var enemy_unit: BattleUnit = %EnemyUnit

var units: Array[BattleUnit] = []
var active_unit_index: int = 0

const INVALID_CELL := Vector2i(-1, -1)


func _ready() -> void:
	enemy_unit.sprite.flip_h = true
	
	var battle_unit_start_cell: Vector2i = Vector2i(1, 2)
	var enemy_unit_start_cell: Vector2i = Vector2i(2, 4)
	battle_unit.set_new_cell(battle_unit_start_cell, hex_board.cell_to_position(battle_unit_start_cell))
	enemy_unit.set_new_cell(enemy_unit_start_cell, hex_board.cell_to_position(enemy_unit_start_cell))
	
	units = [battle_unit, enemy_unit]

func _get_active_unit() -> BattleUnit:
	return units[active_unit_index]

func _get_blocked_cells(active_unit: BattleUnit) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	
	for unit in units:
		if unit != active_unit:
			result.append(unit.current_cell)
	
	return result

func _on_hex_board_cell_selected(cell: Vector2i) -> void:
	if cell == INVALID_CELL:
		return
	
	var active_unit: BattleUnit = _get_active_unit()
	
	if active_unit.current_cell == cell:
		hex_board.set_reachable_cells(hex_board.get_cells_in_range(cell, active_unit.movement_points, _get_blocked_cells(active_unit)))
	elif cell in hex_board.reachable_cells:
		active_unit.set_new_cell(cell, hex_board.cell_to_position(cell))
		hex_board.set_reachable_cells([])
		
	else:
		hex_board.set_reachable_cells([])
