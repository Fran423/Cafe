extends Node

signal object_placed
var current_money : float = 1300
var object_dragged : Node
var prices : Dictionary = {
	'Coffee' = 2.5,
	'Cosmic coffee' = 2.5,
	'Vanilla' = 5,
	'Alcohol' = 5,
	'Ginger' = 5,
	'Pepper' = 5,
	'Milk' = 5,
	'Food' = 5,
	'Ice' = 2
}





var order_possibilities : Dictionary = {
	'coffee' = ['normal','cosmico']
}
