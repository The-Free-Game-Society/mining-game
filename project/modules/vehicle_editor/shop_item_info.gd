class_name ShopItemInfo
extends Resource
## DEPRECATED. Or rather, I'm just instantiating shop items manually instead of through code.
## Similar to resource_info.gd. I made them seperate scripts, because I think
## I heard somewhere that it's good to give seperate problems seperate solutions.

@export var name: StringName
@export var icon: Texture2D
@export var prices: Array[ResourceInfo]


@warning_ignore("shadowed_variable")
func _init(name: StringName = self.name, icon: Texture2D = self.icon,
		prices: Array[ResourceInfo] = self.prices)-> void:
	self.name = name
	self.icon = icon
	self.prices = prices
