class_name VehicleMountedPart
extends VehicleBasePart

enum RotateMode {
	NONE,
	TWO_WAY,
	FOUR_WAY,
}

@export var rotate_mode: RotateMode
@export var power_required: int
@export var build_mode_texture: Texture2D
@export var game_mode_texture: Texture2D
@export var game_mode_scene: PackedScene
## don't show the frame under it
@export var full_visual_replacement: bool = false
# @export var unique: bool= false


func get_build_mode_texture()-> Texture2D:
	if not build_mode_texture:
		assert(game_mode_texture)
		return game_mode_texture
	return build_mode_texture


func get_game_mode_texture()-> Texture2D:
	return game_mode_texture


func init(_data: VehicleGridPartData, _vehicle: Vehicle)-> void:
	pass


func tick(_data: VehicleGridPartData, _vehicle: Vehicle, _tile_pos: Vector2i, _delta: float)-> void:
	pass


func get_power_usage(_data: VehicleGridPartData)-> float:
	return power_required


func get_power_production(_data: VehicleGridPartData)-> float:
	return 0


func can_rotate()-> bool:
	return rotate_mode != RotateMode.NONE
