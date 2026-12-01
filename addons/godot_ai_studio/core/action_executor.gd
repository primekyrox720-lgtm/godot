@tool
class_name AIActionExecutor
extends RefCounted

static func execute_actions(actions: Array, plugin: EditorPlugin) -> Dictionary:
	var edited_root := EditorInterface.get_edited_scene_root()
	if not edited_root:
		return {"success": false, "error": "Aucune scène ouverte dans l'éditeur. Ouvrez ou créez une scène 3D."}

	var undo_redo := plugin.get_undo_redo()
	undo_redo.create_action("Lovable AI : Génération de scène")

	var created_nodes: Array[Node] = []

	for action in actions:
		if not (action is Dictionary):
			continue
		var type: String = action.get("type", "")
		match type:
			"spawn_asset":
				var path: String = action.get("path", "")
				if not ResourceLoader.exists(path):
					continue
				var scn = load(path)
				if scn is PackedScene:
					var instance = scn.instantiate()
					instance.name = action.get("name", path.get_file().get_basename())
					_apply_transform(instance, action)
					
					undo_redo.add_do_method(edited_root, "add_child", instance)
					undo_redo.add_do_method(instance, "set_owner", edited_root)
					undo_redo.add_do_reference(instance)
					undo_redo.add_undo_method(edited_root, "remove_child", instance)
					created_nodes.append(instance)

			"create_node":
				var class_type: String = action.get("class", "Node3D")
				if ClassDB.can_instantiate(class_type):
					var node = ClassDB.instantiate(class_type)
					node.name = action.get("name", class_type)
					_apply_transform(node, action)

					undo_redo.add_do_method(edited_root, "add_child", node)
					undo_redo.add_do_method(node, "set_owner", edited_root)
					undo_redo.add_do_reference(node)
					undo_redo.add_undo_method(edited_root, "remove_child", node)
					created_nodes.append(node)

			"run_gdscript":
				var code: String = action.get("code", "")
				if not code.is_empty():
					var script := GDScript.new()
					script.source_code = "@tool\nextends RefCounted\nfunc run(scene_root: Node):\n" + _indent_code(code)
					if script.reload() == OK:
						var runner = script.new()
						runner.run(edited_root)

	undo_redo.commit_action()
	return {"success": true, "count": created_nodes.size()}

static func _apply_transform(node: Node, action: Dictionary) -> void:
	if not (node is Node3D):
		return
	var pos_arr: Array = action.get("position", [0.0, 0.0, 0.0])
	var rot_arr: Array = action.get("rotation", [0.0, 0.0, 0.0])
	var scale_arr: Array = action.get("scale", [1.0, 1.0, 1.0])

	node.position = Vector3(float(pos_arr[0]), float(pos_arr[1]), float(pos_arr[2]))
	node.rotation_degrees = Vector3(float(rot_arr[0]), float(rot_arr[1]), float(rot_arr[2]))
	node.scale = Vector3(float(scale_arr[0]), float(scale_arr[1]), float(scale_arr[2]))

static func _indent_code(raw: String) -> String:
	var lines := raw.split("\n")
	var out := ""
	for l in lines:
		out += "\t" + l + "\n"
	return out
