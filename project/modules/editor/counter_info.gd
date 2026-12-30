class_name CounterInfo
extends Resource

@export var display_name: StringName
@export var icon: Texture2D
@export var count: int


@warning_ignore("shadowed_variable")
func _init(display_name: StringName = self.display_name,
		icon: Texture2D = self.icon, count: int = self.count)-> void:
	self.display_name = display_name
	self.icon = icon
	self.count = count
