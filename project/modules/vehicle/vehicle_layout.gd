class_name VehicleLayout
extends Resource

@export var frame_parts: Dictionary[Vector2i, VehicleFramePart]
@export var mounted_parts: Dictionary[Vector2i, VehicleMountedPart]
@export var grid_data: Dictionary[Vector2i, VehicleGridPartData]


func add_frame(pos: Vector2i, frame: VehicleFramePart) -> void:
	frame_parts[pos] = frame


func add_mounted_part(
	pos: Vector2i,
	part: VehicleMountedPart,
	rotation: Vector2i = Vector2i.UP,
) -> void:
	assert(has_frame_at(pos) and not has_mounted_part_at(pos))
	mounted_parts[pos] = part
	grid_data[pos] = VehicleGridPartData.new(rotation)


func remove_frame(pos: Vector2i, with_integrity_check: bool = false)-> Array[Vector2i]:
	var removed_arr: Array[Vector2i]

	_do_remove_frame(pos)
	removed_arr.append(pos)

	if with_integrity_check:
		var patches: Array[Array] = _integrity_check()
		if patches.size() > 1:
			patches.pop_front()
			for patch: Array in patches:
				for tile: Vector2i in patch:
					_do_remove_frame(tile)
					removed_arr.append(tile)

	return removed_arr


func _do_remove_frame(pos: Vector2i) -> void:
	if has_mounted_part_at(pos):
		remove_part(pos)
	if not frame_parts.erase(pos):
		push_warning("_do_remove_frame(%s): part doesn't exist" % str(pos))


func remove_part(pos: Vector2i) -> void:
	if not mounted_parts.erase(pos):
		push_warning("remove_part(%s): part doesn't exist" % str(pos))


func _integrity_check(without_tiles: Array[Vector2i] = [])-> Array[Array]:
	var patches: Array[Array]

	var computed_tiles: int = 0
	patches.append(_get_patch(Vector2i.ZERO, without_tiles))
	computed_tiles += patches[0].size()

	while computed_tiles < frame_parts.keys().size() - without_tiles.size():
		for pos: Vector2i in frame_parts.keys():
			if pos in without_tiles:
				continue
			var has_tile_been_computed: bool = false
			for patch: Array[Vector2i] in patches:
				if pos in patch:
					has_tile_been_computed = true
					break

			if not has_tile_been_computed:
				patches.append(_get_patch(pos, without_tiles))
				computed_tiles += patches[-1].size()
				break
	return patches


func _get_patch(starting_tile: Vector2i, without_tiles: Array[Vector2i] = [])-> Array[Vector2i]:
	var tiles: Array[Vector2i] = [starting_tile]
	var new_tiles: Array[Vector2i] = [starting_tile]


	while not new_tiles.is_empty():
		var current_tile: Vector2i = new_tiles.pop_front()
		for neighbor: Vector2i in get_neighbor_frames(current_tile):
			if neighbor in without_tiles:
				continue
			if neighbor not in tiles and neighbor not in new_tiles:
				new_tiles.append(neighbor)
				tiles.append(neighbor)

	return tiles


func get_frame_at(pos: Vector2i)-> VehicleFramePart:
	if not has_frame_at(pos):
		return null
	return frame_parts[pos]


func get_grid_data_at(pos: Vector2i)-> VehicleGridPartData:
	if not has_mounted_part_at(pos):
		return null
	return grid_data[pos]


func can_build_frame_at(pos: Vector2i, new_frame: VehicleFramePart = null)-> bool:
	if has_frame_at(pos):
		if new_frame and get_frame_at(pos).hitpoints < new_frame.hitpoints:
			return true
		return false
	if has_mounted_part_at(pos):
		return false
	if not has_neighbor_frame(pos):
		return false

	return true


func can_mount_part_at(pos: Vector2i)-> bool:
	if not has_frame_at(pos):
		return false
	if has_mounted_part_at(pos):
		return false

	return true


func has_frame_at(pos: Vector2i)-> bool:
	return frame_parts.has(pos)


func has_mounted_part_at(pos: Vector2i)-> bool:
	return mounted_parts.has(pos)


func has_neighbor_frame(pos: Vector2i, only_horizontal: bool = true)-> bool:
	for x: int in range(-1, 2):
		for y: int in range(-1, 2):
			if x == 0 and y == 0:
				continue
			if only_horizontal and x != 0 and y != 0:
				continue
			if has_frame_at(pos + Vector2i(x, y)):
				return true
	return false


func get_weight()-> int:
	var result: int = 0
	for part: VehicleFramePart in get_all_frame_parts():
		result += part.weight
	for pos: Vector2i in get_all_mounted_part_tiles():
		result += get_mounted_part_at(pos).weight
	return result


func get_all_frame_parts()-> Array[VehicleFramePart]:
	return frame_parts.values()


func get_all_mounted_part_tiles()-> Array[Vector2i]:
	return mounted_parts.keys()


func get_all_mounted_parts()-> Array[VehicleMountedPart]:
	return mounted_parts.values()


func get_mounted_part_at(pos: Vector2i)-> VehicleMountedPart:
	if not mounted_parts.has(pos):
		return null
	return mounted_parts[pos]


func get_neighbor_frames(pos: Vector2i)-> Array[Vector2i]:
	var result: Array[Vector2i]
	for x: int in range(-1, 2):
		for y: int in range(-1, 2):
			if x == 0 and y == 0 or (x != 0 and y != 0):
				continue
			var neighbor_pos: Vector2i = Vector2i(x, y) + pos
			if has_frame_at(neighbor_pos):
				result.append(neighbor_pos)
	return result


func get_mounted_parts_of_type(
	filter_part: VehicleMountedPart,
	rotation_white_list: Array[Vector2i] = [],
	only_enabled: bool = true,
)-> Array[Vector2i]:
	var result: Array[Vector2i]

	for pos: Vector2i in mounted_parts.keys():
		var mounted_part: VehicleMountedPart = get_mounted_part_at(pos)
		var data: VehicleGridPartData = get_grid_data_at(pos)
		if mounted_part != filter_part:
			continue
		if rotation_white_list.is_empty() or data.rotation in rotation_white_list:
			if not data.enabled and only_enabled:
				continue
			result.append(pos)

	return result


func get_stats()-> VehicleStats:
	var stats: VehicleStats = VehicleStats.new()
	stats.update(self)
	return stats
