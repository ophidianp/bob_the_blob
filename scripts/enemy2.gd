extends CharacterBody2D


const SPEED = 30.0
const JUMP_VELOCITY = -400.0
var dir = 1
const GROW_AMOUNT = 0.1

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	if position.x >= 2267:
		dir = -1
	if position.x <= 1990:
		dir = 1
	
	# Handle jump.
	velocity.x = dir * SPEED
	$AnimatedSprite2D.flip_h = dir < 0
	
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	
	

	move_and_slide()

func _on_stomp_area_body_entered(body: Node2D) -> void:
	if "ground_slam" in body and body.ground_slam:
		queue_free()
		body.grow()

func _on_kill_area_body_entered(body: Node2D) -> void:
	if "ground_slam" in body and not body.ground_slam:
		body.dead = true
		
