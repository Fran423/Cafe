extends Node2D

var perfect_order : Array[Dictionary] = [{
	'order name' = 'Espresso',
	'coffee' = ['normal'],
	'type' = 'Cup',
	'extras' = [],
}]
var patience_running : bool = false
var max_patience : float = 10
var patience_left : float = 10 

var food_ordered : Array = []
@export var pesos : Dictionary[String,int] = {
	'coffee' = 10,
	'extras' = 3,
	'type' = 4,
	'ice' = 4,
	'food' = 10
}
@onready var notification_scene : PackedScene = load('uid://d2so5cfrqepcj')
var cards_scene : PackedScene = load('uid://lq4ggl27d7lh')
var legit : bool
var card : Node
var credentials_given : bool = false
var credentials_rejected : bool = false
var dialogues_said : Array[String]
var dialogue_script : Dictionary[String,Array] = {
	'greetings' = [{
		'side' = 1,
		'text' = '[center][font_size=50][shake rate=40 level=20]COFFEE!!',
		'pitch' = 0.001
		}],
	
	'clarification' = [{
		'side' = 0,
		'text' = '[shake rate=40 level=20]NO TIME FOR THAT.',
		'pitch' = 1
		}],
	
	'credential question' = [
		{
		'side' = 0,
		'text' = 'Sir, i need your credentials.',
		'pitch' = 1
		},
		{
		'side' = 1,
		'text' = 'Huh? Oh! Of course. Sorry.',
		'pitch' = 1,
		'action' = 'give_credentials'
		}
		],
		
	'credentials rejected' = [
		{
		'side' = 0,
		'text' = 'These credentials are outdated.',
		'pitch' = 1
		},
		{
		'side' = 1,
		'text' = '[i]Oh.',
		'pitch' = 1,
		'action' = 'give_credentials'
		}
	],
	
	'leave rejected' = [
		{
		'side' = 1,
		'text' = 'UGH. GOTTA GO!',
		'pitch' = 0.01,
		'action' = 'leave_rejected'
		}
	],
	
	'leave bad' = [
		{
		'side' = 1,
		'text' = 'THANKS.',
		'pitch' = 0.01,
		'action' = 'leave_served'
		}
	],
	'leave mid' = [
		{
		'side' = 1,
		'text' = 'THANKS.',
		'pitch' = 0.01,
		'action' = 'leave_served'
		}
	],
	'leave good' = [
		{
		'side' = 1,
		'text' = 'THANKS.',
		'pitch' = 0.01,
		'action' = 'leave_served'
		}
	]
}
signal dialogue_composed
@onready var letter = load_json("res://letter.json")
@onready var guion = load_json("res://default_script.json")
@onready var sprite_paths : Dictionary = load_json("res://costumers/character_handler.json")
var key : String = 'Ton'

func change_sprite(expression):
	var body = load(sprite_paths[key][expression]['body'])
	var face = load(sprite_paths[key][expression]['head'])
	$Body.texture = body
	$Button.texture_normal = face
	body = body.get_image()
	face = face.get_image()
	var bitmap = BitMap.new()
	bitmap.create_from_image_alpha(face,0.1)
	$Button.texture_click_mask = bitmap

func load_json(path: String) -> Dictionary:
	var file = FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("No se pudo abrir el archivo: " + path)
		return {}
	var content = file.get_as_text()
	file.close()
	var data = JSON.parse_string(content)
	if data is Dictionary:
		return data
	push_error("El JSON no contiene un Dictionary válido")
	return {}

func entered_counter(textbox,reader):
	change_sprite('neutral')
	$Whistle.play()
	give_credentials()
	$Button.disabled = false
	$PatienceBar.max_value = max_patience
	$PatienceBar.indeterminate = false
	patience_running = true
	get_tree().current_scene.change_music('change track','uid://bhh8ffidu1doj')
	connect('dialogue_composed',textbox.new_bubble)
	textbox.connect('box_clicked',box_clicked)
	textbox.connect('bubble_advanced',next_bubble)
	reader.connect('credentials_rejected',rejected)
	await get_tree().process_frame
	next_dialogue('greetings')

