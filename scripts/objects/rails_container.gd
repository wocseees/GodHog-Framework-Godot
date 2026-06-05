extends Node3D

# ready
func _ready() -> void:
	for child in get_children():
		_setup_rail_recursive(child)

	child_entered_tree.connect(_setup_rail_recursive)

# setup rails recursively
func _setup_rail_recursive(node: Node) -> void:
	_setup_rail(node)
	for child in node.get_children():
		_setup_rail_recursive(child)

# setup rail node
func _setup_rail(node: Node) -> void:
	if node is StaticBody3D or node is Area3D or node is VisualInstance3D or node is Path3D:
		node.add_to_group("Rails")
		if node is CollisionObject3D:
			node.collision_layer = 4
			node.collision_mask = 0
