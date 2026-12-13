extends Node2D

@onready var dragging_component = $DraggingComponent
@onready var area : Rect2 = Rect2($PlaceRect.get_rect().position+global_position,$PlaceRect.get_rect().size)
@export var viewport : Node
var coffee : String
var compressed : int = 0

func update_area():
	area = Rect2($PlaceRect.get_rect().position+global_position,$PlaceRect.get_rect().size)
func _ready() -> void:
	dragging_component.original_location = global_position
	
func return_to_og_location():
	var tween : Tween = create_tween()
	tween.tween_property(self,'position',dragging_component.original_location,get_process_delta_time()*dragging_component.return_delay)
	var scale_tween = create_tween()
	scale_tween.tween_property($Sprite,'scale',Vector2(1,1),0.5).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	await tween.finished
	update_area()
func compress():
	compressed += 1

func use(destination : Node):
	$AnimationPlayer.play("place")
	if destination.name in ['MolinilloCosmico','MolinilloCafe'] and destination.current_coffee_amount >= destination.coffee_price_amount:
		if coffee == '':
			$Sprite.scale = Vector2(1,1)
			if destination.name == 'MolinilloCafe' and coffee != 'normal':
				coffee = 'normal'
			elif destination.name == 'MolinilloCosmico':
				coffee = 'cosmic'
			elif destination.name == 'Cafetera':
				destination.add(coffee)
		else:
			return_to_og_location()
	elif destination.name == 'Trash':
		if coffee not in [null,'']:
			coffee = ''
			get_tree().current_scene.notifier('Emptied!',0,global_position,'Kitchen')
		else:
			get_tree().current_scene.notifier('Already empty!',0,global_position,'Kitchen')
		return_to_og_location()

var mouse_mode : String = 'none'
func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and !Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		if Geometry2D.is_point_in_polygon(event.position-global_position,$DraggingComponent.drag_area) and Main.object_dragged == null:
			if mouse_mode != 'hover':
				mouse_mode = 'hover'
				$Sprite.material.set('shader_parameter/outline_color',Color.WHITE)
				$Sprite.material.set('shader_parameter/outline_width',4)
		else:
			if mouse_mode != 'none':
				mouse_mode = 'none'
				$Sprite.material.set('shader_parameter/outline_color',Color.BLACK)
				$Sprite.material.set('shader_parameter/outline_width',2)
