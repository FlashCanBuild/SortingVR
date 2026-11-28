## Automatically imports Kenney's Space Station Models with mesh collisions, 
## eliminating the need for separate collision bodies.
@tool
extends EditorScenePostImport

func _post_import(scene: Node) -> Object:
	_add_trimesh_to_meshes(scene)
	return scene

func _add_trimesh_to_meshes(node: Node) -> void:
	if node is MeshInstance3D and node.mesh != null:
		node.create_trimesh_collision()
	for child in node.get_children():
		_add_trimesh_to_meshes(child)
