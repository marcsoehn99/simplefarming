extends Node

signal coins_changed(new_amount: int)
signal game_time_updated(minutes: int)

var coins: int = 50:
	set(value):
		coins = value
		coins_changed.emit(coins)

var game_time_minutes: int = 0
var _time_accumulator: float = 0.0

const SECONDS_PER_GAME_MINUTE: float = 1.0


func _ready() -> void:
	pass


func _process(delta: float) -> void:
	_time_accumulator += delta
	if _time_accumulator >= SECONDS_PER_GAME_MINUTE:
		_time_accumulator -= SECONDS_PER_GAME_MINUTE
		game_time_minutes += 1
		game_time_updated.emit(game_time_minutes)


func can_afford(price: int) -> bool:
	return coins >= price


func spend(amount: int) -> bool:
	if not can_afford(amount):
		return false
	coins -= amount
	return true


func earn(amount: int) -> void:
	coins += amount


func get_day() -> int:
	return game_time_minutes / 1440 + 1


func get_hour() -> int:
	return (game_time_minutes % 1440) / 60


func get_minute() -> int:
	return game_time_minutes % 60


func get_time_string() -> String:
	return "Tag %d  %02d:%02d" % [get_day(), get_hour(), get_minute()]
