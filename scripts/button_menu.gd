extends Button


# button animations below

@export var hover_scale := Vector2(1.08, 1.08)
@export var press_scale := Vector2(0.95, 0.95)
@export var duration := 0.12

var styles := {}
var font_colours := {}
var scales := {}
var anim_style: StyleBoxFlat
var last_mode := -1
var tween: Tween

func _ready() -> void:
	styles = {
		DRAW_NORMAL: get_theme_stylebox("normal"),
		DRAW_PRESSED: get_theme_stylebox("pressed"),
		DRAW_HOVER: get_theme_stylebox("hover"),
	}
	font_colours = {
		DRAW_NORMAL: get_theme_color("font_color"), 
		DRAW_HOVER: get_theme_color("font_hover_color"), 
		DRAW_PRESSED: get_theme_color("font_pressed_color"), 
	}
	scales = {
		DRAW_NORMAL: Vector2.ONE,
		DRAW_HOVER: hover_scale,
		DRAW_PRESSED: press_scale,
	}
	
	anim_style = styles[DRAW_NORMAL].duplicate()
	anim_style.border_blend = true
	for state in ['normal', 'hover', 'pressed', 'hover_pressed']:
		add_theme_stylebox_override(state, anim_style)
	set_font_colour(font_colours[DRAW_NORMAL])
	pressed.connect(_on_pressed)


func _process(delta: float) -> void:
	pivot_offset = size / 2
	var mode := get_draw_mode()
	if mode != last_mode and styles.has(mode):
		last_mode = mode
		animate_to(mode)


func animate_to(mode: int) -> void:
	var target: StyleBoxFlat = styles[mode]
	if tween:
		tween.kill()
	tween = create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, 'scale', scales[mode], duration)
	tween.tween_property(anim_style, 'bg_color', target.bg_color, duration)
	tween.tween_property(anim_style, 'border_color', target.border_color, duration)
	for side in ['left', 'top', 'bottom', 'right']:
		tween.tween_property(anim_style, 'border_width_' + side, target.get('border_width_' + side), duration)
		tween.tween_property(anim_style, 'expand_margin_' + side, target.get('expand_margin_' + side), duration)
	for corner in ['top_left', 'top_right', 'bottom_left', 'bottom_right']:
		tween.tween_property(anim_style, 'corner_radius_' + corner, target.get('corner_radius_' + corner), duration)
	tween.tween_method(set_font_colour, get_theme_color("font_color"), font_colours[mode], duration)


func set_font_colour(c: Color) -> void:
	for n in ['font_color', 'font_hover_color', 'font_pressed_color']:
		add_theme_color_override(n,c)
		
func _on_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file('res://scenes/main_menu.tscn')
