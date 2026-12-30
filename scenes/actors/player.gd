extends Node2D

signal arrived

@export var speed: float = 110.0

var _target: Vector2
var _moving: bool = false
var _pending: Callable = Callable()

@onready var _visual: Node2D = $Visual
@onready var _anim: AnimationPlayer = $AnimationPlayer
@onready var _hip: Node2D = $Visual/Rig/Hip

func _ready() -> void:
	_target = global_position
	_ensure_animations()
	_anim.play("idle")

func walk_to(target: Vector2, on_arrived: Callable = Callable()) -> void:
	_target = target
	_pending = on_arrived
	_moving = true

func _process(delta: float) -> void:
	if not _moving:
		return
	var to_target := _target - global_position
	var distance := to_target.length()
	if distance <= 2.0:
		global_position = _target
		_finish_move()
		return
	var direction := to_target / distance
	global_position += direction * minf(speed * delta, distance)
	if absf(direction.x) > 0.01:
		_visual.scale.x = -1.0 if direction.x < 0.0 else 1.0
	if _anim.current_animation != "walk":
		_anim.play("walk")

func _finish_move() -> void:
	_moving = false
	_anim.play("idle")
	arrived.emit()
	if _pending.is_valid():
		var cb := _pending
		_pending = Callable()
		cb.call()
	else:
		_pending = Callable()

func _ensure_animations() -> void:
	if _anim.has_animation("idle") and _anim.has_animation("walk"):
		return
	var lib := AnimationLibrary.new()

	var idle := Animation.new()
	idle.length = 0.8
	idle.loop_mode = Animation.LOOP_LINEAR
	_add_track(idle, "Visual/Rig/Hip:position", [0.0, 0.4, 0.8], [
		Vector2(0, 0), Vector2(0, -1.5), Vector2(0, 0)
	])
	_add_track(idle, "Visual/Rig/Hip/ArmL:rotation", [0.0, 0.4, 0.8], [0.05, -0.05, 0.05])
	_add_track(idle, "Visual/Rig/Hip/ArmR:rotation", [0.0, 0.4, 0.8], [-0.05, 0.05, -0.05])
	_add_track(idle, "Visual/Rig/Hip/LegL:rotation", [0.0, 0.8], [0.0, 0.0])
	_add_track(idle, "Visual/Rig/Hip/LegR:rotation", [0.0, 0.8], [0.0, 0.0])
	lib.add_animation("idle", idle)

	var walk := Animation.new()
	walk.length = 0.6
	walk.loop_mode = Animation.LOOP_LINEAR
	_add_track(walk, "Visual/Rig/Hip/LegL:rotation", [0.0, 0.15, 0.3, 0.45, 0.6], [0.35, 0.0, -0.35, 0.0, 0.35])
	_add_track(walk, "Visual/Rig/Hip/LegR:rotation", [0.0, 0.15, 0.3, 0.45, 0.6], [-0.35, 0.0, 0.35, 0.0, -0.35])
	_add_track(walk, "Visual/Rig/Hip/ArmL:rotation", [0.0, 0.15, 0.3, 0.45, 0.6], [-0.35, 0.0, 0.35, 0.0, -0.35])
	_add_track(walk, "Visual/Rig/Hip/ArmR:rotation", [0.0, 0.15, 0.3, 0.45, 0.6], [0.35, 0.0, -0.35, 0.0, 0.35])
	_add_track(walk, "Visual/Rig/Hip:position", [0.0, 0.15, 0.3, 0.45, 0.6], [
		Vector2(0, 0), Vector2(0, -2.0), Vector2(0, 0), Vector2(0, -2.0), Vector2(0, 0)
	])
	lib.add_animation("walk", walk)

	_anim.add_animation_library("", lib)

func _add_track(anim: Animation, path: String, times: Array, values: Array) -> void:
	var track := anim.add_track(Animation.TYPE_VALUE)
	anim.track_set_path(track, NodePath(path))
	anim.track_set_interpolation_type(track, Animation.INTERPOLATION_LINEAR)
	for i in range(times.size()):
		anim.track_insert_key(track, times[i], values[i])
