class_name Entity

extends CharacterBody3D

@export var health: float = 100

func take_damage(damage: float):
	health -= damage
	print("Entity " + self.to_string() + "health is now " + str(health))
	
func die():
	queue_free()
	print("Entity" + self.to_string() + "killed")
	
func _process(delta: float) -> void:
	if health <= 0:
		die()
