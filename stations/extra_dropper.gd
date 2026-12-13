extends Node2D
@export var extra : String
@onready var area : Rect2 = Rect2($ColorRect.get_rect().position+global_position,$ColorRect.get_rect().size)
@export var price : float
@export var color : Color
var extra_price_amount : float = 10
var current_extra_amount : float = 20
var max_extra_amount : float = 20
var extra_gain_multiplier : float = 5


func _ready() -> void:
	$Label.text = extra
	price = Main.prices[extra]
	
	$SubViewport/FluidLeftMarker.material = $SubViewport/FluidLeftMarker.material.duplicate()
	$DropperTexture.material = $DropperTexture.material.duplicate()
	$SubViewport/FluidLeftMarker.material.set('shader_parameter/wave_frequency_1',randf_range(2.5,4.5))
	$SubViewport/FluidLeftMarker.material.set('shader_parameter/wave_frequency_2',randf_range(2.5,4.5))
	$SubViewport/FluidLeftMarker.material.set('shader_parameter/water_level_percentage',calculate_fluid_percentage())
	$SubViewport/FluidLeftMarker.material.set('shader_parameter/water_color_1',color*Color("9999c9"))
	$SubViewport/TextureProgressBar.tint_under = color
	$SubViewport/Sprite2D.modulate = color
	$SubViewport/FluidLeftMarker.material.set('shader_parameter/water_color_2',color)
	$SubViewport/FluidLeftMarker.material.set('shader_parameter/starting_point',randf_range(-5,5))
	$SubViewport/TextureProgressBar.max_value = max_extra_amount
	$SubViewport/TextureProgressBar.value = current_extra_amount
	$SubViewport/FluidLeftMarker.material.set('shader_parameter/water_level_percentage',calculate_fluid_percentage())
	$AmountMarker.position.y = lerp(0.0,-$SubViewport/TextureProgressBar.size.y,extra_price_amount/max_extra_amount)

func place(object):
	if object.coffee['extras'].count(extra) < 2:
		if current_extra_amount >= extra_price_amount:
			take_extra()
			object.global_position = global_position+Vector2(0,-50)
			$SubViewport/Sprite2D.play("default")
		else:
			get_tree().current_scene.notifier(str('Not enough ',extra.to_lower(),' left!'),0,global_position,'Kitchen')

func take_extra():
	await get_tree().process_frame
	current_extra_amount -= extra_price_amount
	if current_extra_amount < extra_price_amount:
		$AnimationPlayer.play("Warn")
	create_tween().tween_property($SubViewport/TextureProgressBar,'value',current_extra_amount,1).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	
	create_tween().tween_property($SubViewport/FluidLeftMarker.material,'shader_parameter/water_level_percentage',calculate_fluid_percentage(),1).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func calculate_fluid_percentage() -> float:
	var percentage : float = remap(current_extra_amount,0,max_extra_amount,0,1)
	return percentage

var mouse_mode : String = 'none'
func _input(event: InputEvent) -> void:
	var rect : Rect2 = Rect2(position+$ColorRect.position,$ColorRect.size)
	if event is InputEventMouseButton and event.button_index == 2:
		if rect.has_point(event.position) and Main.object_dragged == null:
			mouse_mode = 'press'
			$DropperTexture.material.set('shader_parameter/outline_color',Color.WHITE)
			$DropperTexture.material.set('shader_parameter/outline_width',2)
			while Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and rect.has_point(get_global_mouse_position()) and current_extra_amount <= max_extra_amount:
				current_extra_amount += get_process_delta_time()*extra_gain_multiplier
				$SubViewport/TextureProgressBar.value = current_extra_amount
				
				if int(current_extra_amount) >= extra_price_amount:
					$AnimationPlayer.play("RESET")
				$SubViewport/FluidLeftMarker.material.set('shader_parameter/water_level_percentage',calculate_fluid_percentage())
				await get_tree().process_frame
	if event is InputEventMouseMotion and !Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		if rect.has_point(event.position) and Main.object_dragged == null:
			if mouse_mode != 'hover':
				mouse_mode = 'hover'
				$DropperTexture.material.set('shader_parameter/outline_color',Color.WHITE)
				$DropperTexture.material.set('shader_parameter/outline_width',6)
		else:
			if mouse_mode != 'none':
				mouse_mode = 'none'
				$DropperTexture.material.set('shader_parameter/outline_color',Color.BLACK)
				$DropperTexture.material.set('shader_parameter/outline_width',2)
