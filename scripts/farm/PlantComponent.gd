class_name PlantComponent extends Node

@export var input: InputComponent
@export var selector: PlotSelectComponent
@export var farm: Farm
@export var inventory_comp: InventoryComponent

@onready var energy_system = get_parent().get_node("EnergySystem") #потребление энергии

const energy_consume := 1.0

func _ready() -> void:
	selector.cell_selected.connect(interact)

func interact(cell: Vector2i, item: ItemData) -> void:
	var inv := inventory_comp.inventory
	
	if cell == null:
		push_warning("Selection cell has not been selected")
		return
	
	if item == null:
		if farm.has_crop(cell):
			var crop := farm.get_harvestable(cell)
			
			if crop and inv.can_add(crop.harvest_item, crop.harvest_amount) and energy_system.consume_energy(energy_consume):
				farm.harvest(cell)
				if crop.current_stage <= crop.harvest_stage - 1:
					ItemPickup.spawn(get_tree(), crop.harvest_item.id, crop.harvest_amount, selector.cell_to_world(cell))
				elif crop.current_stage == crop.harvest_stage:
					ItemPickup.spawn(get_tree(), crop.seed_item_id, floor(crop.seed_amount / 2), selector.cell_to_world(cell))
					ItemPickup.spawn(get_tree(), crop.harvest_item.id, floor(crop.seed_amount / 2), selector.cell_to_world(cell))
					
				else:
					ItemPickup.spawn(get_tree(), crop.seed_item_id, crop.seed_amount, selector.cell_to_world(cell))
			else:
				Sfx.play(Sfx.INVALID)

	
	elif item.id == "hoe":
		if not farm.can_plant(cell) and farm.can_dig(cell):
			if energy_system.consume_energy(energy_consume):
				if farm.dig_dirt(cell):
					Sfx.play_variant(Sfx.PLOWING)
				else:
					Sfx.play(Sfx.INVALID)
		else:
			Sfx.play(Sfx.INVALID)
	
	else:
		if item != null and item.id == "cucumber_seed" and farm.can_plant(cell):
			if energy_system.consume_energy(energy_consume) and farm.plant(cell, item.crop):
				inventory_comp.inventory.remove(item, 1)
				Messages.post("-%d %s" % [1, item.display_name])
				Sfx.play_variant(Sfx.PLANTING)
			else:
				Sfx.play(Sfx.INVALID)
		elif item.id == "cucumber_seed":
			Sfx.play(Sfx.INVALID)
