extends CharacterBody2D

# ─────────────────────────────
# 기본 스탯
# ─────────────────────────────
const SPEED = 200.0
const JUMP_VELOCITY = -500.0
const GRAVITY = 980.0

# ─────────────────────────────
# 공격 설정
# ─────────────────────────────
const ATTACK_DAMAGE = 10
var can_attack = true
var attack_cooldown = 0.5      # 공격 쿨타임 (초)
var attack_timer = 0.0
var is_attacking = false
var attack_duration = 0.2      # 공격 판정 유지 시간

# ─────────────────────────────
# 상태 변수
# ─────────────────────────────
var is_facing_right = true

# ─────────────────────────────
# 노드 참조
# ─────────────────────────────
@onready var attack_area = $AttackArea
@onready var sprite = $Sprite2D

func _ready() -> void:
	# 공격 범위 초기 비활성화
	attack_area.monitoring = false

# ─────────────────────────────
# 매 프레임 처리
# ─────────────────────────────
func _physics_process(delta: float) -> void:
	_apply_gravity(delta)
	_handle_jump()
	_handle_movement()
	_handle_attack(delta)
	move_and_slide()

# ─────────────────────────────
# 중력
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
# 이동 (방향키)
# ─────────────────────────────
func _handle_movement() -> void:
	var dir = 0
	if Input.is_action_pressed("move_right"):
		dir = 1
	elif Input.is_action_pressed("move_left"):
		dir = -1

	if dir != 0:
		velocity.x = dir * SPEED
		if dir > 0 and not is_facing_right:
			_flip(true)
		elif dir < 0 and is_facing_right:
			_flip(false)
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

# ─────────────────────────────
# 공격 (X키)
# ─────────────────────────────
func _handle_attack(delta: float) -> void:
	# 쿨타임 감소
	if not can_attack:
		attack_timer += delta
		if attack_timer >= attack_cooldown:
			can_attack = true
			attack_timer = 0.0

	# 공격 판정 시간 처리
	if is_attacking:
		attack_duration -= delta
		if attack_duration <= 0:
			is_attacking = false
			attack_area.monitoring = false
			attack_duration = 0.2  # 초기화

	# X키 입력 시 공격
	if Input.is_action_just_pressed("attack") and can_attack:
		_do_attack()

func _do_attack() -> void:
	can_attack = false
	is_attacking = true
	attack_area.monitoring = true

	# 공격 방향에 따라 AttackArea 위치 조정
	var offset = 60 if is_facing_right else -60
	attack_area.position.x = offset

	print("공격! 데미지: ", ATTACK_DAMAGE)

# ─────────────────────────────
# 공격 범위에 적 감지
# ─────────────────────────────
func _on_attack_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemy"):
		print("적 히트! 데미지: ", ATTACK_DAMAGE)
		if body.has_method("take_damage"):
			body.take_damage(ATTACK_DAMAGE)

# ─────────────────────────────
# 스프라이트 방향 전환
# ─────────────────────────────
func _flip(face_right: bool) -> void:
	is_facing_right = face_right
	sprite.flip_h = not face_right
