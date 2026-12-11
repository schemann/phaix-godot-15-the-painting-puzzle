extends Area3D

const Painting := preload("painting.gd")

signal changed

var painting: Painting

@onready var view: Marker3D = $View

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node3D) -> void:
	var hands := body.get_node_or_null("Hands")
	if hands != null:
		hands.came_near(self)

func _on_body_exited(body: Node3D) -> void:
	var hands := body.get_node_or_null("Hands")
	if hands != null:
		hands.went_away(self)

func hang(new_painting: Painting) -> void:
	painting = new_painting
	if painting != null:
		painting.move_to(view)
	changed.emit()
