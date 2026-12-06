extends PlayerController

@onready var weapon: TracerPistols = $Head/Camera3D/Hands/TracerPistols

func _ready() -> void:
	super()

func _process(delta: float) -> void:
	super(delta)
	if Input.is_action_pressed("fire"):
		weapon.try_fire(camera, self)
