@tool
class_name LevelMapMultiMeshInstance2D
extends MultiMeshInstance2D

const terrain_strength_colors: Array[Color] = [
	Color.RED,
	Color.GREEN,
	Color.BLUE,
]

@export var tile_size: int = 16: set = _set_tile_size
@export var tile_texture: Texture2D: set = _set_tile_texture
@export var level_map: LevelMap
## Extra tiles kept instanced beyond each screen edge, so small pans don't need a recolor.
@export_range(0, 64) var cache_margin: int = 8: set = _set_cache_margin
@export_tool_button("Redraw level map", "Callable") var redraw_editor: Callable = _redraw

var camera_position: Vector2 = Vector2.ZERO: set = _set_camera_position
var cols: int
var rows: int
var _origin_tile: Vector2i = Vector2i.ZERO
var _view_size: Vector2 = Vector2.ZERO

@onready var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	_setup_multimesh()
	make_start_cave()
	_rebuild_grid()
	get_viewport().size_changed.connect(_rebuild_grid)


func _redraw(reset_cave: bool = true) -> void:
	print("Redrawing map")
	if reset_cave:
		make_start_cave()
	if multimesh == null or multimesh.instance_count == 0:
		return
	_rng.seed = level_map.seed
	for i: int in range(multimesh.instance_count):
		var world_coords: Vector2i = _origin_tile + idx_to_grid(i)
		var color: Color = Color.BLACK
		if world_coords in level_map.carved_out_tiles:
			pass
		else:
			var coords: Vector2 = grid_to_world(world_coords)
			var density: float = level_map.density_map.get_noise_2dv(coords)
			color = terrain_strength_colors[density_to_strength(density)]
		multimesh.set_instance_color(i, color)


func density_to_strength(density: float) -> int:
	density = density * 0.5 + 0.5
	if level_map.map_layers[0].threshold_value_size == 0.0:
		if density > level_map.map_layers[0].threshold_value:
			return 2
		elif density > level_map.map_layers[1].threshold_value:
			return 1
		else:
			return 0
	else:
		if (level_map.map_layers[0].threshold_value - level_map.map_layers[0].threshold_value_size < density
				and density < level_map.map_layers[0].threshold_value + level_map.map_layers[0].threshold_value_size):
			return 2
		else:
			return 0


func _set_tile_size(value: int) -> void:
	tile_size = max(1, value)
	if is_node_ready():
		_rebuild_grid()


func _set_tile_texture(value: Texture2D) -> void:
	tile_texture = value
	if is_node_ready():
		_apply_texture()


func _set_cache_margin(value: int) -> void:
	cache_margin = max(0, value)
	if is_node_ready():
		_rebuild_grid()


func _set_camera_position(value: Vector2) -> void:
	camera_position = value
	if is_node_ready():
		_update_view()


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


func screen_to_world(coords: Vector2) -> Vector2:
	return coords + camera_position


func world_to_screen(coords: Vector2) -> Vector2:
	return coords - camera_position


func world_to_grid(coords: Vector2) -> Vector2i:
	return Vector2i((coords / tile_size).floor())


func grid_to_world(coords: Vector2i) -> Vector2:
	return Vector2(coords.x + 0.5, coords.y + 0.5) * tile_size


func screen_to_grid(coords: Vector2) -> Vector2i:
	return world_to_grid(screen_to_world(coords))


func pan(screen_delta: Vector2) -> void:
	camera_position -= screen_delta


func idx_to_grid(idx: int) -> Vector2i:
	return Vector2i(idx % cols, idx / cols)


func _rebuild_grid() -> void:
	if multimesh == null:
		return

	var viewport_size: Vector2 = get_viewport_rect().size
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		return

	if _view_size == Vector2.ZERO:
		# Start with world tile (0, 0) in the middle of the screen.
		camera_position = Vector2(-(Vector2i(viewport_size / tile_size) / 2) * tile_size)
	else:
		camera_position += (_view_size - viewport_size) * 0.5
	_view_size = viewport_size

	var padding: int = 1 + 2 * _get_margin()
	cols = ceili(viewport_size.x / float(tile_size)) + padding
	rows = ceili(viewport_size.y / float(tile_size)) + padding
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
	_update_view(true)


func _get_margin() -> int:
	return 0 if Engine.is_editor_hint() else cache_margin


func _update_view(force_redraw: bool = false) -> void:
	if multimesh == null or multimesh.instance_count == 0:
		return
	var margin: int = _get_margin()
	var camera_tile: Vector2i = world_to_grid(camera_position)
	var offset: Vector2i = camera_tile - _origin_tile
	var left_cache: bool = offset != offset.clamp(Vector2i.ZERO, Vector2i.ONE * margin * 2)
	if force_redraw or left_cache:
		_origin_tile = camera_tile - Vector2i.ONE * margin
		_redraw(false)
	position = world_to_screen(Vector2(_origin_tile * tile_size))
	_update_texture_scroll()


# TODO the shader samples in screen space, so offset it to keep textures anchored to the world.
func _update_texture_scroll() -> void:
	var shader_material: ShaderMaterial = material as ShaderMaterial
	if shader_material == null or Engine.is_editor_hint():
		return
	var scroll_uv: Vector2 = camera_position.posmodv(_view_size) / _view_size
	shader_material.set_shader_parameter("scroll_uv", scroll_uv)


func make_start_cave() -> void:
	# TODO make sure this is deterministic, it is not at the moment
	level_map.carved_out_tiles = {}
	level_map.carved_out_tiles_fringe = {}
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

			var distance_squared: float = (coords - center_coords).length_squared()
			if distance_squared <= radius_squared:
				if force_carving or density_threshold == 1.0:
					cave_carve_out_tile(coords, force_carving)
				else:
					var noise_coords: Vector2 = grid_to_world(coords)
					var density: float = level_map.density_map.get_noise_2dv(noise_coords)
					density = density * 0.5 + 0.5
					density = density * (distance_squared / radius_squared)
					if density <= density_threshold:
						cave_carve_out_tile(coords, false)


func cave_carve_out_tile(coords: Vector2i, force_carving: bool) -> void:
	if force_carving or check_tile_reachability(coords, coords):
		_update_fringe(coords)


func check_tile_resistance(world_coords: Vector2i, drill_strength: int) -> bool:
	var coords: Vector2 = grid_to_world(world_coords)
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
