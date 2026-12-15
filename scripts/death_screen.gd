extends Control




# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	hide()


func _process(delta: float) -> void:
		if Input.is_action_just_pressed("pause"):
			get_tree().paused = not get_tree().paused
			visible = get_tree().paused
		
