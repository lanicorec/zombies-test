class_name HealthComponent
extends ECSComponent

## Health component - manages entity health, damage, and death

@export var max_health: float = 100.0
@export var current_health: float = 100.0
@export var armor: float = 0.0

# Damage multipliers
@export var headshot_multiplier: float = 2.0
@export var crit_multiplier: float = 1.5

# Invincibility frames
@export var invincible: bool = false
@export var invincibility_duration: float = 0.5
var invincibility_timer: float = 0.0

# Regeneration
@export var regenerate: bool = false
@export var regeneration_rate: float = 5.0
@export var regeneration_delay: float = 3.0
var regeneration_timer: float = 0.0

# Death state
@export var is_dead: bool = false

# Signals
signal health_changed(new_health: float, delta: float)
signal died(killer_id: int = -1)
signal damaged(amount: float, damage_type: String, source_id: int = -1)
signal healed(amount: float)


func _init(max_hp: float = 100.0) -> void:
	max_health = max_hp
	current_health = max_hp


## Take damage from a source
func take_damage(amount: float, damage_type: String = "normal", source_id: int = -1, hit_location: String = "body") -> float:
	if is_dead or invincible:
		return 0.0
	
	# Apply damage multipliers
	var final_amount: float = amount
	
	match hit_location:
		"head":
			final_amount *= headshot_multiplier
		"crit":
			final_amount *= crit_multiplier
		_:
			pass
	
	# Apply armor reduction
	if armor > 0:
		final_amount = max(0.0, final_amount - armor)
		armor = max(0.0, armor - (amount * 0.1)) # Armor degrades
	
	# Clamp to max health
	final_amount = min(final_amount, max_health)
	
	current_health = max(0.0, current_health - final_amount)
	
	# Emit signals
	damaged.emit(final_amount, damage_type, source_id)
	health_changed.emit(current_health, -final_amount)
	
	# Start invincibility timer
	if invincibility_duration > 0:
		invincible = true
		invincibility_timer = invincibility_duration
	
	# Start regeneration timer
	if regenerate:
		regeneration_timer = regeneration_delay
	
	# Check for death
	if current_health <= 0.0:
		die(source_id)
	
	return final_amount


## Heal the entity
func heal(amount: float, source_id: int = -1) -> float:
	if is_dead:
		return 0.0
	
	var actual_heal: float = min(amount, max_health - current_health)
	current_health += actual_heal
	
	health_changed.emit(current_health, actual_heal)
	healed.emit(actual_heal)
	
	return actual_heal


## Kill the entity
func die(killer_id: int = -1) -> void:
	if is_dead:
		return
	
	is_dead = true
	current_health = 0.0
	died.emit(killer_id)


## Revive the entity
func revive() -> void:
	is_dead = false
	current_health = max_health
	health_changed.emit(current_health, max_health)


## Update component (called by system)
func update(delta: float) -> void:
	# Update invincibility timer
	if invincible:
		invincibility_timer -= delta
		if invincibility_timer <= 0.0:
			invincible = false
	
	# Update regeneration
	if regenerate and not invincible and current_health < max_health:
		if regeneration_timer > 0:
			regeneration_timer -= delta
		else:
			var heal_amount: float = regeneration_rate * delta
			current_health = min(current_health + heal_amount, max_health)
			health_changed.emit(current_health, heal_amount)


func serialize() -> Dictionary:
	return {
		"max_health": max_health,
		"current_health": current_health,
		"armor": armor,
		"is_dead": is_dead
	}


func deserialize(data: Dictionary) -> void:
	if data.has("max_health"):
		max_health = data["max_health"]
	if data.has("current_health"):
		current_health = data["current_health"]
	if data.has("armor"):
		armor = data["armor"]
	if data.has("is_dead"):
		is_dead = data["is_dead"]
