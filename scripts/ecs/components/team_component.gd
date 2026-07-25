class_name TeamComponent
extends ECSComponent

## Team component - Manages team affiliation for entities

# Team name
@export var team_name: String = "neutral"

# Team color
@export var team_color: Color = Color.WHITE

# Friendly teams (teams that won't attack this team)
@export var friendly_teams: Array = []

# Enemy teams (teams that will attack this team)
@export var enemy_teams: Array = []

# Team ID for bitmask operations
@export var team_id: int = 0

# Whether this entity is a player
@export var is_player: bool = false

# Whether this entity is an NPC
@export var is_npc: bool = false

# Faction (more specific than team)
@export var faction: String = ""


func _init(team: String = "neutral") -> void:
	team_name = team
	
	# Set default friendly/enemy teams
	match team:
		"players":
			friendly_teams = ["players", "survivors"]
			enemy_teams = ["zombies", "dogs", "boss", "enemies"]
			team_color = Color.BLUE
			team_id = 1
			
		"survivors":
			friendly_teams = ["players", "survivors"]
			enemy_teams = ["zombies", "dogs", "boss", "enemies"]
			team_color = Color.GREEN
			team_id = 1
			is_npc = true
			
		"zombies":
			friendly_teams = ["zombies", "dogs", "boss"]
			enemy_teams = ["players", "survivors"]
			team_color = Color.RED
			team_id = 2
			
		"dogs":
			friendly_teams = ["zombies", "dogs", "boss"]
			enemy_teams = ["players", "survivors"]
			team_color = Color.ORANGE
			team_id = 2
			
		"boss":
			friendly_teams = ["zombies", "dogs", "boss"]
			enemy_teams = ["players", "survivors"]
			team_color = Color.PURPLE
			team_id = 2
			
		_:
			friendly_teams = []
			enemy_teams = []
			team_color = Color.WHITE
			team_id = 0


## Check if a team is friendly
func is_friendly(team: String) -> bool:
	return friendly_teams.has(team) or team == team_name


## Check if a team is an enemy
func is_enemy(team: String) -> bool:
	return enemy_teams.has(team)


## Check if an entity is friendly
func is_friendly_to(entity_id: int) -> bool:
	if ecs_manager == null:
		return false
	
	var other_team = ecs_manager.get_component(entity_id, "Team")
	if other_team == null:
		return false
	
	return is_friendly(other_team.team_name)


## Check if an entity is an enemy
func is_enemy_to(entity_id: int) -> bool:
	if ecs_manager == null:
		return false
	
	var other_team = ecs_manager.get_component(entity_id, "Team")
	if other_team == null:
		return false
	
	return is_enemy(other_team.team_name)


func serialize() -> Dictionary:
	return {
		"team_name": team_name,
		"team_color": team_color,
		"friendly_teams": friendly_teams,
		"enemy_teams": enemy_teams,
		"team_id": team_id,
		"is_player": is_player,
		"is_npc": is_npc,
		"faction": faction
	}


func deserialize(data: Dictionary) -> void:
	if data.has("team_name"):
		team_name = data["team_name"]
	if data.has("team_color"):
		team_color = data["team_color"]
	if data.has("friendly_teams"):
		friendly_teams = data["friendly_teams"]
	if data.has("enemy_teams"):
		enemy_teams = data["enemy_teams"]
	if data.has("team_id"):
		team_id = data["team_id"]
	if data.has("is_player"):
		is_player = data["is_player"]
	if data.has("is_npc"):
		is_npc = data["is_npc"]
	if data.has("faction"):
		faction = data["faction"]
