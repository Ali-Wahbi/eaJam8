extends Node2D

signal wallIsPlaced

@export var egg: Node2D
@export var tile_map: TileMapLayer
@export var lvl_up_mgr: Node2D
func getEgg() -> Node2D:
	return egg
	
func getTileMap() -> TileMapLayer:
	return tile_map

func slimeSquashed():
	lvl_up_mgr.addSquash()


func _unhandled_input(event):
	var click_position = get_global_mouse_position()
	if not tile_map.isPointWall(click_position):
		if event.is_action_pressed("MouseRightClick"):
			print("clicked on empty space, wall is placed")
			tile_map.drawWallInPoint(click_position)
			wallIsPlaced.emit()
