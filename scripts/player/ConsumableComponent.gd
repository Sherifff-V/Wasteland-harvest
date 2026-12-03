class_name ConsumableComponent extends Node

@onready var player: Node = get_parent()
@onready var input: InputComponent = player.get_node("InputComponent")
@onready var inventory_comp: InventoryComponent = player.get_node("InventoryComponent")
@onready var hunger_system = player.get_node("HungerSystem")
@onready var health_system = player.get_node("HealthSystem")

const CUCUMBER_ID: StringName = &"cucumber"
const CUCUMBER_HUNGER_RESTORED: float = 25.0

func _ready() -> void:
	input.left_click_pressed.connect(_on_left_click_pressed)


func _on_left_click_pressed(_world_pos: Vector2) -> void:
	if health_system.isDead or hunger_system.hunger >= hunger_system.max_hunger:
		return
	if inventory_comp.selected_index < 0:
		return

	var selected_item: ItemData = inventory_comp.get_selected().item
	if selected_item == null or selected_item.id != CUCUMBER_ID:
		return

	if inventory_comp.inventory.remove(selected_item, 1):
		hunger_system.satisfy_hunger(CUCUMBER_HUNGER_RESTORED)
		player.get_node("AnimationComponent").use_item()
