extends CharacterBody2D

@export var walk_speed := 220.0
@export var run_speed := 320.0
@export var max_hp := 100
@export var knockback_force := 200.0

var hp := max_hp
var invincible := false
var knockback := Vector2.ZERO
var facing := "down"

@onready var anim: AnimatedSprite2D = $Anim
@onready var hurt_timer: Timer = $HurtTimer

func _physics_process(delta: float) -> void:
	var input := Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_down") - Input.get_action_strength("move_up")
	)

	var is_running := Input.is_action_pressed("run")
	var speed := run_speed if is_running else walk_speed

	# Animation + facing
	if input != Vector2.ZERO:
		if abs(input.x) > abs(input.y):
			if input.x < 0:
				facing = "left"
				anim.flip_h = false
			else:
				facing = "right"
				anim.flip_h = true
		else:
			facing = "down" if input.y > 0 else "up"
			anim.flip_h = false

		var prefix := "run_" if is_running else "walk_"
		var dir := "left" if facing == "right" else facing
		anim.play(prefix + dir)

		input = input.normalized()
	else:
		var dir := "left" if facing == "right" else facing
		anim.play("idle_" + dir)

	# APPLY MOVEMENT + KNOCKBACK
	velocity = input * speed
	velocity += knockback
	knockback = knockback.move_toward(Vector2.ZERO, 1000 * delta)

	move_and_slide()

# DAMAGE + KNOCKBACK
func take_damage(amount: int, from_pos: Vector2) -> void:
	if invincible:
		return

	hp -= amount
	print("Player HP:", hp)

	knockback = (global_position - from_pos).normalized() * knockback_force

	invincible = true
	anim.modulate = Color(1, 0.4, 0.4)
	hurt_timer.start()

	if hp <= 0:
		die()

func _on_hurt_timer_timeout() -> void:
	anim.modulate = Color(1, 1, 1)
	invincible = false

func die() -> void:
	print("Player died")
	queue_free()
