class_name ResourceInfoDisplay
extends HBoxContainer
# May be able to be reused for things outside the vehicle editor.

var resource_info: ResourceInfo

@onready var name_fallback: Label = $NameFallback
@onready var icon_rect: TextureRect = $IconRect
@onready var counter: Label = $Counter


# Calling in _process() isn't the cleanest approach, but it's simpler than hooking up signals.
# The reason it's here is so that the counter will update when the resource is changed.
func _process(_delta: float) -> void:
	if resource_info == null:
		push_error("Can't display null resource info.")
		return

	if resource_info.icon == null:
		icon_rect.hide()
		name_fallback.show()
		name_fallback.text = resource_info.name
	else:
		name_fallback.hide()
		icon_rect.show()
		icon_rect.texture = resource_info.icon
		icon_rect.tooltip_text = resource_info.name

	counter.text = str(resource_info.count)
