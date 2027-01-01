extends CharacterBody2D
class_name Player

#@onready var pfoa: Sprite2D = $pfoa
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

# Viteza de deplasare a caracterului
@export var SPEED :int = 100
@export var SPRINT_SPEED :int = 250

var actionabil :bool = false
var current_speed :int = SPEED

func _ready() -> void:
	add_to_group("player")
	#pfoa.visible = false
	actionabil = false
func _physics_process(_delta):
	current_speed = SPEED
	# Input.get_vector preia automat tastele (Săgeți sau WASD dacă sunt mapate așa în Project Settings)
	# Ordinea este: stânga, dreapta, sus, jos
	var direction = Input.get_vector("LEFT", "RIGHT", "UP", "DOWN")
	if Input.is_action_pressed("SPRINT"):
		#print("viteza")
		current_speed = SPRINT_SPEED
		
	if direction:
		# Dacă jucătorul apasă o direcție, înmulțim vectorul direcției cu viteza
		velocity = direction * current_speed
		if direction.x != 0:
			animated_sprite_2d.play("RIGHT" if direction.x > 0 else "LEFT")
		else:
			animated_sprite_2d.play("DOWN" if direction.y > 0 else "UP")
	else:
		# Dacă nu apasă nimic, oprim caracterul
		velocity = Vector2.ZERO
		animated_sprite_2d.stop()
	#print (actionabil)
	# move_and_slide() aplică viteza calculată și gestionează automat coliziunile (alunecarea pe lângă pereți)
	move_and_slide()

func intentie() -> void:
	#pfoa.visible = actionabil
	pass
