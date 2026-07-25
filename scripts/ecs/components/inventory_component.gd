class_name InventoryComponent
extends ECSComponent

## Inventory Component - Manages items and equipment

# Items in inventory
@export var items: Array = []

# Equipped items
@export var equipped_weapon: int = -1  # Index in items array
@export var equipped_armor: int = -1

# Inventory size
@export var max_items: int = 10
@export var max_weight: float = 50.0
@export var current_weight: float = 0.0

# Quick access slots
@export var quick_slots: Array = []  # Array of item indices
@export var max_quick_slots: int = 4

# Signals
signal item_added(item: Dictionary, slot: int)
signal item_removed(item: Dictionary, slot: int)
signal item_equipped(item: Dictionary, slot: int)
signal item_unequipped(item: Dictionary, slot: int)
signal inventory_full()
signal weight_limit_reached()


func _init(max_items_param: int = 10, max_weight_param: float = 50.0) -> void:
	max_items = max_items_param
	max_weight = max_weight_param
	
	# Initialize quick slots
	for i in range(max_quick_slots):
		quick_slots.append(-1)


## Add item to inventory
func add_item(item: Dictionary) -> int:
	# Check if inventory is full
	if items.size() >= max_items:
		inventory_full.emit()
		return -1
	
	# Check weight limit
	var item_weight = item.get("weight", 1.0)
	if current_weight + item_weight > max_weight:
		weight_limit_reached.emit()
		return -1
	
	# Add item
	var slot = items.size()
	items.append(item)
	current_weight += item_weight
	
	item_added.emit(item, slot)
	
	return slot


## Remove item from inventory
func remove_item(slot: int) -> Dictionary:
	if slot < 0 or slot >= items.size():
		return null
	
	var item = items[slot]
	current_weight -= item.get("weight", 1.0)
	
	items.remove_at(slot)
	
	# Update quick slots
	for i in range(quick_slots.size()):
		if quick_slots[i] == slot:
			quick_slots[i] = -1
		if quick_slots[i] > slot:
			quick_slots[i] -= 1
	
	# Update equipped items
	if equipped_weapon == slot:
		equipped_weapon = -1
	elif equipped_weapon > slot:
		equipped_weapon -= 1
	
	if equipped_armor == slot:
		equipped_armor = -1
	elif equipped_armor > slot:
			equipped_armor -= 1
	
	item_removed.emit(item, slot)
	
	return item


## Equip weapon
func equip_weapon(slot: int) -> bool:
	if slot < 0 or slot >= items.size():
		return false
	
	var item = items[slot]
	if item.get("type", "") != "weapon":
		return false
	
	# Unequip current weapon
	if equipped_weapon != -1:
		var old_item = items[equipped_weapon]
		item_unequipped.emit(old_item, equipped_weapon)
	
	equipped_weapon = slot
	item_equipped.emit(item, slot)
	
	return true


## Equip armor
func equip_armor(slot: int) -> bool:
	if slot < 0 or slot >= items.size():
		return false
	
	var item = items[slot]
	if item.get("type", "") != "armor":
		return false
	
	# Unequip current armor
	if equipped_armor != -1:
		var old_item = items[equipped_armor]
		item_unequipped.emit(old_item, equipped_armor)
	
	equipped_armor = slot
	item_equipped.emit(item, slot)
	
	return true


## Set quick slot
func set_quick_slot(slot: int, item_slot: int) -> bool:
	if slot < 0 or slot >= max_quick_slots:
		return false
	
	if item_slot < 0 or item_slot >= items.size():
		quick_slots[slot] = -1
		return true
	
	quick_slots[slot] = item_slot
	return true


## Get quick slot item
func get_quick_slot(slot: int) -> Dictionary:
	if slot < 0 or slot >= max_quick_slots:
		return null
	
	var item_slot = quick_slots[slot]
	if item_slot < 0 or item_slot >= items.size():
		return null
	
	return items[item_slot]


