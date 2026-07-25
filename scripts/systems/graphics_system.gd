class_name GraphicsSystem
extends Node

## Graphics System - Manages visual effects and graphics polish

# Post-processing effects
@export var use_post_processing: bool = true
@export var use_bloom: bool = true
@export var use_ssao: bool = true
@export var use_color_correction: bool = true
@export var use_dof: bool = true
@export var use_motion_blur: bool = false

# Bloom settings
@export var bloom_intensity: float = 0.5
@export var bloom_threshold: float = 0.8
@export var bloom_blur_iterations: int = 4

# SSAO settings
@export var ssao_intensity: float = 1.0
@export var ssao_radius: float = 0.5
@export var ssao_bias: float = 0.01

# Color correction settings
@export var color_correction_brightness: float = 1.0
@export var color_correction_contrast: float = 1.0
@export var color_correction_saturation: float = 1.0
@export var color_correction_hue: float = 0.0

# Depth of field settings
@export var dof_focus_distance: float = 5.0
@export var dof_focus_range: float = 2.0
@export var dof_blur_amount: float = 0.1

# Motion blur settings
@export var motion_blur_amount: float = 0.1

# Ambient occlusion
@export var ambient_occlusion_enabled: bool = true
@export var ambient_occlusion_intensity: float = 1.0

# Shadows
@export var shadow_quality: int = 2  # 0 = Low, 1 = Medium, 2 = High, 3 = Ultra
@export var shadow_distance: float = 50.0
@export var shadow_cascades: int = 4

# Anti-aliasing
@export var anti_aliasing_mode: int = 2  # 0 = None, 1 = FXAA, 2 = MSAA, 3 = TSAA

# Rendering
@export var render_scale: float = 1.0

# Environment
@export var environment: Environment = null
@export var sky: Sky = null
@export var fog_enabled: bool = false
@export var fog_density: float = 0.01
@export var fog_color: Color = Color(0.5, 0.5, 0.5)
@export var fog_height: float = 10.0

# Lighting
@export var exposure: float = 1.0
@export var gamma_correction: bool = true

# Particle effects
@export var particle_quality: int = 2  # 0 = Low, 1 = Medium, 2 = High

# References
var viewport: Viewport = null
var world: WorldEnvironment = null

# Effect nodes
var bloom_node: Node = null
var ssao_node: Node = null
var color_correction_node: Node = null
var dof_node: Node = null
var motion_blur_node: Node = null

# Signals
signal graphics_settings_changed()


func _ready() -> void:
	# Get references
	viewport = get_viewport()
	
	# Find world environment
	world = get_node_or_null("/root/MainLevel/World/WorldEnvironment")
	
	# Setup post-processing effects
	setup_post_processing()
	
	# Apply graphics settings
	apply_graphics_settings()


## Setup post-processing effects
func setup_post_processing() -> void:
	if not use_post_processing:
		return
	
	# Create post-processing nodes
	if use_bloom:
		bloom_node = setup_bloom()
		
	if use_ssao:
		ssao_node = setup_ssao()
		
	if use_color_correction:
		color_correction_node = setup_color_correction()
		
	if use_dof:
		dof_node = setup_dof()
		
	if use_motion_blur:
		motion_blur_node = setup_motion_blur()


## Setup bloom effect
func setup_bloom() -> Node:
	# This would create a bloom effect node
	# For now, this is a placeholder
	return null


## Setup SSAO effect
func setup_ssao() -> Node:
	# This would create a screen-space ambient occlusion node
	# For now, this is a placeholder
	return null


## Setup color correction
func setup_color_correction() -> Node:
	# This would create a color correction node
	# For now, this is a placeholder
	return null


## Setup depth of field
func setup_dof() -> Node:
	# This would create a depth of field node
	# For now, this is a placeholder
	return null


## Setup motion blur
func setup_motion_blur() -> Node:
	# This would create a motion blur node
	# For now, this is a placeholder
	return null


## Apply graphics settings
func apply_graphics_settings() -> void:
	# Apply anti-aliasing
	apply_anti_aliasing()
	
	# Apply shadows
	apply_shadow_settings()
	
	# Apply environment
	apply_environment_settings()
	
	# Apply fog
	apply_fog_settings()
	
	# Apply post-processing
	apply_post_processing_settings()


## Apply anti-aliasing
func apply_anti_aliasing() -> void:
	if viewport == null:
		return
	
	# Set anti-aliasing mode
	match anti_aliasing_mode:
		0:  # None
			viewport.anti_aliasing_mode_3d = Viewport.ANTI_ALIASING_NONE
			
		1:  # FXAA
			viewport.anti_aliasing_mode_3d = Viewport.ANTI_ALIASING_FXAA
			
		2:  # MSAA
			viewport.anti_aliasing_mode_3d = Viewport.ANTI_ALIASING_MSAA
			
		3:  # TSAA
			viewport.anti_aliasing_mode_3d = Viewport.ANTI_ALIASING_TSAA


