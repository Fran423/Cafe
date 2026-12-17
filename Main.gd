extends Node

signal object_placed
var current_money : float = 999999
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
	"Day number" = 0,
	"Upgrades owned" = "[UNAVAILABLE]",
	
	"Total costumers" = 0,
	"Costumers served" = 0,
	"Time spent per costumer" = [],
	"Costumer contentment" = [],
	
	"Rule break penalties" = 0,
	"Total money gained" = 0,
	"Total money lost" = 0,
	
	"Performance grade" = 0,
	"Performance bonus" = 0,
	"[color=RED]Taxes" = 0.0,
	"Final balance" = 0
}

var basic_stats : Dictionary = {
	"Day number" = 0,
	"Upgrades owned" = "[UNAVAILABLE]",
	
	"Total costumers" = 0,
	"Costumers served" = 0,
	"Time spent per costumer" = [],
	"Costumer contentment" = [],
	
	"Rule break penalties" = 0,
	"Total money gained" = 0,
	"Total money lost" = 0,
	
	"Performance grade" = 0,
	"Performance bonus" = 0,
	"[color=RED]Taxes" = 0.0,
	"Final balance" = 0
}



var order_possibilities : Dictionary = {
	'coffee' = ['normal','cosmico']
}
