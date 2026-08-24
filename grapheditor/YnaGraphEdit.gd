class_name YnaGraphEdit
extends GraphEdit

var output_graphnode := GraphNode.new()
var output_button := Button.new()
var output_textbox := TextEdit.new()
var selected_output_ynanode: YnaNode = YnaNode.placeholder()


func _ready() -> void:
	add_child(output_graphnode)
	output_graphnode.title = "Output"
	output_graphnode.add_child(output_button)
	output_graphnode.add_child(output_textbox)
	output_graphnode.resizable = true
	output_button.text = "Generate output"
	output_button.pressed.connect(func():
		output_textbox.text = selected_output_ynanode.get_value()
		)
	output_textbox.custom_minimum_size = Vector2i(400, 300)
	output_textbox.placeholder_text = "your tag code will appear here!"
	output_graphnode.set_slot(1, true, 1, YnaGraphNode.COL_TEXT, false, 0, YnaGraphNode.COL_TEXT)
	
	connection_request.connect(func(from_node: StringName, from_port: int, to_node: StringName, to_port: int):
		var emitter := get_node_from_stringname(from_node)
		
		if to_node == output_graphnode.name and selected_output_ynanode.is_placeholder():
			selected_output_ynanode = emitter.connected_ynanode
			connect_node(from_node, from_port, to_node, to_port)
			return
		
		var receiver := get_node_from_stringname(to_node)
		var success := false
		if not is_instance_valid(emitter) or not is_instance_valid(receiver):
			return
		
		match get_shared_socket_type(emitter, from_port, receiver, to_port):
			YnaGraphNode.SocketType.TEXT:
				success = YnaNode.pair_up(emitter.connected_ynanode, receiver.connected_ynanode, receiver.get_input_argument_for_slot(to_port))
			YnaGraphNode.SocketType.REFERENCE:
				success = true
				receiver.connected_ynanode.source_for_name = emitter.connected_ynanode
		if success:
			connect_node(from_node, from_port, to_node, to_port)
	)
	disconnection_request.connect(func(from_node: StringName, from_port: int, to_node: StringName, to_port: int):
		var emitter := get_node_from_stringname(from_node)
		if to_node == output_graphnode.name:
			selected_output_ynanode = YnaNode.placeholder()
			disconnect_node(from_node, from_port, to_node, to_port)
			return
		var receiver := get_node_from_stringname(to_node)
		if not is_instance_valid(emitter) or not is_instance_valid(receiver):
			return
		match get_shared_socket_type(emitter, from_port, receiver, to_port):
			YnaGraphNode.SocketType.TEXT:
				emitter.connected_ynanode.remove_output_link()
			YnaGraphNode.SocketType.REFERENCE:
				receiver.connected_ynanode.source_for_name = YnaNode.placeholder()
		disconnect_node(from_node, from_port, to_node, to_port)
	)


func get_node_from_stringname(_name: StringName) -> YnaGraphNode:
	var out: Node
	out = get_node("./" + _name)
	if out is YnaGraphNode:
		return out
	else:
		return null

static func get_shared_socket_type(from_node: YnaGraphNode, from_port: int, to_node: YnaGraphNode, to_port: int):
	return from_node.get_output_slot_type(from_port) if from_node.get_output_slot_type(from_port) == to_node.get_input_slot_type(to_port) else -1
