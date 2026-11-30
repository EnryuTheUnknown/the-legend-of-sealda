extends CharacterBody2D

@export var max_hp: int = 3
@export var knockback_force: float = 180.0
@export var knockback_friction: float = 700.0
@export var enemy_range: float = 400

var hp: int = 0
var knockback_velocity: Vector2 = Vector2.ZERO
var hit_flash_timer: float = 0.0
var base_color: Color

@onready var triangle: Polygon2D = $Triangle


var target_player = null


func _ready() -> void:
	hp = max_hp
	base_color = triangle.color


## Damage indicator
func _physics_process(delta: float) -> void:
	if hit_flash_timer > 0.0:
		hit_flash_timer -= delta
		if hit_flash_timer <= 0.0:
			triangle.color = base_color

	knockback_velocity = knockback_velocity.move_toward(Vector2.ZERO, knockback_friction * delta)
	velocity = knockback_velocity
	
	if target_player != null:
		var current_range = self.global_position.distance_to(target_player.global_position) # gets distance to player (in pixels)
		if current_range < enemy_range:
			velocity = velocity.move_toward(target_player.global_position - self.global_position, 100)
	
	move_and_slide()


func _process(_delta: float) -> void:
	for i in get_tree().current_scene.get_children(): # iterates over the root node's children
		if i.is_in_group("Player"):
			target_player = i # sets a "null" player to the one in a root node


# wird aufgerufen, wenn der gegner schaden bekommt
func take_damage(amount: int, hit_from: Vector2) -> void:
	hp -= amount
	hit_flash_timer = 0.1

	# kurz weiß aufblitzen als trefferfeedback
	triangle.color = Color.WHITE

	# vom angreifer wegschubsen
	var push_direction := (global_position - hit_from).normalized()
	if push_direction == Vector2.ZERO:
		push_direction = Vector2.RIGHT
	knockback_velocity = push_direction * knockback_force

	if hp <= 0:
		queue_free()
