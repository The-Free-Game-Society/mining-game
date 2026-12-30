class_name OreInventory
extends Resource

@export var ores: Dictionary[Ore, int]


func add_ore(ore: Ore, amount: int = 1)-> void:
	var new_amount: int = amount
	if ores.has(ore):
		new_amount += ores[ore]
	ores[ore] = new_amount


func add_amount(ore_amount: OreAmount)-> void:
	add_ore(ore_amount.ore, ore_amount.amount)


func has_ore(ore: Ore, amount: int = 1)-> bool:
	if not ores.has(ore):
		return false
	return ores[ore] >= amount


func has_ore_amount(ore_amount: OreAmount)-> bool:
	return has_ore(ore_amount.ore, ore_amount.amount)


func has_ore_amounts(ore_amounts: Array[OreAmount])-> bool:
	for ore_amount: OreAmount in ore_amounts:
		if not has_ore_amount(ore_amount):
			return false
	return true
