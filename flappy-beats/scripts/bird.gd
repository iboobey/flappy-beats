extends CharacterBody2D

const GRAVITY : int = 1000
const MAX_VELOCITY : int = 600
const FLAP_SPEED : int = -500

const START_POS : Vector2 = Vector2(100,400)

var flying : bool = false
var falling : bool = false


func _ready() -> void:
	reset()


func reset():
	falling = false
	flying = false
	position = START_POS
	set_rotation(0)


func _physics_process(delta: float) -> void:
	if flying or falling:
		velocity.y += GRAVITY * delta
		
		if velocity.y >= MAX_VELOCITY:
			velocity.y = MAX_VELOCITY
		
		if flying:
			set_rotation(deg_to_rad(velocity.y * 0.05))
			%BirdSprite.play()
		
		if falling:
			set_rotation(PI / 2)
			%BirdSprite.stop()
		
		move_and_collide(velocity * delta)
	
	else:
		%BirdSprite.stop()


func flap():
	velocity.y = FLAP_SPEED





 
