extends Node2D

var folder_main = "res://tiles/main/"
var folder_exits = "res://tiles/exits/"
var folder_artifacts = "res://tiles/artifacts/"
var folder_deadends = "res://tiles/deadends/"

var tile_deck := []
var cards: Dictionary[Vector2i, Dictionary] = {}
var curr_cords := Vector2i.ZERO
var curr_card: Node2D
var cardinal_directions := {Vector2i.UP: "up", Vector2i.DOWN: "down", Vector2i.LEFT: "left", Vector2i.RIGHT: "right"}
var switches: Dictionary[String, bool] = {}

@onready var hud = get_tree().get_first_node_in_group("hud")
@onready var player = get_parent().get_node("Player")

signal player_spotted

### SETUP ###

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

# Load in all tiles, got the code for this from StackOverflow
func folder_contents(path):
	var scene_loads = []
	
	var folder = DirAccess.open(path)
	if folder:
		folder.list_dir_begin()
		var file_name = folder.get_next()
		while file_name != "":
			if folder.current_is_dir():
				print("Found directory: " + file_name)
			else:
				if file_name.get_extension() == "tscn":
					var full_path = path.path_join(file_name)
					scene_loads.append(load(full_path))
			file_name = folder.get_next()
	else:
		print("An error occurred when trying to access the path.")
	
	return scene_loads

func start(settings):
	randomize()
	curr_cords = Vector2i.ZERO
	cards = {}
	tile_deck.clear()
	
	# load in tile data
	var tiles_all = folder_contents(folder_main)
	# add start tile to deck
	tile_deck.append(tiles_all.pop_front())
	# pick tiles at random to put in deck
	var deck_percent = settings["Cards"]
	var deck_size = round(deck_percent/100.0 * (tiles_all.size()+1))-1
	
	tiles_all.shuffle()
	tile_deck.append_array(tiles_all.slice(0,deck_size))
	print("tiles added: ", deck_size)
	
	# add dead ends
	var dead_percent = settings["DeadEnds"]
	var dead_all = folder_contents(folder_deadends)
	var dead_size = round(dead_percent/100.0 * dead_all.size())
	dead_all.shuffle()
	tile_deck.append_array(dead_all.slice(0, dead_size))
	print("dead ends added: ", dead_size)
	
	# pick random exit and artifact tile
	var exits_deck = folder_contents(folder_exits)
	var artifacts_deck = folder_contents(folder_artifacts)
	var exit_tile = exits_deck.pick_random()
	var artifact_tile = artifacts_deck.pick_random()
	tile_deck.append(exit_tile)
	tile_deck.append(artifact_tile)
	
	# play first card and shuffle the deck
	play_card(curr_cords)
	load_card(curr_cords, Vector2i.ZERO)
	tile_deck.shuffle()

### CARD PLAYING ###

# Pick a card at random to play
func play_card(cords):
	var card = tile_deck.pop_front()
	if card:
		cards[cords] = {"tile": card}

# Load new card into scene	
func load_card(cords, input_dir):
	if curr_card:
		remove_child(curr_card)
		curr_card.queue_free()
	curr_cords = cords
	curr_card = cards[curr_cords]["tile"].instantiate()
	curr_card.name = "curr_card"
	add_child(curr_card)
	rotate_card(cards[curr_cords], input_dir)
	$curr_card.mark_exits()
	
	# store item data
	if cards[curr_cords].has("items"):
		var items_dict = cards[curr_cords]["items"]
		for id in items_dict:
			if items_dict[id]:
				curr_card.items[id].interact()
	else:
		var items_dict = {}
		for id in $curr_card.items:
			items_dict[id] = false
		cards[curr_cords]["items"] = items_dict
	
	# store exits in cards dict
	if not cards[curr_cords].has("exits"):
		var exits_dict = {}
		for exit in $curr_card.exits:
			exits_dict[exit] = $curr_card.exits[exit] != null
		cards[curr_cords]["exits"] = exits_dict
	check_exits()
	
	# block all remaining exits if the deck has run out
	if tile_deck.is_empty():
		curr_card.block_exits()
	
	# colour exits according to state
	$curr_card.mark_exits()
	
	# update guards next position
	if curr_card.guard:
		curr_card.guard.guard_moved.connect(_on_guard_moved)
		curr_card.guard.guard_attempt_move.connect(_on_guard_attempt_move)
		curr_card.guard.calc_next()
		
	# update minimap
	hud.get_node("MiniMap").update(curr_cords)


