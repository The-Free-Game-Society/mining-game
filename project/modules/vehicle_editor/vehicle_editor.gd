class_name VehicleEditor
extends Control

const RESOURCE_INFO_DISPLAY: PackedScene = preload("uid://br8ls4yuypl3o")

@export var resources: Array[ResourceInfo]

@onready var resources_splitter: HBoxContainer = %ResourcesSplitter


func _ready()-> void:
	for resource_info: ResourceInfo in resources:
		var counter_info_display: CounterInfoDisplay = RESOURCE_INFO_DISPLAY.instantiate()
		counter_info_display.counter_info = resource_info
		resources_splitter.add_child(counter_info_display)
