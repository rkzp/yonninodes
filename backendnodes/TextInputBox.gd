class_name TextInputBox
extends YnaSyntaxBaseResource

func do_the_thing(caller_node: YnaNode) -> String:
	return caller_node.textbox_input

func is_setup_complete(_caller_node: YnaNode) -> bool:
	return true
