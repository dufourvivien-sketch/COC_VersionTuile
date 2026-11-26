extends TileMapLayer

const TERRITORY_SIZE := 41

func _ready():
	randomize()
	generate()

func generate():
	clear()

	var source_count = get_tile_set().get_source_count()

	for x in range(TERRITORY_SIZE):
		for y in range(TERRITORY_SIZE):

			var source_id = randi() % source_count

			set_cell(
				Vector2i(x, y),
				source_id,
				Vector2i.ZERO
			)
