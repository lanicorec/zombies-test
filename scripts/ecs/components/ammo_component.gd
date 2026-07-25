class_name AmmoComponent
extends ECSComponent

## Ammo Component - Manages ammunition for weapons

# Ammo types
@export var ammo_types: Dictionary = {}

# Current ammo counts
@export var current_ammo: Dictionary = {}

# Max ammo counts
@export var max_ammo: Dictionary = {}

# Reserve ammo
@export var reserve_ammo: Dictionary = {}

# Max reserve
@export var max_reserve: Dictionary = {}

# Signals
signal ammo_changed(ammo_type: String, new_count: int)
signal out_of_ammo(ammo_type: String)
signal ammo_picked_up(ammo_type: String, amount: int)


func _init() -> void:
	# Initialize with common ammo types
	ammo_types = {
		"pistol": true,
		"rifle": true,
		"shotgun": true,
		"sniper": true,
		"grenade": true,
		"rocket": true
	}
	
	# Set default ammo counts
	for ammo_type in ammo_types:
		current_ammo[ammo_type] = 0
		max_ammo[ammo_type] = get_default_max_ammo(ammo_type)
		reserve_ammo[ammo_type] = 0
		max_reserve[ammo_type] = get_default_max_reserve(ammo_type)


## Get default max ammo for type
func get_default_max_ammo(ammo_type: String) -> int:
	match ammo_type:
		"pistol":
			return 12
		"rifle":
			return 30
		"shotgun":
			return 8
		"sniper":
			return 5
		"grenade":
			return 1
		"rocket":
			return 1
		_:
			return 0


## Get default max reserve for type
func get_default_max_reserve(ammo_type: String) -> int:
	match ammo_type:
		"pistol":
			return 100
		"rifle":
			return 200
		"shotgun":
			return 50
		"sniper":
			return 20
		"grenade":
			return 10
		"rocket":
			return 10
		_:
			return 0


## Use ammo
func use_ammo(ammo_type: String, amount: int = 1) -> bool:
	if not ammo_types.has(ammo_type):
		return false
	
	if current_ammo[ammo_type] < amount:
		out_of_ammo.emit(ammo_type)
		return false
	
	current_ammo[ammo_type] -= amount
	ammo_changed.emit(ammo_type, current_ammo[ammo_type])
	
	return true


## Add ammo
func add_ammo(ammo_type: String, amount: int) -> int:
	if not ammo_types.has(ammo_type):
		return 0
	
	# First fill current ammo
	var space_in_current = max_ammo[ammo_type] - current_ammo[ammo_type]
	var added_to_current = min(amount, space_in_current)
	current_ammo[ammo_type] += added_to_current
	amount -= added_to_current
	
	# Then add to reserve
	if amount > 0:
		var space_in_reserve = max_reserve[ammo_type] - reserve_ammo[ammo_type]
		var added_to_reserve = min(amount, space_in_reserve)
		reserve_ammo[ammo_type] += added_to_reserve
		amount -= added_to_reserve
	
	if added_to_current > 0 or added_to_reserve > 0:
		ammo_changed.emit(ammo_type, current_ammo[ammo_type])
		if added_to_current > 0 or added_to_reserve > 0:
			ammo_picked_up.emit(ammo_type, added_to_current + added_to_reserve)
	
	return added_to_current + added_to_reserve


## Reload from reserve
func reload(ammo_type: String) -> int:
	if not ammo_types.has(ammo_type):
		return 0
	
	if reserve_ammo[ammo_type] <= 0:
		return 0
	
	var space_in_current = max_ammo[ammo_type] - current_ammo[ammo_type]
	var ammo_to_reload = min(space_in_current, reserve_ammo[ammo_type])
	
	current_ammo[ammo_type] += ammo_to_reload
	reserve_ammo[ammo_type] -= ammo_to_reload
	
	ammo_changed.emit(ammo_type, current_ammo[ammo_type])
	
	return ammo_to_reload


## Get current ammo for type
func get_ammo(ammo_type: String) -> int:
	if ammo_types.has(ammo_type):
		return current_ammo[ammo_type]
	return 0


## Get reserve ammo for type
func get_reserve(ammo_type: String) -> int:
	if ammo_types.has(ammo_type):
		return reserve_ammo[ammo_type]
	return 0


## Get total ammo for type
func get_total_ammo(ammo_type: String) -> int:
	if ammo_types.has(ammo_type):
		return current_ammo[ammo_type] + reserve_ammo[ammo_type]
	return 0


## Has ammo
func has_ammo(ammo_type: String, amount: int = 1) -> bool:
	if not ammo_types.has(ammo_type):
		return false
	return current_ammo[ammo_type] >= amount


## Has any ammo (current or reserve)
func has_any_ammo(ammo_type: String) -> bool:
	if not ammo_types.has(ammo_type):
		return false
	return current_ammo[ammo_type] > 0 or reserve_ammo[ammo_type] > 0


## Set ammo type max
func set_max_ammo(ammo_type: String, max_current: int, max_reserve: int) -> void:
	if not ammo_types.has(ammo_type):
		ammo_types[ammo_type] = true
		current_ammo[ammo_type] = 0
		
	max_ammo[ammo_type] = max_current
	max_reserve[ammo_type] = max_reserve


func serialize() -> Dictionary:
	return {
		"current_ammo": current_ammo,
		"reserve_ammo": reserve_ammo
	}


func deserialize(data: Dictionary) -> void:
	if data.has("current_ammo"):
		current_ammo = data["current_ammo"]
	if data.has("reserve_ammo"):
		reserve_ammo = data["reserve_ammo"]
