class_name YnaStaticToken
extends YnaSyntaxBaseResource

@export var text := ""

func do_the_thing(_caller_node: YnaNode) -> String:
	return text

func is_setup_complete(_caller_node: YnaNode) -> bool:
	return true
