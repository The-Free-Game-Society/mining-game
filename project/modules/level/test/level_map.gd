class_name LevelMap
extends Resource

@export var seed: int
@export var density_map: Noise
@export var map_layers: Array[LevelMapLayer]
@export var start_coordinates: Vector2i = Vector2i.ZERO
@export var start_cave_min_radius: int = 36
@export var start_cave_max_radius: int = 42
@export var start_cave_max_radius_density: float = 0.5

@export var carved_out_tiles: Dictionary[Vector2i, bool]
@export var carved_out_tiles_fringe: Dictionary[Vector2i, bool]

@export var tile_size: int = 16
