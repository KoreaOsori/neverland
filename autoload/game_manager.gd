extends Node

# ─────────────────────────────
# 신호 정의 (UI 업데이트 용)
# ─────────────────────────────
signal hp_changed
signal mp_changed
signal level_changed

# ─────────────────────────────
# 플레이어 기본 스탯
# ─────────────────────────────
var player_name = "용사"
var level = 1
var exp = 0
var exp_to_next = 100

# HP / MP
var max_hp = 100
var hp = 100
var max_mp = 50
var mp = 50

# 능력치
var str_stat = 5   # 힘
var dex_stat = 5   # 민첩
var int_stat = 5   # 지능
var luk_stat = 5   # 행운

# 전투 스탯 (능력치 연동)
var attack = 10
var magic_attack = 10
var defense = 5
var speed = 200.0
var critical = 5.0       # 크리티컬 확률 (%)
var critical_dmg = 150.0 # 크리티컬 데미지 (%)
var evasion = 3.0        # 회피율 (%)

# 재화
var gold = 0

# ─────────────────────────────
# 능력치 → 스탯 연동 계산
# ─────────────────────────────
func recalc_stats() -> void:
	# 힘 → HP, 공격력, 방어력
	max_hp = 100 + (str_stat * 10)
	attack = 10 + (str_stat * 2)
	defense = 5 + (str_stat * 1)

	# 민첩 → 속도, 회피율, 크리티컬
	speed = 200.0 + (dex_stat * 5)
	evasion = 3.0 + (dex_stat * 0.5)
	critical = 5.0 + (dex_stat * 0.5)

	# 지능 → MP, 마법공격력
	max_mp = 50 + (int_stat * 8)
	magic_attack = 10 + (int_stat * 2)

	# 행운 → 크리티컬 데미지, 드롭률
	critical_dmg = 150.0 + (luk_stat * 2)

# ─────────────────────────────
# 경험치 & 레벨업
# ─────────────────────────────
func gain_exp(amount: int) -> void:
	exp += amount
	print("경험치 획득: +", amount, " (", exp, "/", exp_to_next, ")")
	if exp >= exp_to_next:
		_level_up()

func _level_up() -> void:
	level += 1
	exp -= exp_to_next
	exp_to_next = int(exp_to_next * 1.4)  # 다음 레벨 필요 경험치 1.4배

	# 레벨업 시 스탯 포인트 지급 (자동 분배 - 추후 수동으로 변경)
	str_stat += 1
	dex_stat += 1
	int_stat += 1
	luk_stat += 1
	recalc_stats()

	# HP/MP 전체 회복
	hp = max_hp
	mp = max_mp
	
	# ─────────────────────────────
	# 신호 발생 (UI 업데이트)
	# ─────────────────────────────
	level_changed.emit()
	hp_changed.emit()
	mp_changed.emit()

	print("=== 레벨 업! Lv.", level, " ===")

# ─────────────────────────────
# HP / MP 변경
# ─────────────────────────────
func take_damage(damage: int) -> void:
	# 회피 판정
	var rand = randf() * 100.0
	if rand < evasion:
		print("회피!")
		return

	# 방어력 적용
	var final_dmg = max(1, damage - defense)
	hp = max(0, hp - final_dmg)
	print("피해: ", final_dmg, " | HP: ", hp, "/", max_hp)

	if hp <= 0:
		_die()

func heal_hp(amount: int) -> void:
	hp = min(max_hp, hp + amount)

func use_mp(amount: int) -> bool:
	if mp < amount:
		print("MP 부족!")
		return false
	mp -= amount
	return true

func restore_mp(amount: int) -> void:
	mp = min(max_mp, mp + amount)

# ─────────────────────────────
# 골드
# ─────────────────────────────
func gain_gold(amount: int) -> void:
	gold += amount
	print("골드 획득: +", amount, " (총 ", gold, "G)")

# ─────────────────────────────
# 사망
# ─────────────────────────────
func _die() -> void:
	print("플레이어 사망...")
	# 추후 게임오버 씬으로 전환

# ─────────────────────────────
# 초기화
# ─────────────────────────────
func _ready() -> void:
	recalc_stats()
	print("GameManager 초기화 완료")
