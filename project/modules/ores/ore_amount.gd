class_name OreAmount
extends Resource

@export var ore: Ore
@export var amount: int


func _init(_ore: Ore = null, _amount: int = 1)-> void:
	assert(_ore != null)
	ore = _ore
	amount = _amount
