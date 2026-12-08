class_name SwitchPageButton
extends Button
## A button that hides the current page and unhides the [member next_page].

@export var next_page: MenuPage ## The button will switch to this [MenuPage] when clicked.

var current_page: MenuPage ## The closest parent that is a [MenuPage].

func _enter_tree() -> void:
	current_page = get_current_page()

func _pressed() -> void: ## Switches to the [member next_page].
	current_page.hide()
	next_page.show()


func get_current_page() -> MenuPage:
	var selected_node: Node = get_parent()
	
	while true:
		if selected_node == null:
			push_error("%s is a SwitchPageButton isn't contained within a MenuPage." % name)
			return null
		elif selected_node.get_class() == MenuPage.new().get_class():
			return selected_node
		else:
			selected_node = selected_node.get_parent()
		
	return null
