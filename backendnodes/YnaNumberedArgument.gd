class_name YnaNumberedArgument
extends YnaTemplateResource

func do_the_thing(caller_node: YnaNode) -> String:
	return template.format(caller_node.integer_argument, "%")
