extends PanelContainer

@export var min_size := Vector2(480, 240)   # size you can tune in the Inspector
@export var font_size := 22

var _npc: Npc
var _player: Node
var _title := Label.new()
var _greeting := Label.new()
var _menu := HBoxContainer.new()
var _page := VBoxContainer.new()

const pixel_font = preload("res://data/fonts/PixelifySans-VariableFont_wght.ttf")

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("npc_dialog")
	custom_minimum_size = min_size

	var t := Theme.new()
	t.default_font_size = font_size
	theme = t

	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(box)
	_greeting.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_title)
	box.add_child(_greeting)
	box.add_child(_menu)
	box.add_child(_page)
	var close_btn := Button.new()
	close_btn.text = "Close"
	close_btn.size_flags_vertical = Control.SIZE_SHRINK_END | Control.SIZE_EXPAND
	close_btn.add_theme_font_override("font", pixel_font)
	close_btn.pressed.connect(close)
	box.add_child(close_btn)
	hide()

func open(npc: Npc, player: Node) -> void:
	_npc = npc
	_player = player
	_title.text = npc.data.display_name
	_title.add_theme_font_override("font", pixel_font)
	_greeting.text = npc.data.greeting
	_greeting.add_theme_font_override("font", pixel_font)
	_clear(_menu)
	_clear(_page)
	for behavior in npc.data.behaviors:
		var b := Button.new()
		b.text = behavior.label
		b.add_theme_font_override("font", pixel_font)
		b.pressed.connect(_open_behavior.bind(behavior))
		_menu.add_child(b)
	show()
	get_tree().paused = true
	_center()

func _open_behavior(behavior: NpcBehavior) -> void:
	_clear(_page)
	behavior.build_page(_page, _npc, _player)
	_center()

func close() -> void:
	hide()
	get_tree().paused = false

func _center() -> void:
	await get_tree().process_frame 
	reset_size()
	global_position = ((get_viewport_rect().size - size) / 2.0).round()

func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()

func _clear(node: Node) -> void:
	for c in node.get_children():
		node.remove_child(c)
		c.queue_free()
