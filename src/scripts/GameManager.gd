extends Node

signal coins_updated(new_count: int)

var current_coins: int = 0:
	set(value):
		current_coins = value
		coins_updated.emit(current_coins)
