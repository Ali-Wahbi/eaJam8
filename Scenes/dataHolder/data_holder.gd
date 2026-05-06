extends Node2D

signal wallIsPlaced

@onready var walls: Sprite2D = $Walls

@export var egg: Node2D
@export var tile_map: TileMapLayer
@export var lvl_up_mgr: Node2D

var showWallIndicator = false
var wallIndicatorOffset: Vector2

func _ready() -> void:
#	Cant convert to vecr2 from vec2i, manual it is
	wallIndicatorOffset.x = tile_map.tile_set.tile_size.x / 2.0
	wallIndicatorOffset.y = tile_map.tile_set.tile_size.y / 2.0

func _process(_delta: float) -> void:
	if showWallIndicator:
		walls.position = calculateIndicatorPos()
		
func getEgg() -> Node2D:
	return egg
	
func getTileMap() -> TileMapLayer:
	return tile_map

func slimeSquashed():
	lvl_up_mgr.addSquash()

func calculateIndicatorPos():
	var wallMapPos = tile_map.local_to_map(get_local_mouse_position())
	var wallLocalPos = tile_map.map_to_local(wallMapPos)
	return wallLocalPos + wallIndicatorOffset
	
func _unhandled_input(event):
	var click_position = get_global_mouse_position()
	if not tile_map.isPointWall(click_position):
		if event.is_action_pressed("MouseRightClick"):
			# show the wall at mouse position
			showWallIndicator = true
			walls.visible = true
			
		if event.is_action_released("MouseRightClick") and walls.visible:
			showWallIndicator = false
			walls.visible = false
			
			print("clicked on empty space, wall is placed")
			
			tile_map.drawWallInPoint(click_position)
			wallIsPlaced.emit()