func build_script():
	var greeting : String = guion["greetings"].pick_random()
	var single_order : String = guion["single order"].pick_random()
	var punchline : String = guion["punch"].pick_random()
	dialogue_script['greetings'][0]['text'] = greeting
	if perfect_order[0]['order name'][0].to_upper() in 'AEIOU' and single_order.to_upper()[single_order.length()-1] == 'A':
		single_order += 'n '
	else:
		single_order += ' '
	dialogue_script['greetings'][1]['text'] = str(single_order, perfect_order[0]['order name'],punchline)


func box_clicked():
	if !credentials_given and !dialogues_said.has('credentials rejected'):
		next_dialogue('credential question')
	elif credentials_rejected and !dialogues_said.has('credentials rejected'):
		next_dialogue('credentials rejected')
	elif !dialogues_said.has('clarification'):
		next_dialogue('clarification')

func next_dialogue(dialogue_alias : String):
	dialogue_composed.emit(dialogue_script[dialogue_alias])
	dialogues_said.append(dialogue_alias)
	
func _ready() -> void:
	await get_tree().create_timer(5,false).timeout
	get_tree().current_scene.new_costumer_on_counter(self)
func next_bubble(dialogue : Dictionary):
	if dialogue.has('action'):
		call(dialogue['action'])

func _process(delta: float) -> void:
	if patience_running:
		patience_left -= delta
		if patience_left <= -0.1:
			deliver([],[])
			
	$PatienceBar.value = patience_left

func leave_rejected():
	$Button.disabled = true
	get_tree().current_scene.costumer_left()
	await get_tree().create_timer(1,false).timeout
	create_tween().tween_property(self,'position:x',-500,2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
	await get_tree().create_timer(2,false).timeout
	queue_free()
func leave_served():
	$Button.disabled = true
	get_tree().current_scene.costumer_left()
	await get_tree().create_timer(1,false).timeout
	create_tween().tween_property(self,'position:x',1652,2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
	await get_tree().create_timer(2,false).timeout
	queue_free()

func give_credentials():
	credentials_given = true
	if card:
		card.queue_free()
	legit = true
	card = cards_scene.instantiate()
	card.position = Vector2(850,300)
	card.legit = legit
	get_parent().call_deferred('add_child',card)

func rejected():
	credentials_rejected = true

func deliver(orders : Array[Dictionary],food : Array):
	card.queue_free()
	$Button.material.set_shader_parameter('active',false)
	$Whistle.play()
	patience_running = false
	get_tree().current_scene.change_music('stop','uid://bhh8ffidu1doj')
	if orders.is_empty() and food.is_empty():
		next_dialogue('leave rejected')
	else:
		var mark = grade(orders,food)
		if mark <= 50:
			next_dialogue('leave bad')
		elif mark < 100:
			next_dialogue('leave mid')
		else:
			next_dialogue('leave good')

func grade(order_delivered : Array[Dictionary], food_delivered : Array) -> int:
	var max_points : float = 0
	var points : float = 0
	var final_price : float = 0
	
	
	final_price *= 1.2
	var price_paid = final_price*(points/max_points)
	pay(price_paid)
	var final_grade : int = int(points/max_points*100)
	$Button/Label.text = str(final_grade,'%')
	return final_grade

func pay(price):
	
	var notifier : Control = notification_scene.instantiate()
	get_tree().current_scene.notifier(str(price),1,position,'Counter')
	

func _on_button_pressed() -> void:
	get_tree().current_scene.deliver_pressed(self)


func _on_button_mouse_entered() -> void:
	if !$Button.disabled:
		$Button.material.set_shader_parameter('active',true)
	
func _on_button_mouse_exited() -> void:
	$Button.material.set_shader_parameter('active',false)
