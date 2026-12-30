extends Node2D

@onready var player: Node2D = $Player
@onready var verb_label: Label = $UI/VerbLabel

var target_position: Vector2
var speed: float = 120.0

func _ready() -> void:
	target_position = player.position
	verb_label.text = "Left click to walk. Right click to examine. Esc to menu."

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		target_position = get_global_mouse_position()
		# Keep the player on the "floor" band.
		target_position.y = clamp(target_position.y, 220.0, 320.0)
		target_position.x = clamp(target_position.x, 40.0, 600.0)
		verb_label.text = "Walking..."
	elif event.is_action_pressed("examine"):
		verb_label.text = "You see nothing special."

func _process(delta: float) -> void:
	if player.position.distance_to(target_position) > 2.0:
		var direction := (target_position - player.position).normalized()
		player.position += direction * speed * delta
		# Simple facing flip.
		if absf(direction.x) > 0.01:
			player.scale.x = signf(direction.x)
	else:
		player.position = target_position
		if verb_label.text == "Walking...":
			verb_label.text = "Left click to walk. Right click to examine. Esc to menu."
