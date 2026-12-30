class_name TestLevel
extends Level

@export var cabin_frame: VehicleFramePart
@export var cabin: VehicleMountedPart
@export var light_frame: VehicleFramePart


func _ready() -> void:
	var layout: VehicleLayout = VehicleLayout.new()

	# This should happen automatically somewhere, cabin is always assumed at (0, 0)
	layout.add_frame(Vector2i.ZERO, cabin_frame)
	layout.add_mounted_part(Vector2i.ZERO, cabin)

	# Just a test
	layout.add_frame(Vector2i.RIGHT, light_frame)

	spawn_vehicle(layout)
