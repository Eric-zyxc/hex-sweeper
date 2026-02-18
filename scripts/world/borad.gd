extends Node2D

@onready var back: TileMapLayer = $Back
@onready var item: TileMapLayer = $Item


# --- Board size ---
var width := 100
var height := 100

# --- Lucky System ---
var lucky := 0      # The lucky value that change the %
var itemP := 2      # The % of the items

# --- Tile identifiers (use the source you discovered) ---
const SRC := 2                  # source id of cover
const SRB := 0                  # source id of back
const SRT := 1                  # source id of item table
const SRN := 4                  # source id of the numbers tiles
const T_ZERO := Vector2i(0, 0)  # just (0, 0)

# --- State grid: each cell starts covered (revealed=false) ---
var grid: Array = []

# Pointy-top hex directions
const HEX_DIRS_ODD = [
	Vector2i(0, -1), Vector2i(+1, -1),
	Vector2i(-1, 0), Vector2i(+1, 0),
	Vector2i(0, +1), Vector2i(+1, +1),
]
const HEX_DIRS_EVEN = [
	Vector2i(-1, -1), Vector2i(0, -1),
	Vector2i(-1, 0), Vector2i(+1, 0),
	Vector2i(-1, +1), Vector2i(0, +1),
]

func _ready() -> void:
	randomize()
	_build_grid()
	_draw_all_cells()

func _build_grid() -> void:
	grid.resize(height)
	for y in range(height):
		grid[y] = []
		for x in range(width):
			grid[y].append({"revealed": false})
			if (randi_range(1, 10) <= itemP):
				grid[y][x]["item"] = true
			else:
				grid[y][x]["item"] = false
	for y in range(height):
		for x in range(width):
			grid[y][x]["neighbor_item_count"] = _neighbor_item_count(x, y)


func _neighbor_item_count(x: int, y: int) -> int:
	var count := 0
	for np in _neighbors(Vector2i(x, y)):
		if _in_bounds(Vector2i(np.x, np.y)) and grid[np.y][np.x]["item"]:
			count += 1
	return count


# Return the Array of the Vector2i neighbors
func _neighbors(p: Vector2i) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	if (p.y % 2 == 1):
		for dir in HEX_DIRS_ODD:
			result.append(p + dir)
	else:
		for dir in HEX_DIRS_EVEN:
			result.append(p + dir)
	
	return result


func _draw_all_cells() -> void:
	back.clear()
	for y in range(height):
		for x in range(width):
			_draw_cell(Vector2i(x, y))

func _draw_cell(p: Vector2i) -> void:
	var cell = grid[p.y][p.x]
	if cell.revealed:
		back.erase_cell(p)
		back.set_cell(p, SRB, T_ZERO)
		if cell.item:
			item.set_cell(p, SRT, T_ZERO)
		else:
			if cell.neighbor_item_count != 0:
				item.set_cell(p, SRN, Vector2i(cell.neighbor_item_count - 1, 0))
	else:
		back.set_cell(p, SRC, T_ZERO)
		
func reveal_chain(p: Vector2i) -> void:
	# Stop if out of bounds
	if !_in_bounds(p):
		return
	
	var cell = grid[p.y][p.x]
	
	if cell.revealed:
		return
	
	# Reveal this one
	grid[p.y][p.x].revealed = true
	_draw_cell(p)
	
	# If this cell has an item nearby, stop here
	if cell.neighbor_item_count > 0:
		return
	
	# Stop if it is a item
	if cell.item:
		return
	
	# Otherwise, recursively reveal neighbors
	if (p.y % 2 == 1):
		for dir in HEX_DIRS_ODD:
			var np = p + dir
			reveal_chain(np)
	else:
		for dir in HEX_DIRS_EVEN:
			var np = p + dir
			reveal_chain(np)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		var mb := event as InputEventMouseButton
		if mb.button_index != MOUSE_BUTTON_LEFT:
			return
		#var cell: Vector2i := back.to_local(mb.position)
		var cell: Vector2i = back.local_to_map(back.get_local_mouse_position())
		if !_in_bounds(cell):
			return
		prints(cell)
		print(grid[cell.y][cell.x])
		if !_in_bounds(cell):
			return
		# flip to revealed if currently covered
		if !grid[cell.y][cell.x].revealed:
			reveal_chain(cell)

# Check is the cell of x and y is in bond
func _in_bounds(p: Vector2i) -> bool:
	return p.x >= 0 and p.x < width and p.y >= 0 and p.y < height
