class_name YnaGraphNode
extends GraphNode

var connected_ynanode: YnaNode
var slotsettings: Array[Slot]
var variantselector := OptionButton.new()
var counterselector := SpinBox.new()

class Slot:
	var node: Control
	var is_setting: bool
	var left_socket_enabled: bool:
		get:
			return TYPE_ENABLED[left_socket_type]
	var right_socket_enabled: bool:
		get:
			return TYPE_ENABLED[right_socket_type]
	var left_socket_type: SocketType
	var right_socket_type: SocketType
	var left_socket_color: Color:
		get:
			return TYPE_COLOR[left_socket_type]
	var right_socket_color: Color:
		get:
			return TYPE_COLOR[right_socket_type]
	
	func _init(_node: Control, _left_socket_type: SocketType, _right_socket_type: SocketType) -> void:
		node = _node
		is_setting = false
		left_socket_type = _left_socket_type
		right_socket_type = _right_socket_type
	
	func purge_or_setting() -> bool:
		if is_setting:
			return true
		else:
			node.queue_free()
			return false
	
	static func new_setting(_node: Control) -> Slot:
		var new := Slot.new(_node, SocketType.NONE, SocketType.NONE)
		new.is_setting = true
		return new
	
	static func bulk(nodes: Array[Control], _left_socket_type: SocketType, _right_socket_type: SocketType) -> Array[Slot]:
		var return_val: Array[Slot] = []
		for i in nodes:
			return_val.append(Slot.new(i, _left_socket_type, _right_socket_type))
		return return_val

const COL_TEXT = Color(1.0, 1.0, 1.0, 1.0)
const COL_REF = Color(0.416, 0.6, 1.0, 1.0)

enum SocketType {
	NONE,
	TEXT,
	REFERENCE,
}

const TYPE_ENABLED = [false, true, true]
const TYPE_COLOR = [Color.BLACK, COL_TEXT, COL_REF]

func _ready() -> void:
	if not connected_ynanode:
		push_error("no connected ynanode on ", self)
		return
	
	slotsettings.append(Slot.new_setting(variantselector))
	variantselector.selected = connected_ynanode.selected_variant
	variantselector.item_selected.connect(func(idx: int):
		connected_ynanode.selected_variant = idx
		rebuild_dynamic_elements()
		)
	slotsettings.append(Slot.new_setting(counterselector))
	counterselector.min_value = 1
	counterselector.max_value = 30
	counterselector.step = 1.0
	counterselector.value_changed.connect(func(a: float):
		connected_ynanode.integer_argument = int(a)
		rebuild_dynamic_elements()
		)
	
	resizable = true
	variantselector.visible = connected_ynanode.type is TemplateProxy
	if variantselector.visible:
		for i in range_reverse(variantselector.item_count):
			variantselector.remove_item(i)
		for t in (connected_ynanode.type as TemplateProxy).variants:
			variantselector.add_item(t.name)
	
	
	rebuild_dynamic_elements()

func get_all_input_slots() -> Array[Slot]:
	var out: Array[Slot] = []
	for slot in slotsettings:
		if slot.left_socket_enabled:
			out.append(slot)
	return out

func get_all_output_slots() -> Array[Slot]:
	var out: Array[Slot] = []
	for slot in slotsettings:
		if slot.right_socket_enabled:
			out.append(slot)
	return out

func get_input_slot_type(port: int) -> SocketType:
	return get_all_input_slots()[port].left_socket_type

func get_input_argument_for_slot(port: int) -> int:
	return port - (1 if get_all_input_slots()[0].left_socket_type == SocketType.REFERENCE else 0)

func get_output_slot_type(port: int) -> SocketType:
	return get_all_output_slots()[port].right_socket_type

