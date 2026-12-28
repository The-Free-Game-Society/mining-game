class_name VehicleFramePart
extends VehicleBasePart

@export var hitpoints: int
@export var texture: Texture2D


func get_build_mode_texture()-> Texture2D:
	return texture


func get_game_mode_texture()-> Texture2D:
	return texture
