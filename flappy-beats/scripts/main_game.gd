extends Node2D

var distance : float = 0.0
var SCROLL_SPEED : int = 180




func _process(delta: float) -> void:
	if not %Bird.flying:
		return
	
	distance += SCROLL_SPEED * delta
	
	%Visualizer.offset = distance
	%Ground.position.x = 864 - fposmod(distance, 864)
	%ScoreLabel.text = str(int((distance + 100) / 432))
	
	var hitbox_shape := %Bird/BirdCollision
	var hitbox : Rect2 = hitbox_shape.global_transform * hitbox_shape.shape.get_rect()
	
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
