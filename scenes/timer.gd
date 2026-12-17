extends Label

var time := 0.0
@export var player: CharacterBody2D
@export var win_screen: Control

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	if player.win:
		player.process_mode = Node.PROCESS_MODE_DISABLED
		win_screen.get_node("Label").text = "Time: " + text
		win_screen.show()
		return
	
	
	
	else:
		time += delta
		var minutes = int(time / 60)
		var seconds = int(time) % 60
		var hundredths = int(time * 100) % 100
		text = "%02d:%02d.%02d" % [minutes, seconds, hundredths]
	
