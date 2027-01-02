class_name LevelChunk
extends Node2D

var cells: Dictionary[Vector2i, GridCell]


# FIXME just for testing purposes
func _draw()-> void:
	for cell_pos: Vector2i in cells:
		draw_texture(cells[cell_pos].block.texture, cell_pos * Level.CELL_SIZE)


func set_terrain_block_type_at(pos: Vector2i, block: TerrainBlockType)-> void:
	var cell: GridCell
	if not _has_cell_at(pos):
		cell = GridCell.new(block)
		cells[_get_local_pos(pos)] = cell
	else:
		cell = _get_cell_at(pos)
		cell.block = block


func get_terrain_block_type_at(pos: Vector2i)-> TerrainBlockType:
	var cell: GridCell = _get_cell_at(pos)
	if not cell:
		return null
	return cell.block


func _get_cell_at(pos: Vector2i)-> GridCell:
	if not _has_cell_at(pos):
		return null
	var local_pos: Vector2i = _get_local_pos(pos)
	return cells[local_pos]


func _has_cell_at(pos: Vector2i)-> bool:
	return cells.has(_get_local_pos(pos))


func _get_local_pos(pos: Vector2i)-> Vector2i:
	return Vector2i(posmod(pos.x, Level.CHUNK_SIZE), posmod(pos.y, Level.CHUNK_SIZE))


class GridCell:
	var block: TerrainBlockType
	var damage: int

	func _init(_block: TerrainBlockType)-> void:
		block = _block
