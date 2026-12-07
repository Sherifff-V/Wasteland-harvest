class_name WeaponData
extends ItemData

@export var ammo_id: StringName = &"ammo_pistol"
@export var damage: int = 1
@export var cooldown: float = 0.25
@export var auto: bool = false
@export var bullet_scene: PackedScene
@export var pellets: int = 1
@export var spread: float = 2.0
@export var durability: int = 0
@export var is_melee: bool = false
@export var melee_range: float = 40.0
