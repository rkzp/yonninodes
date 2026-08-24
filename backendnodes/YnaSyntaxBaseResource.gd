@abstract
class_name YnaSyntaxBaseResource
extends Resource

@export var name := ""
@export_multiline() var description := ""
@export var human_readable_template := ""
@export var documentation_link := ""
var argument_count: int:
	get:
		return socket_names.size()
@export var output_name := "Output"
@export var socket_names: Array[String] = []

func get_template_name(_caller_node: YnaNode) -> String:
	return name

@abstract
func do_the_thing(caller_node: YnaNode) -> String

@abstract
func is_setup_complete(caller_node: YnaNode) -> bool
