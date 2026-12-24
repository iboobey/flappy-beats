extends AudioStreamPlayer


func _ready() -> void:
	stream = preload("res://music/Tetris_Theme.ogg")
	bus = &"Music"
	playback_type = AudioServer.PLAYBACK_TYPE_STREAM
	get_window().files_dropped.connect(func(files): load_song(files[0]))


func load_song(path : String):
	var song = null
	match path.get_extension().to_lower():
		"mp3" : song = AudioStreamMP3.load_from_file(path)
		"ogg" : song = AudioStreamOggVorbis.load_from_file(path)
	
	if song:
		song.loop = true
		var was_playing : bool = playing
		stream = song
		if was_playing:
			play()
