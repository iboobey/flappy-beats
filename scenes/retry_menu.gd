extends Node2D

func _ready() -> void:
	%Score.text = "High Score : " + str(Scoreboard.high_score)


func _on_retry_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_game.tscn")


func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/menu.tscn")
