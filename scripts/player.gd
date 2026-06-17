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
@onready var game_manager = GameManager  # GameManager 자동 로드 참조

# ─────────────────────────────
# 플레이어 상태
# ─────────────────────────────
var is_dead = false
var current_hp = 0  # 게임 시작 시 초기화

func _ready() -> void:
	# 공격 범위 초기 비활성화
	attack_area.monitoring = false
	
	# AttackArea 신호 연결
	attack_area.body_entered.connect(_on_attack_area_body_entered)
	
	# 플레이어 HP 초기화 (GameManager와 동기화)
	current_hp = game_manager.hp
	print("[플레이어] 초기 HP: ", current_hp, " / ", game_manager.max_hp)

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

	# GameManager 공격력 사용
	var damage = game_manager.attack
	print("[플레이어] 공격! 데미지: ", damage, " (공격력: ", game_manager.attack, ")")

# ─────────────────────────────
# 공격 범위에 적 감지
# ─────────────────────────────
func _on_attack_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemy"):
		var damage = game_manager.attack
		print("[플레이어] 적 히트! 데미지: ", damage)
		if body.has_method("take_damage"):
			body.take_damage(damage)

# ─────────────────────────────
# 스프라이트 방향 전환
# ─────────────────────────────
func _flip(face_right: bool) -> void:
	is_facing_right = face_right
	sprite.flip_h = not face_right

# ─────────────────────────────
# 피격 처리
# ─────────────────────────────
func take_damage(damage: int) -> void:
	# 이미 죽었으면 무시
	if is_dead:
		return
	
	# 회피 판정 (GameManager의 회피율 적용)
	var rand = randf() * 100.0
	if rand < game_manager.evasion:
		print("[플레이어] 회피!")
		return
	
	# 최종 데미지 계산: damage - 플레이어 방어력
	var final_damage = max(1, damage - game_manager.defense)
	current_hp = max(0, current_hp - final_damage)
	
	# 게임 매니저 HP 동기화
	game_manager.hp = current_hp
	
	# ─────────────────────────────
	# 신호 발생 (UI 업데이트)
	# ─────────────────────────────
	game_manager.hp_changed.emit()
	
	# ─────────────────────────────
	# 데미지 숫자 표시
	# ─────────────────────────────
	_show_damage_number(final_damage)
	
	# 피격 표시
	sprite.modulate = Color.RED
	await get_tree().create_timer(0.1).timeout
	sprite.modulate = Color.WHITE
	
	print("[플레이어] 피해: ", final_damage, " | HP: ", current_hp, "/", game_manager.max_hp)
	
	# 죽음 판정
	if current_hp <= 0:
		_die()

func _die() -> void:
	is_dead = true
	print("[플레이어] 사망!")
	# 게임 오버 처리는 나중에 구현
	# get_tree().reload_current_scene()

# ─────────────────────────────
# 데미지 숫자 표시
# ─────────────────────────────
func _show_damage_number(damage: int) -> void:
	"""플레이어 위에 데미지 숫자 표시"""
	var floating_label_scene = preload("res://scenes/ui/FloatingLabel.tscn")
	var floating_label = floating_label_scene.instantiate()
	
	# 플레이어 위 중앙에 표시 (y = -50)
	var display_pos = global_position + Vector2(0, -50)
	floating_label.show_damage(damage, display_pos)
	
	# 월드에 추가 (독립적 노드)
	get_tree().root.add_child(floating_label)
	
	print("[시스템] 데미지 표시: -", damage)
