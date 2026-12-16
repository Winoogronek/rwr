extends XROrigin3D

@export var move_speed: float = 2.5
@export var deadzone: float = 0.15

@onready var xr_camera: XRCamera3D = $XRCamera3D
@onready var left_ctrl: XRController3D = $LeftController

func _physics_process(delta: float) -> void:
	var v := left_ctrl.get_vector2("thumbstick")
	if v.length() < deadzone:
		return
	var fwd := -xr_camera.global_transform.basis.z
	fwd.y = 0.0
	var right := xr_camera.global_transform.basis.x
	right.y = 0.0
	# W Godot wychylenie drążka do przodu daje dodatnie v.y.
	var dir := fwd.normalized() * v.y + right.normalized() * v.x
	global_position += dir.limit_length(1.0) * move_speed * delta
