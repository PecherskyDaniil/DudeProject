extends Node2D

@onready var slime=get_node("slime")
@onready var slime_animation=get_node("slime/AnimationPlayer")
@onready var box_anim=get_node("box2/AnimationPlayer")
@onready var dude=get_node("physics_dude")
func _ready() -> void:
	box_anim.play("idle")
	#slime_animation.play("idle")
	slime_animation.play("appear_and_pulse")
	slime_animation.animation_finished.connect(_on_appear_and_pulse_ended)

func _on_hit_box():
	box_anim.play("hit_box")




func _on_appear_and_pulse_ended(name):
	if name=="appear_and_pulse":
		slime_animation.play("idle")
		#slime_animation.play("idle_texture")
		#slime_animation.play("explosion")
	if name=="destroy":
		slime.queue_free()

func _on_physics_dude_hitted_slime() -> void:
	slime_animation.play("destroy")
	slime.get_child(2).get_child(0).disabled=true
	#await get_tree().create_timer(0.5).timeout
