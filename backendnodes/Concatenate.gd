class_name Concatenate
extends YnaTemplateResource


func do_the_thing(caller_node: YnaNode) -> String:
	return caller_node.get_children_values_as_concat_string(template)

func is_setup_complete(caller_node: YnaNode) -> bool:
	return caller_node.get_input_ynanodes().size() == caller_node.integer_argument
