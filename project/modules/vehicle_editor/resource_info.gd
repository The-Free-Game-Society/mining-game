class_name ResourceInfo
extends Resource
# "ResourceInfo" as in game resource info.
# I would put this as a subclass in vehicle_editor.gd, but it'll only show up as
# a type in the export property menu if it's a seperate script.

@export var name: StringName
@export var icon: Texture2D
@export var count: int


@warning_ignore("shadowed_variable")
func _init(name: StringName = self.name, icon: Texture2D = self.icon,
		count: int = self.count)-> void:
	self.name = name
	self.icon = icon
	self.count = count
