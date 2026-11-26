extends CharacterBody2D

const SHURIKEN = preload("res://shuriken.tscn")

const SPEED = 300.0
const JUMP_VELOCITY = -400.0

var dash_speed:int = 600
var gravity:float = 1000.0
var fall_gravity:float = 1400.0
var num_jumps:int = 1
var attack:bool = false

enum STATES {
	IDLE,
	WALK,
	JUMP,
	FALL,
	ATTACK,
	DASH
}

var current_state:STATES = STATES.IDLE


func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("attack"):
		current_state = STATES.ATTACK
	#if Input.is_action_just_pressed("shuriken"):
		#shuriken()
	if Input.is_action_just_pressed("dash"):
		current_state = STATES.DASH
	
	match current_state:
		STATES.IDLE:
			if Input.is_action_pressed("left") or Input.is_action_pressed("right"):
				current_state = STATES.WALK
			elif Input.is_action_just_pressed("jump") and is_on_floor():
				velocity.y = JUMP_VELOCITY
				current_state = STATES.JUMP
		STATES.WALK:
			if not Input.is_action_pressed("left") and not Input.is_action_pressed("right"):
				current_state = STATES.IDLE
			elif Input.is_action_pressed("jump"):
				velocity.y = JUMP_VELOCITY
				current_state = STATES.JUMP
		STATES.ATTACK:
			if Input.is_action_pressed("jump") and is_on_floor():
				$Attack.monitoring = false
				velocity.y = JUMP_VELOCITY
				current_state = STATES.JUMP
		
	if Input.is_action_pressed("left"):
		flip(true)
	elif Input.is_action_pressed("right"):
		flip(false)

	if Input.is_action_just_released("jump") and velocity.y < 0:
		velocity.y = JUMP_VELOCITY / 4

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		if velocity.y < 0:
			velocity.y += gravity * delta
		else:
			velocity.y += fall_gravity * delta
	
	match current_state:
		STATES.IDLE:
			velocity.x = move_toward(velocity.x, 0, SPEED)
			$Animations.play("idle")
		STATES.WALK:
			velocity.x = Input.get_axis("left", "right") * SPEED
			$Animations.play("walk")
		STATES.JUMP:
			velocity.x = Input.get_axis("left", "right") * SPEED
			$Animations.play("jump")
			if velocity.y > 0:
				current_state = STATES.FALL
		STATES.FALL:
			velocity.x = Input.get_axis("left", "right") * SPEED
			$Animations.play("fall")
			if is_on_floor():
				if velocity.x == 0:
					current_state = STATES.IDLE
				else:
					current_state = STATES.WALK
		STATES.ATTACK:
			velocity.x = Input.get_axis("left", "right") * SPEED
			$Animations.play("attack")
		STATES.DASH:
			if $Sprites.flip_h == true:
				velocity.x = dash_speed * -1
			else:
				velocity.x = dash_speed
			$Animations.play("dash")
	
	move_and_slide()

func flip(left:bool):
	if left:
		$Sprites.flip_h = true
	else:
		$Sprites.flip_h = false

#func shuriken():
	#var shuriken = SHURIKEN.instantiate()
	#shuriken.global_position = $Marker2D.global_position
	#add_child(shuriken)

func animation_finish():
	if is_on_floor():
		if velocity.x == 0:
			current_state = STATES.IDLE
		else:
			current_state = STATES.WALK
	else:
		current_state = STATES.FALL
