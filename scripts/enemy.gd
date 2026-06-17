extends CharacterBody2D

# ─────────────────────────────
# 몬스터 기본 스탯
# ─────────────────────────────
var max_hp = 50
var hp = 50
var attack_damage = 5
var move_speed = 60.0
const GRAVITY = 980.0

# ─────────────────────────────
# 노드 참조
# ─────────────────────────────
@onready var label = $Label
@onready var sprite = $Sprite2D
@onready var game_manager = GameManager  # GameManager 자동 로드 참조

# ─────────────────────────────
# AI 파라미터
# ─────────────────────────────
var player_ref = null
var detection_range = 150.0    # 감지 거리
var attack_range = 50.0        # 공격 거리
var is_chasing = false         # 플레이어 추적 중인지 여부
var attack_cooldown = 2.0      # 공격 쿨타임 (초)
var attack_timer = 0.0         # 공격 쿨타임 카운터

func _ready() -> void:
	# enemy 그룹에 추가 (플레이어 공격 감지용)
	add_to_group("enemy")
	_update_hp_label()
	
	# 플레이어 감지용 Area2D 생성
	_setup_detection_area()

func _physics_process(delta: float) -> void:
	_apply_gravity(delta)
	_ai_chase(delta)    # AI 추적 로직
	_ai_attack(delta)   # AI 공격 로직
	move_and_slide()

# ─────────────────────────────
# 중력
# ─────────────────────────────
func _apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y += GRAVITY * delta

# ─────────────────────────────
# 피격 처리
# ─────────────────────────────
func take_damage(damage: int) -> void:
	# 플레이어 회피율 적용
	var rand = randf() * 100.0
	if rand < game_manager.evasion:
		print("[몬스터] 플레이어가 회피!")
		return
	
	# 최종 데미지 계산: damage - 몬스터 방어력 (기본 1)
	# 몬스터는 고정 방어력 사용 (나중에 데이터로 변경)
	var monster_defense = 1
	var final_dmg = max(1, damage - monster_defense)
	hp = max(0, hp - final_dmg)
	
	# ─────────────────────────────
	# 데미지 숫자 표시
	# ─────────────────────────────
	_show_damage_number(final_dmg)
	
	print("[몬스터] 피해: ", final_dmg, " | HP: ", hp, "/", max_hp)
	_update_hp_label()

	# 피격 시 빨간색으로 잠깐 변경
	sprite.modulate = Color.RED
	await get_tree().create_timer(0.15).timeout
	sprite.modulate = Color.WHITE

	if hp <= 0:
		_die()

# ─────────────────────────────
# HP 라벨 업데이트
# ─────────────────────────────
func _update_hp_label() -> void:
	label.text = "HP: " + str(hp) + "/" + str(max_hp)

# ─────────────────────────────
# 감지 시스템 설정
# ─────────────────────────────
func _setup_detection_area() -> void:
	# DetectionArea 생성
	var detection_area = Area2D.new()
	detection_area.name = "DetectionArea"
	add_child(detection_area)
	
	# CollisionShape2D 생성
	var collision = CollisionShape2D.new()
	var shape = CircleShape2D.new()
	shape.radius = detection_range
	collision.shape = shape
	detection_area.add_child(collision)
	
	# 신호 연결
	detection_area.area_entered.connect(_on_detection_area_entered)
	detection_area.area_exited.connect(_on_detection_area_exited)
	
	print("[몬스터] 감지 시스템 활성화 (범위: ", detection_range, "px)")

# ─────────────────────────────
# AI 감지 콜백
# ─────────────────────────────
func _on_detection_area_entered(area: Area2D) -> void:
	# 플레이어 감지 (PlayerHitbox 또는 "player" 그룹)
	if area.name == "PlayerHitbox" or area.is_in_group("player"):
		player_ref = area.get_parent()  # 플레이어 노드 저장
		is_chasing = true
		print("[몬스터] 플레이어 감지! (", player_ref.name, ")")

func _on_detection_area_exited(area: Area2D) -> void:
	# 플레이어 범위 벗어남
	if area == player_ref or area.get_parent() == player_ref:
		player_ref = null
		is_chasing = false
		velocity.x = 0  # 이동 멈춤
		print("[몬스터] 플레이어 감지 해제!")

# ─────────────────────────────
# AI 추적 로직
# ─────────────────────────────
func _ai_chase(delta: float) -> void:
	# 추적 중이 아니거나 플레이어가 없으면 반환
	if not is_chasing or player_ref == null:
		return
	
	# 플레이어 위치 계산
	var player_pos = player_ref.global_position.x
	var monster_pos = global_position.x
	
	# 거리 계산
	var distance = abs(player_pos - monster_pos)
	
	# 공격 거리 도달 시 멈춤
	if distance <= attack_range:
		velocity.x = 0
		return
	
	# 플레이어 방향으로 이동
	if player_pos > monster_pos:
		velocity.x = move_speed  # 오른쪽 이동
	else:
		velocity.x = -move_speed  # 왼쪽 이동

# ─────────────────────────────
# AI 공격 로직
# ─────────────────────────────
func _ai_attack(delta: float) -> void:
	# 추적 중이 아니거나 플레이어가 없으면 반환
	if not is_chasing or player_ref == null:
		return
	
	# 플레이어와의 거리 계산
	var player_pos = player_ref.global_position.x
	var monster_pos = global_position.x
	var distance = abs(player_pos - monster_pos)
	
	# 공격 거리 판정 (50px 이상이면 공격 불가)
	if distance > attack_range:
		return
	
	# 공격 쿨타임 처리
	if attack_timer < attack_cooldown:
		attack_timer += delta
		return  # 아직 쿨타임 중
	
	# 공격 실행
	_do_attack()

func _do_attack() -> void:
	# 쿨타임 초기화
	attack_timer = 0.0
	
	# 플레이어에게 데미지 전달
	var damage = attack_damage
	print("[몬스터] 공격! 데미지: ", damage)
	
	if player_ref and player_ref.has_method("take_damage"):
		player_ref.take_damage(damage)

# ─────────────────────────────
# 사망 처리
# ─────────────────────────────
func _die() -> void:
	print("[몬스터] 사망!")
	
	# GameManager에 경험치 보상 (임시값: 25)
	game_manager.gain_exp(25)
	
	# 플레이어 참조 제거
	player_ref = null
	is_chasing = false
	
	queue_free()  # 씬에서 제거

# ─────────────────────────────
# 데미지 숫자 표시
# ─────────────────────────────
func _show_damage_number(damage: int) -> void:
	"""몬스터 위에 데미지 숫자 표시"""
	var floating_label_scene = preload("res://scenes/ui/FloatingLabel.tscn")
	var floating_label = floating_label_scene.instantiate()
	
	# 몬스터 위 중앙에 표시 (y = -50)
	var display_pos = global_position + Vector2(0, -50)
	floating_label.show_damage(damage, display_pos)
	
	# 월드에 추가 (독립적 노드)
	get_tree().root.add_child(floating_label)
	
	print("[시스템] 데미지 표시: -", damage)
