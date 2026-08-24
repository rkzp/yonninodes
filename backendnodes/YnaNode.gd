class_name YnaNode
extends RefCounted

@export var type: YnaSyntaxBaseResource:
	get:
		if is_instance_valid(type):
			return type
		else:
			return DummyString.get_persistent()
var source_for_name: YnaNode
@export var textbox_input := ""
@export var integer_argument := 1
@export var selected_variant := 0
var connected_socket := 0

static var relations: Dictionary[YnaNode, YnaNode] = {} # emitter, receiver
static var existing_placeholder: PlaceholderYnaNode

static func placeholder() -> PlaceholderYnaNode:
	if not existing_placeholder:
		existing_placeholder = PlaceholderYnaNode.new()
	return existing_placeholder

class PlaceholderYnaNode extends YnaNode:
	func _init() -> void:
		pass
	func get_value() -> String:
		return ""
	func is_placeholder() -> bool:
		return true

func is_placeholder() -> bool:
	return false

func _init() -> void:
	relations[self] = placeholder()

func get_real_type() -> YnaSyntaxBaseResource:
	return type.get_selected_variant(self) if type is TemplateProxy else type

func get_argument_count() -> int:
	return integer_argument if get_real_type() is Concatenate else get_real_type().argument_count

func get_value() -> String:
	if type.is_setup_complete(self):
		return type.do_the_thing(self)
	else:
		return "<setup error in template %>".format(type.get_template_name(self), "%")

func get_input_ynanodes() -> Array[YnaNode]:
	var out: Array[YnaNode]
	for i in get_argument_count():
		out.append(placeholder())
	for node in relations.keys() as Array[YnaNode]:
		if node == self:
			continue
		if relations[node] != self:
			continue
		out[node.connected_socket] = node
	return out

func get_children_values() -> Array[String]:
	return get_input_ynanodes().map(func(node: YnaNode) -> String: return node.get_value()) as Array[String]

func get_children_values_as_concat_string(separator := ",") -> String:
	return separator.join(PackedStringArray(get_children_values()))

func remove_output_link() -> void:
	if not is_placeholder():
		relations[self] = placeholder()

func remove_all_input_links() -> void:
	for emitter in relations.keys():
		if relations[emitter] == self:
			relations[emitter] = placeholder()

func cleanup() -> void:
	remove_all_input_links()
	relations.erase(self)
	for parentnode in relations:
		if parentnode.source_for_name == self:
			parentnode.source_for_name = YnaNode.placeholder()
	

static func pair_up(output: YnaNode, input: YnaNode, socket: int) -> bool:
	if output.is_placeholder():
		return false
	if input.is_placeholder():
		return false
	var current := input
	while not relations[current].is_placeholder():
		current = relations[current]
		if current == output:
			return false
	
	if socket >= input.get_argument_count():
		return false
	
	#input.get_input_ynanodes()[socket].remove_output_link()
	
	if not relations[output].is_placeholder():
		return false
	
	relations[output] = input
	output.connected_socket = socket
	print("successful connection")
	return true
