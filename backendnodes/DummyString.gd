class_name DummyString
extends YnaSyntaxBaseResource

@export var is_safe := true

static var persistent: DummyString

func do_the_thing(_caller_node: YnaNode) -> String:
	if not is_safe:
		push_error("what the fuck")
	return ""

func is_setup_complete(caller_node: YnaNode) -> bool:
	if not is_safe:
		push_warning("a temporary DummyString has attempted verification by ", caller_node)
	return is_safe

static func create_temporary(_name := "something went horribly wrong wtf") -> DummyString:
	push_warning("a temporary DummyString was created! " + _name)
	var new = DummyString.new()
	new.name = _name
	new.is_safe = false
	return new

static func get_persistent() -> DummyString:
	if not persistent:
		persistent = DummyString.new()
	return persistent
