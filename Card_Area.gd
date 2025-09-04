extends Area2D

var game_manager : Node2D
var background : ColorRect
var clicked : bool

# On click
func _input_event(viewport, event, shape_idx):
	if event.is_action_pressed("Left_Click"):
		print("clicked", self.get_parent().card_id)
		clicked = not clicked
		change_color()
		if game_manager:
			game_manager.slot_on_click(self)

func change_color():
	if background:
		if clicked: 
			background.show()
		else:
			background.hide()

# Called when the node enters the scene tree for the first time.
func _ready():
	# find game manager
	var current_scene = get_tree().current_scene
	game_manager = current_scene.find_child('Game_Manager', true, false)
	background = $ClickedBackground
	clicked = false
	

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

