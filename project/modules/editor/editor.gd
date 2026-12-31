class_name Editor
extends Control
# Camera navigation could also be moved to a script on the camera or something.

const RESOURCE_INFO_DISPLAY: PackedScene = preload("uid://br8ls4yuypl3o")
const ZOOM_FACTOR: float = 1.1

@export var resources: Array[ResourceInfo]

@onready var resources_splitter: HBoxContainer = %ResourcesSplitter
@onready var camera: Camera2D = %Camera
@onready var tile_map: TileMapLayer = %TileMapLayer


func _ready()-> void:
	for resource_info: ResourceInfo in resources:
		var counter_info_display: CounterInfoDisplay = RESOURCE_INFO_DISPLAY.instantiate()
		counter_info_display.counter_info = resource_info
		resources_splitter.add_child(counter_info_display)

	for shop_item: ShopItem in get_tree().get_nodes_in_group(&"shop_items"):
		shop_item.selected.connect(_on_shop_item_selected)


func zoom(factor: float, target_position: Vector2)-> void:
	camera.zoom *= factor
	var offset: Vector2 = (target_position - camera.offset) / factor + camera.offset
	camera.offset += target_position - offset


func zoom_in(target_position: Vector2 = camera.get_global_mouse_position())-> void:
	zoom(ZOOM_FACTOR, target_position)


func zoom_out(target_position: Vector2 = camera.get_global_mouse_position())-> void:
	zoom(1.0 / ZOOM_FACTOR, target_position)


func _on_mouse_detector_gui_input(event: InputEvent) -> void:
	# TODO: Zoom in on the cursor
	if event.is_action_pressed(&"zoom_in"):
		zoom_in()
	if event.is_action_pressed(&"zoom_out"):
		zoom_out()

	# TODO: Might also want to add arrows/WASD to pan camera.
	if event is InputEventMouseMotion and Input.is_action_pressed(&"pan"):
		camera.offset -= (event as InputEventMouseMotion).relative / camera.zoom


func _on_zoom_out_button_pressed() -> void:
	zoom_out()


func _on_zoom_in_button_pressed() -> void:
	zoom_in()


func _on_shop_item_selected(_shop_item: ShopItem)-> void:
	pass
