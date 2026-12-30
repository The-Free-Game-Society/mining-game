class_name Vehicle
extends RigidBody2D

signal initialized

const PART_SIZE: int = 64

@export var part_tick_interval: int = 1
@export var rolling_friction: float = 0.2
@export var brake_friction: float = 2.0
@export var mass_impact: float = 0.0025
@export var frame_nodes: Node2D
@export var mounted_nodes: Node2D

var layout: VehicleLayout
var stats: VehicleStats
var speed: float
var available_power: float
var used_power: float
var stored_power: float
var power_supply_ratio: float
var acceleration_force: float
var rotation_torque: float
var mounted_part_nodes: Array[VehicleMountedPartNode]
var coll_shape_tile_pos_lookup: Dictionary[int, Vector2i]
var frame_damage: Dictionary[Vector2i, float]
var tiles: Dictionary[Vector2i, Tile]


func _physics_process(delta: float) -> void:
	if Engine.get_physics_frames() % part_tick_interval == 0:
		tick_parts()

	speed = linear_velocity.dot(-global_transform.y)

	speed += acceleration_force / (mass * mass_impact) * delta
	speed *= 1 - delta * rolling_friction

	linear_velocity = speed * -global_transform.y

	var applied_torque: float = rotation_torque
	if speed < -1:
		applied_torque *= -1

	angular_velocity = applied_torque / (mass * mass_impact)

	for object: VehicleMountedPartNode in mounted_part_nodes:
		object.physics_tick(self, delta)

	#update_debug_window()


func initialize(p_layout: VehicleLayout) -> void:
	layout = p_layout.duplicate(true)

	var ctr: int = 0
	for tile_pos: Vector2i in layout.frame_parts.keys():
		var frame: VehicleFramePart = layout.get_frame_at(tile_pos)
		var mounted_part: VehicleMountedPart = layout.get_mounted_part_at(tile_pos)
		tiles[tile_pos] = Tile.new()

		var part_pos: Vector2 = tile_pos * PART_SIZE

		add_frame_part(frame, tile_pos, part_pos)

		coll_shape_tile_pos_lookup[ctr] = tile_pos
		ctr += 1

		if mounted_part:
			add_mounted_part(mounted_part, tile_pos, part_pos)

	update_stats()
	mass = stats.weight

	initialized.emit()


func add_frame_part(frame: VehicleFramePart, tile_pos: Vector2i, part_pos: Vector2)-> void:
	var frame_sprite: Sprite2D = Sprite2D.new()
	frame_sprite.position = part_pos
	frame_sprite.texture = frame.get_game_mode_texture()
	frame_sprite.name = str(tile_pos)
	frame_nodes.add_child(frame_sprite)
	tiles[tile_pos].frame_node = frame_sprite

	var rect_shape: RectangleShape2D = RectangleShape2D.new()
	rect_shape.size = Vector2.ONE * PART_SIZE
	var coll_shape: CollisionShape2D = CollisionShape2D.new()
	coll_shape.position = part_pos
	coll_shape.shape = rect_shape
	coll_shape.name = str(tile_pos)
	add_child(coll_shape)
	tiles[tile_pos].collision_shape = coll_shape


func add_mounted_part(part: VehicleMountedPart, tile_pos: Vector2i, part_pos: Vector2) -> void:
	var data: VehicleGridPartData = layout.get_grid_data_at(tile_pos)
	var node2d: Node2D
	if part.game_mode_texture:
		var sprite: Sprite2D = Sprite2D.new()
		sprite.position = part_pos
		sprite.texture = part.game_mode_texture
		node2d = sprite
	else:
		assert(part.game_mode_scene, "Requires scene if no game mode texture is supplied")
		var object: VehicleMountedPartNode = part.game_mode_scene.instantiate()
		object.position = part_pos
		object.init(part)
		mounted_part_nodes.append(object)
		node2d = object

	var ang: float = Vector2.UP.angle_to(data.rotation)
	node2d.rotation = ang
	node2d.name = str(tile_pos)

	mounted_nodes.add_child(node2d)
	tiles[tile_pos].mounted_part_node = node2d

	if part.full_visual_replacement:
		tiles[tile_pos].frame_node.hide()

	part.init(data, self)


func tick_parts() -> void:
	var delta: float = part_tick_interval / 60.0

	used_power = 0.0
	power_supply_ratio = 0.0
	var total_power: float = 0

	for tile_pos: Vector2i in layout.get_all_mounted_part_tiles():
		var part: VehicleMountedPart = layout.get_mounted_part_at(tile_pos)
		var data: VehicleGridPartData = layout.get_grid_data_at(tile_pos)
		if data.enabled:
			total_power += part.get_power_production(data)
			used_power += part.get_power_usage(data)

	available_power = total_power

	stored_power = min(stored_power, stats.power_capacity)

	if used_power > total_power:
		var power_delta: float = used_power - total_power
		var stored_power_delta: float = min(power_delta, stored_power)
		total_power += stored_power_delta
		stored_power -= stored_power_delta
	else:
		stored_power = min(stored_power + (total_power - used_power), stats.power_capacity)


	assert(stored_power >= 0)

	if used_power > 0:
		power_supply_ratio = clampf(total_power / used_power, 0, 1)
	else:
		power_supply_ratio = 1

	assert(not is_nan(power_supply_ratio))

	acceleration_force = 0
	rotation_torque = 0
	for tile_pos: Vector2i in layout.mounted_parts.keys():
		var data: VehicleGridPartData = layout.get_grid_data_at(tile_pos)
		var part: VehicleMountedPart = layout.get_mounted_part_at(tile_pos)
		if data.enabled:
			part.tick(data, self, tile_pos, delta)

	for object: VehicleMountedPartNode in mounted_part_nodes:
		object.tick(self, delta)


func update_stats() -> void:
	stats = layout.get_stats()

	if stats.weight > 1:
		mass = stats.weight


#func update_debug_window():
	#debug_window.set_value("acceleration", acceleration_force)
	#debug_window.set_value("torque", rotation_torque)
	#debug_window.set_value("speed", speed)
	#debug_window.set_value("available power", available_power)
	#debug_window.set_value("used power", used_power)
	#debug_window.set_value("stored power", stored_power)
	#debug_window.set_value("power ratio", power_supply_ratio)


func get_tile_transform(tile_pos: Vector2i, data: VehicleGridPartData = null)-> Transform2D:
	var trans: Transform2D = Transform2D()
	if data:
		trans = trans.rotated(Vector2.UP.angle_to(data.rotation))
	trans.origin = Vector2(tile_pos) * PART_SIZE # + Vector2.ONE * PART_SIZE * 0.5
	trans = trans.rotated(rotation)
	trans.origin += position
	return trans


class Tile:
	var frame_node: Node2D
	var mounted_part_node: Node2D
	var collision_shape: CollisionShape2D
