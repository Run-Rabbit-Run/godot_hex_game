@tool

extends Node2D

class_name HexBoard

signal cell_selected(cell: Vector2i)


@export var size: float = 36.0:
	set(value):
		size = value
		queue_redraw()

@export var fill_color: Color = Color("132a3c8a"):
	set(value):
		fill_color = value
		queue_redraw()

@export var outline_color: Color = Color("6bd8e6cc"):
	set(value):
		outline_color = value
		queue_redraw()

@export_range(1, 20) var columns: int = 9:
	set(value):
		columns = value
		queue_redraw()

@export_range(1, 20) var rows: int = 7:
	set(value):
		rows = value
		queue_redraw()

@export var hover_color: Color = Color("4de1b1bf"):
	set(value):
		hover_color = value
		queue_redraw()

@export var selected_color: Color = Color("ff8659e6"):
	set(value):
		selected_color = value
		queue_redraw()

@export var reachable_color: Color = Color("f4d35ea8"):
	set(value):
		reachable_color = value
		queue_redraw()


const POINTS_SIZE: int = 6
const INVALID_CELL := Vector2i(-1, -1)
const EVEN_ROW_DIRECTIONS: Array[Vector2i] = [
	Vector2i(1, 0),
	Vector2i(-1, 0),
	Vector2i(0, -1),
	Vector2i(-1, -1),
	Vector2i(0, 1),
	Vector2i(-1, 1),
]
const ODD_ROW_DIRECTIONS: Array[Vector2i] = [
	Vector2i(1, 0),
	Vector2i(-1, 0),
	Vector2i(1, -1),
	Vector2i(0, -1),
	Vector2i(1, 1),
	Vector2i(0, 1),
]

var hovered_cell: Vector2i = INVALID_CELL
var selected_cell: Vector2i = INVALID_CELL
var reachable_cells: Array[Vector2i] = []


func set_reachable_cells(cells: Array[Vector2i]) -> void:
	reachable_cells = cells
	queue_redraw()

func get_cells_in_range(start_cell: Vector2i, movement_range: int, blocked_cells: Array[Vector2i]) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	var frontier: Array[Vector2i] = [start_cell]
	var distances: Dictionary[Vector2i, int] = {
		start_cell: 0,
	}
	
	while frontier.is_empty() == false:
		var next_cell: Vector2i = frontier.pop_front()
		var neighbors: Array[Vector2i] = get_neighbors(next_cell)
		for neighbor in neighbors:
			if neighbor in distances:
				continue
			
			if neighbor in blocked_cells:
				continue
			
			var next_cell_movement = distances[next_cell] + 1
			
			if next_cell_movement > movement_range:
				continue
			
			frontier.append(neighbor)
			result.append(neighbor)
			distances[neighbor] = next_cell_movement
	
	return result

func cell_to_position(cell: Vector2i) -> Vector2:
	return _cell_to_pixel(cell.x, cell.y)

func is_cell_valid(cell: Vector2i) -> bool:
	if 0 <= cell.x and cell.x < columns and 0 <= cell.y and cell.y < rows:
		return true
	else:
		return false

func get_neighbors(cell: Vector2i) -> Array[Vector2i]:
	var directions: Array[Vector2i] = []
	var result: Array[Vector2i] = []
	
	if cell.y % 2 != 0:
		directions = ODD_ROW_DIRECTIONS
	else:
		directions = EVEN_ROW_DIRECTIONS
	
	for direction in directions:
		var neighbor = cell + direction
		
		if is_cell_valid(neighbor):
			result.append(neighbor)
	
	return result

func _get_cell_at_position(local_mouse_position: Vector2) -> Vector2i:
	for column in range(columns):
		for row in range(rows):
			var center := _cell_to_pixel(column, row)
			var points := _get_hex_points(center)
			if Geometry2D.is_point_in_polygon(local_mouse_position, points):
				return Vector2i(column, row)
	
	return INVALID_CELL


func _get_hex_points(center: Vector2) -> PackedVector2Array:
	var result := PackedVector2Array()
	
	for i in range(POINTS_SIZE):
		var angle: float = deg_to_rad(60.0 * i - 90.0)
		var x: float = cos(angle) * size
		var y: float = sin(angle) * size
		var point: Vector2 = Vector2(x, y) + center
		result.append(point)
	
	return result


func _cell_to_pixel(column: int, row: int) -> Vector2:
	var horizontal_step: float = size * sqrt(3)
	var row_offset: float = 0.5 if row % 2 == 1 else 0.0
	var x: float = horizontal_step * (column + row_offset)
	var y: float = size * 1.5 * row
	
	return Vector2(x, y)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var new_hovered_cell = _get_cell_at_position(get_local_mouse_position())
		
		if hovered_cell != new_hovered_cell:
			hovered_cell = new_hovered_cell
			queue_redraw()
	
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		selected_cell = _get_cell_at_position(get_local_mouse_position())
		if is_cell_valid(selected_cell):
			cell_selected.emit(selected_cell)
		else:
			reachable_cells = []
		
		queue_redraw()


func _draw() -> void:
	for column in range(columns):
		for row in range(rows):
			var color := fill_color
			var current_cell = Vector2i(column, row)
			if current_cell == selected_cell:
				color = selected_color
			elif current_cell == hovered_cell:
				color = hover_color
			elif current_cell in reachable_cells:
				color = reachable_color
				
			var center := _cell_to_pixel(column, row)
			var fill_points := _get_hex_points(center)
			draw_colored_polygon(fill_points, color)
			
			var outline_points := fill_points.duplicate()
			outline_points.append(fill_points[0])
			draw_polyline(outline_points, outline_color)
