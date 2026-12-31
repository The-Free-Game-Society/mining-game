extends Node

@export_category("Data Directories")
@export_dir var vehicle_parts_directory: String

var vehicle_parts: Array[VehicleBasePart]


func _ready() -> void:
	assert(vehicle_parts_directory)
	_load_resources_into_array(vehicle_parts, vehicle_parts_directory)


static func _load_resources_into_array(arr: Array, dir: String) -> void:
	for res: Resource in _load_resources_from_dir(dir):
		arr.append(res)


static func _load_resources_from_dir(dir: String)-> Array[Resource]:
	var result: Array[Resource]
	for res: String in ResourceLoader.list_directory(dir):
		var path: String = dir.path_join(res)
		if res.ends_with("/"):
			result.append_array(_load_resources_from_dir(path))
		else:
			result.append(load(path))
	return result
