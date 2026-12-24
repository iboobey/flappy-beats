extends Node2D

const BARS : int = 24
const MAX_HEIGHT : float = 180
const FLOOR_Y : float = 768
const WIDTH : float = 864.0

var levels : Array = []
var spectrum : AudioEffectSpectrumAnalyzerInstance


func _ready() -> void:
	levels.resize(BARS)
	levels.fill(0.0)
	spectrum = AudioServer.get_bus_effect_instance(AudioServer.get_bus_index("Music"), 0)


func _process(delta: float) -> void:
	
	var low : float = 40.0
	for i in BARS:
		var high : float = 40.0 * pow(10_000.0 / 40.0, float(i + 1) / BARS)
		var volume : float = spectrum.get_magnitude_for_frequency_range(low, high).length()
		var target : float = clampf((linear_to_db(volume) + 60.0) / 60.0, 0.0, 1.0)
		
		levels[i] = lerp(levels[i], target, 1.0 - exp(-12.0 * delta))
		
		low = high
		queue_redraw()


func _draw() -> void:
	var w : float = WIDTH / BARS
	for i in BARS:
		var height : float = 20.0 + levels[i] * (MAX_HEIGHT - 18.0)
		var color : Color =  Color.from_hsv(float(i) / BARS, 0.75, 1.0, 1.0)
		
		draw_rect(Rect2(i * w + 2, 0, w - 4, height), color)
		draw_rect(Rect2(i * w + 2, FLOOR_Y - height, w - 4, height), color)
