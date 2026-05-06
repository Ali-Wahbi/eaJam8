extends Node2D

@export var enemy: PackedScene
@export var disabled: bool = true
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if not disabled:
		spawnEnemy()
	pass # Replace with function body.

func spawnEnemy():
	var ne = enemy.instantiate()
	ne.position = position
	add_sibling.call_deferred(ne)
	await get_tree().create_timer(2).timeout
	spawnEnemy()
	
