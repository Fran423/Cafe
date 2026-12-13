extends Node

signal object_placed
var current_money : float = 1300
var object_dragged : Node

var starting_quota : float = 500
var daily_quota_increase : float = 25
var day : int = 1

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

var daily_stats : Dictionary = {
	"Day number" = 1,
	"Upgrades owned" = "[UNAVAILABLE]",
	
	"Total costumers" = 0,
	"Costumers served" = 0,
	"Time spent per costumer" = 0,
	"Costumer contentment" = "[UNAVAILABLE]",
	
	"Rule break penalties" = 0,
	"Total oney gained" = 0,
	"Total oney lost" = 0,
	
	"Performance grade" = "[UNAVAILABLE]",
	"Performance bonus" = "[UNAVAILABLE]",
	"Final balance" = 1300.00
}




var order_possibilities : Dictionary = {
	'coffee' = ['normal','cosmico']
}
