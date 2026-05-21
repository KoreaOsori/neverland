extends CharacterBody2D

# ─────────────────────────────
# 기본 스탯
# ─────────────────────────────
const SPEED = 200.0        # 이동 속도
const JUMP_VELOCITY = -500.0  # 점프 힘 (음수 = 위)
const GRAVITY = 980.0      # 중력

# ─────────────────────────────
# 상태 변수
# ─────────────────────────────
var is_facing_right = true  # 캐릭터 방향

# ─────────────────────────────
# 매 프레임 물리 처리
# ─────────────────────────────
func _physics_process(delta: float) -> void:
	_apply_gravity(delta)
	_handle_jump()
	_handle_movement()
	move_and_slide()

# ─────────────────────────────
# 중력 적용
# ─────────────────────────────
func _apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y += GRAVITY * delta

# ─────────────────────────────
# 점프 (C키)
# ─────────────────────────────
func _handle_jump() -> void:
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

# ─────────────────────────────
# 좌우 이동 (방향키)
# ─────────────────────────────
func _handle_movement() -> void:
	var dir = 0
	if Input.is_action_pressed("move_right"):
		dir = 1
	elif Input.is_action_pressed("move_left"):
		dir = -1

	if dir != 0:
		velocity.x = dir * SPEED
		# 스프라이트 방향 전환
		if dir > 0 and not is_facing_right:
			_flip(true)
		elif dir < 0 and is_facing_right:
			_flip(false)
	else:
		# 이동 입력 없으면 서서히 멈춤
		velocity.x = move_toward(velocity.x, 0, SPEED)

# ─────────────────────────────
# 스프라이트 좌우 반전
# ─────────────────────────────
func _flip(face_right: bool) -> void:
	is_facing_right = face_right
	$Sprite2D.flip_h = not face_right
