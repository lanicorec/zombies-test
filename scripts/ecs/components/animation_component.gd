class_name AnimationComponent
extends ECSComponent

## Animation component - manages Mixamo model animations

# Animation states
@export enum AnimationState {
	IDLE,
	WALK,
	RUN,
	CROUCH,
	JUMP,
	FALL,
	ATTACK_MELEE,
	ATTACK_RANGED,
	RELOAD,
	HIT,
	DEATH,
	STUNNED,
	INTERACT,
	DANCE,
	CUSTOM
}

# Current animation state
@export var current_state: AnimationState = AnimationState.IDLE
@export var previous_state: AnimationState = AnimationState.IDLE

# Animation player reference
@export var animation_player: AnimationPlayer = null

# Skeleton reference for Mixamo models
@export var skeleton: Skeleton3D = null

# Animation library
@export var animation_library: Dictionary = {}

# Blend parameters
@export var blend_speed: float = 10.0
@export var current_blend: float = 0.0

# Animation speed
@export var animation_speed: float = 1.0

# Loop settings
@export var loop_animations: bool = true

# Crossfade settings
@export var crossfade_duration: float = 0.2
@export var is_crossfading: bool = false
@export var crossfade_timer: float = 0.0

# Animation events
@export var animation_events: Dictionary = {}

# Signals
signal animation_changed(old_state: AnimationState, new_state: AnimationState)
signal animation_finished(animation_name: String)
signal animation_event(event_name: String)


func _init() -> void:
	# Initialize default animation library
	animation_library = {
		AnimationState.IDLE: "idle",
		AnimationState.WALK: "walk",
		AnimationState.RUN: "run",
		AnimationState.CROUCH: "crouch",
		AnimationState.JUMP: "jump",
		AnimationState.FALL: "fall",
		AnimationState.ATTACK_MELEE: "attack_melee",
		AnimationState.ATTACK_RANGED: "attack_ranged",
		AnimationState.RELOAD: "reload",
		AnimationState.HIT: "hit",
		AnimationState.DEATH: "death",
		AnimationState.STUNNED: "stunned",
		AnimationState.INTERACT: "interact",
		AnimationState.DANCE: "dance"
	}


## Set animation state
func set_state(new_state: AnimationState, force: bool = false) -> void:
	if current_state == new_state and not force:
		return
	
	previous_state = current_state
	current_state = new_state
	
	# Play the animation
	play_animation(get_animation_name(new_state))
	
	animation_changed.emit(previous_state, new_state)


## Get animation name from state
func get_animation_name(state: AnimationState) -> String:
	if animation_library.has(state):
		return animation_library[state]
	return ""


## Play animation by name
func play_animation(animation_name: String) -> void:
	if animation_player == null:
		return
	
	if animation_player.current_animation == animation_name:
		return
	
	# Start crossfade
	is_crossfading = true
	crossfade_timer = crossfade_duration
	
	animation_player.play(animation_name)
	animation_player.speed_scale = animation_speed
	animation_player.loop_mode = Animation.LOOP_LINEAR if loop_animations else Animation.END_STOP


## Queue animation (play after current finishes)
func queue_animation(animation_name: String) -> void:
	if animation_player == null:
		return
	
	animation_player.queue(animation_name)


## Stop current animation
func stop() -> void:
	if animation_player != null:
		animation_player.stop()


## Update animation component
func update(delta: float) -> void:
	# Update crossfade
	if is_crossfading:
		crossfade_timer -= delta
		if crossfade_timer <= 0.0:
			is_crossfading = false
	
	# Check for animation events
	if animation_player != null and animation_player.is_active():
		var current_anim = animation_player.current_animation
		var current_pos = animation_player.current_animation_position
		
		if animation_events.has(current_anim):
			var events = animation_events[current_anim]
			for event in events:
				if current_pos >= event["time"] and not event.get("triggered", false):
					event["triggered"] = true
					animation_event.emit(event["name"])


## Add animation event
func add_animation_event(animation_name: String, event_name: String, time: float) -> void:
	if not animation_events.has(animation_name):
		animation_events[animation_name] = []
	
	animation_events[animation_name].append({
		"name": event_name,
		"time": time,
		"triggered": false
	})


## Clear animation events
func clear_animation_events(animation_name: String = "") -> void:
	if animation_name == "":
		animation_events.clear()
	elif animation_events.has(animation_name):
		animation_events[animation_name].clear()


## Set animation speed
func set_speed(speed: float) -> void:
	animation_speed = speed
	if animation_player != null:
		animation_player.speed_scale = speed


## Set loop mode
func set_loop(loop: bool) -> void:
	loop_animations = loop
	if animation_player != null:
		animation_player.loop_mode = Animation.LOOP_LINEAR if loop else Animation.END_STOP


## Register Mixamo animation
func register_mixamo_animation(state: AnimationState, animation_name: String) -> void:
	animation_library[state] = animation_name


func serialize() -> Dictionary:
	return {
		"current_state": current_state,
		"animation_speed": animation_speed,
		"loop_animations": loop_animations,
		"crossfade_duration": crossfade_duration,
		"animation_library": animation_library
	}


func deserialize(data: Dictionary) -> void:
	if data.has("current_state"):
		current_state = data["current_state"]
	if data.has("animation_speed"):
		animation_speed = data["animation_speed"]
	if data.has("loop_animations"):
		loop_animations = data["loop_animations"]
	if data.has("crossfade_duration"):
		crossfade_duration = data["crossfade_duration"]
	if data.has("animation_library"):
		animation_library = data["animation_library"]
