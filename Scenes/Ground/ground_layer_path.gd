extends TileMapLayer

var astar = AStarGrid2D.new()
var map_rect = Rect2i()

# Called when the node enters the scene tree for the first time.
func _ready():
	var tile_size = tile_set.tile_size
	var tilemap_size = get_used_rect().end - get_used_rect().position
	map_rect = Rect2i(get_used_rect().position, tilemap_size)
	
	astar.region = map_rect
	astar.cell_size = tile_size
	astar.offset = tile_size # disable the offset, no need in this case
	astar.default_compute_heuristic = AStarGrid2D.HEURISTIC_MANHATTAN
	astar.default_estimate_heuristic = AStarGrid2D.HEURISTIC_MANHATTAN
	astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	astar.update()
	updatePathsAndWalls(tile_size.x, tile_size.y)
#	176, 238
#	160, 224

func is_point_walkable(local_position):
	var map_position = local_to_map(local_position)
	if map_rect.has_point(map_position):
		return not astar.is_point_solid(map_position)
	return false

func isPointWall(local_position) -> bool:
	var map_position = local_to_map(local_position)
	if map_rect.has_point(map_position):
		var tile_data = get_cell_tile_data(map_position)
		return tile_data and tile_data.get_custom_data('name') == "wall"
	return false

func updatePathsAndWalls(xSize, ySize):
	for i in xSize:
		for j in ySize:
			var coordinates = Vector2i(i, j)
			var tile_data = get_cell_tile_data(coordinates)
			if tile_data and tile_data.get_custom_data('name') == "wall":
				astar.set_point_solid(coordinates)

func drawWallInPoint(local_position):
	var map_position = local_to_map(local_position)
	var wall_source_id = 1 # id of the source of the wall tile
	var atlas_coords = Vector2i(1,0) # coordinates of the wall in the tile source
	var alt = 0 # default
	if map_rect.has_point(map_position):
		set_cell(map_position, wall_source_id, atlas_coords, alt)
		updatePathsAndWalls(tile_set.tile_size.x, tile_set.tile_size.y)
