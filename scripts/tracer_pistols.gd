class_name TracerPistols

extends Node3D

@export var damage := 5.0
@export var fire_rate := 10.0
@export var range := 100.0

@onready var left_pistol: Node3D = $LeftPistol
@onready var right_pistol: Node3D = $RightPistol
@onready var animation_player: AnimationPlayer = $AnimationPlayer

var next_pistol := 0

var cooldown := 0.0


func _process(delta: float) -> void:
	cooldown = maxf(cooldown - delta, 0.0)


func try_fire(camera: Camera3D, shooter: CollisionObject3D) -> void:
	if cooldown > 0.0:
		return

	cooldown = 1.0 / fire_rate
	shoot(camera, shooter)

	
func shoot(camera: Camera3D, shooter: CollisionObject3D) -> void:
	var origin := camera.global_position
	var direction := -camera.global_transform.basis.z

	var query := PhysicsRayQueryParameters3D.create(
		origin,
		origin + direction * range
	)
	query.exclude = [shooter.get_rid()] # dont hit yourself. idiot.
	
	var result := camera.get_world_3d().direct_space_state.intersect_ray(query)
	
	# play anims
	if next_pistol == 0:
		fire_left_pistol()
	else:
		fire_right_pistol()
	next_pistol = 1 - next_pistol

	if result:
		var target = result.collider

		if target.has_method("take_damage"):
			target.take_damage(damage)
			
func fire_left_pistol():
	animation_player.play("left_recoil")
	
func fire_right_pistol():
	animation_player.play("right_recoil")
	
