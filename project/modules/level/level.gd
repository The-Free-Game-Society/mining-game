class_name Level
extends Node

## Grid cell size in pixels
const CELL_SIZE: int = 16
## Level chunk size in grid cells
const CHUNK_SIZE: int = 32

var chunks: Dictionary[Vector2i, LevelChunk]
var vehicle: Vehicle


func spawn_vehicle(layout: VehicleLayout)-> void:
	vehicle = SceneLibrary.vehicle.instantiate()
	add_child(vehicle)
	vehicle.initialize(layout)


func set_block_type(pos: Vector2i, block: TerrainBlockType)-> void:
	var chunk: LevelChunk = _get_chunk_at(pos)
	chunk.set_terrain_block_type_at(pos, block)


func _get_chunk_at(pos: Vector2i)-> LevelChunk:
	var chunk_coords: Vector2i = _get_chunk_coords_at(pos)
	if not _has_chunk(chunk_coords):
		return _add_chunk(chunk_coords)
	return _get_chunk(chunk_coords)


func _has_chunk(chunk_coords: Vector2i)-> bool:
	return chunks.has(chunk_coords)


func _add_chunk(chunk_coords: Vector2i)-> LevelChunk:
	var chunk: LevelChunk = LevelChunk.new()
	chunk.position = chunk_coords * CHUNK_SIZE * CELL_SIZE
	add_child(chunk)
	chunks[chunk_coords] = chunk
	return chunk


func _get_chunk(chunk_coords: Vector2i)-> LevelChunk:
	assert(_has_chunk(chunk_coords))
	return chunks[chunk_coords]


func _get_chunk_coords_at(pos: Vector2i)-> Vector2i:
	return Vector2i((Vector2(pos) / CHUNK_SIZE).floor())
