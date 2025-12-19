extends CharacterBody2D

@export var speed := 140.0
@export var target_path: NodePath
@export var damage := 10
@export var hit_cooldown := 0.6

var target_in_hitbox: Node = null
var can_hit := true
var facing := "down"  # "up", "down", "left", "right"

@onready var target: Node2D = get_node_or_null(target_path)
@onready var hit_timer: Timer = $HitCooldown
@onready var anim: AnimatedSprite2D = $Anim

func _ready() -> void:
	# Ensure enemy shows immediately
	anim.play("idle_down")

func _physics_process(_delta: float) -> void:
	# Re-acquire target if it wasn't ready at start
	if target == null and target_path != NodePath():
		target = get_node_or_null(target_path)

	var move_vec := Vector2.ZERO

	if target != null:
		move_vec = target.global_position - global_position
		if move_vec.length_squared() > 1.0:
			move_vec = move_vec.normalized()
		else:
			move_vec = Vector2.ZERO

	velocity = move_vec * speed
	move_and_slide()

	_update_anim(move_vec)

func _update_anim(v: Vector2) -> void:
	# Same style as player: pick facing from movement vector, then play idle/walk.
	if v != Vector2.ZERO:
		if abs(v.x) > abs(v.y):
			if v.x < 0:
				facing = "left"
				anim.flip_h = false
			else:
				facing = "right"
				anim.flip_h = true  # right = left flipped
		else:
			facing = "down" if v.y > 0 else "up"
			anim.flip_h = false

		var dir := "left" if facing == "right" else facing
		anim.play("walk_" + dir)
	else:
		var dir := "left" if facing == "right" else facing
		anim.play("idle_" + dir)

# HITBOX SIGNALS
func _on_hitbox_body_entered(body: Node) -> void:
	if body.has_method("take_damage"):
		target_in_hitbox = body
		_try_hit()

func _on_hitbox_body_exited(body: Node) -> void:
	if body == target_in_hitbox:
		target_in_hitbox = null

func _try_hit() -> void:
	if not can_hit:
		return
	if target_in_hitbox == null:
		return

	# If your Player.take_damage expects (amount, from_pos)
	target_in_hitbox.take_damage(damage, global_position)

	can_hit = false
	hit_timer.start(hit_cooldown)

func _on_hit_cooldown_timeout() -> void:
	can_hit = true
	_try_hit()
