extends Button

var dialog := FileDialog.new()
var web_callback

func _ready() -> void:
	focus_mode = Control.FOCUS_NONE
	pressed.connect(pick)
	if OS.has_feature("web"):
		web_callback = JavaScriptBridge.create_callback(on_web_file)
		JavaScriptBridge.eval("""
			window.pickSong = (done) => {
				const input = document.createElement('input');
				input.type = 'file';
				input.accept = '.mp3,.ogg';
				input.onchange = async () => {
					const file = input.files[0];
					if (file) done(file.name, await file.arrayBuffer());
				};
				input.click();
			};
		""", true)
	else:
		dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
		dialog.access = FileDialog.ACCESS_FILESYSTEM
		dialog.use_native_dialog = true
		dialog.filters = ["*.mp3, *.ogg ; Music"]
		dialog.file_selected.connect(Music.load_song)
		add_child(dialog)


func pick():
	if OS.has_feature("web"):
		JavaScriptBridge.get_interface("window").pickSong(web_callback)
	else:
		dialog.popup_centered()


func on_web_file(args):
	var path: String = "user://upload." + str(args[0]).get_extension().to_lower()
	FileAccess.open(path, FileAccess.WRITE).store_buffer(
			JavaScriptBridge.js_buffer_to_packed_byte_array(args[1]))
	Music.load_song(path)
