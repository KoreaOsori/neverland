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

func _ready() -> void:
	# enemy 그룹에 추가 (플레이어 공격 감지용)
	add_to_group("enemy")
	_update_hp_label()

func _physics_process(delta: float) -> void:
	_apply_gravity(delta)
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
	hp -= damage
	print("몬스터 HP: ", hp, " / ", max_hp)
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
# 사망 처리
# ─────────────────────────────
func _die() -> void:
	print("몬스터 사망!")
	queue_free()  # 씬에서 제거
