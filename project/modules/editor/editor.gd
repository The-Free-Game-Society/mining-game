class_name Editor
extends Control
# Camera navigation could also be moved to a script on the camera or something.

const RESOURCE_INFO_DISPLAY: PackedScene = preload("uid://br8ls4yuypl3o")
const ZOOM_FACTOR: float = 1.1

@export var resources: Array[ResourceInfo]

@onready var resources_splitter: HBoxContainer = %ResourcesSplitter
@onready var camera: Camera2D = %Camera


func _ready()-> void:
	for resource_info: ResourceInfo in resources:
		var counter_info_display: CounterInfoDisplay = RESOURCE_INFO_DISPLAY.instantiate()
		counter_info_display.counter_info = resource_info
		resources_splitter.add_child(counter_info_display)


func zoom_in() -> void:
	camera.zoom *= ZOOM_FACTOR


func zoom_out() -> void:
	camera.zoom /= ZOOM_FACTOR


func _on_mouse_detector_gui_input(event: InputEvent) -> void:
	# TODO: Zoom in on the cursor
	if event.is_action_pressed(&"zoom_in"):
		zoom_in()
	if event.is_action_pressed(&"zoom_out"):
		zoom_out()

	# TODO: Might also want to add arrows/WASD to pan camera.
	if event is InputEventMouseMotion and Input.is_action_pressed(&"pan"):
		camera.position -= (event as InputEventMouseMotion).screen_relative


func _on_zoom_out_button_pressed() -> void:
	zoom_out()


func _on_zoom_in_button_pressed() -> void:
	zoom_in()
