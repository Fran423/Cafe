extends Node2D

var perfect_order : Array[Dictionary] = [{
	'order name' = '[shake]COFFEE!!',
	'coffee' = ['normal'],
	'type' = 'Cup',
	'extras' = [],
}]
var patience_running : bool = false
var max_patience : float = 12
var patience_threshold : float = 35
var patience_left : float = 12
var time_taken : float

var shaking : bool = false
var shaking_intensity : float = 1.5
var shaking_time_left : float = 0
var shaking_time_interval : float = 0.05

var center_pos_x = 512
var food_ordered : Array = [
	'Croissant',
	'Tomato toast']
@export var pesos : Dictionary[String,int] = {
	'coffee' = 10,
	'extras' = 3,
	'type' = 4,
	'ice' = 4,
	'food' = 5
}
@onready var notification_scene : PackedScene = load('uid://d2so5cfrqepcj')
var cards_scene : PackedScene = load('uid://lq4ggl27d7lh')
var legit : bool
var card : Node
var happy : bool
var credentials_given : bool = false
var credentials_rejected : bool = false
var dialogues_said : Array[String]
var dialogue_script : Dictionary[String,Array] = {
	'greetings' = [{
		'side' = 1,
		'text' = '[shake]COFFEE!!!',
		'pitch' = 1
		}],
	
	'clarification' = [{
		'side' = 1,
		'text' = 'NO TIME FOR THAT!!',
		'pitch' = 1
		}],
	
	'credential question' = [
		{
		'side' = 1,
		'text' = 'NO TIME FOR THAT!!',
		'pitch' = 1
		}],
		
	'credentials rejected' = [
		{
		'side' = 1,
		'text' = 'NO TIME FOR THAT!!',
		'pitch' = 1
		}],
	
	'leave rejected' = [
		{
		'side' = 1,
		'text' = 'Ugh... Sorry. Gotta go...',
		'pitch' = 1,
		'action' = 'leave_rejected'
		}
	],
	
	'leave bad' = [
		{
		'side' = 1,
		'text' = 'Ugh... Sorry. Gotta go...',
		'pitch' = 1,
		'action' = 'leave_served'
		}
	],
	'leave good' = [
		{
		'side' = 1,
		'text' = 'HELL YEAH!!',
		'pitch' = 0,
		'action' = 'leave_served'
		}
	]
}
signal dialogue_composed
@onready var letter = load_json("res://letter.json")
@onready var guion = load_json("res://default_script.json")
@onready var sprite_paths : Dictionary = load_json("res://costumers/character_handler.json")
var character : String = "Ton"

var breath_speed : float = 1
var breath_amount : float = 10
var breath_time : float = 0
var nervous : bool = false

func change_sprite(expression):
	var face = load(sprite_paths[character][expression]['head'])
	$Button.texture_normal = face
	var body = load(sprite_paths[character][expression]['body'])
	$Body.texture = body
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
	$Whistle.play()
	get_tree().current_scene.change_bg_music('uid://bhh8ffidu1doj')
	give_credentials()
	change_sprite('neutral')
	$Button.disabled = false
	$PatienceBar.max_value = max_patience
	$PatienceBar.indeterminate = false
	patience_running = true
	connect('dialogue_composed',textbox.new_bubble)
	textbox.connect('box_clicked',box_clicked)
	textbox.connect('bubble_advanced',next_bubble)
	reader.connect('credentials_read',read_credentials)
	await get_tree().process_frame
	next_dialogue('greetings')


func box_clicked():
	if !credentials_given and !dialogues_said.has('credentials rejected'):
		next_dialogue('credential question')
		patience_left += 3
	elif credentials_rejected and !dialogues_said.has('credentials rejected'):
		next_dialogue('credentials rejected')
		if !shaking:
			start_shaking()
		
	elif !dialogues_said.has('clarification'):
		next_dialogue('clarification')

func next_dialogue(dialogue_alias : String):
	dialogue_composed.emit(dialogue_script[dialogue_alias])
	dialogues_said.append(dialogue_alias)
	if !$Animations.is_playing():
		$Animations.play("Bob head")
		await $Animations.animation_finished
	
func _ready() -> void:
	patience_threshold = max_patience*0.3
	position.x = -600
	create_tween().tween_property(self,'position:x',center_pos_x,2).set_trans(Tween.TRANS_BACK)
	
	patience_running = true
	await get_tree().create_timer(2,false).timeout
	
	patience_left = max_patience
	get_tree().current_scene.new_costumer_on_counter(self)

