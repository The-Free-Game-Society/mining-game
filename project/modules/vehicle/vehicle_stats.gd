class_name VehicleStats

var weight: int
var acceleration_force: float
var power_capacity: int
var min_power_generated: int
var bonus_power_generated: int
var max_power_required: int


func update(layout: VehicleLayout)-> void:
	weight = layout.get_weight()

	acceleration_force = 0
	power_capacity = 0
	min_power_generated = 0
	bonus_power_generated = 0

	max_power_required = 0
	for part: VehicleMountedPart in layout.get_all_mounted_parts():
		max_power_required += part.power_required
