class_name Drop
extends RigidBody2D
## Uma gota de água.

const RADIUS := 4.5

func _ready() -> void:
    collision_layer = 2          # gotas ficam na camada 2
    collision_mask = 3           # colidem com cenário (1) e outras gotas (2)
    continuous_cd = RigidBody2D.CCD_MODE_CAST_RAY
    linear_damp = 0.05
    var pm := PhysicsMaterial.new()
    pm.friction = 0.1
    pm.bounce = 0.1
    physics_material_override = pm
    var cs := CollisionShape2D.new()
    var sh := CircleShape2D.new()
    sh.radius = RADIUS
    cs.shape = sh
    add_child(cs)

func _draw() -> void:
    draw_circle(Vector2.ZERO, RADIUS, Color("0ea5e9"))
