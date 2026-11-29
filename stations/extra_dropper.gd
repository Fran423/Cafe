extends Node2D
@export var extra : String
@onready var area : Rect2 = Rect2($ColorRect.get_rect().position+global_position,$ColorRect.get_rect().size)
@export var price : float

func _ready() -> void:
	$Label.text = extra
	price = Main.prices[extra]

func place(object):
	if object.coffee['extras'].count(extra) < 3:
		object.global_position = global_position+Vector2(0,-50)
		
