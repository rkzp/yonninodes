class_name TemplatePaletteEntry
extends VBoxContainer

var graphedit: GraphEdit
var linked_template: YnaSyntaxBaseResource
var sublist := VBoxContainer.new()

func _ready() -> void:
	setup_ui()

func setup_ui():
	var main_button := create_button(linked_template)
	add_child(main_button)
	
	if linked_template is TemplateProxy:
		var listoffset := HBoxContainer.new()
		add_child(listoffset)
		var spacer := Control.new()
		spacer.custom_minimum_size = Vector2i(30, 0)
		listoffset.add_child(spacer)
		listoffset.add_child(sublist)
		sublist.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		for subtemplate in linked_template.variants.size():
			sublist.add_child(create_button(linked_template, subtemplate))
		main_button.pressed.connect(func(): sublist.visible = not sublist.visible)
		sublist.hide()
	else:
		main_button.pressed.connect(make_nodes_for_template(linked_template))
	
	if not linked_template.documentation_link.is_empty():
		var docslink := LinkButton.new()
		docslink.uri = linked_template.documentation_link
		docslink.text = "Read documentation for " + linked_template.name
		add_child(docslink)
	
	add_spacer(true)

func create_button(template: YnaSyntaxBaseResource, variant := -1) -> Button:
	var out := Button.new()
	out.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	out.alignment = HORIZONTAL_ALIGNMENT_LEFT
	var formatted_info: String = ""
	match [template is TemplateProxy, variant <= -1]:
		[true, true]: # main button
			formatted_info = "---- %\n\n%".format([template.name, template.description, ], "%") + ("" if template.human_readable_template.is_empty() else "\nSyntax: " + template.human_readable_template)
		[true, false]: # sublist button
			formatted_info = "---- %\n\n%".format([template.variants[variant].name, template.variants[variant].description], "%")
			out.pressed.connect(make_nodes_for_template(template, variant))
		[false, _]: # main button without sublist
			formatted_info = "---- %\n\n%\nSyntax: %".format([template.name, template.description, template.human_readable_template], "%")
			out.pressed.connect(make_nodes_for_template(template))
	out.text = formatted_info
	return out

func make_nodes_for_template(template: YnaSyntaxBaseResource, variant := 0) -> Callable:
	return func():
		var ynanode := YnaNode.new()
		if template is TemplateProxy:
			ynanode.type = template if template.switch else template.variants[variant] 
		else:
			ynanode.type = template
		ynanode.selected_variant = variant
		var ynagraphnode := YnaGraphNode.new()
		ynagraphnode.connected_ynanode = ynanode
		graphedit.add_child(ynagraphnode)
