class_name AnimationSystem
extends ECSSystem

## Animation System - Manages Mixamo model animations

# Animation cache
var animation_cache: Dictionary = {}

# Active animations
var active_animations: Dictionary = {}


func _init() -> void:
	priority = 30  # Lower priority than AI


## Update animation system
func update(delta: float) -> void:
	if ecs_manager == null:
		return
	
	# Update all animation components
	var animation_entities = ecs_manager.get_entities_with_component("Animation")
	
	for entity_id in animation_entities:
		var animation = ecs_manager.get_component(entity_id, "Animation")
		if animation != null:
			update_animation(entity_id, animation, delta)


## Update a single animation component
func update_animation(entity_id: int, animation: AnimationComponent, delta: float) -> void:
	# Update animation component
	animation.update(delta)
	
	# Sync with actual AnimationPlayer if available
	if animation.animation_player != null:
		sync_animation_player(animation)
	
	# Update blend between animations
	update_blending(animation, delta)


## Sync animation player with component
func sync_animation_player(animation: AnimationComponent) -> void:
	if animation.animation_player == null:
		return
	
	# Set animation speed
	animation.animation_player.speed_scale = animation.animation_speed
	
	# Set loop mode
	if animation.loop_animations:
		animation.animation_player.loop_mode = Animation.LOOP_LINEAR
	else:
		animation.animation_player.loop_mode = Animation.END_STOP
	
	# Check if current animation matches state
	var expected_anim = animation.get_animation_name(animation.current_state)
	if animation.animation_player.current_animation != expected_anim:
		animation.animation_player.play(expected_anim)


## Update animation blending
func update_blending(animation: AnimationComponent, delta: float) -> void:
	if not animation.is_crossfading:
		return
	
	animation.crossfade_timer -= delta
	if animation.crossfade_timer <= 0:
		animation.is_crossfading = false


## Load a Mixamo animation
func load_mixamo_animation(animation_path: String) -> Animation:
	if animation_cache.has(animation_path):
		return animation_cache[animation_path]
	
	var animation = load(animation_path)
	if animation != null:
		animation_cache[animation_path] = animation
	
	return animation


## Register Mixamo animations for an entity
func register_mixamo_animations(entity_id: int, animation_map: Dictionary) -> void:
	if ecs_manager == null:
		return
	
	var animation = ecs_manager.get_component(entity_id, "Animation")
	if animation == null:
		return
	
	for state in animation_map:
		animation.register_mixamo_animation(state, animation_map[state])


## Set animation state for an entity
func set_animation_state(entity_id: int, state: AnimationComponent.AnimationState) -> void:
	if ecs_manager == null:
		return
	
	var animation = ecs_manager.get_component(entity_id, "Animation")
	if animation != null:
		animation.set_state(state)


## Play animation for an entity
func play_animation(entity_id: int, animation_name: String) -> void:
	if ecs_manager == null:
		return
	
	var animation = ecs_manager.get_component(entity_id, "Animation")
	if animation != null:
		animation.play_animation(animation_name)


## Get current animation state for an entity
func get_animation_state(entity_id: int) -> AnimationComponent.AnimationState:
	if ecs_manager == null:
		return AnimationComponent.AnimationState.IDLE
	
	var animation = ecs_manager.get_component(entity_id, "Animation")
	if animation != null:
		return animation.current_state
	
	return AnimationComponent.AnimationState.IDLE


## Update animation based on movement
func update_movement_animation(entity_id: int) -> void:
	if ecs_manager == null:
		return
	
	var movement = ecs_manager.get_component(entity_id, "Movement")
	var animation = ecs_manager.get_component(entity_id, "Animation")
	
	if movement == null or animation == null:
		return
	
	# Determine animation state based on movement
	if movement.is_sprinting:
		animation.set_state(AnimationComponent.AnimationState.RUN)
	elif movement.is_crouching:
		if movement.is_moving:
			animation.set_state(AnimationComponent.AnimationState.CROUCH)
		else:
			animation.set_state(AnimationComponent.AnimationState.IDLE)
	elif movement.is_moving:
		animation.set_state(AnimationComponent.AnimationState.WALK)
	elif not movement.is_grounded:
		if movement.velocity.y > 0:
			animation.set_state(AnimationComponent.AnimationState.JUMP)
		else:
			animation.set_state(AnimationComponent.AnimationState.FALL)
	else:
		animation.set_state(AnimationComponent.AnimationState.IDLE)


## Update animation based on combat
func update_combat_animation(entity_id: int) -> void:
	if ecs_manager == null:
		return
	
	var weapon = ecs_manager.get_component(entity_id, "Weapon")
	var animation = ecs_manager.get_component(entity_id, "Animation")
	
	if weapon == null or animation == null:
		return
	
	# Check for firing animation
	if weapon.is_firing:
		if weapon.weapon_type == WeaponComponent.WeaponType.MELEE:
			animation.set_state(AnimationComponent.AnimationState.ATTACK_MELEE)
		else:
			animation.set_state(AnimationComponent.AnimationState.ATTACK_RANGED)
	elif weapon.is_reloading:
		animation.set_state(AnimationComponent.AnimationState.RELOAD)


## Create animation events for Mixamo models
func create_animation_events(entity_id: int) -> void:
	if ecs_manager == null:
		return
	
	var animation = ecs_manager.get_component(entity_id, "Animation")
	if animation == null:
		return
	
	# Add common animation events
	# Footstep events
	animation.add_animation_event("walk", "footstep_left", 0.25)
	animation.add_animation_event("walk", "footstep_right", 0.75)
	animation.add_animation_event("run", "footstep_left", 0.2)
	animation.add_animation_event("run", "footstep_right", 0.6)
	
	# Attack events
	animation.add_animation_event("attack_melee", "melee_hit", 0.5)
	animation.add_animation_event("attack_ranged", "gun_fire", 0.3)
	
	# Reload events
	animation.add_animation_event("reload", "reload_start", 0.1)
	animation.add_animation_event("reload", "reload_end", 0.9)


## Handle animation event
func _on_animation_event(entity_id: int, event_name: String) -> void:
	match event_name:
		"footstep_left", "footstep_right":
			play_footstep_sound(entity_id)
			
		"melee_hit":
			# Apply melee damage
			apply_melee_damage(entity_id)
			
		"gun_fire":
			# Play gunshot sound
			play_gunshot_sound(entity_id)
			
		"reload_start":
			# Play reload sound
			play_reload_sound(entity_id, true)
			
		"reload_end":
			# Play reload finish sound
			play_reload_sound(entity_id, false)


## Play footstep sound
func play_footstep_sound(entity_id: int) -> void:
	# This would play a footstep sound at the entity's position
	pass


## Apply melee damage
func apply_melee_damage(entity_id: int) -> void:
	if ecs_manager == null:
		return
	
	var weapon = ecs_manager.get_component(entity_id, "Weapon")
	var transform = ecs_manager.get_component(entity_id, "Transform")
	
	if weapon == null or transform == null:
		return
	
	# Check for hits in melee range
	var hit_entities = weapon.check_melee_hit(transform.position, transform.rotation)
	
	# Apply damage to hit entities
	for target_id in hit_entities:
		var damage = ecs_manager.get_component(entity_id, "Damage")
		if damage != null:
			damage.deal_damage(target_id, "body")


## Play gunshot sound
func play_gunshot_sound(entity_id: int) -> void:
	# This would play a gunshot sound
	pass


## Play reload sound
func play_reload_sound(entity_id: int, is_start: bool) -> void:
	# This would play a reload sound
	pass
