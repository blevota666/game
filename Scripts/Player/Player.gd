extends CharacterBody2D

const SPEED = 300.0
const JUMP_VELOCITY = -400.0
const ROLL_SPEED = 600.0
const WALL_JUMP_VELOCITY = Vector2(400, -350)
const GRAVITY = 980.0

var is_rolling = false
var can_roll = true
var roll_timer = 0.0
const ROLL_DURATION = 0.35
const ROLL_COOLDOWN = 0.5

var is_wall_sliding = false
const WALL_SLIDE_SPEED = 100.0

# These nodes will need to be added in the scene:
# Sprite2D (Sprite2D)
# CoyoteTimer (Timer)
# AttackArea (Area2D) with CollisionShape2D
@onready var sprite = $Sprite2D if has_node("Sprite2D") else null
@onready var coyote_timer = $CoyoteTimer if has_node("CoyoteTimer") else null
@onready var attack_area = $AttackArea if has_node("AttackArea") else null

func _physics_process(delta):
	if is_rolling:
		_handle_roll(delta)
		move_and_slide()
		return

	_handle_gravity(delta)
	_handle_wall_slide(delta)
	_handle_jump()
	_handle_movement(delta)
	_handle_combat()
	_check_roll()
	
	move_and_slide()

func _handle_gravity(delta):
	if not is_on_floor() and not is_wall_sliding:
		velocity.y += GRAVITY * delta

func _handle_wall_slide(delta):
	if is_on_wall_only() and velocity.y > 0:
		var direction = Input.get_axis("ui_left", "ui_right")
		if (direction < 0 and get_wall_normal().x > 0) or (direction > 0 and get_wall_normal().x < 0):
			is_wall_sliding = true
			velocity.y = min(velocity.y, WALL_SLIDE_SPEED)
			return
	is_wall_sliding = false

func _handle_jump():
	if Input.is_action_just_pressed("ui_accept"):
		var can_coyote_jump = coyote_timer and not coyote_timer.is_stopped()
		if is_on_floor() or can_coyote_jump:
			velocity.y = JUMP_VELOCITY
		elif is_wall_sliding:
			velocity.x = get_wall_normal().x * WALL_JUMP_VELOCITY.x
			velocity.y = WALL_JUMP_VELOCITY.y
			is_wall_sliding = false

func _handle_movement(delta):
	var direction = Input.get_axis("ui_left", "ui_right")
	if direction:
		velocity.x = direction * SPEED
		if sprite:
			if direction < 0:
				sprite.flip_h = true
			elif direction > 0:
				sprite.flip_h = false
		if attack_area:
			if direction < 0:
				attack_area.scale.x = -1
			elif direction > 0:
				attack_area.scale.x = 1
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		
	# Start Coyote Timer
	if not is_on_floor() and coyote_timer and coyote_timer.is_stopped() and velocity.y >= 0:
		coyote_timer.start()

func _check_roll():
	if Input.is_action_just_pressed("roll") and can_roll and is_on_floor():
		is_rolling = true
		can_roll = false
		velocity.y = 0
		var direction = Input.get_axis("ui_left", "ui_right")
		
		# Role in facing direction if no movement key is pressed
		if direction == 0:
			if sprite:
				direction = -1 if sprite.flip_h else 1
			else:
				direction = 1
				
		velocity.x = direction * ROLL_SPEED
		
		# Invincibility frames logic goes here (collision layer masking etc)
		
		get_tree().create_timer(ROLL_DURATION).timeout.connect(_end_roll)
		get_tree().create_timer(ROLL_COOLDOWN).timeout.connect(func(): can_roll = true)

func _handle_roll(delta):
	# Velocity maintained during roll. Gravity/Movement logic ignored.
	pass

func _end_roll():
	is_rolling = false
	# Invincibility frames off

func _handle_combat():
	if Input.is_action_just_pressed("attack"):
		print("Sword Slash! (Insert animation and hitbox logic here)")
		# Usually enable AttackArea collision logic for a fraction of a second
