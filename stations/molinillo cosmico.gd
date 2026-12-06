extends Node2D

@onready var area : Rect2 = Rect2($ColorRect.get_rect().position+global_position,$ColorRect.get_rect().size)
var price : float
var coffee_price_amount : float = 15
var current_coffee_amount : float = 50
var max_coffee_amount : float = 100
var coffee_gain_multiplier : float = 5

func _ready() -> void:
	price = Main.prices['Cosmic coffee']
	$TextureProgressBar.max_value = max_coffee_amount
	$TextureProgressBar.value = current_coffee_amount
	$AmountMarker.position.y = ($TextureProgressBar.max_value/-$TextureProgressBar.size.y)*(coffee_price_amount+1)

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
	create_tween().tween_property($TextureProgressBar,'value',current_coffee_amount,1).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _input(event: InputEvent) -> void:
	var rect : Rect2 = Rect2(position+$ColorRect.position,$ColorRect.size)
	if event is InputEventMouseButton and event.button_index == 2:
		if rect.has_point(event.position):
			while Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and rect.has_point(get_global_mouse_position()):
				current_coffee_amount += get_process_delta_time()*coffee_gain_multiplier
				$TextureProgressBar.value = current_coffee_amount
				if int(current_coffee_amount) >= coffee_price_amount:
					$AnimationPlayer.play("RESET")
				await get_tree().process_frame
