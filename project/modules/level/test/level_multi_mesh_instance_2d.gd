@tool
class_name LevelMapMultiMeshInstance2D
extends MultiMeshInstance2D

const TERRAIN_STRENGTH_COLORS: Array[Color] = [
	Color.RED,
	Color.GREEN,
	Color.BLUE,
]

@export var tile_size: int = 16: set = _set_tile_size
@export var tile_texture: Texture2D: set = _set_tile_texture
@export var level_map: LevelMap
@export_tool_button("Redraw level map", "Callable") var redraw_editor: Callable = _redraw

var cols: int
var rows: int

@onready var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	_setup_multimesh()
	_rebuild_grid()
	get_viewport().size_changed.connect(_rebuild_grid)


func _redraw(reset_cave: bool = true) -> void:
	print("Redrawing map")
	if reset_cave:
		make_start_cave()
	if multimesh == null or multimesh.instance_count == 0:
		return
	_rng.seed = level_map.seed
	@warning_ignore("integer_division")
	var world_to_screen_offset: Vector2i = Vector2i(rows / 2, cols / 2)
	for i: int in range(multimesh.instance_count):
		var world_coords: Vector2i = idx_to_grid(i) - world_to_screen_offset
		var color: Color = Color.BLACK
		if world_coords in level_map.carved_out_tiles:
			pass
		else:
			var coords: Vector2 = grid_to_screen(world_coords)
			var density: float = level_map.density_map.get_noise_2dv(coords)
			color = TERRAIN_STRENGTH_COLORS[density_to_strength(density)]
		multimesh.set_instance_color(i, color)


func density_to_strength(density: float) -> int:
	density = density * 0.5 + 0.5
	if level_map.map_layers[0].threshold_value_size == 0.0:
		if density > level_map.map_layers[0].threshold_value:
			return 2
		if density > level_map.map_layers[1].threshold_value:
			return 1
		return 0

	if (level_map.map_layers[0].threshold_value - level_map.map_layers[0].threshold_value_size < density
			and density < level_map.map_layers[0].threshold_value + level_map.map_layers[0].threshold_value_size):
		return 2
	return 0


func _set_tile_size(value: int) -> void:
	tile_size = max(1, value)
	if is_node_ready():
		_rebuild_grid()


func _set_tile_texture(value: Texture2D) -> void:
	tile_texture = value
	if is_node_ready():
		_apply_texture()


func _setup_multimesh() -> void:
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_2D
	multimesh.use_colors = true

	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2(tile_size, tile_size)
	multimesh.mesh = quad
	_apply_texture()


func _apply_texture() -> void:
	texture = tile_texture


func screen_to_grid(coords: Vector2) -> Vector2i:
	var world_to_screen_offset: Vector2i = Vector2i(rows / 2, cols / 2)
	return Vector2i((coords - Vector2.ONE * 0.5) / tile_size) - world_to_screen_offset


func grid_to_screen(coords: Vector2i) -> Vector2:
	return Vector2(coords.x + 0.5, coords.y + 0.5) * tile_size


func idx_to_grid(idx: int) -> Vector2i:
	return Vector2i(idx % cols, idx / cols)


func _rebuild_grid() -> void:
	if multimesh == null:
		return

	var viewport_size: Vector2 = get_viewport_rect().size
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		return

	cols = ceili(viewport_size.x / float(tile_size))
	rows = ceili(viewport_size.y / float(tile_size))
	var total: int = cols * rows

	var quad: QuadMesh = multimesh.mesh
	if quad == null:
		quad = QuadMesh.new()
		multimesh.mesh = quad
	quad.size = Vector2(tile_size, tile_size)

	multimesh.instance_count = 0
	multimesh.use_colors = true
	multimesh.instance_count = total

	var half: float = float(tile_size) * 0.5
	var idx: int = 0
	for y: int in range(rows):
		for x: int in range(cols):
			var pos: Vector2 = Vector2(x * tile_size + half, y * tile_size + half)
			multimesh.set_instance_transform_2d(idx, Transform2D(0.0, pos))
			idx += 1
	_redraw()


func make_start_cave() -> void:
	# TODO make sure this is deterministic, it is not at the moment
	level_map.carved_out_tiles = {}
	make_cave_at_coords(Vector2i.ZERO, level_map.start_cave_min_radius, 1.0, true)
	make_cave_at_coords(
		Vector2i.ZERO,
		level_map.start_cave_max_radius,
		level_map.start_cave_max_radius_density,
		false,
	)


func get_coords_within_radius(center_coords: Vector2i, radius: int) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	var radius_squared: int = radius * radius
	for x: int in radius * 2:
		for y: int in radius * 2:
			var coords: Vector2i = center_coords + Vector2i(x - radius, y - radius)
			var distance_squared: float = (coords - center_coords).length_squared()
			if distance_squared <= radius_squared:
				result.append(coords)
	return result


func make_cave_at_coords(
	center_coords: Vector2i,
	radius: int,
	density_threshold: float,
	force_carving: bool,
) -> void:
	var radius_squared: int = radius * radius
	for x: int in radius * 2:
		for y: int in radius * 2:
			var coords: Vector2i = center_coords + Vector2i(x - radius, y - radius)
			if coords in level_map.carved_out_tiles:
				continue

			make_cave_at_tile(
				coords,
				center_coords,
				radius_squared,
				density_threshold,
				force_carving,
			)


func make_cave_at_tile(tile: Vector2i,
	center_coords: Vector2i,
	radius_squared: int,
	density_threshold: float,
	force_carving: bool
)-> void:
	var distance_squared: float = (tile - center_coords).length_squared()
	if distance_squared <= radius_squared:
		if force_carving or density_threshold == 1.0:
			cave_carve_out_tile(tile, force_carving)
		else:
			var noise_coords: Vector2 = grid_to_screen(tile)
			var density: float = level_map.density_map.get_noise_2dv(noise_coords)
			density = density * 0.5 + 0.5
			density = density * (distance_squared / radius_squared)
			if density <= density_threshold:
				cave_carve_out_tile(tile, false)


func cave_carve_out_tile(coords: Vector2i, force_carving: bool) -> void:
	if force_carving or check_tile_reachability(coords, coords):
		_update_fringe(coords)


func check_tile_resistance(world_coords: Vector2i, drill_strength: int) -> bool:
	var coords: Vector2 = grid_to_screen(world_coords)
	var density: float = level_map.density_map.get_noise_2dv(coords)
	return density_to_strength(density) <= drill_strength


func drill_carve_out_tile(coords: Vector2i, drill_strength: int) -> void:
	if check_tile_reachability(coords, coords) and check_tile_resistance(coords, drill_strength):
		_update_fringe(coords)


func _update_fringe(coords: Vector2i) -> void:
	if coords in level_map.carved_out_tiles_fringe:
		level_map.carved_out_tiles_fringe.erase(coords)
	level_map.carved_out_tiles[coords] = true
	# TODO increase fringe size
	for i: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		var target: Vector2i = coords + i
		if target in level_map.carved_out_tiles:
			continue
		if target in level_map.carved_out_tiles_fringe:
			continue
		level_map.carved_out_tiles_fringe[target] = true
	#level_map.carved_out_tiles[coords]


func check_tile_reachability(target: Vector2i, from: Vector2i) -> bool:
	return target in level_map.carved_out_tiles_fringe and \
	target == from
	# TODO check which tiles can be digged
