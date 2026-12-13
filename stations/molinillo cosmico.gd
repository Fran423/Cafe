extends Node2D

@onready var area : Rect2 = Rect2($ColorRect.get_rect().position+global_position,$ColorRect.get_rect().size)
var price : float
var coffee_price_amount : float = 15
var current_coffee_amount : float = 50
var max_coffee_amount : float = 100
var coffee_gain_multiplier : float = 5
var basic_texture_size_y : float

func _ready() -> void:
	price = Main.prices['Cosmic coffee']
	$SubViewport/TextureProgressBar.max_value = max_coffee_amount
	$SubViewport/TextureProgressBar.value = current_coffee_amount
	$SubViewport/ProgressTexture.size = $SubViewport/TextureProgressBar.size - Vector2(36,76)
	
	basic_texture_size_y = $SubViewport/ProgressTexture.size.y
	$SubViewport/ProgressTexture.size.y = basic_texture_size_y * (current_coffee_amount/max_coffee_amount)
	$SubViewport/ProgressTexture.position = $SubViewport/TextureProgressBar.position + Vector2(18,36) - Vector2(0,($SubViewport/ProgressTexture.size.y-basic_texture_size_y))
	$AmountMarker.position.y = ($SubViewport/TextureProgressBar.max_value/-$SubViewport/TextureProgressBar.size.y)*(coffee_price_amount+1) - 16

func place(object):
	object.global_position = global_position+Vector2(0,-50)
	if object.coffee == '':
		if current_coffee_amount >= coffee_price_amount:
			object.global_position = global_position+Vector2(0,-50)
			$AudioGrindGrains.play()
			get_tree().current_scene.notifier(str(price),-1,global_position,'Kitchen')
			await get_tree().process_frame
			take_coffee()
		else:
			get_tree().current_scene.notifier('Not enough coffee left!',0,global_position,'Kitchen')
			object.return_to_og_location()
	else:
		get_tree().current_scene.notifier('Filter is full!',0,global_position,'Kitchen')
		object.return_to_og_location()

func take_coffee():
	current_coffee_amount -= coffee_price_amount
	if current_coffee_amount < coffee_price_amount:
		$AnimationPlayer.play("Warn")
	create_tween().tween_property($SubViewport/TextureProgressBar,'value',current_coffee_amount,1).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var final_size = basic_texture_size_y * (current_coffee_amount/max_coffee_amount)
	var final_pos = $SubViewport/TextureProgressBar.position + Vector2(18,36) - Vector2(0,(final_size-basic_texture_size_y))
	create_tween().tween_property($SubViewport/ProgressTexture,'size:y',final_size,1).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	create_tween().tween_property($SubViewport/ProgressTexture,'position',final_pos,1).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

var mouse_mode : String = 'none'
func _input(event: InputEvent) -> void:
	var rect : Rect2 = Rect2(position+$ColorRect.position,$ColorRect.size)
	if event is InputEventMouseButton and event.button_index == 2:
		if rect.has_point(event.position):
			mouse_mode = 'press'
			$GrinderTexture.material.set('shader_parameter/outline_color',Color.WHITE)
			$GrinderTexture.material.set('shader_parameter/outline_width',2)
			while Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and rect.has_point(get_global_mouse_position()) and current_coffee_amount <= max_coffee_amount:
				current_coffee_amount += get_process_delta_time()*coffee_gain_multiplier
				$SubViewport/TextureProgressBar.value = current_coffee_amount
				var final_size = basic_texture_size_y * (current_coffee_amount/max_coffee_amount)
				$SubViewport/ProgressTexture.size.y = final_size
				var final_pos = $SubViewport/TextureProgressBar.position + Vector2(18,36) - Vector2(0,(final_size-basic_texture_size_y))
				$SubViewport/ProgressTexture.position = final_pos
				if int(current_coffee_amount) >= coffee_price_amount:
					$AnimationPlayer.play("RESET")
				await get_tree().process_frame
	if event is InputEventMouseMotion and !Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		if rect.has_point(event.position) and Main.object_dragged == null:
			if mouse_mode != 'hover':
				mouse_mode = 'hover'
				$GrinderTexture.material.set('shader_parameter/outline_color',Color.WHITE)
				$GrinderTexture.material.set('shader_parameter/outline_width',6)
		else:
			if mouse_mode != 'none':
				mouse_mode = 'none'
				$GrinderTexture.material.set('shader_parameter/outline_color',Color.BLACK)
				$GrinderTexture.material.set('shader_parameter/outline_width',2)
