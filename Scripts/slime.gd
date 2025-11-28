extends CharacterBody2D

var health = 75
@export var speed = 90
@export var gravity = 900
@export var attack_cooldown = 1.0
var damage = 1

var player_in_detect = false
var player_in_attack = false

@onready var player = $"../Player"
@onready var anim = $AnimatedSprite2D

# DetectArea = detects proximity
@onready var detect_area = $DetectArea

# AttackArea = detects if player is inside attack reach
@onready var attack_area = $AttackArea

# Hitbox = the damage area (Area2D)
@onready var hitbox = $Hitbox
@onready var hitbox_shape = $Hitbox/CollisionShape2D

var can_attack = true


func _ready():
	# Connect proximity signals
	detect_area.body_entered.connect(_on_detect_entered)
	detect_area.body_exited.connect(_on_detect_exited)

	attack_area.body_entered.connect(_on_attack_entered)
	attack_area.body_exited.connect(_on_attack_exited)

	# Disable hitbox until attacking
	hitbox.monitoring = false
	hitbox.monitorable = false


func _physics_process(delta):
	# Gravity
	if not is_on_floor():
		velocity.y += gravity * delta

	# Attack behavior
	if player_in_attack:
		anim.play("attack")
		attack_player()
		velocity.x = 0

	# Follow player
	elif player_in_detect:
		anim.play("run")
		follow_player()

	# Idle
	else:
		anim.play("idle")
		velocity.x = 0

	move_and_slide()

	if health <= 0:
		queue_free()


func follow_player():
	if not player:
		return

	var going_right = player.global_position.x > global_position.x
	velocity.x = speed * (1 if going_right else -1)

	anim.flip_h = not going_right

	_flip_hitbox(going_right)


# ----------------------------------------------------------
# ATTACK LOGIC + DAMAGE + HITBOX ACTIVATION
# ----------------------------------------------------------
func attack_player():
	if not can_attack or not player:
		return

	can_attack = false

	# ENABLE hitbox during active window
	hitbox.monitoring = true
	hitbox.monitorable = true

	# Damage if player is inside hitbox
	if player in hitbox.get_overlapping_bodies():
		if player.has_method("take_damage"):
			player.take_damage(damage)

	# Attack active for 0.2 seconds
	await get_tree().create_timer(0.2).timeout

	# Disable hitbox
	hitbox.monitoring = false
	hitbox.monitorable = false

	# Cooldown
	await get_tree().create_timer(attack_cooldown).timeout
	can_attack = true


# ----------------------------------------------------------
# HITBOX FLIP LEFT / RIGHT
# ----------------------------------------------------------
func _flip_hitbox(facing_right: bool):
	if facing_right:
		hitbox.position.x = abs(hitbox.position.x)
		hitbox_shape.position.x = abs(hitbox_shape.position.x)
	else:
		hitbox.position.x = -abs(hitbox.position.x)
		hitbox_shape.position.x = -abs(hitbox_shape.position.x)


# ----------------------------------------------------------
# AREA SIGNALS
# ----------------------------------------------------------
func _on_detect_entered(body):
	if body.name == "Player":
		player = body
		player_in_detect = true

func _on_detect_exited(body):
	if body.name == "Player":
		player_in_detect = false
		player = null

func _on_attack_entered(body):
	if body.name == "Player":
		player_in_attack = true

func _on_attack_exited(body):
	if body.name == "Player":
		player_in_attack = false
