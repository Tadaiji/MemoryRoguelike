extends Node2D

var card_node
var card_nodes
var clicked_card_nodes : Array[Node2D]
var end_round_button : Button
var end_level_button: Button
var points_label : RichTextLabel
var points : int = 0
var board : Node
var board_rect : Node2D
@export var deck : Array[Node]
var card_flip_timer : Timer
var added_points_timer: Timer
var points_in_round: int = 0
var added_points_label: RichTextLabel
var level_counter: int = 0 # counts +1 for each won round
var round_counter: Array[int] = [5, 5, 7, 7, 7] # counter for the lenght of round 
var round_points: Array[int] = [10, 15, 20, 30, 50] # counter for needed points of a round
var round_counter_index: int = 0
var round_points_index: int = 0
var current_round_counter: int # current selected round counter
var current_round_points: int # current selected round points 
var current_round: int = 0
var round_label: RichTextLabel
var selected_card_flip_timer: Timer

# Called when the node enters the scene tree for the first time.
func _ready():
	var current_scene = get_tree().current_scene
	
	generate_basic_deck()
	board = current_scene.find_child("Board", true, false)
	points_label = current_scene.find_child("Points_Label", true, false)
	added_points_label = current_scene.find_child("Added_Points_Label", true, false)
	card_flip_timer = current_scene.find_child("Card_Flip_Timer", true, false)
	added_points_timer = current_scene.find_child("Added_Points_Timer", true, false)
	round_label = current_scene.find_child("Round_Label", true, false)
	selected_card_flip_timer = current_scene.find_child("Selected_Card_Flip_Timer", true, false)
	end_round_button = current_scene.find_child("End_Round_Button", true, false)
	if end_round_button: 
		end_round_button.hide()
	
	end_level_button = current_scene.find_child("End_Level_Button", true, false)
	if end_level_button: 
		end_level_button.hide()
	
	board_rect = current_scene.find_child("starting_point", true, false)
	if board_rect:
		ready_board()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func generate_basic_deck():
	var card_resource = load("res://card.tscn")
	for i in range(6):
		var basic_card = card_resource.instantiate()
		basic_card.name = "Card_" + str(i)
		basic_card.card_id = i
		deck.append(basic_card)

#region utils
func add_points(add):
	points += add
	points_in_round += add
	show_points()

func show_points():
	if points_label:
		points_label.clear()
		points_label.add_text("Points: " + str(points) + " / " + str(current_round_points))

func check_pair():
	## Checks and scores pairs 
	for first_node in clicked_card_nodes: 
		for node in clicked_card_nodes:
			if node != first_node:
				var node_parent = node.get_parent()
				var found_pair = first_node.get_parent()
				var found_pair_scored = not found_pair.scored
				var node_parent_scored = not node_parent.scored
				var scored_bool = found_pair_scored or node_parent_scored
				var id_bool = node_parent.card_id == found_pair.card_id
				if id_bool and scored_bool:
					found_pair.set_scored(true)
					node_parent.set_scored(true)
					print("set found pair scored: ",found_pair.scored)
					print("set node_parent scored: ",node_parent.scored)
					add_points(found_pair.points + node_parent.points)

func find_cards():
	if board:
		card_nodes = board.find_children("Card_*", "Node2D", true, false)
		if card_nodes:
			print("card_nodes size: ",card_nodes.size())
		else:
			print("no card_nodes")

func create_pairs():
	# Creates paired nodes for the current deck
	for card in card_nodes:
		card.on_round_start(self)

#endregion

#region board functions
func sort_cards_on_board():
	# Sorts cards to fit board in rows and columns 
	if board_rect:
		var starting_point = board_rect.global_position
		
		# set cards in rows and columns 
		var rows = card_nodes.size() / (card_nodes.size() / 2)
		var columns = deck.size()
		var available_nodes = card_nodes.duplicate(false)
		for row in rows:
			for column in columns:
				# choose random card
				var node_index = randf_range(0, available_nodes.size())
				var node = available_nodes[node_index]
				available_nodes.remove_at(node_index)
				
				# set new position of selected card 
				var new_position = starting_point
				var node_x = node.transform.x.x
				var node_y = node.transform.y.y
				var new_y = (node_y * (150 * row))
				var new_x = (node_x * ((150 * column) + 1))
				new_position.x += new_x
				new_position.y += new_y
				node.set_global_position(new_position)

