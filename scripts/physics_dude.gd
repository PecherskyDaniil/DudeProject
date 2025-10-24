extends CharacterBody2D

const SPEED=200.0
const JUMP_VELOCITY=-400.0
const GRAVITY=800.0

var double_used=false
var double_anim_played=false

@onready var animation=get_node("AnimationPlayer")
@onready var sprite=get_node("Sprite2D")

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y+=GRAVITY*delta
		animation.play("fall")
	
	var direction=Input.get_axis("ui_left","ui_right")
	velocity.x=direction*SPEED
	
	if Input.is_action_just_pressed("ui_up") and is_on_floor():
		velocity.y=JUMP_VELOCITY
	
	if Input.is_action_just_pressed("ui_up") and not is_on_floor() and not double_used:
		velocity.y=JUMP_VELOCITY
		double_used=true
		double_anim_played=false
	
	if velocity.y<0 and not double_used:
		animation.play("jump")
	elif velocity.y<0 and double_used:# and not double_anim_played:
		animation.play("double_jump")
		double_anim_played=true
	
	if is_on_floor():
		double_used=false
	
	if direction!=0:
		sprite.flip_h=direction<0
		animation.play("run")
	elif direction==0 and velocity.y==0:
		animation.play("idle")
	
	
	
	move_and_slide()
