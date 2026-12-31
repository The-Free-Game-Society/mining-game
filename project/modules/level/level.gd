class_name Level
extends Node

var vehicle: Vehicle


func spawn_vehicle(layout: VehicleLayout)-> void:
	vehicle = SceneLibrary.vehicle.instantiate()
	add_child(vehicle)
	vehicle.initialize(layout)