### PLAYER MOVEMENT THROUGH MAP ###

# Change card when player walks through exit
func change_card(input_dir) -> Vector2i:
	var next = curr_cords + input_dir
	var new = false
	var entry_point: Vector2
	if not cards.has(next):
		play_card(next)
		new = true
	load_card(next, input_dir)
	if new:
		entry_point = $curr_card/spawn_point.global_position
	else:
		entry_point = get_entry_point(next, input_dir)
	
	return entry_point

# Get the correct entry the player walked through
func get_entry_point(next, input_dir) -> Vector2:
	var next_card = cards[next]
	var entry_dir = _rotate_vect(-input_dir, -next_card["rotation"])
	var entry_name = cardinal_directions[entry_dir]
	var entry_point = $curr_card.get_node("exit_"+entry_name).get_node("entry_point")
	return entry_point.global_position


### ROTATION OF TILES ###

# Calc the appropriate rotation of the tile 
func _quarter_turns(from, to) -> int:
	return posmod(roundi(Vector2(from).angle_to(Vector2(to)) / (PI / 2.0)), 4)

# Rotate a vector by a set ammount of quarter turns
func _rotate_vect(dir, turns) -> Vector2i:
	return Vector2i(Vector2(dir).rotated(turns * PI / 2.0).round())

# Rotate the tile to have its local south face the exit player walked through the first time	
func rotate_card(card, input_dir) -> void:
	if not card.has("rotation"):
		card["rotation"] = _quarter_turns($curr_card/exit_down.dir, -input_dir)
	$curr_card.rotation = card["rotation"] * PI / 2.0
	
	# Align card with screen
	var offsets := [Vector2i(0, 0), Vector2i(512, 0), Vector2i(512, 512), Vector2i(0, 512)]
	$curr_card.global_position = offsets[card["rotation"]]


### STATES OF CARDS ###

# Check whether exits should be linked or blocked
func check_exits():
	var exits = curr_card.exits
	for exit in exits.values():
		if exit:
			var exit_dir = _rotate_vect(exit.dir, cards[curr_cords]["rotation"])
			var neighbour = exit_dir + curr_cords
			if cards.has(neighbour):
				neighbour = cards[neighbour]
				var opp_exit_dir = _rotate_vect(-exit_dir, -neighbour["rotation"])
				var opp_exit = cardinal_directions[opp_exit_dir]
				if neighbour["exits"][opp_exit]:
					exit.linked = true
				else:
					curr_card.block_exit(exit)


### GUARD INTERACTIONS ###

# move guard to next spot on path
func _on_guard_moved():
	var guard = curr_card.guard
	if guard:
		await get_tree().physics_frame
		if is_instance_valid(guard) and guard.spot_player():
			print("map: player spotted")
			player_spotted.emit()

# check if player and guard were going to collide (swap tiles or go onto same tile) and stop movement of guard (and player)
func check_guard(player_next) -> bool:
	var guard = curr_card.guard
	if guard and player:
			return (player_next == guard.global_position)
	return false

func _on_guard_attempt_move() -> void:
	var guard = curr_card.guard
	if guard and player:
		guard.player_on_path = (guard.next_pos == player.global_position)

### ITEM INTERACTIONS ###

func item_interact(id) -> void:
	print("registered item interaction in map")
	var item = null
	if curr_card.items.has(id):
		print("item exitsts")
		item = curr_card.items[id]
		item.interact()
		var items_dict = cards[curr_cords]["items"]
		items_dict[id] = not items_dict[id]
		if item is Toggleable:
			switches[id] = items_dict[id]
