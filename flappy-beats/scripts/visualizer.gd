extends Node2D

const BARS : int = 36
const MIN_GAP : float = 280.0

var heights : Array = []
var jitter : Dictionary = {}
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
		var x : float = fposmod(i * 36 - offset + 36, BARS * 36.0) - 34
		var h : float = min(heights[i % 12], (768 - MIN_GAP) / 2)
		
		bar_list.append(Rect2(x, 0, 32, h))
		bar_list.append(Rect2(x, 768 - h, 32, h))
	return bar_list


func _process(delta: float) -> void:
	for i in 12:
		var high := i >= 9
		var volume = spectrum.get_magnitude_for_frequency_range(40 * pow(275, i / 12.0), 40 * pow(275, (i + 1) / 12.0)).length()
		peaks[i] = maxf(volume, maxf(peaks[i] * exp(-0.5 * delta), 0.0001))
		
		var target := lerpf(160 if high else 70, 260 if high else 200, volume / peaks[i])
		
		if randf() < delta:
			jitter[i] = randf_range(-30, 30)
		heights[i] = move_toward(heights[i], target + jitter.get(i, 0.0), 300 * delta)
		queue_redraw()


func _draw() -> void:
	var music := %MusicPlayer
	var progress : float = music.get_playback_position() / music.stream.get_length()
	
	var base_color : float = 0.25 + 0.5 * sin(TAU * progress)
	
	
	for bar in bars():
		var color : Color = Color.from_hsv(base_color + bar.size.y / 2000, 0.85, 1)
		for size in [7, 5, 3]:
			draw_rect(bar.grow(size), Color(color, 0.45))
		
		draw_rect(bar, color)
		var tip_y = bar.end.y - 5 if bar.position.y == 0 else bar.position.y
		var tip : Rect2 = Rect2(bar.position.x, tip_y, bar.size.x, 5)
		
		for size in [4, 2, 1]:
			draw_rect(tip.grow(size), Color(1, 1, 1, 0.2))