func ready_board():
	# Makes board ready for the first round 
	if board and end_round_button: 
		end_round_button.hide()
		current_round_counter = round_counter[round_counter_index]
		current_round_points = round_points[round_points_index]
		show_round_counter()
		show_points()
		create_deck()
		# finds 6 cards 
		find_cards()
		# creates their pairs
		create_pairs()
		sort_cards_on_board()
		show_cards_on_round_start()

func add_round_index():
	# Increments round counter on level end
	if round_counter_index+1 < round_counter.size() and round_points_index+1 < round_points.size():
		round_counter_index += 1
		round_points_index += 1
		current_round_counter = round_counter[round_counter_index]
		current_round_points = round_points[round_points_index]

func create_deck():
	for card in deck:
		board.add_child(card)

func clear_board():
	# makes cards and board disapeare 
	if board:
		for card in board.find_children("Card*"):
			card.hide()
		board.hide()

func reset_cards():
	for card in card_nodes:
		card.set_scored(false)

func show_cards_on_round_start():
	for card in card_nodes:
		card.change_card_side()
	
	if card_flip_timer:
		print("start flip timer")
		card_flip_timer.start()

func new_round():
	# resets cards and reorders them
	if board:
		clicked_card_nodes.clear()
		end_round_button.hide()
		show_round_counter()
		find_cards()
		reset_cards()
		sort_cards_on_board()
		show_cards_on_round_start()

func show_added_points():
	added_points_label.text = "+" + str(points_in_round)
	added_points_timer.start()

func show_round_counter():
	round_label.text = "Round: " + str(current_round) + " / "+ str(current_round_counter)

func show_selected_face_on_round_end():
	# Flips selected cards so that player sees what was selected. 
	for selected in clicked_card_nodes:
		selected.get_parent().change_card_side()
	
	if selected_card_flip_timer:
		selected_card_flip_timer.start()
		await selected_card_flip_timer.timeout
	
	for selected in clicked_card_nodes:
		selected.get_parent().change_card_side()
	
	if selected_card_flip_timer:
		selected_card_flip_timer.start()
		await selected_card_flip_timer.timeout

func end_round():
	# Show selected card faces. 
	await show_selected_face_on_round_end()
	
	if points >= current_round_points:
		# Show End level button to exit the level
		if end_level_button:
			end_level_button.show()
	
	if current_round+1 <= current_round_counter: 
		# Make next round ready
		current_round += 1 
		check_pair()
		show_added_points()
		new_round()
	else:
		# No more rounds in this level open shop or something
		pass

#endregion

#region slots 
func _on_end_round_button_pressed():
	if clicked_card_nodes.size() >= 2:
		end_round()

func slot_on_click(clicked_node):
	# On click of card 
	if not clicked_card_nodes.has(clicked_node):
		clicked_card_nodes.append(clicked_node)
	else:
		clicked_card_nodes.erase(clicked_node)
	
	if clicked_card_nodes.size() >= 2:
		end_round_button.show()

func _on_card_flip_timer_timeout():
	print("flip timer timeout")
	for card in card_nodes:
		card.change_card_side()

func _on_added_points_timer_timeout():
	added_points_label.text = ""
	points_in_round = 0

func _on_end_level_button_button_down():
	# Call shop scene or something 
	print("end level")
	pass # Replace with function body.

#endregion

#region getter and setter
func add_to_deck(card):
	deck.append(card)

func set_card_start(card):
	card.set_global_position(board_rect.global_position)

func _add_card_node(card):
	card_nodes.append(card)

#endregion


