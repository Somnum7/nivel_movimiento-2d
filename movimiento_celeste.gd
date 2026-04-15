extends CharacterBody2D

const SPEED = 300.0
const JUMP_VELOCITY = -400.0
const WALL_SLIDE_SPEED = 60.0 # Velocidad al deslizarse por la pared

var jumps_made = 0
var can_dash = true
var is_dashing = false

func _physics_process(delta: float) -> void:
	
	if not is_on_floor():
		if is_on_wall() and velocity.y > 0 and not is_dashing:
			velocity.y = WALL_SLIDE_SPEED # Se desliza lento
			can_dash = true # Recarga el dash al tocar pared
		elif not is_dashing:
			velocity += get_gravity() * delta
	else:
		# Al tocar el suelo reiniciamos todo
		jumps_made = 0
		can_dash = true

	# 2. LÓGICA DE SALTO (Normal, Doble y de Pared)
	if Input.is_action_just_pressed("salto"):
		# PRIORIDAD 1: Salto de Pared
		if is_on_wall() and not is_on_floor():
			velocity.y = JUMP_VELOCITY
			# Nos empuja en dirección opuesta a la pared
			velocity.x = get_wall_normal().x * SPEED 
		# PRIORIDAD 2: Salto normal o doble
		elif jumps_made < 2:
			velocity.y = JUMP_VELOCITY
			jumps_made += 1
	
	# Salto Variable: Si sueltas el botón mientras subes, el salto se corta
	if Input.is_action_just_released("salto") and velocity.y < 0:
		velocity.y = velocity.y * 0.5

	# 3. MOVIMIENTO HORIZONTAL (Con Inercia/Fricción)
	var direction := Input.get_axis("mover_izq", "mover_der")
	if direction:
		# Aceleración gradual (valor 25)
		velocity.x = move_toward(velocity.x, direction * SPEED, 25)
	else:
		# Fricción gradual (valor 20 para que no patine excesivamente)
		velocity.x = move_toward(velocity.x, 0, 20)

	# 4. LÓGICA DEL DASH (Tecla TAB por defecto)
	if Input.is_action_just_pressed("dash") and can_dash:
		is_dashing = true
		can_dash = false
		
		# Determina dirección del dash (según hacia donde se mueve o mira)
		var dash_dir = direction if direction != 0 else (1 if velocity.x >= 0 else -1)
		
		velocity.x = dash_dir * 700 # Velocidad de impulso
		velocity.y = 0 # No cae mientras dashea
		
		# Espera 0.15 segundos y termina el dash
		await get_tree().create_timer(0.15).timeout
		is_dashing = false

	# 5. EJECUTAR EL MOVIMIENTO FÍSICO
	move_and_slide()
