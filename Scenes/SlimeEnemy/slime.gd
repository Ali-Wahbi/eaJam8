extends Node2D


@onready var damage_area: Area2D = $DamageArea
@onready var sprite: AnimatedSprite2D = $sprite

#Exports
@export var health: int = 3
@export var damage_color: Color
@export var move_speed: float = 3

#var current_path: Array[Vector2i]
var current_path: PackedVector2Array
var slime_can_move: bool = true

var data_holder: Node2D
var prev_posX: float = 0.0 
# Statics
static var staticTileML: TileMapLayer
static var staticEgg: Node2D

static var selected: Node2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	setup()
	if staticEgg:
		findPathToEgg()
	
	pass # Replace with function body.

func setup():
	if not data_holder: # ever enemy needs the data holder
		findDataHolder()
	if data_holder:
		data_holder.wallIsPlaced.connect(findPathToEgg)
		if not staticTileML or not staticEgg:
			staticTileML = data_holder.getTileMap()
			staticEgg = data_holder.getEgg()
			print("found data: ", staticEgg, " -- ", staticTileML)

var target_pos
var target_pos_temp = Vector2.ZERO
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(_delta):
	if current_path.is_empty() or not staticTileML or not slime_can_move:
		return
		
	#var target_position = staticTileML.map_to_local(getFrontAndFlip())
	if target_pos != target_pos_temp:
		target_pos = getFrontAndFlip()
		target_pos_temp = target_pos
	global_position = global_position.move_toward(target_pos, move_speed)
	
	if global_position == target_pos:
		target_pos = getFrontAndFlip()
		current_path.remove_at(0)
		var x: Array[Vector2] = []
		x.pop_front()

func getFrontAndFlip():
	print("get front Called")
	sprite.flip_h = prev_posX > position.x
	prev_posX = position.x
	return current_path[0]

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("MouseClick") and selected == self and slime_can_move:
		health -= 1
		#print(self, " took damage.")
		#print(health)
		takeDamageIndicator()
		checkHealth()

func findDataHolder():
	var dh = get_tree().get_first_node_in_group("DataHolder")
	if dh:
		data_holder = dh
		#print("Found Data Holder")

func findPathToEgg():
	var walkable = staticTileML.is_point_walkable(staticEgg.position)
	if walkable:
		#current_path = staticTileML.astar.get_id_path(
			#staticTileML.local_to_map(global_position),
			#staticTileML.local_to_map(staticEgg.position)
		#).slice(1)
		# calculate the egg point with an offset
		var endPoint = Vector2(staticEgg.position.x - staticTileML.tile_set.tile_size.x, staticEgg.position.y - staticTileML.tile_set.tile_size.y)
		current_path = staticTileML.astar.get_point_path(
			staticTileML.local_to_map(global_position),
			staticTileML.local_to_map(endPoint)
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
		data_holder.slimeSquashed()
		slime_can_move = false
		await get_tree().create_timer(1).timeout
		queue_free()

var tween: Tween
func takeDamageIndicator():
	if tween:
		tween.kill()
	tween = create_tween()
	var originalMod = Color.WHITE
	tween.tween_property(self, 'modulate', damage_color, 0.15)
	tween.tween_property(self, 'modulate', originalMod, 0.25)
	
