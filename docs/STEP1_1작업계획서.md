# STEP 1: HP/MP 스탯 시스템 통합 - 작업 계획서

**작성일**: 2026년 6월 17일  
**범위**: GameManager와 게임 씬 완전 연동  
**목표**: 플레이어-몬스터 전투 시스템 기초 완성

---

## 📊 현재 상태 분석

### ✅ 이미 구현된 부분
```
player.gd:
  ✅ _do_attack() 함수 구현됨
  ✅ AttackArea 활성화/비활성화 로직
  ✅ _on_attack_area_body_entered() 콜백
  ✅ _flip() 스프라이트 방향 전환

enemy.gd:
  ✅ take_damage() 함수 기본 구현
  ✅ HP 라벨 업데이트
  ✅ 피격 표시 (색상 변경)
  ✅ _die() 사망 처리
```

### ❌ 부족한 부분
```
player.gd:
  ❌ GameManager 접근 없음
  ❌ 플레이어 공격력이 상수값 (ATTACK_DAMAGE = 10)
  ❌ take_damage() 함수 없음 (플레이어가 피해를 받을 수 없음)

enemy.gd:
  ❌ GameManager 회피율 미적용
  ❌ GameManager 방어력 미적용
  ❌ 피해 계산이 단순함 (damage - defense 안 함)
  ❌ 경험치 보상 없음
```

---

## 🎯 STEP 1 작업 목표

### 목표 1: 공격 시스템 완성
**플레이어 공격 → 몬스터 데미지 계산 (GameManager 연동)**

```
현재 흐름:
  player.gd → _do_attack()
          → attack_area.monitoring = true
          → _on_attack_area_body_entered() 콜백
          → enemy.take_damage(ATTACK_DAMAGE) ← 상수값

목표 흐름:
  player.gd → _do_attack()
          → attack_area.monitoring = true
          → _on_attack_area_body_entered() 콜백
          → damage = GameManager.attack (능력치 기반)
          → enemy.take_damage(damage)
          → 회피율, 방어력 계산 적용
```

### 목표 2: 피해 받기 시스템 추가
**플레이어가 몬스터 공격을 받을 수 있도록 구현**

```
추가될 기능:
  1. player.gd에 take_damage() 함수 추가
  2. GameManager의 회피율, 방어력 적용
  3. HP 감소 처리
```

---

## 📝 구체적인 작업 내용

### 작업 1: player.gd 수정

#### 1-1. GameManager 참조 추가

**현재 코드** (26~31줄):
```gdscript
@onready var attack_area = $AttackArea
@onready var sprite = $Sprite2D
```

**변경 후**:
```gdscript
@onready var attack_area = $AttackArea
@onready var sprite = $Sprite2D
@onready var game_manager = GameManager  # ← 추가

# ─────────────────────────────
# 플레이어 상태
# ─────────────────────────────
var is_dead = false
var current_hp = 0  # 게임 시작 시 초기화
```

---

#### 1-2. _ready() 함수 수정 (초기화 추가)

**현재 코드** (34~37줄):
```gdscript
func _ready() -> void:
	# 공격 범위 초기 비활성화
	attack_area.monitoring = false
```

**변경 후**:
```gdscript
func _ready() -> void:
	# 공격 범위 초기 비활성화
	attack_area.monitoring = false
	
	# AttackArea 신호 연결
	attack_area.body_entered.connect(_on_attack_area_body_entered)
	
	# 플레이어 HP 초기화
	current_hp = game_manager.hp
	print("플레이어 초기 HP: ", current_hp, " / ", game_manager.max_hp)
```

---

#### 1-3. _do_attack() 함수 수정 (GameManager 연동)

**현재 코드** (95~105줄):
```gdscript
func _do_attack() -> void:
	can_attack = false
	is_attacking = true
	attack_area.monitoring = true

	# 공격 방향에 따라 AttackArea 위치 조정
	var offset = 60 if is_facing_right else -60
	attack_area.position.x = offset

	print("공격! 데미지: ", ATTACK_DAMAGE)
```

**변경 후**:
```gdscript
func _do_attack() -> void:
	can_attack = false
	is_attacking = true
	attack_area.monitoring = true

	# 공격 방향에 따라 AttackArea 위치 조정
	var offset = 60 if is_facing_right else -60
	attack_area.position.x = offset

	# GameManager 공격력 사용
	var damage = game_manager.attack
	print("공격! 데미지: ", damage, " (공격력: ", game_manager.attack, ")")
```

---

#### 1-4. take_damage() 함수 추가 (새로 작성)

**위치**: `_flip()` 함수 아래에 추가

```gdscript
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
	print("플레이어 사망!")
	# 게임 오버 처리는 나중에 구현
	# get_tree().reload_current_scene()
```

---

### 작업 2: enemy.gd 수정

#### 2-1. GameManager 참조 추가

**현재 코드** (10~16줄):
```gdscript
@onready var label = $Label
@onready var sprite = $Sprite2D
```

