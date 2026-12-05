extends CharacterBody2D


const SPEED = 100.0
const JUMP_VELOCITY = -300.0
const SPRINT_SPEED = 175.0
var current_speed = SPEED


func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
		$AnimatedSprite2D.play("jump")

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		$AnimatedSprite2D.play("jump")
		
	#if Input.is_action_just_pressed("crouch") and is_on_floor():
		#$CollisionShape2D.shape.size = Vector2(32, 24)
		#$AnimatedSprite2D.play("crouch")
		
	# will figure out this ^ later
	

	if Input.is_action_pressed("sprint"):
		current_speed = SPRINT_SPEED
	else:
		current_speed = SPEED
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("left", "right")
	if direction:
		velocity.x = direction * current_speed
		$AnimatedSprite2D.play("walk")
	else:
		velocity.x = move_toward(velocity.x, 0, current_speed)
		$AnimatedSprite2D.play("idle")
	if direction < 0:
		$AnimatedSprite2D.flip_h = true
	if direction > 0:
		$AnimatedSprite2D.flip_h = false
	if not is_on_floor() and Input.is_action_just_pressed("crouch"):
		velocity.y += 200.0

	move_and_slide()





func _on_area_2d_body_entered(body: Node2D) -> void:
	get_tree().call_deferred("reload_current_scene")
