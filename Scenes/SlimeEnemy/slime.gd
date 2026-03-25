extends Node2D

signal SlimeSquashed
@onready var damage_area: Area2D = $DamageArea

@export var health: int = 3
@export var damageColor: Color
@export var moveSpeed: float = 3

#@export var tilemap: TileMapLayer
#@export var egg: Node2D


var current_path: Array[Vector2i]
var canMove: bool = true

var dataHolder: Node2D

static var staticTileML: TileMapLayer
static var staticEgg: Node2D

static var selected: Node2D
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	setup()
	if staticEgg:
		findPathToEgg(staticEgg.position)
	
	pass # Replace with function body.

func setup():
	if not dataHolder: # ever enemy needs the data holder
		findDataHolder()
	if dataHolder:
		if not staticTileML or not staticEgg:
			staticTileML = dataHolder.getTileMap()
			staticEgg = dataHolder.getEgg()
			print("found data: ", staticEgg, " -- ", staticTileML)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(_delta):
	if current_path.is_empty() or not staticTileML or not canMove:
		return
		
	var target_position = staticTileML.map_to_local(current_path.front())
	global_position = global_position.move_toward(target_position, moveSpeed)
	
	if global_position == target_position:
		current_path.pop_front()



func _input(event: InputEvent) -> void:
	if event.is_action_pressed("MouseClick") and selected == self and canMove:
		health -= 1
		print(self, " took damage.")
		print(health)
		takeDamageIndicator()
		checkHealth()

# remove later
func _unhandled_input(event):
	return
	var click_position = get_global_mouse_position()
	if staticTileML.is_point_walkable(click_position):
		if event.is_action_pressed("MouseClick"):
			var from = staticTileML.local_to_map(global_position)
			var to = staticTileML.local_to_map(click_position)
			current_path = staticTileML.astar.get_id_path(
				from,
				to
			).slice(1)

func findDataHolder():
	var dh = get_tree().get_first_node_in_group("DataHolder")
	if dh:
		dataHolder = dh
		print("Found Data Holder")

func findPathToEgg(eggPos):
	if staticTileML.is_point_walkable(eggPos):
		current_path = staticTileML.astar.get_id_path(
			staticTileML.local_to_map(global_position),
			staticTileML.local_to_map(eggPos)
		).slice(1)

func _on_damage_area_mouse_entered() -> void:
	print("Mouse entered")
	selected = self

func _on_damage_area_mouse_exited() -> void:
	selected = null


func checkHealth():
	if health == 0:
		remove_child(damage_area)
#		play death animations and particles
		dataHolder.slimeSquashed()
		canMove = false
		await get_tree().create_timer(1).timeout
		queue_free()

var tween: Tween
func takeDamageIndicator():
	if tween:
		tween.kill()
	tween = create_tween()
	var originalMod = Color.WHITE
	tween.tween_property(self, 'modulate', damageColor, 0.15)
	tween.tween_property(self, 'modulate', originalMod, 0.25)
	
