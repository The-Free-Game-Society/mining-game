extends Node2D

const MAP_SAVE_PATH: String = "user://level_map_test.tres"
const BIOMES: Array[String] = [
	"res://modules/level/test/biome_a.tres",
	"res://modules/level/test/biome_b.tres",

]

var drill_size: int = 2
var drill_power: int = 0

@onready var level_map_mesh: LevelMapMultiMeshInstance2D = $MultiMeshInstance2D


func _ready() -> void:
	var power_buttons: Array[Button] = [%Drill0Button, %Drill1Button, %Drill2Button]
	for i: int in len(power_buttons):
		power_buttons[i].pressed.connect(set.bind("drill_power", i))
	var size_buttons: Array[Button] = [%Size2Button, %Size3Button, %Size4Button]
	for i: int in len(size_buttons):
		size_buttons[i].pressed.connect(set.bind("drill_size", i + 2))
	var biome_buttons: Array[Button] = [%BiomeAButton, %BiomeBButton]
	for i: int in len(biome_buttons):
		biome_buttons[i].pressed.connect(load_biome.bind(i))
	(%SaveButton as Button).pressed.connect(serialize)
	(%LoadButton as Button).pressed.connect(deserialize)
	(%ResetButton as Button).pressed.connect(reset_view)
	(%SeedSpinBox as SpinBox).value_changed.connect(reset_seed)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if ((event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT
				and event.is_pressed()):
			drill_screen((event as InputEventMouseButton).position)
	elif event is InputEventMouseMotion:
		var motion: InputEventMouseMotion = event as InputEventMouseMotion
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
			level_map_mesh.pan(motion.relative)
		elif Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			drill_screen((event as InputEventMouse).position)


func load_biome(idx: int) -> void:
	level_map_mesh.level_map = ResourceLoader.load(BIOMES[idx])
	level_map_mesh._redraw()


func serialize() -> void:
	ResourceSaver.save(level_map_mesh.level_map, MAP_SAVE_PATH)


func deserialize() -> void:
	if ResourceLoader.exists(MAP_SAVE_PATH):
		level_map_mesh.level_map = ResourceLoader.load(MAP_SAVE_PATH)
		level_map_mesh._redraw(false)
	else:
		print("Nothing to load")


func reset_seed(value: float) -> void:
	level_map_mesh.level_map.seed = int(value)
	level_map_mesh._redraw(true)


func reset_view() -> void:
	level_map_mesh.camera_position = Vector2.ZERO


func drill_screen(screen_coords: Vector2) -> void:
	#var level_map: LevelMap = level_map_mesh.level_map
	var coords: Vector2i = level_map_mesh.screen_to_grid(screen_coords)
	prints("drill_screen", coords, drill_size, drill_power)
	for i: Vector2i in level_map_mesh.get_coords_within_radius(coords, drill_size):
		level_map_mesh.drill_carve_out_tile(i, drill_power)
	level_map_mesh._redraw(false)
