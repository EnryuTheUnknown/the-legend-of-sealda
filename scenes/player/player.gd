extends CharacterBody2D

@export var move_speed: float = 120.0
@export var block_move_speed: float = 65.0
@export var swing_duration: float = 0.16
@export var attack_cooldown: float = 0.1
@export var sword_damage: int = 1
@export var parry_window: float = 0.18
@export var parry_cooldown: float = 0.3

var look_direction: Vector2 = Vector2.RIGHT
var is_attacking: bool = false
var is_blocking: bool = false
var swing_timer: float = 0.0
var cooldown_timer: float = 0.0
var parry_timer: float = 0.0
var parry_cooldown_timer: float = 0.0
var hit_enemies: Array[Node] = []

@onready var viewing_direction: Node2D = $ViewingDirection
@onready var sword_hitbox: Area2D = $ViewingDirection/SwordHitbox
@onready var shield: Sprite2D = $ViewingDirection/Shield


func _ready() -> void:
	_rotate_viewing_direction()
	_stop_attack()
	_stop_blocking()
	sword_hitbox.area_entered.connect(_on_sword_hitbox_area_entered)


func _physics_process(delta: float) -> void:
	if cooldown_timer > 0.0:
		cooldown_timer -= delta
	if parry_cooldown_timer > 0.0:
		parry_cooldown_timer -= delta

	if Input.is_action_just_pressed("attack") and not is_attacking and cooldown_timer <= 0.0:
		_stop_blocking()
		_start_attack()

	if is_attacking:
		_update_attack(delta)
		velocity = Vector2.ZERO
	else:
		_handle_shield(delta)
		var move_input := Input.get_vector("move_left", "move_right", "move_up", "move_down")

		if is_blocking:
			velocity = move_input * block_move_speed
		else:
			_update_look_direction(move_input)
			velocity = move_input * move_speed

	move_and_slide()


# schwert einblenden und von -45 grad aus loslegen
func _start_attack() -> void:
	is_attacking = true
	swing_timer = swing_duration
	hit_enemies.clear()
	sword_hitbox.visible = true
	sword_hitbox.monitoring = true
	sword_hitbox.rotation = deg_to_rad(-45.0)


# schwert während dem schlag bis +45 grad drehen
func _update_attack(delta: float) -> void:
	swing_timer -= delta
	var safe_duration := maxf(swing_duration, 0.01)
	var progress := 1.0 - clampf(swing_timer / safe_duration, 0.0, 1.0)
	sword_hitbox.rotation = lerpf(deg_to_rad(-45.0), deg_to_rad(45.0), progress)

	if swing_timer <= 0.0:
		cooldown_timer = attack_cooldown
		_stop_attack()


# schwert wieder verstecken und hitbox ausmachen
func _stop_attack() -> void:
	is_attacking = false
	sword_hitbox.visible = false
	sword_hitbox.monitoring = false
	sword_hitbox.rotation = 0.0


# wenn das schwert eine gegner-DamageBox trifft, schaden austeilen
func _on_sword_hitbox_area_entered(area: Area2D) -> void:
	var target := area.get_parent()
	if target != null and target.has_method("take_damage") and not hit_enemies.has(target):
		hit_enemies.append(target)
		target.take_damage(sword_damage, global_position)


## schild bei rechtsklick hochhalten und kurzes parier-fenster starten
func _handle_shield(delta: float) -> void:
	if not Input.is_action_pressed("shield"):
		if is_blocking:
			_stop_blocking()
		return

	if not is_blocking:
		is_blocking = true
		shield.visible = true

	if Input.is_action_just_pressed("shield") and parry_cooldown_timer <= 0.0:
		parry_timer = parry_window
		parry_cooldown_timer = parry_cooldown

	if parry_timer > 0.0:
		parry_timer -= delta
		shield.modulate = Color(1.0, 0.85, 0.2)
	else:
		shield.modulate = Color(0.55, 0.8, 1.0)


func _stop_blocking() -> void:
	is_blocking = false
	parry_timer = 0.0
	shield.visible = false


# blickrichtung auf 8 richtungen (45 grad) einrasten lassen
func _update_look_direction(move_input: Vector2) -> void:
	if move_input == Vector2.ZERO:
		return

	var snapped_angle := snappedf(move_input.angle(), PI / 4.0)
	var next_direction := Vector2.from_angle(snapped_angle)

	if not next_direction.is_equal_approx(look_direction):
		look_direction = next_direction
		_rotate_viewing_direction()


func _rotate_viewing_direction() -> void:
	viewing_direction.rotation = look_direction.angle()
