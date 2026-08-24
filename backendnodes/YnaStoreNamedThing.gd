class_name YnaStoreNamedThing
extends YnaTemplateResource

@export var recall_prefix: String

func do_the_thing(caller_node: YnaNode) -> String:
	return template.format(caller_node.get_children_values(), "%")
