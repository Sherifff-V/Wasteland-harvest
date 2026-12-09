class_name Player extends CharacterBody2D

@onready var input_component: InputComponent = $InputComponent
@onready var movement_component: MovementComponent = $MovementComponent
@onready var inventory_comp: InventoryComponent = $InventoryComponent
@onready var ui_comp: UIComponent = $UIComponent
@onready var shooting: ShootingComponent = $ShootingComponent

#системы
@onready var hp_sys = $HealthSystem
@onready var energy_sys: EnergySystem = $EnergySystem
@onready var hunger_sys = $HungerSystem
@onready var sleep_sys: SleepSystem = $SleepSystem

func _ready() -> void:
	input_component.debug_checkinventorysig.connect(checkInventory)
	
	#системы
	hp_sys.hp_changed.connect(_on_hp_changed)
	ui_comp.update_hp_bar(hp_sys.hp, hp_sys.maxhp)
	energy_sys.energy_changed.connect(_on_energy_changed)
	ui_comp.update_energy_bar(energy_sys.energy, energy_sys.max_energy)
	hunger_sys.hunger_changed.connect(_on_hunger_changed)
	ui_comp.update_hunger_bar(hunger_sys.hunger, hunger_sys.max_hunger)
	
	GameClock.game_started.connect(_on_game_start)
	
func checkInventory() -> void: # debug only
		
	var selected_item = inventory_comp.get_selected().item
	if selected_item:
		print("selected item name: ", selected_item.display_name, ", amount: ", inventory_comp.inventory.count(selected_item))
	

#системы
func take_damage(amount: int) -> void:
	var previous_hp: int = hp_sys.hp
	hp_sys.take_damage(amount)
	if hp_sys.hp < previous_hp:
		Sfx.play_variant(Sfx.PLAYER_DAMAGE)

func _on_game_start() -> void:
	_give_starting_loadout()
	print("game started")

func _on_hp_changed(new_hp: int) -> void:
	ui_comp.update_hp_bar(new_hp, hp_sys.maxhp)

func _on_energy_changed(current_energy: float) -> void:
	ui_comp.update_energy_bar(current_energy, energy_sys.max_energy)

func _on_hunger_changed(current_hunger: float) -> void:
	ui_comp.update_hunger_bar(current_hunger, hunger_sys.max_hunger)

func collect(item_id: StringName, amount: int) -> int:
	var item: ItemData = ItemDatabase.create_item(item_id)
	var left := inventory_comp.inventory.add(item, amount)
	var got := amount - left
	if got > 0:
		Messages.post("+%d %s" % [got, item.display_name])
	if left > 0:
		Messages.post("Inventory full", Color.ORANGE_RED, 2.0)
	return left

func disable_movement() -> void:
	velocity = Vector2.ZERO

func _physics_process(delta: float) -> void:
	if hp_sys.isDead or sleep_sys.is_sleeping: #прекращение движения при смерти или во сне
		disable_movement()
		return
	movement_component.move(self, input_component.move_direction, delta)
	
func _give_starting_loadout() -> void:
	var inv := inventory_comp.inventory
	var pistol = ItemDatabase.create_item(&"pistol")
	var shotgun = ItemDatabase.create_item(&"shotgun")
	var shovel = ItemDatabase.create_item(&"shovel")
	var ammo = ItemDatabase.create_item(&"ammo_pistol")
	var ammo_shell = ItemDatabase.create_item(&"ammo_shell")
	var hoe = ItemDatabase.create_item(&"hoe")
	var seed = ItemDatabase.create_item(&"cucumber_seed")
	
	if pistol == null:
		print("ОШИБКА: pistol.tres не загружен!")
		return
	if shotgun == null:
		print("ОШИБКА: shotgun.tres не загружен!")
		return
	if shovel == null:
		print("ОШИБКА: shovel.tres не загружен!")
		return
	if ammo == null:
		print("ОШИБКА: ammo_pistol.tres не загружен!")
		return
	if ammo_shell == null:
		print("ОШИБКА: ammo_shell.tres не загружен!")
		return
	
	if inventory_comp.inventory.count(hoe) == 0: 
		inventory_comp.inventory.add(hoe, 1)
	inventory_comp.inventory.add(seed, 5)
	
	if inv.count(pistol) < 1:
		inv.add_to_slot(pistol, 6, 1)
	if inv.count(shotgun) < 1:
		inv.add_to_slot(shotgun, 7, 1)
	if inv.count(shovel) < 1:
		inv.add_to_slot(shovel, 8, 1)
	inv.add_to_slot(ammo, 3, 30)
	inv.add_to_slot(ammo_shell, 4, 12)
