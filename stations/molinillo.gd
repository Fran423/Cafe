extends Node2D

@onready var area : Rect2 = Rect2($ColorRect.get_rect().position+global_position,$ColorRect.get_rect().size)
var price : float
var coffee_price_amount : float = 15
var current_coffee_amount : float = 50
var max_coffee_amount : float = 100
func _ready() -> void:
	price = Main.prices['Coffee']

func place(object):
	if object.coffee == '':
		object.global_position = global_position+Vector2(0,-50)
		get_tree().current_scene.notifier(str(price),-1,global_position,'Kitchen')
		$AudioGrindGrains.play()
		take_coffee()
	else:
		get_tree().current_scene.notifier('Filter is full!',0,global_position,'Kitchen')
		object.return_to_og_location()

func take_coffee():
	current_coffee_amount -= coffee_price_amount
	create_tween().tween_property($TextureProgressBar,'value',current_coffee_amount,1).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _input(event: InputEvent) -> void:
	return
	if event is InputEventMouseButton and event.button_index == 2:
		var new_drag_area : PackedVector2Array
		for point in [$ColorRect.get_rect().position,$ColorRect.get_rect().size]:
			new_drag_area.append(to_global(point))
		if Geometry2D.is_point_in_polygon(event.position,new_drag_area):
			while Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and Geometry2D.is_point_in_polygon(get_global_mouse_position(),new_drag_area):
				print('hi')
