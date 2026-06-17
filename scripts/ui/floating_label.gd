extends Node2D
# ─────────────────────────────────────────────────
# FloatingLabel 스크립트
# 플레이어/몬스터가 피해를 입을 때 위로 떠오르는 데미지 숫자 표시
# ─────────────────────────────────────────────────

@onready var label = $Label
var damage = 0
var lifetime = 1.5  # 표시 지속 시간 (초)

func _ready() -> void:
	# Label 노드 존재 여부 확인
	if label:
		label.text = str(damage)
	
	# Tween 애니메이션 시작
	_play_animation()

# ─────────────────────────────────────────────────
# Tween 애니메이션 재생
# ─────────────────────────────────────────────────
func _play_animation() -> void:
	# Tween 생성 (병렬 실행)
	var tween = create_tween()
	tween.set_parallel(true)  # 모든 애니메이션 동시 실행
	
	# 1. Y 좌표: 위로 60px 이동 (1.5초)
	tween.tween_property(self, "position:y", position.y - 60, lifetime)
	
	# 2. 투명도: 1.0 → 0.0 (1.5초)
	tween.tween_property(label, "modulate:a", 0.0, lifetime)
	
	# 애니메이션 완료 후 노드 제거
	await tween.finished
	queue_free()

# ─────────────────────────────────────────────────
# 데미지 숫자 설정 및 표시
# ─────────────────────────────────────────────────
func show_damage(dmg: int, pos: Vector2) -> void:
	"""
	데미지 숫자를 설정하고 표시합니다.
	
	Arguments:
		dmg: 표시할 데미지값
		pos: 월드 좌표 (Vector2)
	"""
	damage = dmg
	global_position = pos
	if label:
		label.text = str(damage)
