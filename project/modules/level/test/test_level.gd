class_name TestLevel
extends Level

@export var light_frame: VehicleFramePart
@export var dirt_block: TerrainBlockType


func _ready() -> void:
	init_terrain()
	init_vehicle()


func init_terrain()-> void:
	for x: int in range(-100, 100):
		for y: int in range(-100, 100):
			var pos: Vector2i = Vector2i(x, y)
			if pos.length() < 20:
				continue
			set_block_type(pos, dirt_block)

	for chunk: Node2D in chunks.values():
		chunk.queue_redraw()


func init_vehicle()-> void:
	var layout: VehicleLayout = VehicleLayout.new()

	# This should happen automatically somewhere, cabin is always assumed at (0, 0)
	layout.add_frame(Vector2i.ZERO, ResourceLibrary.cabin_frame)
	layout.add_mounted_part(Vector2i.ZERO, ResourceLibrary.cabin_part)

	# Just a test
	layout.add_frame(Vector2i.RIGHT, light_frame)

	spawn_vehicle(layout)
