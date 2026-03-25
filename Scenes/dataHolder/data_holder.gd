extends Node2D

@export var egg: Node2D
@export var tileMap: TileMapLayer
@export var lvlUpMgr: Node2D
func getEgg() -> Node2D:
	return egg
	
func getTileMap() -> TileMapLayer:
	return tileMap

func slimeSquashed():
	lvlUpMgr.addSquash()
