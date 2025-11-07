extends CharacterBody3D

## --- Estados del Jugador ---
enum State {
	IDLE,
	WALK,
	RUN,
	JUMP,
	FALL
}

## --- Nodos Requeridos ---
@export var mesh_node: Node3D
@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var spring_arm: SpringArm3D = $CameraPivot/SpringArm3D
@onready var sound_player: AudioStreamPlayer3D = $AudioStreamPlayer3D
## MODIFICADO: Referencia al nuevo nodo pivote
@onready var camera_pivot: Node3D = $CameraPivot

## --- Constantes de Movimiento ---
@export_group("Velocidades")
@export var WALK_SPEED: float = 3.5
@export var RUN_SPEED: float = 7.0
@export var JUMP_VELOCITY: float = 5.0

@export_group("Interpolación (Suavizado)")
@export var ACCELERATION: float = 10.0
@export var DECELERATION: float = 12.0
@export var ROTATION_SPEED: float = 10.0

@export_group("Rotación de Cámara")
@export var MOUSE_SENSITIVITY: float = 0.2
@export var MIN_PITCH: float = -70.0 # Ángulos en grados
@export var MAX_PITCH: float = 70.0
@export var death_height: float = -20.0  # Altura a la que el jugador "muere"
var start_position: Vector3

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var current_state: State = State.IDLE
var previous_state: State = State.IDLE


func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	start_position = global_position

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		camera_pivot.rotate_y(deg_to_rad(-event.relative.x * MOUSE_SENSITIVITY))
		spring_arm.rotate_x(deg_to_rad(-event.relative.y * MOUSE_SENSITIVITY))
		spring_arm.rotation.x = clamp(spring_arm.rotation.x, deg_to_rad(MIN_PITCH), deg_to_rad(MAX_PITCH))
	if Input.is_action_just_pressed("ui_cancel"):
		if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		else:
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _physics_process(delta: float) -> void:
	# 1. Aplicar gravedad
	if not is_on_floor():
		velocity.y -= gravity * delta
	# 2. Manejar el salto
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		sound_player.play()
	# 3. Obtener la entrada del jugador
	var input_dir_2d := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var is_running: bool = Input.is_action_pressed("run")

	# 4. MODIFICADO: Calcular la dirección 3D relativa al pivote de la cámara.
	var direction := (camera_pivot.global_transform.basis.z * input_dir_2d.y + camera_pivot.global_transform.basis.x * input_dir_2d.x)
	direction.y = 0
	direction = direction.normalized()
	# 5. Calcular la velocidad (con aceleración y deceleración)
	var target_speed = RUN_SPEED if is_running and direction != Vector3.ZERO else WALK_SPEED
	var target_velocity = direction * target_speed
	if direction != Vector3.ZERO:
		velocity.x = lerp(velocity.x, target_velocity.x, ACCELERATION * delta)
		velocity.z = lerp(velocity.z, target_velocity.z, ACCELERATION * delta)
	else:
		velocity.x = lerp(velocity.x, 0.0, DECELERATION * delta)
		velocity.z = lerp(velocity.z, 0.0, DECELERATION * delta)
	# 6. Rotar el personaje (la malla) para que mire en la dirección del movimiento
	if direction != Vector3.ZERO and mesh_node:
		var target_basis = Transform3D().looking_at(-direction, Vector3.UP).basis
		mesh_node.basis = mesh_node.basis.slerp(target_basis, ROTATION_SPEED * delta)
	# 7. Actualizar el estado y la animación
	_update_state_and_animation(direction, is_running)
	# 8. Mover el personaje
	move_and_slide()
	# 9. Comprobar si el jugador ha caído al vacío
	if global_position.y < death_height:
		global_position = start_position
		velocity = Vector3.ZERO # ¡Muy importante!

func _update_state_and_animation(input_direction: Vector3, is_running: bool):
	if is_on_floor():
		if input_direction != Vector3.ZERO:
			if is_running:
				current_state = State.RUN
			else:
				current_state = State.WALK
		else:
			current_state = State.IDLE
	else:
		if velocity.y > 0:
			current_state = State.JUMP
		else:
			current_state = State.FALL
	if current_state == previous_state:
		return
	previous_state = current_state
	match current_state:
		State.IDLE:
			anim_player.play("iddleanim_")
		State.WALK:
			anim_player.play("walkanim_")
		State.RUN:
			anim_player.play("runanim_")
		State.JUMP:
			anim_player.play("jumpanim_")
		State.FALL:
			anim_player.play("flipanim_")
