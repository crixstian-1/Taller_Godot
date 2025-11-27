extends Node

@export var player_scene: PackedScene
var player: Node3D

@export var mob_scene: PackedScene

@onready var pause_menu = $CanvasLayer/PauseMenu
var is_paused = false

# sistema de vidas:
@export var max_lives := 3
var current_lives := 0

@onready var life_label = $UserInterface/LifeLabel


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	current_lives = max_lives
	update_lives_ui()
	player = $Player
	
	player.hit.connect(_on_player_hit)
	$UserInterface/Retry.hide()
	

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_mob_timer_timeout() -> void:
	var mob = mob_scene.instantiate()

	var mob_spawn_location = get_node("SpawnPath/SpawnLocation")
	mob_spawn_location.progress_ratio = randf()

	var player_position = player.position
	mob.initialize(mob_spawn_location.position, player_position)

	add_child(mob)
	
	# conectar el score
	mob.squashed.connect($UserInterface/ScoreLabel._on_mob_squashed.bind())


func _on_player_hit() -> void:
	current_lives -= 1
	update_lives_ui()

	if current_lives <= 0:
		# GAME OVER
		player.play_damage_sound()
	
		$MobTimer.stop()
		$UserInterface/Retry.show()
	else:
		respawn_player()
	
func _unhandled_input(event):
	if event.is_action_pressed("ui_accept") and $UserInterface/Retry.visible:
		# This restarts the current scene.
		get_tree().reload_current_scene()

################### Menu de pausa ######################
func _input(event):
	if event.is_action_pressed("ui_cancel"):
		toggle_pause()

func toggle_pause():
	is_paused = !is_paused
	
	get_tree().paused = is_paused
	pause_menu.visible = is_paused
	
	
func pause_game():
	is_paused = false
	get_tree().paused = false
	pause_menu.visible = false

func _on_resume_game_button_pressed() -> void:
	pause_game()


func _on_reset_game_button_pressed() -> void:
	pause_game()
	get_tree().reload_current_scene()


### sitema de vidas ###
func update_lives_ui():
	var hearts := ""
	for i in range(current_lives):
		hearts += "❤️"
	life_label.text = hearts
	
func respawn_player():
	# Reiniciar posición del jugador
	var spawn = $PlayerSpawn
	var new_player = player_scene.instantiate()

	new_player.position = spawn.position
	add_child(new_player)
	
	player = new_player 
	player.hit.connect(_on_player_hit)
	$MobTimer.start()
