class_name TrashData
extends Resource

enum Rarity {
	COMMON,
	UNCOMMON,
	RARE,
	EPIC,
	LEGENDARY
}

enum TrashType {
	JUNK,      # Standard physics object, minimal effect
	WEAPON,    # Deals damage on impact
	SUPPORT,   # Heals or buffs on impact/use
	UTILITY    # Special effects (smoke, slow, etc.)
}

@export_group("Identity")
@export var id: String = "trash_001"
@export var display_name: String = "Junk"
@export_multiline var description: String = "Just a piece of trash."
@export var icon: Texture2D

@export_group("Stats")
@export var rarity: Rarity = Rarity.COMMON
@export var type: TrashType = TrashType.JUNK
@export var value: int = 1

@export_subgroup("Combat")
@export_range(0, 1000) var effect_value: float = 10.0 
@export_range(0.1, 10.0) var fire_rate_multiplier: float = 1.0

@export_subgroup("Physics")
@export_range(0.1, 100.0) var mass_override: float = 1.0

@export_group("Spawning")
@export_file("*.tscn") var trash_scene_path: String
