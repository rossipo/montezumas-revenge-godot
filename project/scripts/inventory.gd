extends Node2D
class_name Inventory

func clear() -> void:
	for child in get_children():
		child.queue_free()	

func append(item: Node2D) -> void:
	item.position.x = 6.0+(get_child_count())*16.0
	item.position.y = 1.0
	item.call_deferred("reparent", self, false)

func has_sword() -> bool:
	for child in get_children():
		if child is Sword:
			return true
	return false

func has_torch() -> bool:
	for child in get_children():
		if child is Torch:
			return true
	return false

func has_key(color: Types.KeyColor) -> bool:
	for child in get_children():
		if not child is Key:
			continue
		var key: Key = child
		if key.color == color:
			return true
	return false

func is_full() -> bool:
	return get_child_count() == 5
	
func remove_last_key(color: Types.KeyColor) -> void:
	var children = get_children()
	for i in children.size():
		var child = children[-i-1]
		if not child is Key:
			continue
		var key: Key = child
		if key.color == color:
			remove_child(key)
			key.queue_free()
			rearrange()
			break

func remove_first_with_cls(cls_name:String) -> void:
	for child in get_children():
		if Utils.is_instance_of(child, cls_name):
			remove_child(child)
			child.queue_free()
			rearrange()
			return

func rearrange() -> void:
	var children = get_children()
	for i in children.size():
		var child = children[i]
		child.position.x = 6.0+i*16.0
		child.position.y = 1.0
