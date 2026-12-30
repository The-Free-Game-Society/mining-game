@tool
class_name ResourceInfo
extends CounterInfo
## "ResourceInfo" as in game resource.
## Automatically sets display_name and icon depending on the resource type.
## type can also be used to see if two ResourceInfo(s) are the same type.
# Might be good to override display_name and icon to read-only. Not sure how to do that, though.

enum Type {
	IRON,
	TITANIUM,
	GOLD,
	URANIUM,
}

const TYPE_ICONS: Dictionary[Type, Texture2D] = {
	Type.IRON: null,
	Type.TITANIUM: null,
	Type.GOLD: null,
	Type.URANIUM: null,
}

@export var type: Type:
	set(value):
		type = value
		var type_name: String = Type.find_key(type)
		# Maybe not the most sturdy system, especially if some are two words.
		display_name = type_name.to_pascal_case()
		icon = TYPE_ICONS[type]


@warning_ignore("shadowed_variable", "shadowed_variable_base_class")
func _init(display_name: StringName = self.display_name,
		icon: Texture2D = self.icon, count: int = self.count, type: Type = self.type)-> void:
	super(display_name, icon, count)
	self.type = type
