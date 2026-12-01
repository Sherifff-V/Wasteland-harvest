class_name TradeOffer extends Resource

@export var cost: Array[ItemAmount] = []
@export var reward: Array[ItemAmount] = []

func describe() -> String:
	return "%s  ->  %s" % [_join(cost), _join(reward)]

func _join(list: Array[ItemAmount]) -> String:
	var parts := PackedStringArray()
	for a in list:
		if a.item:
			parts.append("%dx %s" % [a.amount, a.item.display_name])
	return ", ".join(parts)

func can_afford(inv: Inventory) -> bool:
	for c in cost:
		if inv.count(c.item) < c.amount:
			return false
	return true

## if the rewards don't fit, everything is undone
func execute(inv: Inventory) -> bool:
	if not can_afford(inv):
		return false
	for c in cost:
		inv.remove(c.item, c.amount)

	var added := []
	for r in reward:
		var left := inv.add(r.item, r.amount)
		added.append([r, r.amount - left])
		if left > 0:
			for a in added: # no room: take the rewards back
				if a[1] > 0:
					inv.remove(a[0].item, a[1])
			for c in cost: # .nd return the payment
				inv.add(c.item, c.amount)
			return false
	return true
