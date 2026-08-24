class_name YnaTemplateWithNamedKey
extends YnaTemplateResource

func do_the_thing(caller_node: YnaNode) -> String:
	var prefix := ""
	if caller_node.source_for_name.get_real_type() is YnaStoreNamedThing:
		prefix = caller_node.source_for_name.get_real_type().recall_prefix
	return template.format([prefix + caller_node.source_for_name.get_children_values().front(), caller_node.get_children_values_as_concat_string(",")], "%")

func is_setup_complete(caller_node: YnaNode) -> bool:
	if not is_instance_valid(caller_node.source_for_name):
		return false
	if caller_node.source_for_name.is_placeholder():
		return false
	if argument_count > 0:
		return caller_node.get_input_ynanodes().size() == caller_node.integer_argument
	return true
