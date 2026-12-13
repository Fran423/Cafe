extends Node2D

@onready var area : Rect2 = Rect2($Hitbox.get_rect().position+global_position,$Hitbox.get_rect().size)
@onready var envase_marca : Marker2D = $EnvaseMarca
@onready var cazo_marca : Marker2D = $CazoMarca
var filling : bool = false
var value_needed : float = 5
var fillings_left : float = 5
var medium_fillings : float = 5
var random_filling_range_size : float = 0.5

var items : Dictionary = {
	'cazo' = null,
	'envase' = null
}



#func add(coffee):
#	pass

func _ready() -> void:
	if fillings_left < 1:
		$SubViewport/SmokeBad.emitting = true
	elif fillings_left <= 2:
		$SubViewport/SmokeWarn.emitting = true


func fix():
	fillings_left = medium_fillings + randf_range(-random_filling_range_size,random_filling_range_size)
	$SubViewport/SmokeBad.emitting = false
	$SubViewport/SmokeWarn.emitting = false
func place(object):
	if object.name == 'Cazo':
		if items['cazo'] == null:
			
			
			if object.coffee in [null,'']:
				get_tree().current_scene.notifier('Filter is empty!',0,global_position,'Kitchen')
				object.return_to_og_location()
				return
			elif object.compressed <= 0:
				get_tree().current_scene.notifier('Filter not pressed!',0,global_position,'Kitchen')
				object.return_to_og_location()
				return
			items['cazo'] = object
			$AudioObjectPlaced.play()
			object.global_position = $CazoMarca.global_position
			object.get_node('DraggingComponent').connect('grabbed',cazo_retirado)
		else:
			object.return_to_og_location()
			return
	elif object.is_in_group('Envases'):
		if items['envase'] == null:
			$AudioObjectPlaced.play()
			object.global_position = $EnvaseMarca.global_position
			object.change_pos($EnvaseMarca.global_position)
			items['envase'] = object
			object.get_node('DraggingComponent').connect('grabbed',envase_retirado)
		else:
			get_tree().current_scene.notifier('Remove the last cup first!',0,global_position,'Kitchen')
			object.return_to_og_location()
			return
	fill_cup()
func cazo_retirado():
	if items['cazo'] != null:
		items['cazo'].get_node('DraggingComponent').disconnect('grabbed',cazo_retirado)
		items['cazo'] = null
		
func envase_retirado():
	if items['envase'] != null:
		items['envase'].get_node('DraggingComponent').disconnect('grabbed',envase_retirado)
		items['envase'] = null
		
func fill_cup():
	if items['cazo'] != null and items['envase'] != null:
		if fillings_left < 1:
			get_tree().current_scene.notifier('The machine is making noises...',0,global_position,'Kitchen')
			items['cazo'].return_to_og_location()
			cazo_retirado()
		elif items['envase'].coffee['coffee'].size() < 2:
			fillings_left -= 1
			if fillings_left < 1:
				$SubViewport/SmokeBad.emitting = true
				$SubViewport/SmokeWarn.emitting = false
			elif fillings_left <= 2:
				$SubViewport/SmokeBad.emitting = false
				$SubViewport/SmokeWarn.emitting = true
			items['envase'].coffee['coffee'].append(items['cazo'].coffee)
			items['cazo'].get_node('DraggingComponent').draggable = false
			items['envase'].get_node('DraggingComponent').draggable = false
			items['envase'].use(self)
			items['cazo'].use(self)
			$AudioWorking.play()
			await get_tree().create_timer(0.5,false).timeout
			items['cazo'].get_node('DraggingComponent').draggable = true
			items['envase'].get_node('DraggingComponent').draggable = true
			items['cazo'].return_to_og_location()
			items['cazo'].coffee = ''
			items['cazo'].compressed = 0
			
			cazo_retirado()
		else:
			get_tree().current_scene.notifier('Cup is full!',0,global_position,'Kitchen')
			items['cazo'].return_to_og_location()
			cazo_retirado()

func _process(delta: float) -> void:
	if filling:
		$ProgressBubble.global_position = get_global_mouse_position() + Vector2(-$ProgressBubble.size.x/2,-$ProgressBubble.size.x)

func _input(event: InputEvent) -> void:
	var rect : Rect2 = Rect2(position+$Hitbox.position,$Hitbox.size)
	if event is InputEventMouseButton and event.button_index == 2:
		if event.pressed and medium_fillings-fillings_left >= 1:
			if rect.has_point(event.position):
				$AnimationPlayer.play("appear")
				filling = true
				$ProgressBubble.max_value = value_needed
				var value_fixed : float = 0
				while Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and rect.has_point(get_global_mouse_position()):
					value_fixed += get_process_delta_time()
					$ProgressBubble.value = value_fixed
					if value_fixed >= value_needed:
						$AnimationPlayer.play("fixed")
						filling = false
						await $AnimationPlayer.animation_finished
						filling = false
						fix()
						return
					await get_tree().process_frame
				filling = false
				$AnimationPlayer.play_backwards("appear")
	
		
