extends Control

var transformation_matrix = Transform2D(Vector2(64, 16), Vector2(-16, 64), Vector2.ZERO)
var tile_size = Vector2(64,64)
var outline_size := 4.0
var player_size := Vector2(4,4)

@onready var container = $SubViewportContainer
@onready var outlines = $SubViewportContainer/SubViewport/Outlines
@onready var tiles = $SubViewportContainer/SubViewport/Tiles
@onready var player = $SubViewportContainer/SubViewport/Player

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	outlines.position = container.size / 2.0 
	tiles.position = container.size / 2.0 
	player.position = container.size / 2.0 
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass


func update(cords_vector) -> void:
	var location_vector =  transformation_matrix * Vector2(cords_vector)
	location_vector -= tile_size / 2
	
	var outline := ColorRect.new()
	outline.color = Color.WHITE
	outline.position = location_vector - Vector2(outline_size, outline_size)
	outline.size = tile_size + (Vector2(outline_size, outline_size) * 2)
	outlines.add_child(outline)

	var rect := ColorRect.new()
	rect.color = Color(0.385, 0.385, 0.385, 1.0)
	rect.position = location_vector
	rect.size = tile_size
	tiles.add_child(rect)
	
	# You Are Here
	var dot := ColorRect.new()
	dot.color = Color(0.847, 0.719, 0.151, 1.0)
	dot.position = location_vector + tile_size / 2 - player_size/2
	dot.size = player_size
	for d in player.get_children():
		player.remove_child(d)
		d.queue_free()
	player.add_child(dot)
	
func reset():
	var elements = get_children()
	for el in elements:
		for t in el.get_children():
			el.remove_child(t)
			t.queue_free()
