class_name VehicleEditor
extends Control

const RESOURCE_INFO_DISPLAY: PackedScene = preload("uid://br8ls4yuypl3o")

@export var resources: Array[ResourceInfo]

@onready var resources_splitter: HBoxContainer = %ResourcesSplitter


func _ready()-> void:
	for resource_info: ResourceInfo in resources:
		var resource_info_display: ResourceInfoDisplay = RESOURCE_INFO_DISPLAY.instantiate()
		resource_info_display.resource_info = resource_info
		resources_splitter.add_child(resource_info_display)
