@tool
extends Node2D
class_name SwingHazard

signal player_hit(body: Node2D)

## When disabled, the crystal stays at the scene's origin.
@export var movement_enabled: bool = true:
	set(value):
		movement_enabled = value
		if is_node_ready():
			set_physics_process(movement_enabled and not Engine.is_editor_hint())
			_update_hitbox()
		queue_redraw()
## Distance from the center of the patrol to either end, in pixels.
@export_range(1.0, 200.0, 1.0) var travel: float = 58.0:
	set(value):
		travel = value
		_update_hitbox()
		queue_redraw()
@export_range(0.5, 10.0, 0.1) var cycle_seconds: float = 3.2
## Start at the top at 0, or at the bottom at 0.5.
@export_range(0.0, 1.0, 0.01) var start_phase: float = 0.0:
	set(value):
		start_phase = value
		_update_hitbox()
## Show the patrol guide in the editor viewport.
@export var show_patrol_guide: bool = true:
	set(value):
		show_patrol_guide = value
		queue_redraw()

var _elapsed: float = 0.0
@onready var _hitbox: Area2D = $Hitbox


func _ready() -> void:
	_update_hitbox()
	set_physics_process(movement_enabled and not Engine.is_editor_hint())
	if Engine.is_editor_hint():
		return
	_hitbox.body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	_elapsed = fposmod(_elapsed + delta, cycle_seconds)
	_update_hitbox()


func _update_hitbox() -> void:
	if _hitbox == null:
		return
	if not movement_enabled:
		_hitbox.position.y = 0.0
		return
	var phase := start_phase + _elapsed / cycle_seconds
	_hitbox.position.y = -cos(TAU * phase) * travel


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group(&"player"):
		player_hit.emit(body)


func _draw() -> void:
	if not Engine.is_editor_hint() or not movement_enabled or not show_patrol_guide:
		return
	var guide := Color(1.0, 0.72, 0.48, 0.5)
	draw_line(Vector2(0.0, -travel), Vector2(0.0, travel), guide)
	draw_line(Vector2(-4.0, -travel), Vector2(4.0, -travel), guide)
	draw_line(Vector2(-4.0, travel), Vector2(4.0, travel), guide)
