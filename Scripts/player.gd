extends CharacterBody2D


var health = 10
var SPEED = 230.0
const JUMP_VELOCITY = -300.0

# --- DASH ---
var dash_speed = 500
var is_dashing = false
var dash_time = 0.2   # duration
var dash_timer = 0.0
var dash_cooldown = 0.6
var dash_cooldown_timer = 0.0
var original_mask
var original_layer
@export var normal_layer = 1
@export var ghost_layer = 4


# --- ATTACK ---
var attack_type = 0 # 0 = none, 1 = attack_1, 2 = attack_2
var is_attacking = false
var attack_time = 0.45
var attack_timer = 0.0
var make_damage = 25

# --- HITBOX ---
@onready var hitbox = $Hitbox
@onready var hitbox_shape = $Hitbox/CollisionShape2D


@onready var animated_sprite_2d = $AnimatedSprite2D


func _ready():
	disable_hitbox()
	original_mask = collision_mask

func _physics_process(delta):
	if health <= 0:
		get_tree().reload_current_scene()
	
	# Dashing cooldown timer
	if dash_cooldown_timer > 0:
		dash_cooldown_timer -= delta
		
	# Start dash
	if Input.is_action_just_pressed("dash") and dash_cooldown_timer <= 0:
		is_dashing = true
		dash_timer = dash_time
		dash_cooldown_timer = dash_cooldown
		animated_sprite_2d.play("dash")
		
		original_mask = collision_mask
		original_layer = collision_layer
		collision_layer = ghost_layer   # ghost mode
		collision_mask = 0              # collide with nothing
		
	if is_dashing:
		dash_timer -= delta
		
		# Move in facing direction
		@warning_ignore("confusable_local_declaration")
		var direction = -1 if animated_sprite_2d.flip_h else 1
		velocity.x = direction * dash_speed

		if dash_timer <= 0:
			is_dashing = false
			collision_layer = original_layer
			collision_mask = original_mask

		# During dash, skip normal movement & animations
		move_and_slide()
		return
		
	
	# ATTACK INPUT
	if not is_attacking:
		if Input.is_action_just_pressed("attack-1"):
			is_attacking = true
			attack_type = 1
			attack_timer = attack_time
			animated_sprite_2d.play("attack-1")
			#velocity.x = 0
		elif Input.is_action_just_pressed("attack-2"):
			is_attacking = true
			attack_type = 2
			attack_timer = attack_time
			animated_sprite_2d.play("attack-2")
			#velocity.x = 0d
	
	if is_attacking:
		attack_timer -= delta
		
		# --- ATTACK 1 ---
		if attack_type == 1:
			# enable hitbox on third frame
			if animated_sprite_2d.frame == 2:
				enable_hitbox()
			else:
				disable_hitbox()
		# --- ATTACK 2 ---
		elif attack_type == 2:
			if animated_sprite_2d.frame in [1, 2]:
				enable_hitbox()
			else:
				disable_hitbox()

		if attack_timer <= 0:
			is_attacking = false
			attack_type = 0
			disable_hitbox()

		# --- DO NOT RETURN BEFORE GRAVITY ---
		# Apply gravity even while attacking
		if not is_on_floor():
			velocity += get_gravity() * delta

		# Optional: lock horizontal movement
		velocity.x = move_toward(velocity.x, 0, SPEED)

		move_and_slide()
		return

	
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		animated_sprite_2d.play("jump")
	
	var direction = Input.get_axis("left", "right")
	
	# Player animations
	if is_on_floor():
		if direction:
			animated_sprite_2d.play("run")
		else:
			animated_sprite_2d.play("idle")
	else:
		animated_sprite_2d.play("jump")
	
	if direction:
		velocity.x = direction * SPEED
		if direction == 1:
			animated_sprite_2d.flip_h = false
			hitbox.position.x = abs(hitbox.position.x)
		else:
			animated_sprite_2d.flip_h = true
			hitbox.position.x = -abs(hitbox.position.x)
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()


func enable_hitbox():
	hitbox_shape.disabled = false

func disable_hitbox():
	hitbox_shape.disabled = true


func _on_hitbox_body_entered(body):
	if body.is_in_group("enemy"):
		body.health -= make_damage
		
		
func take_damage(amount):
	health -= amount
	print("Player took damage:", amount)
