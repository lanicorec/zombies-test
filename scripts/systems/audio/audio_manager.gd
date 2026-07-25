class_name AudioManager
extends Node

## Audio Manager - Central audio system for sound effects and music

# Audio streams (loaded on demand)
var audio_streams: Dictionary = {}

# Audio players
var sfx_players: Array = []
var music_players: Array = []

# Current music
var current_music: String = ""
var music_volume: float = 1.0
var sfx_volume: float = 1.0
var master_volume: float = 1.0

# Music fade
var is_fading: bool = false
var fade_target: float = 0.0
var fade_duration: float = 1.0
var fade_timer: float = 0.0

# Audio settings
@export var max_sfx_players: int = 16
@export var music_crossfade_duration: float = 1.0

# Audio groups
@export enum AudioGroup { MASTER, MUSIC, SFX, AMBIENT, VOICE, UI }

# Signals
signal music_started(music_name: String)
signal music_stopped()
signal music_faded_out()
signal sfx_played(sfx_name: String)
signal volume_changed(group: AudioGroup, volume: float)


func _ready() -> void:
	# Initialize audio players
	for i in range(max_sfx_players):
		var player = AudioStreamPlayer3D.new()
		player.name = "SFX_Player_%d" % i
		player.bus = "SFX"
		add_child(player)
		sfx_players.append(player)
	
	# Initialize music players
	for i in range(2):  # Two for crossfading
		var player = AudioStreamPlayer.new()
		player.name = "Music_Player_%d" % i
		player.bus = "Music"
		add_child(player)
		music_players.append(player)
	
	# Set default volumes
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), linear_to_db(master_volume))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"), linear_to_db(music_volume))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("SFX"), linear_to_db(sfx_volume))


func _process(delta: float) -> void:
	# Update fade
	if is_fading:
		fade_timer += delta
		var progress = min(1.0, fade_timer / fade_duration)
		
		for player in music_players:
			player.volume_db = lerp_db(player.volume_db, linear_to_db(fade_target), progress)
		
		if fade_timer >= fade_duration:
			is_fading = false
			if fade_target == 0.0:
				music_faded_out.emit()


## Play a sound effect
func play_sfx(sfx_name: String, position: Vector3 = Vector3.ZERO, volume: float = 1.0, pitch: float = 1.0) -> AudioStreamPlayer3D:
	# Find an available SFX player
	for player in sfx_players:
		if not player.playing:
			return _play_sfx_on_player(player, sfx_name, position, volume, pitch)
	
	# All players busy, use the first one (or create a new one)
	if sfx_players.size() < max_sfx_players:
		var new_player = AudioStreamPlayer3D.new()
		new_player.name = "SFX_Player_%d" % sfx_players.size()
		new_player.bus = "SFX"
		add_child(new_player)
		sfx_players.append(new_player)
		return _play_sfx_on_player(new_player, sfx_name, position, volume, pitch)
	
	# Use first player and stop current playback
	return _play_sfx_on_player(sfx_players[0], sfx_name, position, volume, pitch)


## Play SFX on a specific player
func _play_sfx_on_player(player: AudioStreamPlayer3D, sfx_name: String, position: Vector3, volume: float, pitch: float) -> AudioStreamPlayer3D:
	# Load audio stream
	var stream = load_audio_stream(sfx_name)
	if stream == null:
		return null
	
	# Configure player
	player.stream = stream
	player.volume_db = linear_to_db(volume * sfx_volume * master_volume)
	player.pitch_scale = pitch
	player.position = position
	
	# Play
	player.play()
	sfx_played.emit(sfx_name)
	
	return player


## Play music
func play_music(music_name: String, fade_duration_param: float = -1.0, loop: bool = true) -> void:
	if current_music == music_name:
		return
	
	# Load music stream
	var stream = load_audio_stream(music_name)
	if stream == null:
		return
	
	# Determine which player to use
	var active_player_index = 0
	if music_players[0].playing:
		active_player_index = 1
	
	var new_player = music_players[active_player_index]
	var old_player = music_players[1 - active_player_index]
	
	# Set up new player
	new_player.stream = stream
	new_player.volume_db = linear_to_db(0.0)
	new_player.loop = loop
	
	# Start fading
	if fade_duration_param > 0:
		fade_duration = fade_duration_param
	
	is_fading = true
	fade_target = music_volume * master_volume
	fade_timer = 0.0
	
	# Start new player
	new_player.play()
	
	# Stop old player after fade
	if old_player.playing:
		# Fade out old player
		old_player.volume_db = linear_to_db(music_volume * master_volume)
		# Will be stopped after fade completes
	
	current_music = music_name
	music_started.emit(music_name)


