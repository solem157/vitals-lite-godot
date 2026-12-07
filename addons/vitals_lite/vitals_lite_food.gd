@tool
@icon("res://addons/vitals_lite/icons/consumable.svg")
class_name VitalsLiteFood
extends Resource
## Food, drink or medicine for [VitalsLite]. Pass it to
## [method VitalsLite.consume]. Works with any inventory system.

@export var id: StringName = &"food"
@export var display_name: String = "Food"
## Used by the demo pickups. Not required by the addon.
@export var color: Color = Color(1.0, 0.7, 0.33)
## Added to each vital at once. Use negative numbers to remove
## (salty food: [code]thirst = -10[/code]).
@export var health: float = 0.0
@export var hunger: float = 0.0
@export var thirst: float = 0.0
