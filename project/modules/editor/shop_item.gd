@tool
class_name ShopItem
extends Button

signal selected(shop_item: ShopItem)

const RESOURCE_INFO_DISPLAY: PackedScene = preload("uid://br8ls4yuypl3o")
const DISABLED_COLOR: Color = Color(0.5, 0.5, 0.5, 0.5)

@export var prices: Array[ResourceInfo]

@export var item_name: String = "":
	set(value):
		item_name = value
		if not is_node_ready():
			await ready
		label.text = item_name

@export var item_icon: Texture2D:
	set(value):
		icon = value
		if not is_node_ready():
			await ready
		icon_rect.texture = icon

var _previous_prices: Array[ResourceInfo] # Used to update live in the editor.

@onready var icon_rect: TextureRect = %IconRect
@onready var label: Label = %Label
@onready var price_tags: VFlowContainer = %PriceTags


func _process(_delta: float)-> void:
	if prices != _previous_prices:
		for price_tag: CounterInfoDisplay in price_tags.get_children():
			price_tag.queue_free()
		for price_info: ResourceInfo in prices:
			var counter_info_display: CounterInfoDisplay = RESOURCE_INFO_DISPLAY.instantiate()
			counter_info_display.counter_info = price_info
			# Flip it so the number is first. Might cause problems if we actually use localization.
			counter_info_display.layout_direction = Control.LAYOUT_DIRECTION_RTL
			price_tags.add_child(counter_info_display)
			counter_info_display.padding = false

	_previous_prices = prices.duplicate(false)


func _on_toggled(_toggled_on: bool) -> void:
	for shop_item: ShopItem in get_tree().get_nodes_in_group(&"shop_items"):
		shop_item.set_pressed_no_signal(shop_item == self)# and toggled_on)
	selected.emit(self)
