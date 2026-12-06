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
	$ColorRect.color = color
	$Label.text = extra
	price = Main.prices[extra]
	$TextureProgressBar.max_value = max_extra_amount
	$TextureProgressBar.value = current_extra_amount
	$AmountMarker.position.y = lerp(0.0,-$TextureProgressBar.size.y,extra_price_amount/max_extra_amount)

func place(object):
	if object.coffee['extras'].count(extra) < 2:
		if current_extra_amount >= extra_price_amount:
			take_extra()
			object.global_position = global_position+Vector2(0,-50)
		else:
			get_tree().current_scene.notifier(str('Not enough ',extra.to_lower(),' left!'),0,global_position,'Kitchen')

func take_extra():
	await get_tree().process_frame
	current_extra_amount -= extra_price_amount
	if current_extra_amount < extra_price_amount:
		$AnimationPlayer.play("Warn")
	create_tween().tween_property($TextureProgressBar,'value',current_extra_amount,1).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _input(event: InputEvent) -> void:
	var rect : Rect2 = Rect2(position+$ColorRect.position,$ColorRect.size)
	if event is InputEventMouseButton and event.button_index == 2:
		if rect.has_point(event.position):
			while Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and rect.has_point(get_global_mouse_position()):
				current_extra_amount += get_process_delta_time()*extra_gain_multiplier
				$TextureProgressBar.value = current_extra_amount
				print(current_extra_amount)
				if int(current_extra_amount) >= extra_price_amount:
					$AnimationPlayer.play("RESET")
				await get_tree().process_frame