func _process(delta: float) -> void:
	if patience_running:
		time_taken += delta
		patience_left -= delta
		if patience_left <= -0.1:
			deliver([],[])
		elif patience_left <= patience_threshold and !shaking:
			start_shaking()
	if shaking:
		shaking_time_left -= delta
		if shaking_time_left <= 0:
			position.x = center_pos_x+shaking_intensity
			shaking_intensity *= -1
			shaking_time_left = shaking_time_interval
	$PatienceBar.value = patience_left
	if patience_running:
		breath_time += delta*breath_speed
		$Body.position.y = sin(breath_time)*breath_amount-80
		$Button.position.y = lerp($Button.position.y,$Body.position.y-640,delta*2)

func start_shaking():
	shaking = true
	patience_running = false
	change_sprite('impatient')
	$Animations.play('Start shaking')
	await $Animations.animation_finished
	patience_running = true
	breath_amount *= 0.5
	breath_speed *= 5

func next_bubble(dialogue : Dictionary):
	if dialogue.has('action'):
		call(dialogue['action'])

func leave_rejected():
	$Whistle.play()
	$Button.disabled = true
	get_tree().current_scene.change_bg_music()
	await get_tree().create_timer(1.2,false).timeout
	create_tween().tween_property(self,'position:x',-600,1).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	await get_tree().create_timer(1.5,false).timeout
	get_tree().current_scene.costumer_left(self,false)
	queue_free()
func leave_served():
	$Button.disabled = true
	get_tree().current_scene.change_bg_music()
	Main.daily_stats["Time spent per costumer"].append(time_taken)
	await get_tree().create_timer(1.2,false).timeout
	create_tween().tween_property(self,'position:x',1752,1).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	await get_tree().create_timer(1.5,false).timeout
	get_tree().current_scene.costumer_left(self,true)
	queue_free()

func give_credentials():
	credentials_given = true
	if card:
		card.queue_free()
	legit = 1
	card = cards_scene.instantiate()
	card.position = Vector2(850,300)
	card.legit = legit
	get_parent().call_deferred('add_child',card)

func read_credentials(result):
	credentials_rejected = !result
	get_tree().current_scene.costumer_checked = true

func deliver(orders : Array[Dictionary],food : Array):
	shaking = false
	patience_running = 0
	$Animations.play("Jump")
	if card:
		card.queue_free()
	$Button.material.set_shader_parameter('active',false)
	if orders.is_empty() and food.is_empty():
		next_dialogue('leave rejected')
		happy = false
		change_sprite('angry')
		$AudioReject.play()
	else:
		Main.daily_stats['Costumers served'] += 1
		happy = true
		var mark : bool = grade(orders,food)
		if mark:
			next_dialogue('leave good')
			change_sprite('happy')
			$AudioCorrect.play()
		else:
			next_dialogue('leave bad')
			change_sprite('angry')
			$AudioMistake.play()
			

func grade(order_delivered : Array[Dictionary], food_delivered : Array) -> bool:
	var final_price : float = 0
	 
	#final price
	for order in perfect_order:
		match order['coffee']:
			'normal': final_price += Main.prices['Coffee']
			'cosmic': final_price += Main.prices['Cosmic coffee']
		for extra in order['extras']:
			final_price += Main.prices[extra]
		for food in food_ordered:
			final_price += Main.prices['Food']
	final_price *= 1.2
	for i : Dictionary in perfect_order:
		i.erase('order name')
	var price_paid : float
	#checks every type of coffee and returns false if the amount of that type doesn't match with the order delivered
	if order_delivered.size() != perfect_order.size():
		price_paid = 0
		pay(price_paid)
		return false
	for i in range(order_delivered.size()):
		for x in perfect_order[i]['coffee']:
			if order_delivered[i]['coffee'].count(x) != perfect_order[i]['coffee'].count(x):
				price_paid = 0
				pay(price_paid)
				Main.daily_stats["Costumer contentment"].append(0)
				return false
		if perfect_order[i]['type'] != order_delivered[i]['type']:
			price_paid = 0
			pay(price_paid)
			Main.daily_stats["Costumer contentment"].append(0)
			return false
		for x in perfect_order[i]['extras']:
			if order_delivered[i]['extras'].count(x) != perfect_order[i]['extras'].count(x):
				price_paid = 0
				pay(price_paid)
				Main.daily_stats["Costumer contentment"].append(0)
				return false
	price_paid = final_price
	pay(price_paid)
	Main.daily_stats["Costumer contentment"].append(1)
	return true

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
