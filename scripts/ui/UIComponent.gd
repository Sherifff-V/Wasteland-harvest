class_name UIComponent extends Node

signal harvestable_nearby_changed(is_near: bool)

@export var farm: Farm
@export var selector: PlotSelectComponent
@export var inv_comp: InventoryComponent

@onready var player: Node2D = get_parent()
@onready var hp_bar: TextureProgressBar = get_tree().current_scene.get_node("UI/MoodleContainer/MoodleRows/HealthRow/HealthFill")
@onready var energy_bar: TextureProgressBar = get_tree().current_scene.get_node("UI/MoodleContainer/MoodleRows/EnergyRow/EnergyFill")
@onready var hunger_bar: TextureProgressBar = get_tree().current_scene.get_node("UI/MoodleContainer/MoodleRows/HungerRow/HungerFill")
@onready var eat_prompt: PanelContainer = get_tree().current_scene.get_node("UI/EatPrompt")
@onready var hunger_system = player.get_node("HungerSystem")

var _was_near := false

func _ready() -> void:
	eat_prompt.hide()
	inv_comp.selected_changed.connect(_on_item_selected)
	inv_comp.deselect.connect(_on_item_deselected)
	inv_comp.inventory.slot_changed.connect(_on_inventory_slot_changed)
	hunger_system.hunger_changed.connect(_on_hunger_changed_for_prompt)

func _process(_delta: float) -> void:
	#harvest hint
	var center := selector.world_to_cell(player.global_position)
	var near := farm.nearest_harvestable(center, selector.selection_range) != farm.NO_CELL
	if near != _was_near:
		_was_near = near
		harvestable_nearby_changed.emit(near)
		
func update_hp_bar(hp: int, max_hp: int) -> void:
	hp_bar.max_value = maxf(max_hp, 1.0)
	hp_bar.value = hp

func update_energy_bar(energy: float, max_energy: float) -> void:
	energy_bar.max_value = maxf(max_energy, 1.0)
	energy_bar.value = energy

func update_hunger_bar(hunger: float, max_hunger: float) -> void:
	hunger_bar.max_value = maxf(max_hunger, 1.0)
	hunger_bar.value = hunger
	_update_eat_prompt()

func _on_item_selected(_index: int) -> void:
	_update_eat_prompt()

func _on_item_deselected(_index: int) -> void:
	eat_prompt.hide()

func _on_inventory_slot_changed(_index: int) -> void:
	_update_eat_prompt()

func _on_hunger_changed_for_prompt(_current_hunger: float) -> void:
	_update_eat_prompt()

func _update_eat_prompt() -> void:
	if inv_comp.selected_index < 0:
		eat_prompt.hide()
		return

	var selected_item: ItemData = inv_comp.get_selected().item
	var can_eat: bool = (
		selected_item != null
		and selected_item.id == &"cucumber"
		and hunger_system.hunger < hunger_system.max_hunger
		and not hunger_system.health_system.isDead
	)
	eat_prompt.visible = can_eat
