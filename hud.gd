extends CanvasLayer

@onready var money_label = $Control/MoneyLabel
@onready var zone_label = $Control/ZoneLabel
@onready var controls_label = $Control/ControlsLabel

func _ready():
	money_label.text = "RD$ 25,000"
	zone_label.text = "Santo Domingo - Plaza de la Bandera"
	controls_label.text = "WASD: Moverse | Shift: Correr | F: Subir/Bajar del Auto"

func set_zone(zone_name: String):
	zone_label.text = zone_name
