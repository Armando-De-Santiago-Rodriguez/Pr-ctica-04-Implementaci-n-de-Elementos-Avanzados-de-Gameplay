# hud.gd
extends Control

@onready var coin_label: Label = $CoinLabel
# 1. Añadimos la referencia al nuevo Label del timer
@onready var timer_label: Label = $TimerLabel

# 2. Creamos una variable para almacenar el tiempo transcurrido (en segundos)
var time_elapsed: float = 0.0

func _ready():
	# Tu código existente para las monedas
	GameManager.coins_updated.connect(update_coins)
	update_coins(GameManager.current_coins)

# 3. Usamos la función _process, que se llama en cada fotograma
func _process(delta: float):
	time_elapsed += delta
	update_timer_display()


func update_coins(count: int):
	coin_label.text = "Gorros: %s" % count

# 4. Creamos una nueva función para formatear el tiempo
func update_timer_display():
	var minutes = int(time_elapsed) / 60
	var seconds = int(time_elapsed) % 60
	timer_label.text = "Tiempo: %02d:%02d" % [minutes, seconds]
