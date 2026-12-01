@tool
class_name AIAssetAnalyzer
extends RefCounted

static func analyze_asset(asset_path: String) -> Dictionary:
	var res = load(asset_path)
	if not res:
		return {"error": "Impossible de charger %s" % asset_path}

	var data: Dictionary = {
		"path": asset_path,
		"filename": asset_path.get_file(),
		"dimensions": Vector3.ZERO,
		"aabb_min": Vector3.ZERO,
		"aabb_max": Vector3.ZERO,
		"pivot_alignment": "center",
		"pivot_offset_from_bottom": Vector3.ZERO
	}

	if res is PackedScene:
		var instance = res.instantiate()
		if instance is Node3D:
			var combined_aabb := AABB()
			var first := true
			var stack: Array[Node] = [instance]
			while not stack.is_empty():
				var n = stack.pop_back()
				if n is MeshInstance3D and n.mesh:
					var rel: Transform3D = instance.global_transform.affine_inverse() * n.global_transform
					var box: AABB = rel * n.mesh.get_aabb()
					combined_aabb = box if first else combined_aabb.merge(box)
					first = false
				for c in n.get_children():
					stack.push_back(c)
			
			if not first:
				_calc_bounds(data, combined_aabb)
		instance.queue_free()

	elif res is Mesh:
		_calc_bounds(data, res.get_aabb())

	return data

static func _calc_bounds(data: Dictionary, aabb: AABB) -> void:
	data["dimensions"] = aabb.size
	data["aabb_min"] = aabb.position
	data["aabb_max"] = aabb.end
	var bottom_center := Vector3(aabb.get_center().x, aabb.position.y, aabb.get_center().z)
	data["pivot_offset_from_bottom"] = -bottom_center
	data["pivot_alignment"] = "bottom_center" if is_zero_approx(bottom_center.length_squared()) else "offset"

static func format_for_prompt(d: Dictionary) -> String:
	return "- `%s` | Dimensions: (%.2fx%.2fx%.2fm) | Alignement pivot: %s (compensation sol Y: %.2f)" % [
		d.get("path", ""), d["dimensions"].x, d["dimensions"].y, d["dimensions"].z,
		d["pivot_alignment"], d["pivot_offset_from_bottom"].y
	]
