extends CharacterBody2D

const SPEED=200.0
const JUMP_VELOCITY=-400.0
const GRAVITY=800.0
const STUN_TIME=0.5

enum State {IDLE,RUN,JUMP,DOUBLE_JUMP,STUN}

var double_jump=false
var stun_delay=0
var current_state:State=State.IDLE



@onready var animation=get_node("AnimationPlayer")
@onready var sprite=get_node("Sprite2D")
signal hitted_box
signal hitted_slime
var platform=null
func set_state(new_state:State):
	current_state=new_state
	#print(current_state)

func handle_idle(delta):
	animation.play("idle")
	var direction=Input.get_axis("left","right")
	if direction!=0:
		velocity.x=direction*SPEED
		set_state(State.RUN)
	else:
		#velocity.x=0
		velocity.x=move_toward(velocity.x,0,SPEED/10)
	
	if Input.is_action_just_pressed("jump"):
		velocity.y=JUMP_VELOCITY
		double_jump=true
		set_state(State.JUMP)
		

func update_flip():
	sprite.flip_h=velocity.x<0


func handle_run(delta):
	animation.play("run")
	var direction=Input.get_axis("left","right")
	if direction!=0:
		sprite.flip_h=direction<0
		velocity.x=direction*SPEED
	else:
		#velocity.x=0
		set_state(State.IDLE)
		return
	
	if Input.is_action_just_pressed("jump"):
		velocity.y=JUMP_VELOCITY
		double_jump=true
		set_state(State.JUMP)

func handle_jump(delta):
	animation.play("jump")
	if Input.is_action_just_pressed("jump") and double_jump:
		velocity.y=JUMP_VELOCITY
		double_jump=false
		set_state(State.DOUBLE_JUMP)
	
	var direction=Input.get_axis("left","right")
	if direction!=0:
		velocity.x=lerp(velocity.x,direction*SPEED,0.2)
	else:
		velocity.x=move_toward(velocity.x,0,SPEED/50)
		
func handle_double_jump(delta):
	animation.play("double_jump")
	
	if velocity.y>0:
		set_state(State.JUMP)

func handle_collisions(delta):
	#platform=null
	var collisions_count=get_slide_collision_count()
	for i in collisions_count:
		var collision=get_slide_collision(i)
		var collider=collision.get_collider()
		var normal= collision.get_normal()
		if "box2" in collider.name:
			var force=4
			if normal.y<-0:
				force/=2
			hitted_box.emit()
			velocity=normal*SPEED*force
			stun_delay=0.2
			set_state(State.STUN)
		if "wall" in collider.name:
			velocity=normal*SPEED
			stun_delay=STUN_TIME
			set_state(State.STUN)
		if "breach" in collider.name:
			platform=collider
		if "slime" in collider.name and normal.y<-0.8:
			hitted_slime.emit()
			
	if Input.is_action_just_pressed("fall") and platform!=null:
		print("AAA")
		for child in platform.get_children():
			child.disabled=true
		await get_tree().create_timer(0.1).timeout
		for child in platform.get_children():
			child.disabled=false
func handle_stun(delta):
	if stun_delay<=0:
		set_state(State.IDLE)
	stun_delay-=delta
	
		

func _ready() -> void:
	set_state(State.IDLE)

func _physics_process(delta: float) -> void:
	match current_state:
		State.IDLE:
			handle_idle(delta)
		State.RUN:
			handle_run(delta)
		State.JUMP:
			handle_jump(delta)
		State.DOUBLE_JUMP:
			handle_double_jump(delta)
		State.STUN:
			handle_stun(delta)
	if not is_on_floor():
		velocity.y+=GRAVITY*delta
	handle_collisions(delta)
	update_flip()
	move_and_slide()
	if is_on_floor() and (current_state==State.JUMP or current_state==State.DOUBLE_JUMP):
		if abs(velocity.x)>0:
			set_state(State.RUN)
		else:
			set_state(State.IDLE)
