class_name MovementComponent
extends ECSComponent

## Movement component - handles entity movement properties

# Movement speed
@export var move_speed: float = 5.0
@export var sprint_speed: float = 8.0
@export var crouch_speed: float = 2.5
@export var current_speed: float = 5.0

# Movement state
@export var is_moving: bool = false
@export var is_sprinting: bool = false
@export var is_crouching: bool = false

# Movement direction (normalized)
@export var direction: Vector3 = Vector3.ZERO

# Acceleration and deceleration
@export var acceleration: float = 10.0
@export var deceleration: float = 10.0

# Jump properties
@export var can_jump: bool = false
@export var jump_force: float = 5.0
@export var is_jumping: bool = false
@export var gravity: float = 9.8
@export var gravity_scale: float = 1.0

# Ground detection
@export var is_grounded: bool = true
@export var ground_check_distance: float = 0.1

# Rotation
@export var rotate_towards_movement: bool = true
@export var rotation_speed: float = 10.0

# Movement mode
@export enum MovementMode { WALK, RUN, CROUCH, FLY, SWIM }
@export var movement_mode: MovementMode = MovementMode.WALK

# Stamina for sprinting
@export var max_stamina: float = 100.0
@export var current_stamina: float = 100.0
@export var stamina_regen_rate: float = 20.0
@export var stamina_drain_rate: float = 30.0

# Signals
signal movement_started(direction: Vector3)
signal movement_stopped()
signal jumped()
signal landed()
signal stamina_changed(new_stamina: float)


func _init(speed: float = 5.0) -> void:
	move_speed = speed
	current_speed = speed


## Set movement direction
func set_direction(new_direction: Vector3) -> void:
	direction = new_direction
	is_moving = direction.length_squared() > 0.01
	
	if is_moving:
		movement_started.emit(direction)
	else:
		movement_stopped.emit()


## Jump
func jump() -> bool:
	if not can_jump or not is_grounded:
		return false
	
	is_jumping = true
	is_grounded = false
	jumped.emit()
	return true


## Land
func land() -> void:
	is_jumping = false
	is_grounded = true
	landed.emit()


## Set sprinting state
func set_sprinting(sprinting: bool) -> void:
	is_sprinting = sprinting
	if sprinting:
		current_speed = sprint_speed
	else:
		current_speed = move_speed


## Set crouching state
func set_crouching(crouching: bool) -> void:
	is_crouching = crouching
	if crouching:
		current_speed = crouch_speed
		movement_mode = MovementMode.CROUCH
	else:
		current_speed = move_speed
		movement_mode = MovementMode.WALK


## Update stamina
func update_stamina(delta: float) -> void:
	if is_sprinting and is_moving:
		current_stamina = max(0.0, current_stamina - stamina_drain_rate * delta)
		stamina_changed.emit(current_stamina)
		
		if current_stamina <= 0.0:
			set_sprinting(false)
	elif not is_sprinting and current_stamina < max_stamina:
		current_stamina = min(max_stamina, current_stamina + stamina_regen_rate * delta)
		stamina_changed.emit(current_stamina)


func serialize() -> Dictionary:
	return {
		"move_speed": move_speed,
		"sprint_speed": sprint_speed,
		"crouch_speed": crouch_speed,
		"current_speed": current_speed,
		"is_moving": is_moving,
		"is_sprinting": is_sprinting,
		"is_crouching": is_crouching,
		"direction": direction,
		"is_grounded": is_grounded,
		"current_stamina": current_stamina,
		"max_stamina": max_stamina
	}


func deserialize(data: Dictionary) -> void:
	if data.has("move_speed"):
		move_speed = data["move_speed"]
	if data.has("sprint_speed"):
		sprint_speed = data["sprint_speed"]
	if data.has("crouch_speed"):
		crouch_speed = data["crouch_speed"]
	if data.has("current_speed"):
		current_speed = data["current_speed"]
	if data.has("is_moving"):
		is_moving = data["is_moving"]
	if data.has("is_sprinting"):
		is_sprinting = data["is_sprinting"]
	if data.has("is_crouching"):
		is_crouching = data["is_crouching"]
	if data.has("direction"):
		direction = data["direction"]
	if data.has("is_grounded"):
		is_grounded = data["is_grounded"]
	if data.has("current_stamina"):
		current_stamina = data["current_stamina"]
	if data.has("max_stamina"):
		max_stamina = data["max_stamina"]
