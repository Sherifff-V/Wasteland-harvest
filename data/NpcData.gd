class_name NpcData extends Resource

@export var id: StringName
@export var display_name := "1"
@export var texture: Texture2D
@export var greeting := "1"
@export var behaviors: Array[NpcBehavior] = []
