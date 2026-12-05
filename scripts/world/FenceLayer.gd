class_name FenceLayer extends TileMapLayer

signal fence_destroyed(cell: Vector2i)

## true: enemies walk around fences (the cells are solid for the pathfinder).
## false: they plan a path through fences and break them.
@export var block_pathing := true
@export var path_weight := 6.0 # only used when block_pathing is off
@export var max_health := 5
@export var terrain_set := 0
@export var terrain := 0

const NO_CELL := Vector2i(-999999, -999999)

var _hp := {} # Vector2i -> int
var _pathfinder: GridPathfinder
var _flash_cell := NO_CELL

func _ready() -> void:
	add_to_group("breakable")
	_setup.call_deferred()

func _setup() -> void:
	_pathfinder = get_tree().get_first_node_in_group("pathfinder") as GridPathfinder
	for cell in get_used_cells():
		_mark(cell)

func _mark(cell: Vector2i) -> void:
	if _pathfinder == null:
		return
	if block_pathing:
		_pathfinder.set_blocked(cell, true)
	else:
		_pathfinder.set_cell_weight(cell, path_weight)

func _unmark(cell: Vector2i) -> void:
	if _pathfinder == null:
		return
	_pathfinder.set_blocked(cell, false)
	_pathfinder.set_cell_weight(cell, 1.0)

func has_fence(cell: Vector2i) -> bool:
	return get_cell_source_id(cell) != -1

func add_fence(cell: Vector2i) -> void:
	var cells: Array[Vector2i] = [cell]
	for n in get_surrounding_cells(cell):
		if has_fence(n):
			cells.append(n)
	set_cells_terrain_connect(cells, terrain_set, terrain, false)
	_hp.erase(cell)
	_mark(cell)

func remove_fence(cell: Vector2i) -> void:
	erase_cell(cell)
	_hp.erase(cell)
	_unmark(cell)
	var cells: Array[Vector2i] = []
	for n in get_surrounding_cells(cell):
		if has_fence(n):
			cells.append(n)
	if not cells.is_empty():
		set_cells_terrain_connect(cells, terrain_set, terrain, false)

## Enemies call this with the point where they hit.
func take_damage_at(world_point: Vector2, amount: int) -> void:
	var cell := local_to_map(to_local(world_point))
	if not has_fence(cell):
		return
	var hp: int = _hp.get(cell, max_health) - amount
	if hp <= 0:
		remove_fence(cell)
		fence_destroyed.emit(cell)
	else:
		_hp[cell] = hp
		_flash(cell)

# red flash on the hit tile
func _use_tile_data_runtime_update(coords: Vector2i) -> bool:
	return coords == _flash_cell

func _tile_data_runtime_update(_coords: Vector2i, tile_data: TileData) -> void:
	tile_data.modulate = Color(1, 0.4, 0.4)

func _flash(cell: Vector2i) -> void:
	_flash_cell = cell
	notify_runtime_tile_data_update()
	await get_tree().create_timer(0.12).timeout
	_flash_cell = NO_CELL
	notify_runtime_tile_data_update()
