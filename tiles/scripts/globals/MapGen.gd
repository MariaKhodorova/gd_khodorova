extends Node

func _empty_map (size: Vector2i) -> Array[Array]:
	var map: Array[Array] = []
	for y in size.y:
		map.append([])
		map[y].resize(size.x)
		for x in size.x:
			map[y][x]  = 0
			
	return map
	

func _random(size: Vector2i) -> Array[Array]:
	var map: Array[Array] = _empty_map(size)
	for y in size.y:
		for x in size.x:
			if randf() < 0.8:
				map[y][x] = 1
	return map


func _kruskal_maze(size: Vector2i) -> Array[Array]:
	var map: Array[Array] = _empty_map(size)
	var parent: Dictionary = {}

	# создаем клетки лабиринта (проходы)
	for y in range(1, size.y, 2):
		for x in range(1, size.x, 2):
			map[y][x] = 1
			var cell := Vector2i(x, y)
			parent[cell] = cell

	# список стен между соседними клетками
	var walls: Array = []
	for y in range(1, size.y, 2):
		for x in range(1, size.x, 2):
			if x + 2 < size.x:
				walls.append({"wall": Vector2i(x + 1, y), "a": Vector2i(x, y), "b": Vector2i(x + 2, y)})
			if y + 2 < size.y:
				walls.append({"wall": Vector2i(x, y + 1), "a": Vector2i(x, y), "b": Vector2i(x, y + 2)})

	walls.shuffle()

	# алгоритм Крускала: убираем стену, если клетки в разных множествах
	for w in walls:
		var a: Vector2i = _dsu_find(parent, w["a"])
		var b: Vector2i = _dsu_find(parent, w["b"])
		if a != b:
			parent[a] = b
			var wall: Vector2i = w["wall"]
			map[wall.y][wall.x] = 1

	return map


func _dsu_find(parent: Dictionary, x: Vector2i) -> Vector2i:
	while parent[x] != x:
		parent[x] = parent[parent[x]]
		x = parent[x]
	return x


func _get_random_free_cell(map: Array[Array]) -> Vector2i:
	var free_cells: Array[Vector2i] = []
	
	for y in map.size():
		for x in map[y].size():
			if map[y][x] == 1:
				free_cells.append(Vector2i(x, y))
	
	if not free_cells.is_empty():
		return free_cells.pick_random()
		
	return Vector2i(-1, -1)

var neighbours: Array[Vector2i] = [
	Vector2i(-1,0), Vector2i(1,0), Vector2i(0,-1), Vector2i(0,1)
]

func _decorate(map: Array[Array], decorate_chance: float) -> Array[Array]:
	for y in range(1, map.size()-1):
		for x in range(1, map[0].size()-1):
			if map[y][x] > 0:
				var pos = Vector2i(x,y)
				var count: int = 0
				for nb in neighbours:
					var nb_pos = pos+nb
					if map[nb_pos.y][nb_pos.x] > 0:
						count += 1
				if count == neighbours.size():
					if randf() < decorate_chance:
						map[pos.y][pos.x] = 2
	return map
