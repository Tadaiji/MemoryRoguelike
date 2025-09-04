extends Node2D
# class_name CardData 

@export var card_id : int
@export var display_name : String
@export var points : int
@export var scored : bool = false
@export var paired_node : Node2D
@export var game_manager: Node2D
@export var card_name_label: RichTextLabel
@export var card_points_label: RichTextLabel
var background : Area2D
var show_front : bool = false
var sprite_frontside : Sprite2D
var sprite_backside : Sprite2D
var current_color: Color
var round_counter: int

var sprite_textures: Array = ["res://alien-svgrepo-com.svg"]

#func _init(id, name, p):
	#card_id = id 
	#display_name = name
	#points = p

func pair_node(pairing):
	# Sets the paired node 
	paired_node = pairing

func create_pair():
	# Creates the needed pair for the playing round 
	if game_manager:
		var pairing = self.duplicate()
		pairing.name = self.name + "_1"
		pairing.card_id = card_id
		pairing.pair_node(self)
		pair_node(pairing)
		self.get_parent().add_child(pairing)
		if not current_color:
			get_random_color()
		
		game_manager._add_card_node(pairing)

func add_game_manager(manager):
	game_manager = manager

func on_round_start(manager):
	add_game_manager(manager)
	if not paired_node:
		create_pair()

func set_scored(new_scored):
	scored = new_scored
	if background:
		if not scored:
			background.clicked = false
		background.change_color()

func find_card_faces() -> bool:
	sprite_backside = $Backside
	sprite_frontside = $Frontside
	if sprite_backside and sprite_frontside:
		return true
	return false

func flip_card():
	if sprite_backside and sprite_frontside:
		if show_front:
			sprite_backside.hide()
			sprite_frontside.show()
		else:
			sprite_frontside.hide()
			sprite_backside.show()	

func change_card_side():
	show_front = not show_front
	if sprite_backside and sprite_frontside:
		flip_card()
	else:
		var found = find_card_faces()
		flip_card()	

func scale_sprite_to_size(sprite: Sprite2D, new_size: Vector2) -> Vector2:
	if sprite.texture != null:
		return new_size / sprite.texture.get_size()
	return Vector2(1, 1)		

func get_random_color():
	current_color = Color.from_hsv(randf_range(0.0, 1.0), 1.0, 1.0)
	if not sprite_frontside:
		sprite_frontside = $Frontside
	sprite_frontside.material.set_shader_parameter("new_color", current_color)
	if paired_node:
		paired_node.set_color(current_color)

func set_color(new_color):
	if not sprite_frontside:
		sprite_frontside = $Frontside
	sprite_frontside.material.set_shader_parameter("new_color", new_color)
	current_color = new_color

func _ready():
	var current_scene = get_tree().current_scene
	game_manager = current_scene.find_child("Game_Manager", true, false)
	print(game_manager)
	background = $Area2D
	sprite_backside = $Backside
	sprite_frontside = $Frontside
	sprite_backside.hide()
	if not sprite_frontside.texture:
		var front_texture : CompressedTexture2D = load(sprite_textures[0])
		sprite_frontside.set_texture(front_texture)
		sprite_frontside.size = scale_sprite_to_size(sprite_frontside, Vector2(16, 16))
	
	display_name = display_name + "_" + str(card_id)
	
	card_name_label = $Frontside/Card_Name
	card_points_label = $Frontside/Card_Points
	if card_name_label: 
		card_name_label.text = display_name
	
	if card_points_label: 
		card_points_label.text = str(points)
	
	if game_manager:
		create_pair()
		if not current_color:
			get_random_color()
