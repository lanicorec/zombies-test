class_name PowerupComponent
extends ECSComponent

## Powerup Component - Manages powerup properties

# Powerup type
@export var powerup_type: int = 0  # PowerupType enum

# Powerup name
@export var name: String = "Powerup"

# Powerup description
@export var description: String = ""

# Powerup value
@export var value: float = 0.0

# Duration (0 = instant)
@export var duration: float = 0.0

# Current duration (counts down)
@export var current_duration: float = 0.0

# Whether powerup is active
@export var is_active: bool = false

# Whether powerup has been collected
@export var is_collected: bool = false

# Spawn time
@export var spawn_time: float = 0.0

# Respawn time
@export var respawn_time: float = 30.0

# Cooldown
@export var cooldown: float = 0.0

# Visual effects
@export var glow_intensity: float = 1.0
@export var pulse_speed: float = 2.0
@export var rotation_speed: Vector3 = Vector3(0, 1.0, 0)

# Signals
signal collected(player_id: int)
signal activated(player_id: int)
signal expired()
signal respawning()


func _init(powerup_type_param: int = 0) -> void:
	powerup_type = powerup_type_param


## Update powerup
func update(delta: float) -> void:
	# Update cooldown
	if cooldown > 0:
		cooldown -= delta
		if cooldown <= 0:
			# Respawn
			is_collected = false
			is_active = false
			respawning.emit()
	
	# Update current duration
	if is_active and current_duration > 0:
		current_duration -= delta
		if current_duration <= 0:
			is_active = false
			expired.emit()


## Activate powerup
func activate(player_id: int) -> void:
	is_active = true
	current_duration = duration
	is_collected = true
	activated.emit(player_id)


## Collect powerup
func collect(player_id: int) -> bool:
	if is_collected:
		return false
	
	is_collected = true
	collected.emit(player_id)
	
	# Start cooldown
	cooldown = respawn_time
	
	return true


## Reset powerup
func reset() -> void:
	is_collected = false
	is_active = false
	current_duration = duration
	cooldown = 0.0


func serialize() -> Dictionary:
	return {
		"powerup_type": powerup_type,
		"name": name,
		"description": description,
		"value": value,
		"duration": duration,
		"current_duration": current_duration,
		"is_active": is_active,
		"is_collected": is_collected,
		"spawn_time": spawn_time,
		"respawn_time": respawn_time
	}


func deserialize(data: Dictionary) -> void:
	if data.has("powerup_type"):
		powerup_type = data["powerup_type"]
	if data.has("name"):
		name = data["name"]
	if data.has("description"):
		description = data["description"]
	if data.has("value"):
		value = data["value"]
	if data.has("duration"):
		duration = data["duration"]
		current_duration = data.get("current_duration", duration)
	if data.has("is_active"):
		is_active = data["is_active"]
	if data.has("is_collected"):
		is_collected = data["is_collected"]
	if data.has("spawn_time"):
		spawn_time = data["spawn_time"]
	if data.has("respawn_time"):
		respawn_time = data["respawn_time"]
