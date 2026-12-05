class_name NavBaker
extends NavigationRegion2D
## Builds the walkable area when the game starts: the `bounds` rectangle minus every
## obstacle (StaticBody2D on the obstacle layer) placed as a child of this node.
## So obstacles can be moved freely in the editor without baking by hand.

## Walkable area of the level, in this node's local space.
@export var bounds: Rect2 = Rect2(-1000, -1000, 2000, 2000)
## Keep paths this far from obstacles. Use the radius of the biggest walking enemy.
@export var agent_radius: float = 12.0
## Physics layers read as obstacles (layer 5 = 16).
@export_flags_2d_physics var obstacle_mask: int = 16
## If set, obstacles are read from nodes in this group (and their children)
## instead of this node's children. Handy when walls/obstacles live elsewhere in the level.
@export var source_group: StringName = &""


func _ready() -> void:
	bake()


func bake() -> void:
	var poly := NavigationPolygon.new()
	var a := bounds.position
	var b := bounds.end
	poly.add_outline(PackedVector2Array([a, Vector2(b.x, a.y), b, Vector2(a.x, b.y)]))
	poly.agent_radius = agent_radius
	poly.parsed_geometry_type = NavigationPolygon.PARSED_GEOMETRY_STATIC_COLLIDERS
	poly.parsed_collision_mask = obstacle_mask
	if source_group != &"":
		poly.source_geometry_mode = NavigationPolygon.SOURCE_GEOMETRY_GROUPS_WITH_CHILDREN
		poly.source_geometry_group_name = source_group
	else:
		poly.source_geometry_mode = NavigationPolygon.SOURCE_GEOMETRY_ROOT_NODE_CHILDREN
	navigation_polygon = poly
	bake_navigation_polygon(false)
