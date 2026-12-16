extends XRController3D

@onready var ray: RayCast3D = $TeleportRay
@onready var marker: MeshInstance3D = $TeleportMarker
@onready var xr_origin: XROrigin3D = get_parent() as XROrigin3D
@onready var xr_camera: XRCamera3D = xr_origin.get_node("XRCamera3D")

var webxr: XRInterface

func _ready() -> void:
	marker.visible = false
	webxr = XRServer.find_interface("WebXR")
	if webxr:
		webxr.select.connect(_on_select)

func _process(_delta: float) -> void:
	marker.visible = _has_target()
	if marker.visible:
		marker.global_transform = Transform3D(Basis.IDENTITY, ray.get_collision_point())

# Tylko powierzchnie zbliżone do poziomych (bez teleportu w ściany).
func _has_target() -> bool:
	return ray.is_colliding() and ray.get_collision_normal().y > 0.7

func _on_select(input_source_id: int) -> void:
	var source: XRPositionalTracker = webxr.get_input_source_tracker(input_source_id)
	if source and source.name == tracker:
		teleport_now()

func teleport_now() -> void:
	if not _has_target():
		return
	var target := ray.get_collision_point()
	var cam_offset := xr_camera.global_position - xr_origin.global_position
	cam_offset.y = 0.0
	xr_origin.global_position = target - cam_offset
