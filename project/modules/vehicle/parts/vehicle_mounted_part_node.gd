class_name VehicleMountedPartNode
extends Node2D

var part: VehicleMountedPart


func init(_part: VehicleMountedPart):
	part = _part


func tick(_vehicle: Vehicle, _delta: float):
	pass


func physics_tick(_vehicle: Vehicle, _delta: float):
	pass


func on_destroyed(_vehicle: Vehicle):
	pass
