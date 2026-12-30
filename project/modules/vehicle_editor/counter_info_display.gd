@tool
class_name CounterInfoDisplay
extends HBoxContainer

@export var counter_info: CounterInfo
@export var suffix: String

@export var padding: bool = true:
	set(value):
		if not is_node_ready():
			await ready
		padding = value
		counter.size_flags_horizontal = Control.SIZE_EXPAND_FILL if padding else Control.SIZE_EXPAND

@onready var name_fallback: Label = $NameFallback
@onready var icon_rect: TextureRect = $IconRect
@onready var counter: Label = $Counter


# Calling in _process() isn't the cleanest approach, but it's simpler than hooking up signals.
# The reason it's here is so that the counter will update when the counter info is changed.
func _process(_delta: float) -> void:
	if counter_info == null:
		if not Engine.is_editor_hint():
			push_error("Can't display null counter info.")
		return

	if counter_info.icon == null:
		icon_rect.hide()
		name_fallback.show()
		name_fallback.text = counter_info.display_name
	else:
		name_fallback.hide()
		icon_rect.show()
		icon_rect.texture = counter_info.icon
		icon_rect.tooltip_text = counter_info.display_name

	counter.text = str(counter_info.count) + suffix
