# Zombie Survival Game

A 3D zombie survival game built with Godot Engine and ECS (Entity Component System) architecture.

## Features

### Core Architecture
- **ECS Framework**: Entity Component System for flexible game object management
- **Event-driven design**: Signals for communication between systems
- **Modular systems**: Each game feature is a separate, reusable system

### Gameplay Features
- **Procedural City Generation**: Randomly generated city with buildings, streets, and spawn points
- **Round-based Gameplay**: Wave-based zombie spawning with increasing difficulty
- **Special Rounds**: Dog rounds, boss rounds, and special enemy rounds
- **Multiple Game Modes**: Survival, Campaign, Horde, Time Trial
- **Difficulty Levels**: Easy, Normal, Hard, Insane

### AI Systems
- **GOAP (Goal-Oriented Action Planning)**: For zombie AI decision making
- **StateTree**: Hierarchical state machine for survivor NPC behavior
- **Navigation**: Pathfinding for AI movement
- **Perception System**: Vision and hearing for AI awareness

### Combat System
- **Multiple Weapon Types**: Pistol, Rifle, Shotgun, Sniper, Melee, Grenade Launcher, Flame Thrower
- **Damage System**: Different damage types with multipliers
- **Headshots**: Bonus damage for headshots
- **Critical Hits**: Random critical hits with bonus damage
- **Area of Effect**: For explosives and flame weapons
- **Knockback**: Physics-based knockback from attacks

### Animation System
- **Mixamo Model Support**: Ready for Mixamo animations
- **Animation Blending**: Smooth transitions between animations
- **Animation Events**: Trigger events at specific animation frames
- **State-based Animation**: Automatic animation selection based on entity state

### UI/HUD
- **Health and Stamina Bars**: Visual feedback for player status
- **Ammo Display**: Current and reserve ammo counts
- **Score and Statistics**: Track kills, headshots, and score
- **Wave Information**: Current wave and round display
- **Crosshair**: Customizable crosshair
- **Pause Menu**: Pause and resume gameplay
- **Game Over Screen**: Restart or quit after death

## Project Structure

```
zombies-test/
├── project.godot           # Godot project configuration
├── README.md               # This file
├── scripts/
│   ├── ecs/                # ECS Framework
│   │   ├── components/     # All ECS components
│   │   │   ├── component.gd
│   │   │   ├── transform_component.gd
│   │   │   ├── health_component.gd
│   │   │   ├── movement_component.gd
│   │   │   ├── collision_component.gd
│   │   │   ├── render_component.gd
│   │   │   ├── animation_component.gd
│   │   │   ├── damage_component.gd
│   │   │   ├── weapon_component.gd
│   │   │   ├── ammo_component.gd
│   │   │   ├── team_component.gd
│   │   │   ├── ai_controller_component.gd
│   │   │   ├── nav_agent_component.gd
│   │   │   └── inventory_component.gd
│   │   ├── systems/         # All ECS systems
│   │   │   ├── ecs_system.gd
│   │   │   ├── transform_system.gd
│   │   │   ├── movement_system.gd
│   │   │   ├── collision_system.gd
│   │   │   ├── health_system.gd
│   │   │   ├── combat_system.gd
│   │   │   ├── ai_system.gd
│   │   │   └── animation_system.gd
│   │   └── ecs_manager.gd   # Main ECS manager
│   ├── ai/                 # AI Systems
│   │   ├── goap/           # GOAP implementation
│   │   │   ├── goap_agent.gd
│   │   │   ├── goap_goal.gd
│   │   │   └── goap_action.gd
│   │   └── statetree/      # StateTree implementation
│   │       ├── state_tree.gd
│   │       ├── state_node.gd
│   │       └── state_transition.gd
│   ├── managers/           # Game managers
│   │   ├── game_manager.gd
│   │   └── round_manager.gd
│   ├── world/              # World generation
│   │   └── city_generator.gd
│   ├── entities/           # Entity scripts
│   │   ├── zombies/
│   │   ├── survivors/
│   │   └── animals/
│   ├── systems/           # Additional systems
│   ├── ui/                 # UI controllers
│   │   ├── main_menu.gd
│   │   └── hud.gd
│   ├── levels/             # Level scripts
│   │   └── main_level.gd
│   └── utils/              # Utility scripts
├── scenes/
│   ├── levels/
│   │   └── main_level.tscn
│   ├── ui/
│   │   ├── main_menu.tscn
│   │   └── hud.tscn
│   └── entities/
├── assets/
│   ├── models/
│   │   ├── zombies/
│   │   ├── survivors/
│   │   ├── animals/
│   │   └── props/
│   ├── textures/
│   ├── audio/
│   └── shaders/
└── data/
```

