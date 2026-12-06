extends Node
## Autoload "BuildSetup". In an exported game (web or desktop) it removes the
## development-only MCPRuntime helper, which would otherwise keep trying to connect
## to the editor tools (and print errors in the browser console).
## Running from the Godot editor is not affected.

func _ready() -> void:
	if not OS.has_feature("template"):
		return
	var mcp := get_node_or_null(^"/root/MCPRuntime")
	if mcp:
		mcp.set_process(false)
		mcp.queue_free()