## Apply shadow settings
func apply_shadow_settings() -> void:
	# Configure shadow quality
	match shadow_quality:
		0:  # Low
			ProjectSettings.set("rendering/shadows/directional_light_shadow_mode", 0)
			ProjectSettings.set("rendering/shadows/omni_light_shadow_mode", 0)
			ProjectSettings.set("rendering/shadows/spot_light_shadow_mode", 0)
			
		1:  # Medium
			ProjectSettings.set("rendering/shadows/directional_light_shadow_mode", 1)
			ProjectSettings.set("rendering/shadows/omni_light_shadow_mode", 1)
			ProjectSettings.set("rendering/shadows/spot_light_shadow_mode", 1)
			
		2:  # High
			ProjectSettings.set("rendering/shadows/directional_light_shadow_mode", 2)
			ProjectSettings.set("rendering/shadows/omni_light_shadow_mode", 2)
			ProjectSettings.set("rendering/shadows/spot_light_shadow_mode", 2)
			
		3:  # Ultra
			ProjectSettings.set("rendering/shadows/directional_light_shadow_mode", 3)
			ProjectSettings.set("rendering/shadows/omni_light_shadow_mode", 3)
			ProjectSettings.set("rendering/shadows/spot_light_shadow_mode", 3)
	
	# Set shadow distance
	ProjectSettings.set("rendering/shadows/directional_light_shadow_distance", shadow_distance)
	
	# Set shadow cascades
	ProjectSettings.set("rendering/shadows/directional_light_cascades", shadow_cascades)


## Apply environment settings
func apply_environment_settings() -> void:
	if world == null:
		return
	
	# Set environment
	if environment != null:
		world.environment = environment
		
	# Set sky
	if sky != null:
		world.sky = sky


## Apply fog settings
func apply_fog_settings() -> void:
	if world == null:
		return
	
	# Enable/disable fog
	world.fog_enabled = fog_enabled
	
	if fog_enabled:
		world.fog_density = fog_density
		world.fog_color = fog_color
		world.fog_height = fog_height


## Apply post-processing settings
func apply_post_processing_settings() -> void:
	# Apply bloom settings
	if use_bloom and bloom_node != null:
		# Would configure bloom effect
		pass
	
	# Apply SSAO settings
	if use_ssao and ssao_node != null:
		# Would configure SSAO effect
		pass
	
	# Apply color correction settings
	if use_color_correction and color_correction_node != null:
		# Would configure color correction
		pass
	
	# Apply DOF settings
	if use_dof and dof_node != null:
		# Would configure depth of field
		pass
	
	# Apply motion blur settings
	if use_motion_blur and motion_blur_node != null:
		# Would configure motion blur
		pass


## Create particle effect
func create_particle_effect(effect_type: String, position: Vector3, direction: Vector3 = Vector3.ZERO) -> GPUParticles3D:
	var particle_scene = preload("res://scenes/effects/%s.tscn" % effect_type)
	if particle_scene == null:
		return null
	
	var particles = particle_scene.instantiate()
	if particles is GPUParticles3D:
		particles.global_position = position
		particles.direction = direction
		get_tree().root.add_child(particles)
		
		# Auto-queue free when finished
		particles.finish_timeout = 5.0
		particles.connect("finished", Callable(particles, "queue_free"))
		
		return particles
	
	particles.queue_free()
	return null


## Create blood effect
func create_blood_effect(position: Vector3, direction: Vector3 = Vector3.ZERO) -> void:
	create_particle_effect("blood", position, direction)


## Create explosion effect
func create_explosion_effect(position: Vector3, scale: float = 1.0) -> void:
	# Create explosion particles
	var particles = create_particle_effect("explosion", position)
	if particles != null:
		particles.scale = Vector3(scale, scale, scale)
	
	# Create shockwave effect
	create_particle_effect("shockwave", position)


## Create muzzle flash
func create_muzzle_flash(position: Vector3, direction: Vector3 = Vector3.FORWARD) -> void:
	create_particle_effect("muzzle_flash", position, direction)


## Create bullet tracer
func create_bullet_tracer(start_pos: Vector3, end_pos: Vector3) -> void:
	# Create a line of particles from start to end
	var direction = (end_pos - start_pos).normalized()
	var distance = start_pos.distance_to(end_pos)
	
	# Create tracer at start position
	create_particle_effect("bullet_tracer", start_pos, direction)


## Create hit marker
func create_hit_marker(position: Vector3, is_headshot: bool = false) -> void:
	if is_headshot:
		create_particle_effect("hit_marker_headshot", position)
	else:
		create_particle_effect("hit_marker", position)


## Create screen shake
func create_screen_shake(intensity: float = 1.0, duration: float = 0.5) -> void:
	var camera = get_viewport().get_camera_3d()
	if camera == null:
		return
	
	# This would be implemented with a camera shake script
	# For now, this is a placeholder
	pass


