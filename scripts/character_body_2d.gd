extends CharacterBody2D


const SPEED = 100.0
const JUMP_VELOCITY = -300.0
const SPRINT_SPEED = 175.0
const WATER_GRAVITY = 0.3
const WATER_SINK_SPEED = 60.0
const SWIM_VELOCITY = -150.0
const GROW_AMOUNT = 0.1
const MAX_SCALE  = 2.0

var current_speed = SPEED
var ground_slam = false
var level = 0
var win = false

@export var tile_map_layer: TileMapLayer
@export var death_screen: Control

var under_water: bool = false
const MAX_TIME_UNDER = 30.0
var air_left = MAX_TIME_UNDER
var dead = false


func check_if_under() -> bool:
	if tile_map_layer == null:
		return false
	var cell := tile_map_layer.local_to_map(tile_map_layer.to_local(global_position))
	var data := tile_map_layer.get_cell_tile_data(cell)
	return data != null and data.get_custom_data("under_water")

func _ready() -> void:
	$O2_Bar.max_value = MAX_TIME_UNDER

func grow() -> void:
	var new_size = min(scale.x + GROW_AMOUNT, MAX_SCALE)
	create_tween().tween_property(self, 'scale', Vector2(new_size,new_size), 0.2)
	level += 1

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		if under_water:
			velocity += get_gravity() * WATER_GRAVITY * delta
			$AnimatedSprite2D.play("jump")
		else:
			velocity += get_gravity() * delta
			$AnimatedSprite2D.play("jump")

	# Handle jump.
	if Input.is_action_just_pressed("jump"):
		if is_on_floor():
			velocity.y = JUMP_VELOCITY
			$AnimatedSprite2D.play("jump")
		elif under_water:
			velocity.y = SWIM_VELOCITY
			$AnimatedSprite2D.play("jump")
			
			
	if level >= 8:
		win = true
		
		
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
		ground_slam = true
	if is_on_floor() and ground_slam:
		var below := tile_map_layer.local_to_map(tile_map_layer.to_local(global_position + Vector2(0,12)))
		var data := tile_map_layer.get_cell_tile_data(below)
		if data != null and data.get_custom_data("breakable"):
			tile_map_layer.erase_cell(below)
		else:
			ground_slam = false
	under_water = check_if_under()
	if under_water:
		$O2_Bar.visible = true
		$O2_Bar.value = air_left
		air_left -= delta
		if air_left <= 0 and not dead:
			dead = true
	else:
		air_left = MAX_TIME_UNDER
		$O2_Bar.visible = false
	if dead:
		get_tree().paused = true
		death_screen.show()

	move_and_slide()
	
	
func _on_area_2d_body_entered(body: Node2D) -> void:
	if body == self:
		dead = true
