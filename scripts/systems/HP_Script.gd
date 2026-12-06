class_name HealthSystem extends Node
signal hp_changed(current_hp: int)
signal died

@export var maxhp := 100
@export var flash_target: CanvasItem

var hp:= 100
var isDead := false	

func _ready() -> void:
	hp = maxhp

func setup(new_maxhp: int) -> void:
	maxhp = maxi(new_maxhp, 1)
	hp = maxhp
	isDead = false
	hp_changed.emit(hp)
	
	if flash_target == null:
		flash_target = get_parent() as CanvasItem

#ф-ия хила
func heal(amount:int) -> void:
	if amount <= 0 or isDead:
		return
	hp = mini(hp + amount, maxhp)
	hp_changed.emit(hp)
	print("HP: ", hp, "/", maxhp)
	
	
#ф-ия получения урона
func take_damage(amount : int) -> void:
	if amount <= 0 or isDead: 
		return
	hp = maxi(hp - amount, 0)
	
	if hp == 0:
		isDead = true

	hp_changed.emit(hp)
	
	if flash_target:
		flash_target.modulate = Color(3, 0.4, 0.4)
		var tween := create_tween()
		tween.tween_property(flash_target, "modulate", Color.WHITE, 0.15)
		if isDead:
			tween.finished.connect(died.emit)
	elif isDead:
		died.emit()
		

	print("HP: ", hp, "/", maxhp)
