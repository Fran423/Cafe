extends Control

@onready var labels : Array[Label] = [$VBoxContainer4/VBoxContainer4/Days, 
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
	$VBoxContainer4/VBoxContainer3/PerformanceBonus2]

var number
func _ready() -> void:
	create_tween().tween_property($VBoxContainer4/Label3,'visible_ratio',1,0.5)
	create_tween().tween_property($VBoxContainer4/Label,'visible_ratio',1,0.5)
	create_tween().tween_property($VBoxContainer4/Label2,'visible_ratio',1,0.5)

var current_label : int = 0
var base_value = 0
@onready var base_text = Main.daily_stats.keys()[current_label]
@onready var value = Main.daily_stats.values()[current_label]
func _process(delta: float) -> void:
	if current_label < labels.size():
		
		if labels[current_label].visible_ratio < 1:
			labels[current_label].visible_characters += 1
		else:
			
			current_label += 1
			if current_label >= labels.size():
				return
			base_value = 0
			base_text = Main.daily_stats.keys()[current_label]
			value = Main.daily_stats.values()[current_label]
		labels[current_label].text = str(base_text,': ',value)
