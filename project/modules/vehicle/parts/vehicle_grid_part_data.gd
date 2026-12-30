class_name VehicleGridPartData
extends Resource

const ROTATIONS: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]

@export var rotation: Vector2i = Vector2i.UP

var enabled: bool = true
var live_data: Dictionary


func _init(rot: Vector2i = Vector2i.UP)-> void:
	rotation = rot
