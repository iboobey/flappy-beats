extends Node2D

var distance : float = 0.0
var SCROLL_SPEED : int = 180

var score


func _process(delta: float) -> void:
	if not %Bird.flying:
		return
	
	distance += SCROLL_SPEED * delta
	
	%Visualizer.offset = distance
	score = int((distance + 100) / 432)
	%ScoreLabel.text = str(score)
	
	var hitbox_shape := %Bird/BirdCollision
	var hitbox : Rect2 = %Bird.transform * hitbox_shape.transform * hitbox_shape.shape.get_rect()
	
	if %Visualizer.bars().any(func(bar): return hitbox.intersects(bar)):
		%Bird.falling = true
		%Bird.flying = false
		%MusicPlayer.stop()


func _input(event: InputEvent) -> void:
	if not event.is_action_pressed("flap"):
		return
	if not %Bird.falling:
		%Bird.flying = true
		%Bird.flap()
	elif %Bird.position.y > 936:
		get_tree().reload_current_scene()


func _on_bottom_panel_area_body_entered(body: Node2D) -> void:
	if body == %Bird:
		%Bird.falling = false
		if score > Scoreboard.high_score:
			Scoreboard.high_score = score
		
		await get_tree().create_timer(0.45).timeout
		await get_tree().process_frame
		get_tree().change_scene_to_file("res://scenes/retry_menu.tscn")
