class_name Level
extends Node

const VEHICLE_SCENE: PackedScene = preload("uid://dcfv25ycg2v15")

var vehicle: Vehicle


func spawn_vehicle(layout: VehicleLayout)-> void:
	vehicle = VEHICLE_SCENE.instantiate()
	add_child(vehicle)
	vehicle.initialize(layout)
