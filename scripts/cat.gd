extends CharacterBody3D

@export var wander_speed := 1.8
@export var follow_speed := 3.8
@export var wander_radius := 8.0
@export var rescue_distance := 2.0
@export var shelter_distance := 2.5

var player: CharacterBody3D
var shelter: Node3D
var rescued := false
var home_origin: Vector3
var target_position: Vector3
var turn_timer := 0.0

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	shelter = get_tree().get_first_node_in_group("shelter")
	home_origin = global_position
	_pick_wander_target()

func _physics_process(delta: float) -> void:
	if shelter != null and rescued and global_position.distance_to(shelter.global_position) < shelter_distance:
		rescued = false
		visible = false
		get_tree().call_group("hud", "rescued_cat")
		set_physics_process(false)
		return

	var distance_to_player := global_position.distance_to(player.global_position)
	if rescued:
		_move_towards(shelter.global_position, follow_speed, delta)
	elif distance_to_player < rescue_distance and Input.is_action_just_pressed("interact"):
		rescued = true
		get_tree().call_group("hud", "show_message", "Cat following you — take it to the shelter!")
	elif distance_to_player < 4.0:
		# Cats are shy; move away from nearby players.
		var away := (global_position - player.global_position).normalized()
		_move_towards(global_position + away, wander_speed, delta)
	else:
		turn_timer -= delta
		if turn_timer <= 0 or global_position.distance_to(target_position) < 0.5:
			_pick_wander_target()
		_move_towards(target_position, wander_speed, delta)

func _pick_wander_target() -> void:
	var angle := randf() * TAU
	var distance := randf_range(1.0, wander_radius)
	var offset := Vector3(cos(angle) * distance, 0, sin(angle) * distance)
	target_position = home_origin + offset
	turn_timer = randf_range(2.0, 5.0)

func _move_towards(destination: Vector3, move_speed: float, delta: float) -> void:
	var direction := (destination - global_position)
	direction.y = 0
	if direction.length() > 0.1:
		velocity.x = direction.normalized().x * move_speed
		velocity.z = direction.normalized().z * move_speed
		look_at(global_position + direction, Vector3.UP)
	else:
		velocity.x = move_toward(velocity.x, 0, move_speed)
		velocity.z = move_toward(velocity.z, 0, move_speed)
	move_and_slide()
