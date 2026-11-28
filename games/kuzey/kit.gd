class_name Kit
extends RefCounted
static func hit_stop(node: Node, time := 0.08) -> void:
	Engine.time_scale = 0.05
	await node.get_tree().create_timer(time, true, false, true).timeout
	Engine.time_scale = 1.0
	
static func box(s: Sprite2D) -> Rect2:
	var r := s.get_rect()
	return Rect2(s.to_global(r.position), r.size * s.global_scale).grow(-8)
