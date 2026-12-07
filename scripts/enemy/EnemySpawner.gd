class_name EnemySpawner extends Node

@export var enemy_scene: PackedScene
@export var pool: Array[EnemyData]
@export var enemies_root: Node2D
@export var bounds: MapBounds

var offscreen_range := 50.0

func spawn_enemy() -> bool:
	if enemy_scene == null or enemies_root == null or bounds == null or pool.is_empty():
		push_error("EnemySpawner: assign enemy_scene, enemies_root, bounds, and a non-empty pool.")
		return false
	var pos: Variant = _find_spawn_position()
	if pos == null:
		return false
	var enemy: Enemy = enemy_scene.instantiate() as Enemy
	if enemy == null:
		return false
	enemy.data = pool.pick_random()
	enemies_root.add_child(enemy)
	enemy.global_position = pos
	return true

func _find_spawn_position() -> Variant:
	var center := bounds.world_rect.get_center()
	var bounds_length := bounds.world_rect.size.length()
	var ring := bounds_length / 2.0 + offscreen_range
	
	for attempt in 20:
		var pos := center + Vector2.from_angle(deg_to_rad(randf_range(45.0, 135.0))) * ring * randf_range(1.0, 1.3)
		return pos
	return null
