extends Control

@onready var labels : Array[RichTextLabel] = [$VBoxContainer4/VBoxContainer4/Days, 
	$VBoxContainer4/VBoxContainer4/Upgrades, 
	
	$VBoxContainer4/VBoxContainer/Costumers, 
	$VBoxContainer4/VBoxContainer/Served, 
	$VBoxContainer4/VBoxContainer/TimeSpent, 
	$VBoxContainer4/VBoxContainer/Contentment, 
	
	$VBoxContainer4/VBoxContainer2/Penalties, 
	$VBoxContainer4/VBoxContainer2/MoneyGained, 
	$VBoxContainer4/VBoxContainer2/MoneyLost, 
	
	$VBoxContainer4/VBoxContainer3/Performance, 
	$VBoxContainer4/VBoxContainer3/PerformanceBonus, 
	$VBoxContainer4/VBoxContainer3/Taxes,
	$VBoxContainer4/VBoxContainer3/FinalBalance]

@export var mode : String = 'Stats' #Transition #Finished
var number
func _ready() -> void:
	print(Main.daily_stats)
	if Main.daily_stats["Time spent per costumer"] is Array and !Main.daily_stats["Time spent per costumer"].is_empty():
		var sum : float = 0
		for i in Main.daily_stats["Time spent per costumer"]:
			sum += i
		sum = float(sum/Main.daily_stats["Time spent per costumer"].size())
		Main.daily_stats["Time spent per costumer"] = str("%.2f"%sum,'s')
	elif Main.daily_stats["Time spent per costumer"].is_empty():
		Main.daily_stats["Time spent per costumer"] = '[color=RED]\nNO COSTUMERS SERVED.'

	if Main.daily_stats["Costumer contentment"].is_empty():
		Main.daily_stats["Costumer contentment"] = '[color=RED]\nNO COSTUMERS SERVED.'
	else:
		var sum = 0
		
		for i in Main.daily_stats["Costumer contentment"]:
			sum += i
		var tamaño = Main.daily_stats["Costumer contentment"].size()
		var result = (float(sum)/float(tamaño))*100
		Main.daily_stats["Costumer contentment"] = str("%.2f"%result,'%')
	Main.daily_stats["[color=RED]Taxes"] = Main.starting_quota
	Main.current_money -= Main.daily_stats["[color=RED]Taxes"]
	Main.daily_stats["Final balance"] = Main.current_money
	Main.daily_stats["Day number"] = Main.day
	
	await statistics()
	if mode == 'Stats':
		await get_tree().create_timer(1,false).timeout
	mode = 'Transition'
	
	$AnimationPlayer.play("open")

var time : float
const beeping_speed : float = 2
func _process(delta: float) -> void:
	time += delta*beeping_speed
	$Label.self_modulate.a = sin(time)+0.7
func statistics():
	
	create_tween().tween_property($VBoxContainer4/Label3,'visible_ratio',1,0.5)
	create_tween().tween_property($VBoxContainer4/Label,'visible_ratio',1,0.5)
	create_tween().tween_property($VBoxContainer4/Label2,'visible_ratio',1,0.5)
	for i in labels.size():
		var color = colors(i, Main.daily_stats.values()[i])
		while labels[i].visible_ratio < 1:
			labels[i].visible_characters += 1
			$Typing.play()
			if mode == 'Stats':
				await get_tree().process_frame
		labels[i].visible_characters = -1
		var base_text = str(Main.daily_stats.keys()[i])
		var value = 0
		if Main.daily_stats.values()[i] is int:
			var speed : float = 0
			labels[i].text = str(base_text,': [color=#',color,']',int(value))
			if Main.daily_stats.values()[i] != 0:
				speed = Main.daily_stats.values()[i]
			
			while value < Main.daily_stats.values()[i]:
				value += get_process_delta_time()/(1/speed)
				if int(value) < int(value +get_process_delta_time()/(1/speed)):
					$Tick.play()
				labels[i].text = str(base_text,': [color=#',color,']',int(value))
				if mode == 'Stats':
					await get_tree().process_frame
		elif Main.daily_stats.values()[i] is float:
			var speed : float = 0
			labels[i].text = str(base_text,': [color=#',color,']',"%.2f" % value)
			if Main.daily_stats.values()[i] != 0:
				speed = Main.daily_stats.values()[i]
				
			
			while value < Main.daily_stats.values()[i]:
				value += get_process_delta_time()/(1/speed)
				labels[i].text = str(base_text,': [color=#',color,']',"%.2f" % value)
				$Tick.play()
				if mode == 'Stats':
					await get_tree().process_frame
			value = Main.daily_stats.values()[i]
			labels[i].text = str(base_text,': [color=#',color,']',"%.2f" % value)
		else:
			labels[i].text = str(base_text,': ',Main.daily_stats.values()[i])
		if i >= labels.size()-1:
			$Wing.play()
		else:
			$Ding.play()
		
	return

func colors(i,value) -> String:
	var color : Color = Color.WHITE
	match i:
		3:
			color = Color.GREEN
		5:
			if value is not String:
				if value < 50:
					color = Color.RED
				else:
					color = Color.GREEN
		6:
			if value > 0:
				color = Color.RED
		7:
			color = Color.GREEN
		8:
			color = Color.RED
	return color.to_html()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if mode == 'Stats':
			mode = 'Transition'
			return
		elif mode == 'Transition':
			mode = 'Finished'
			$AnimationPlayer.speed_scale = 30
			await get_tree().create_timer(0.05,false).timeout
			$AnimationPlayer.speed_scale = 1
			return
		else:
			mode = 'None'
			$AnimationPlayer.play("finish")
			await get_tree().create_timer(1,false).timeout
			for stat in Main.daily_stats.keys():
				Main.daily_stats[stat] = Main.basic_stats[stat]
			Main.day += 1
			print(Main.daily_stats)
			await get_tree().process_frame
			get_tree().change_scene_to_file("uid://bv35xih2ylybd")
