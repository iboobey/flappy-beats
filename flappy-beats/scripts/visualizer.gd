extends Node2D

const BARS : int = 24

var heights : Array = []
var offset : float = 0.0

var peaks : Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]

@onready var spectrum : AudioEffectSpectrumAnalyzerInstance = AudioServer.get_bus_effect_instance(AudioServer.get_bus_index("Music"), 0)


func _ready() -> void:
	assert(spectrum != null, "SpectrumAnalyzer is not assigned to the bus!!!!!!")
	heights.resize(BARS)
	heights.fill(0.0)


func bars():
	var bar_list : Array = []
	for i in BARS:
		var x : float = fposmod(i * 36 - offset + 36, 864.0) - 34
		var h : float = heights[i % 12]
		
		bar_list.append(Rect2(x, 0, 32, h))
		bar_list.append(Rect2(x, 768 - h, 32, h))
	return bar_list


func _process(delta: float) -> void:
	for i in 12:
		var high := i >= 9
		var volume = spectrum.get_magnitude_for_frequency_range(40 * pow(275, i / 12.0), 40 * pow(275, (i + 1) / 12.0)).length()
		peaks[i] = maxf(volume, maxf(peaks[i] * exp(-0.5 * delta), 0.0001))
		
		var target := lerpf(160 if high else 70, 260 if high else 200, volume / peaks[i])
		
		heights[i] = move_toward(heights[i], target, 300 * delta)
		queue_redraw()


func _draw() -> void:
	var music := %MusicPlayer
	var progress : float = music.get_playback_position() / music.stream.get_length()
	
	var base_color : float = 0.25 + 0.5 * sin(TAU * progress)
	
	
	for bar in bars():
		draw_rect(bar, Color.from_hsv(base_color + bar.size.y / 2000, 0.85, 1))