func rebuild_dynamic_elements() -> void:
	var real_type = connected_ynanode.get_real_type()
	name = real_type.name
	
	counterselector.visible = real_type is Concatenate
	variantselector.selected = connected_ynanode.selected_variant
	
	slotsettings = slotsettings.filter(func(slot: Slot) -> bool: return slot.purge_or_setting())
	
	title = real_type.get_template_name(connected_ynanode)
	if real_type is TextInputBox:
		slotsettings = [Slot.new(create_textbox(), SocketType.NONE, SocketType.TEXT)]
	elif real_type is YnaStaticToken:
		slotsettings = [Slot.new(create_label(real_type.text), SocketType.NONE, SocketType.TEXT)]
		#SocketType.TEXT, SocketType.NONE, SocketType.TEXT, SocketType.REFERENCE, SocketType.NONE, SocketType.TEXT, SocketType.TEXT
	elif real_type is YnaStoreNamedThing: 
		slotsettings.append(Slot.new(bulk_labels([real_type.output_name]).front(), SocketType.NONE, SocketType.TEXT))
		slotsettings.append(Slot.new(bulk_labels([real_type.socket_names[0]]).front(), SocketType.TEXT, SocketType.REFERENCE))
		slotsettings += Slot.bulk(bulk_labels(real_type.socket_names.slice(1)), SocketType.TEXT, SocketType.NONE)
	elif real_type is YnaTemplateWithNamedKey:
		slotsettings.append(Slot.new(bulk_labels([real_type.output_name]).front(), SocketType.NONE, SocketType.TEXT))
		slotsettings.append(Slot.new(bulk_labels([real_type.socket_names[0]]).front(), SocketType.REFERENCE, SocketType.NONE))
		slotsettings += Slot.bulk(bulk_labels(real_type.socket_names.slice(1)), SocketType.TEXT, SocketType.NONE)
	elif real_type is Concatenate:
		slotsettings.append(Slot.new(bulk_labels([real_type.output_name]).front(), SocketType.NONE, SocketType.TEXT))
		slotsettings += Slot.bulk(bulk_labels(stamp_string(real_type.socket_names.front(), connected_ynanode.integer_argument)), SocketType.TEXT, SocketType.NONE)
	elif real_type is YnaTemplateResource:
		slotsettings.append(Slot.new(bulk_labels([real_type.output_name]).front(), SocketType.NONE, SocketType.TEXT))
		slotsettings += Slot.bulk(bulk_labels(real_type.socket_names), SocketType.TEXT, SocketType.NONE)
	else:
		return
	set_slot_parameters()
	size.y = 0

func set_slot_parameters() -> void:
	var skipped_slots := 0
	for paramid in slotsettings.size():
		var param = slotsettings[paramid]
		if param.node.get_parent() != self:
			add_child(param.node)
		if not param.node.visible:
			skipped_slots += 1
			continue
		var real_paramid = paramid - skipped_slots
		set_slot_enabled_left(real_paramid, param.left_socket_enabled)
		set_slot_enabled_right(real_paramid, param.right_socket_enabled)
		set_slot_type_left(real_paramid, param.left_socket_type)
		set_slot_type_right(real_paramid, param.right_socket_type)
		set_slot_color_left(real_paramid, param.left_socket_color)
		set_slot_color_right(real_paramid, param.right_socket_color)

func bulk_labels(text: Array[String]) -> Array[Control]:
	var out: Array[Control]
	for t in text:
		out.append(create_label(t))
	return out

func create_textbox() -> TextEdit:
	var out := TextEdit.new()
	out.custom_minimum_size = Vector2i(300, 200)
	out.text_changed.connect(func():connected_ynanode.textbox_input = out.text)
	return out

static func create_label(text: String) -> Label:
	var out := Label.new()
	out.text = text
	return out

static func stamp_string(string: String, count: int) -> Array[String]:
	var out: Array[String] = []
	for i in count:
		out.append(string.format([i + 1], "%"))
	return out

static func range_reverse(count: int) -> Array[int]:
	var out := range(count)
	out.reverse()
	return out

func _input(event: InputEvent) -> void:
	if event.is_action("ui_text_delete") and selected:
		connected_ynanode.cleanup()
		connected_ynanode = YnaNode.placeholder()
		queue_free()