## Stop music
func stop_music(fade: bool = true) -> void:
	if current_music == "":
		return
	
	if fade:
		is_fading = true
		fade_target = 0.0
		fade_timer = 0.0
	else:
		for player in music_players:
			player.stop()
		current_music = ""
		music_stopped.emit()


## Pause music
func pause_music() -> void:
	for player in music_players:
		if player.playing:
			player.pause()


## Resume music
func resume_music() -> void:
	for player in music_players:
		if player.paused:
			player.play()


## Set volume for a group
func set_volume(group: AudioGroup, volume: float) -> void:
	volume = clamp(volume, 0.0, 1.0)
	
	match group:
		AudioGroup.MASTER:
			master_volume = volume
			AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), linear_to_db(volume))
			
		AudioGroup.MUSIC:
			music_volume = volume
			AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"), linear_to_db(volume))
			
		AudioGroup.SFX:
			sfx_volume = volume
			AudioServer.set_bus_volume_db(AudioServer.get_bus_index("SFX"), linear_to_db(volume))
			
		AudioGroup.AMBIENT:
			AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Ambient"), linear_to_db(volume))
			
		AudioGroup.VOICE:
			AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Voice"), linear_to_db(volume))
			
		AudioGroup.UI:
			AudioServer.set_bus_volume_db(AudioServer.get_bus_index("UI"), linear_to_db(volume))
	
	volume_changed.emit(group, volume)


## Get volume for a group
func get_volume(group: AudioGroup) -> float:
	match group:
		AudioGroup.MASTER:
			return master_volume
		AudioGroup.MUSIC:
			return music_volume
		AudioGroup.SFX:
			return sfx_volume
		_:
			return 1.0


## Load audio stream
func load_audio_stream(name: String) -> AudioStream:
	if audio_streams.has(name):
		return audio_streams[name]
	
	# Try different extensions
	var paths = [
		"res://assets/audio/music/%s.ogg" % name,
		"res://assets/audio/music/%s.mp3" % name,
		"res://assets/audio/music/%s.wav" % name,
		"res://assets/audio/sfx/%s.ogg" % name,
		"res://assets/audio/sfx/%s.mp3" % name,
		"res://assets/audio/sfx/%s.wav" % name,
		"res://assets/audio/%s.ogg" % name,
		"res://assets/audio/%s.mp3" % name,
		"res://assets/audio/%s.wav" % name
	]
	
	for path in paths:
		if ResourceLoader.exists(path):
			var stream = load(path)
			if stream != null:
				audio_streams[name] = stream
				return stream
	
	# Try without extension
	var path_no_ext = "res://assets/audio/%s" % name
	if ResourceLoader.exists(path_no_ext):
		var stream = load(path_no_ext)
		if stream != null:
			audio_streams[name] = stream
			return stream
	
	push_warning("Audio file not found: %s" % name)
	return null


## Preload audio streams
func preload_audio_streams(audio_list: Array) -> void:
	for audio_name in audio_list:
		load_audio_stream(audio_name)


## Play UI sound
func play_ui_sound(sound_name: String, volume: float = 1.0) -> void:
	var player = AudioStreamPlayer.new()
	player.bus = "UI"
	player.stream = load_audio_stream(sound_name)
	if player.stream != null:
		player.volume_db = linear_to_db(volume * sfx_volume * master_volume)
		add_child(player)
		player.play()
		# Auto-queue free
		yield(player, "finished")
		player.queue_free()


## Play ambient sound
func play_ambient(sound_name: String, position: Vector3 = Vector3.ZERO, volume: float = 1.0, loop: bool = true) -> AudioStreamPlayer3D:
	var player = AudioStreamPlayer3D.new()
	player.bus = "Ambient"
	player.stream = load_audio_stream(sound_name)
	player.position = position
	player.volume_db = linear_to_db(volume * sfx_volume * master_volume)
	player.loop = loop
	add_child(player)
	player.play()
	return player


## Stop all sounds
func stop_all() -> void:
	for player in sfx_players:
		player.stop()
	
	for player in music_players:
		player.stop()
	
	current_music = ""


## Clear audio cache
func clear_cache() -> void:
	audio_streams.clear()


## Helper: Convert linear volume to dB
func linear_to_db(linear: float) -> float:
	if linear <= 0.0001:
		return -80.0
	return log(linear) * 8.68588963806503655302257837833935287665


## Helper: Convert dB to linear volume
func db_to_linear(db: float) -> float:
	return pow(10.0, db / 20.0)