**변경 후**:
```gdscript
@onready var label = $Label
@onready var sprite = $Sprite2D
@onready var game_manager = GameManager  # ← 추가

# ─────────────────────────────
# 추적 관련
# ─────────────────────────────
var player_ref = null
```

---

#### 2-2. take_damage() 함수 수정 (GameManager 회피율 적용)

**현재 코드** (27~40줄):
```gdscript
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
```

**변경 후**:
```gdscript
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
	
	# GameManager 플레이어 경험치 처리는 _die()에서
	
	print("[몬스터] 피해: ", final_dmg, " | HP: ", hp, "/", max_hp)
	_update_hp_label()

	# 피격 시 빨간색으로 잠깐 변경
	sprite.modulate = Color.RED
	await get_tree().create_timer(0.15).timeout
	sprite.modulate = Color.WHITE

	if hp <= 0:
		_die()
```

---

#### 2-3. _die() 함수 수정 (경험치 처리 추가)

**현재 코드** (57~59줄):
```gdscript
func _die() -> void:
	print("몬스터 사망!")
	queue_free()  # 씬에서 제거
```

**변경 후**:
```gdscript
func _die() -> void:
	print("몬스터 사망!")
	
	# GameManager에 경험치 보상 (임시값: 25)
	game_manager.gain_exp(25)
	
	queue_free()  # 씬에서 제거
```

---

## 🔍 변경 요약

### player.gd 변경사항
| 항목 | 변경 전 | 변경 후 |
|------|--------|--------|
| GameManager 참조 | ❌ 없음 | ✅ @onready var game_manager |
| 공격력 | 상수 (10) | GameManager.attack |
| 회피 처리 | ❌ 없음 | ✅ GameManager 회피율 적용 |
| take_damage() | ❌ 없음 | ✅ 플레이어 피해 함수 추가 |
| HP 초기화 | ❌ 없음 | ✅ _ready()에서 초기화 |

### enemy.gd 변경사항
| 항목 | 변경 전 | 변경 후 |
|------|--------|--------|
| GameManager 참조 | ❌ 없음 | ✅ @onready var game_manager |
| 피해 계산 | hp -= damage | ✅ GameManager 회피율 + 방어력 적용 |
| 방어력 적용 | ❌ 없음 | ✅ max(1, damage - defense) |
| 경험치 처리 | ❌ 없음 | ✅ _die()에서 GameManager.gain_exp() |

---

## ✅ 검증 체크리스트

### 구현 후 확인사항
- [ ] 플레이어 공격 시 damage = GameManager.attack 출력
- [ ] 몬스터 피해 계산에 회피율 적용됨
- [ ] 몬스터 사망 시 경험치 획득 메시지 출력
- [ ] 플레이어 피해 받기 가능 (나중에 몬스터 공격 추가 후 테스트)
- [ ] 플레이어 HP 라벨 추가 필요 (STEP 4에서 HUD로 처리)

### 게임 플레이 테스트
1. 플레이어 공격 → 몬스터 HP 감소 확인
2. 몬스터 사망 → "경험치 획득" 메시지 확인
3. 경험치 누적 → 레벨업 조건 확인
4. 레벨업 → 스탯 증가 확인

---

## 💻 구현 순서

```
1. player.gd 수정
   ├─ GameManager 참조 추가
   ├─ _ready()에 초기화 코드 추가
   ├─ _do_attack() 수정 (GameManager.attack 사용)
   └─ take_damage() 함수 추가

2. enemy.gd 수정
   ├─ GameManager 참조 추가
   ├─ take_damage() 수정 (회피율 + 방어력 적용)
   └─ _die() 수정 (경험치 처리)

3. Godot 에디터 확인
   ├─ 플레이어 씬이 정상 로드되는지 확인
   ├─ 몬스터 공격 시 데미지 계산 확인
   └─ 콘솔 로그에서 메시지 확인
```

---

## 📌 예상 결과

### 구현 후 게임 흐름
```
1. 플레이어 X키 입력 → _do_attack() 호출
2. damage = GameManager.attack (기본 10) 
3. 공격 범위에 몬스터가 있으면 take_damage(10) 호출
4. 몬스터 take_damage():
   - 회피 판정: rand < evasion (3%)
   - 데미지 계산: max(1, 10 - 방어력)
   - HP 감소
5. 몬스터 HP <= 0 → _die()
   - GameManager.gain_exp(25) 호출
   - 플레이어 경험치 +25
   - 몬스터 제거

결과: 플레이어가 공격으로 몬스터를 처치하고 경험치 획득!
```

---

## ⏰ 예상 작업 시간

- **파일 수정**: 20~30분 (2개 파일)
- **Godot 테스트**: 10~20분
- **디버깅**: 10~20분

**총 예상 시간**: 40분~1시간

---

**상태**: 작업 계획서 완성, 구현 준비 완료  
**다음 단계**: 위 계획에 따라 코드 수정 진행
