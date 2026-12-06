class_name TradeBehavior extends NpcBehavior

@export var offers: Array[TradeOffer] = []

const pixel_font = preload("res://data/fonts/PixelifySans-VariableFont_wght.ttf")

func _init() -> void:
	label = "Trade"

func build_page(page: VBoxContainer, _npc: Node2D, player: Node) -> void:
	_fill(page, player.inventory_comp.inventory)

func _fill(page: VBoxContainer, inv: Inventory) -> void:
	for c in page.get_children():
		page.remove_child(c)
		c.queue_free()
	for offer in offers:
		var row := HBoxContainer.new()
		var text := Label.new()
		text.text = offer.describe()
		text.add_theme_font_override("font", pixel_font)
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var btn := Button.new()
		btn.text = "Trade"
		btn.add_theme_font_override("font", pixel_font)
		btn.disabled = not offer.can_afford(inv) # cant afford
		btn.pressed.connect(_on_trade.bind(offer, page, inv))
		row.add_child(text)
		row.add_child(btn)
		page.add_child(row)

func _on_trade(offer: TradeOffer, page: VBoxContainer, inv: Inventory) -> void:
	if offer.execute(inv):
		Messages.post("Traded: " + offer.describe(), Color.GOLD)
	else:
		Messages.post("Not enough room", Color.ORANGE_RED, 1.0)
	_fill(page, inv) # refresh the buttons
