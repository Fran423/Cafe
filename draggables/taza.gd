extends CharacterBody2D

@onready var dragging_component = $DraggingComponent
@onready var area : Rect2 = Rect2($PlaceRect.get_rect().position+global_position,$PlaceRect.get_rect().size)
@onready var viewport : Node = get_tree().current_scene.kitchen_texture
var falling : bool = false
var original_pos : Vector2
var coffee : Dictionary = {
	'coffee' = [],
	'type' = [],
	'extras' = []
}
signal original_position_changed
func _physics_process(delta: float) -> void:
	if !is_on_floor():
		if falling:
			velocity.y += get_gravity().y*delta
	if global_position.y > 1300:
		failsafe()
	move_and_slide()

func change_pos(pos):
	original_position_changed.emit()
	original_pos = pos
	$DraggingComponent.original_location = original_pos

func place(object):
	if object.name == 'Hielo':
		if coffee['extras'].count('Ice') < 2:
			get_tree().current_scene.notifier(str(object.price),-1,global_position,'Kitchen')
			coffee['extras'].append('Ice')
		else:
			get_tree().current_scene.notifier('Ice limit reached!',0,global_position,'Kitchen')
		object.return_to_og_location()

func failsafe():
	global_position = get_tree().current_scene.get_node(viewport.texture.viewport_path).size/2
	velocity.y = 0

func update_area():
	area = Rect2($PlaceRect.get_rect().position+global_position,$PlaceRect.get_rect().size)
func _ready() -> void:
	$Sprite.material = $Sprite.material.duplicate()
	$Label.text = coffee['type']
	dragging_component.original_location = original_pos
func return_to_og_location():
	if viewport == get_tree().current_scene.counter_texture:
		falling = true
		var scale_tween = create_tween()
		scale_tween.tween_property($Sprite,'scale',Vector2(1,1),0.5).set_ease(Tween.EASE_OUT)
	else:
		falling = false
		var tween = create_tween()
		tween.tween_property(self,'position',dragging_component.original_location,get_process_delta_time()*dragging_component.return_delay)
		var scale_tween = create_tween()
		scale_tween.tween_property($Sprite,'scale',Vector2(1,1),0.5).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	velocity.y = 0

func use(destination : Node):
	update_area()
	$AnimationPlayer.play("place")
	if destination.is_in_group('Extras'):
		
		if destination.current_extra_amount < destination.extra_price_amount:
			return_to_og_location()
			return
		if coffee['extras'].count(destination.extra) < 2:
			coffee['extras'].append(destination.extra)
			get_tree().current_scene.notifier(str(destination.price),-1,global_position,'Kitchen')
			await get_tree().create_timer(0.5,false).timeout
		else:
			get_tree().current_scene.notifier(str('Enough ',destination.extra.to_lower(),'!'),0,global_position,'Kitchen')
		return_to_og_location()
	elif destination.name == 'Trash':
		change_pos(Vector2.ZERO)
		queue_free()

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