## Getting Started

### Prerequisites
- Godot Engine 4.2 or later
- (Optional) Mixamo animations for characters

### Running the Game
1. Open the project in Godot Engine
2. Run the main scene (`scenes/main_menu.tscn`)
3. Click "Play Game" to start

### Controls
- **Movement**: WASD or Arrow Keys
- **Jump**: Space
- **Sprint**: Shift
- **Crouch**: Ctrl
- **Shoot**: Left Mouse Button
- **Reload**: R
- **Interact**: E
- **Pause**: Escape

## Architecture Overview

### ECS Framework
The game uses an Entity Component System architecture:

- **Entities**: Simple IDs that represent game objects
- **Components**: Pure data containers (Transform, Health, Movement, etc.)
- **Systems**: Logic that processes entities with specific components

### Key Systems

1. **Transform System**: Updates entity positions and rotations
2. **Movement System**: Handles entity movement based on input and physics
3. **Collision System**: Detects and resolves collisions between entities
4. **Health System**: Manages health, damage, and death
5. **Combat System**: Handles attacks, damage calculation, and hits
6. **AI System**: Manages AI behavior for zombies and NPCs
7. **Animation System**: Controls Mixamo animations based on entity state

### AI Systems

#### GOAP (Zombies)
- **Goals**: Find player, attack player, flee from danger
- **Actions**: Move, attack, chase, wander
- **World State**: Tracks what the AI knows about the world
- **Planning**: Uses A* search to find optimal action sequences

#### StateTree (Survivors)
- **States**: Idle, Patrol, Combat, Flee, Cover
- **Transitions**: Conditions for switching between states
- **Hierarchical**: States can have child states
- **Blackboard**: Shared data between states

### Round System
- **Waves**: Zombies spawn in waves with increasing difficulty
- **Special Rounds**: Every 5th round is a dog round, every 10th is a boss round
- **Modifiers**: Speed, health, and damage multipliers increase with round number
- **Spawn Points**: Zombies spawn at designated points around the city

## Extending the Game

### Adding a New Component
1. Create a new script in `scripts/ecs/components/`
2. Extend `ECSComponent` or `RefCounted`
3. Register the component in `ecs_manager.gd`
4. Add the component to entities as needed

### Adding a New System
1. Create a new script in `scripts/ecs/systems/`
2. Extend `ECSSystem`
3. Add the system to `ecs_manager.gd`
4. Implement the `update()` method

### Adding a New Entity Type
1. Create a new script in `scripts/entities/`
2. Use `ecs.create_entity()` to create the entity
3. Add required components
4. Configure component properties

## Configuration

### Game Settings
Edit `project.godot` to configure:
- Window size and settings
- Input mappings
- Rendering settings

### Difficulty Settings
Edit `game_manager.gd` to adjust:
- Health multipliers
- Damage multipliers
- Spawn rates
- Round modifiers

## License

This project is licensed under the MIT License.

## Credits

- **Engine**: Godot Engine (https://godotengine.org)
- **3D Models**: Mixamo (https://www.mixamo.com) - For character animations
- **Assets**: Placeholder assets included for development

## Roadmap

- [x] Create project structure and core architecture
- [x] Implement ECS (Entity Component System) framework
- [x] Create procedural city generator
- [x] Implement GOAP zombie AI system
- [x] Create survivor NPC system with StateTree
- [x] Implement animation system for Mixamo models
- [x] Create combat and damage systems
- [x] Implement round-based game management
- [x] Create UI and HUD systems
- [x] Add dog rounds and special enemies
- [ ] Add sound effects and music
- [ ] Implement save/load system
- [ ] Add multiplayer support
- [ ] Create more enemy types
- [ ] Add power-ups and upgrades
- [ ] Implement achievements
- [ ] Add leaderboards
- [ ] Create more maps/levels
- [ ] Add cutscenes and story
- [ ] Polish graphics and effects
