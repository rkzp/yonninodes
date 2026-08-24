class_name TemplateProxy
extends YnaSyntaxBaseResource

@export var switch := true
@export var variants: Array[YnaSyntaxBaseResource] = []

func get_selected_variant(caller_node: YnaNode) -> YnaSyntaxBaseResource:
	if variants.is_empty():
		return DummyString.create_temporary("there was no variants in %. probably a bug.".format(name, "%"))
	return variants[caller_node.selected_variant]

func get_template_name(caller_node: YnaNode) -> String:
	return get_selected_variant(caller_node).name if is_setup_complete(caller_node) else "TEMPLATEPROXY " + name

func do_the_thing(caller_node: YnaNode) -> String:
	return get_selected_variant(caller_node).do_the_thing(caller_node)

func is_setup_complete(caller_node: YnaNode) -> bool:
	if variants.is_empty():
		return false
	return (get_selected_variant(caller_node).is_setup_complete(caller_node)
		and caller_node.selected_variant < variants.size()
		and caller_node.selected_variant >= 0)
