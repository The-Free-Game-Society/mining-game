extends GutTest

const SCENE: PackedScene = preload("res://modules/level/test/test_level_generator.tscn")

var _level: Node2D
var _map: LevelMapMultiMeshInstance2D


func before_each() -> void:
	_level = SCENE.instantiate() as Node2D
	add_child_autofree(_level)
	_map = _level.get_node("MultiMeshInstance2D") as LevelMapMultiMeshInstance2D


func test_right_drag_pans_camera() -> void:
	var start: Vector2 = _map.camera_position
	var motion: InputEventMouseMotion = InputEventMouseMotion.new()
	motion.button_mask = MOUSE_BUTTON_MASK_RIGHT
	motion.relative = Vector2(30, -20)
	_level.call("_unhandled_input", motion)
	assert_eq(_map.camera_position, start + Vector2(-30, 20))


func test_cache_covers_screen_after_panning_in_any_direction() -> void:
	var screen_end: Vector2 = _map.get_viewport_rect().size - Vector2.ONE
	var deltas: Array[Vector2] = [
		Vector2(5000, 3), Vector2(-9000, 7), Vector2(11, 7000), Vector2(-5, -9000),
	]
	for delta: Vector2 in deltas:
		_map.pan(delta)
		var cache: Rect2 = Rect2(_map.position, Vector2(_map.cols, _map.rows) * _map.tile_size)
		assert_true(cache.has_point(Vector2.ZERO) and cache.has_point(screen_end), str(delta))


func test_mined_tile_stays_mined_after_leaving_and_returning() -> void:
	var tile: Vector2i = _map.level_map.carved_out_tiles_fringe.keys()[0]
	_map.drill_carve_out_tile(tile, 2)
	_map.pan(Vector2(4000, 4000))
	_map.pan(Vector2(-4000, -4000))
	assert_true(tile in _map.level_map.carved_out_tiles)
	var screen: Vector2 = _map.world_to_screen(_map.grid_to_world(tile))
	assert_eq(_map.screen_to_grid(screen), tile)
	var cell: Vector2i = Vector2i(((screen - _map.position) / _map.tile_size).floor())
	assert_eq(_map.multimesh.get_instance_color(cell.y * _map.cols + cell.x), Color.BLACK)