## Use quick slot
func use_quick_slot(slot: int) -> bool:
	if slot < 0 or slot >= max_quick_slots:
		return false
	
	var item_slot = quick_slots[slot]
	if item_slot < 0 or item_slot >= items.size():
		return false
	
	var item = items[item_slot]
	
	# Use the item
	return use_item(item_slot)


## Use item
func use_item(slot: int) -> bool:
	if slot < 0 or slot >= items.size():
		return false
	
	var item = items[slot]
	var item_type = item.get("type", "")
	
	match item_type:
		"weapon":
			return equip_weapon(slot)
			
		"armor":
			return equip_armor(slot)
			
		"consumable":
			return consume_item(slot)
			
		"ammo":
			return use_ammo_item(slot)
			
		_:
			return false


## Consume item
func consume_item(slot: int) -> bool:
	if slot < 0 or slot >= items.size():
		return false
	
	var item = items[slot]
	if item.get("type", "") != "consumable":
		return false
	
	# Apply item effect
	var effect = item.get("effect", "")
	apply_consumable_effect(effect, item.get("value", 0.0))
	
	# Remove item
	remove_item(slot)
	
	return true


## Use ammo item
func use_ammo_item(slot: int) -> bool:
	if slot < 0 or slot >= items.size():
		return false
	
	var item = items[slot]
	if item.get("type", "") != "ammo":
		return false
	
	# Add ammo to inventory
	var ammo_type = item.get("ammo_type", "")
	var amount = item.get("amount", 1)
	
	var ammo_comp = ecs_manager.get_component(_get_entity_id(), "Ammo")
	if ammo_comp != null:
		ammo_comp.add_ammo(ammo_type, amount)
	
	# Remove item
	remove_item(slot)
	
	return true


## Apply consumable effect
func apply_consumable_effect(effect: String, value: float) -> void:
	if ecs_manager == null:
		return
	
	match effect:
		"heal":
			var health = ecs_manager.get_component(_get_entity_id(), "Health")
			if health != null:
				health.heal(value)
				
		"stamina":
			var movement = ecs_manager.get_component(_get_entity_id(), "Movement")
			if movement != null:
				movement.current_stamina = min(movement.max_stamina, movement.current_stamina + value)
				
		"speed_boost":
			var movement = ecs_manager.get_component(_get_entity_id(), "Movement")
			if movement != null:
				movement.move_speed *= (1.0 + value)
				movement.sprint_speed *= (1.0 + value)
				
		"damage_boost":
			var damage = ecs_manager.get_component(_get_entity_id(), "Damage")
			if damage != null:
				damage.damage_multiplier *= (1.0 + value)
				
		_:
			pass


## Get equipped weapon
func get_equipped_weapon() -> Dictionary:
	if equipped_weapon < 0 or equipped_weapon >= items.size():
		return null
	
	return items[equipped_weapon]


## Get equipped armor
func get_equipped_armor() -> Dictionary:
	if equipped_armor < 0 or equipped_armor >= items.size():
		return null
	
	return items[equipped_armor]


## Find item by type
func find_item(item_type: String) -> int:
	for i in range(items.size()):
		if items[i].get("type", "") == item_type:
			return i
	return -1


## Find items by type
func find_items(item_type: String) -> Array:
	var result: Array = []
	for i in range(items.size()):
		if items[i].get("type", "") == item_type:
			result.append(i)
	return result


## Get the entity ID this component belongs to
func _get_entity_id() -> int:
	# This would be set by the ECS manager
	# For now, return -1
	return -1


func serialize() -> Dictionary:
	return {
		"items": items,
		"equipped_weapon": equipped_weapon,
		"equipped_armor": equipped_armor,
		"quick_slots": quick_slots
	}


func deserialize(data: Dictionary) -> void:
	if data.has("items"):
		items = data["items"]
	if data.has("equipped_weapon"):
		equipped_weapon = data["equipped_weapon"]
	if data.has("equipped_armor"):
		equipped_armor = data["equipped_armor"]
	if data.has("quick_slots"):
		quick_slots = data["quick_slots"]
