@abstract
class_name VehicleBasePart
extends Resource

@export var name: String
@export_multiline var description: String
# @export var cost: Array[OreAmount]
@export var weight: int
@export var sort_order: String = "h"


@abstract
func get_build_mode_texture()-> Texture2D


@abstract
func get_game_mode_texture()-> Texture2D


func can_rotate()-> bool:
	return false
