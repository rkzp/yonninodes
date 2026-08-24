class_name YnaTemplateResource
extends YnaSyntaxBaseResource

@export var template: String = ""

func do_the_thing(caller_node: YnaNode) -> String:
	return template.format(caller_node.get_children_values(), "%")

func is_setup_complete(caller_node: YnaNode) -> bool:
	return argument_count == caller_node.get_input_ynanodes().size()