## Create slow motion effect
func create_slow_motion(duration: float = 2.0, scale: float = 0.5) -> void:
	# Set engine time scale
	Engine.time_scale = scale
	
	# Reset after duration
	get_tree().create_timer(duration).timeout.connect(func():
		Engine.time_scale = 1.0
	)


## Create screen fade
func create_screen_fade(fade_in: bool = true, duration: float = 1.0, color: Color = Color.BLACK) -> void:
	# This would be implemented with a canvas layer and color rect
	# For now, this is a placeholder
	pass


## Create damage indicator
func create_damage_indicator(direction: Vector2, amount: float) -> void:
	# This would create a UI element showing damage direction and amount
	# For now, this is a placeholder
	pass


## Create kill feed entry
func create_kill_feed_entry(killer: String, victim: String, weapon: String = "") -> void:
	# This would add an entry to the kill feed UI
	# For now, this is a placeholder
	pass


## Create notification
func create_notification(text: String, duration: float = 3.0, color: Color = Color.WHITE) -> void:
	# This would create a notification popup
	# For now, this is a placeholder
	pass


## Set graphics quality preset
func set_graphics_quality(preset: String) -> void:
	match preset:
		"low":
			use_post_processing = false
			use_bloom = false
			use_ssao = false
			use_color_correction = false
			use_dof = false
			use_motion_blur = false
			
			anti_aliasing_mode = 0
			shadow_quality = 0
			particle_quality = 0
			
			bloom_intensity = 0.3
			ssao_intensity = 0.5
			
			
		"medium":
			use_post_processing = true
			use_bloom = true
			use_ssao = false
			use_color_correction = true
			use_dof = false
			use_motion_blur = false
			
			anti_aliasing_mode = 1
			shadow_quality = 1
			particle_quality = 1
			
			bloom_intensity = 0.5
			ssao_intensity = 0.0
			
			
		"high":
			use_post_processing = true
			use_bloom = true
			use_ssao = true
			use_color_correction = true
			use_dof = true
			use_motion_blur = false
			
			anti_aliasing_mode = 2
			shadow_quality = 2
			particle_quality = 2
			
			bloom_intensity = 0.7
			ssao_intensity = 1.0
			
			
		"ultra":
			use_post_processing = true
			use_bloom = true
			use_ssao = true
			use_color_correction = true
			use_dof = true
			use_motion_blur = true
			
			anti_aliasing_mode = 3
			shadow_quality = 3
			particle_quality = 2
			
			bloom_intensity = 1.0
			ssao_intensity = 1.5
			
			
		"custom":
			# Use current settings
			pass
	
	# Apply settings
	apply_graphics_settings()
	
	# Emit signal
	graphics_settings_changed.emit()


## Get graphics quality preset
func get_graphics_quality_preset() -> String:
	if not use_post_processing:
		return "low"
	
	if use_bloom and use_ssao and use_dof and anti_aliasing_mode >= 2:
		return "ultra"
	
	if use_bloom and use_ssao and anti_aliasing_mode >= 1:
		return "high"
	
	if use_bloom and anti_aliasing_mode >= 1:
		return "medium"
	
	return "custom"


## Toggle post-processing
func toggle_post_processing(enabled: bool) -> void:
	use_post_processing = enabled
	apply_graphics_settings()
	graphics_settings_changed.emit()


## Toggle bloom
func toggle_bloom(enabled: bool) -> void:
	use_bloom = enabled
	apply_graphics_settings()
	graphics_settings_changed.emit()


## Toggle SSAO
func toggle_ssao(enabled: bool) -> void:
	use_ssao = enabled
	apply_graphics_settings()
	graphics_settings_changed.emit()


## Toggle color correction
func toggle_color_correction(enabled: bool) -> void:
	use_color_correction = enabled
	apply_graphics_settings()
	graphics_settings_changed.emit()


## Toggle depth of field
func toggle_dof(enabled: bool) -> void:
	use_dof = enabled
	apply_graphics_settings()
	graphics_settings_changed.emit()


## Toggle motion blur
func toggle_motion_blur(enabled: bool) -> void:
	use_motion_blur = enabled
	apply_graphics_settings()
	graphics_settings_changed.emit()


## Set render scale
func set_render_scale(scale: float) -> void:
	render_scale = clamp(scale, 0.5, 2.0)
	
	if viewport != null:
		viewport.size_scale_3d = render_scale
	
	graphics_settings_changed.emit()


## Set exposure
func set_exposure(value: float) -> void:
	exposure = clamp(value, 0.1, 5.0)
	
	if world != null and world.environment != null:
		world.environment.tonemap_exposure = exposure
	
	graphics_settings_changed.emit()


## Set gamma correction
func set_gamma_correction(enabled: bool) -> void:
	gamma_correction = enabled
	
	if world != null and world.environment != null:
		world.environment.tonemap_gamma = 1.0 / 2.2 if enabled else 1.0
	
	graphics_settings_changed.emit()
