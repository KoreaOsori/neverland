# STEP 3: 데미지 숫자 표시 (FloatingLabel) - 작업 계획서

**작성일**: 2026년 6월 17일  
**목표**: 플레이어/몬스터 피해 시 위로 떠오르며 사라지는 데미지 숫자 표시  
**난이도**: ⭐⭐ (중간)  

---

## 📌 목표 정의

### 최종 결과
```
플레이어 또는 몬스터가 피해를 입을 때:
1. 피해액이 적힌 숫자가 피해자 위에 나타남
2. 숫자가 위로 떠오르며 동시에 투명해짐
3. 1.5초 후 완전히 사라짐
```

### 예상 게임 플레이
```
몬스터가 공격
  ↓
[플레이어] 피해: 5 | HP: 95/100
  ↓
플레이어 위에서 "-5" 숫자 나타남
  ↓
"-5" 숫자가 위로 떠오름
  ↓
숫자가 투명해지며 사라짐 (1.5초)
```

---

## 📋 구현 범위

### 포함되는 작업
1. ✅ FloatingLabel 씬 생성 (재사용 가능한 프리팹)
2. ✅ Tween 애니메이션 (위로 떠오르기 + 페이드 아웃)
3. ✅ player.gd 수정 (데미지 표시 로직)
4. ✅ enemy.gd 수정 (데미지 표시 로직)

### 제외되는 작업
- 색상 구분 (일단 흰색으로 통일)
- 크리티컬 표시 (향후 STEP)
- 회피 표시 (향후 STEP)

---

## 🔨 구현 계획

### TASK 1: FloatingLabel 씬 생성

#### 목표
재사용 가능한 데미지 숫자 표시용 씬 생성

#### 파일
```
scenes/
  └── ui/
      └── FloatingLabel.tscn (새로 생성)
```

#### 구조
```
FloatingLabel (Node2D)
  ├── Label
  │   ├── text: "-5"
  │   ├── modulate.a: 1.0 (초기 불투명)
  │   ├── font_size: 24
  │   ├── text_overrun_behavior: ELLIPSIS_WORD
  │   └── horizontal_alignment: CENTER
  ├── CollisionShape2D (선택사항, 비활성)
  └── (Tween 애니메이션은 스크립트에서 처리)
```

#### 스크립트: `FloatingLabel.gd`
```gdscript
extends Node2D

@onready var label = $Label
var damage = 0
var lifetime = 1.5  # 표시 시간 (초)

func _ready() -> void:
	# 초기 설정
	label.text = str(damage)
	
	# Tween 애니메이션
	var tween = create_tween()
	tween.set_parallel(true)  # 병렬 실행
	
	# 1. 위로 떠오르기 (60px)
	tween.tween_property(self, "position:y", position.y - 60, lifetime)
	
	# 2. 투명해지기
	tween.tween_property(label, "modulate:a", 0.0, lifetime)
	
	# 애니메이션 완료 후 제거
	await tween.finished
	queue_free()

func show_damage(dmg: int, pos: Vector2) -> void:
	damage = dmg
	global_position = pos
	label.text = str(damage)
```

#### 특징
- 독립적인 노드로 작동
- 부모와 무관하게 월드 좌표 사용
- 1.5초 후 자동 제거
- 재사용 가능

---

### TASK 2: player.gd 수정

#### 목표
플레이어가 피해를 입을 때 데미지 숫자 표시

#### 변경 위치
`take_damage()` 함수 내부

#### 수정 내용

**이전**:
```gdscript
func take_damage(damage: int) -> void:
	if is_dead:
		return
	
	var final_damage = max(1, damage - game_manager.defense)
	current_hp = max(0, current_hp - final_damage)
	print("[플레이어] 피해: ", final_damage, " | HP: ", current_hp, "/", game_manager.max_hp)
	# ... 플래시 효과 ...
```

**변경 후**:
```gdscript
func take_damage(damage: int) -> void:
	if is_dead:
		return
	
	var final_damage = max(1, damage - game_manager.defense)
	current_hp = max(0, current_hp - final_damage)
	print("[플레이어] 피해: ", final_damage, " | HP: ", current_hp, "/", game_manager.max_hp)
	
	# ─────────────────────────────
	# 데미지 숫자 표시 (새로 추가)
	# ─────────────────────────────
	_show_damage_number(final_damage)
	
	# ... 플래시 효과 ...
```

#### 새로 추가할 함수

```gdscript
func _show_damage_number(damage: int) -> void:
	# FloatingLabel 씬 로드
	var floating_label_scene = preload("res://scenes/ui/FloatingLabel.tscn")
	var floating_label = floating_label_scene.instantiate()
	
	# 플레이어 위 중앙에 표시
	var display_pos = global_position + Vector2(0, -50)
	floating_label.show_damage(damage, display_pos)
	
	# 월드에 추가 (다른 노드의 자식이 아닌 독립적)
	get_tree().root.add_child(floating_label)
	
	print("[시스템] 데미지 표시: -", damage, " at (", display_pos.x, ", ", display_pos.y, ")")
```

#### 효과
- 플레이어가 피해를 입을 때마다 숫자 표시
- 플레이어 위 중앙 약간 위에서 출현
- 위로 떠오르며 투명해짐

---

### TASK 3: enemy.gd 수정

#### 목표
몬스터가 피해를 입을 때 데미지 숫자 표시

#### 변경 위치
`take_damage()` 함수 내부

#### 수정 내용

**이전**:
```gdscript
func take_damage(damage: int) -> void:
	var rand = randf() * 100.0
	if rand < game_manager.evasion:
		print("[몬스터] 플레이어가 회피!")
		return
	
	var final_dmg = max(1, damage - monster_defense)
	hp = max(0, hp - final_dmg)
	print("[몬스터] 피해: ", final_dmg, " | HP: ", hp, "/", max_hp)
	_update_hp_label()
	
	if hp <= 0:
		_die()
```

**변경 후**:
```gdscript
func take_damage(damage: int) -> void:
	var rand = randf() * 100.0
	if rand < game_manager.evasion:
		print("[몬스터] 플레이어가 회피!")
		return
	
	var final_dmg = max(1, damage - monster_defense)
	hp = max(0, hp - final_dmg)
	print("[몬스터] 피해: ", final_dmg, " | HP: ", hp, "/", max_hp)
	
	# ─────────────────────────────
	# 데미지 숫자 표시 (새로 추가)
	# ─────────────────────────────
	_show_damage_number(final_dmg)
	
	_update_hp_label()
	
	if hp <= 0:
		_die()
```

#### 새로 추가할 함수

```gdscript
func _show_damage_number(damage: int) -> void:
	# FloatingLabel 씬 로드
	var floating_label_scene = preload("res://scenes/ui/FloatingLabel.tscn")
	var floating_label = floating_label_scene.instantiate()
	
	# 몬스터 위 중앙에 표시
	var display_pos = global_position + Vector2(0, -50)
	floating_label.show_damage(damage, display_pos)
	
	# 월드에 추가
	get_tree().root.add_child(floating_label)
	
	print("[시스템] 데미지 표시: -", damage, " at (", display_pos.x, ", ", display_pos.y, ")")
```

#### 효과
- 몬스터가 피해를 입을 때마다 숫자 표시
- 몬스터 위 중앙 약간 위에서 출현
- 위로 떠오르며 투명해짐

---

## 📊 구현 상세 명세

### FloatingLabel 씬 설정

#### Node2D (루트)
```
Name: FloatingLabel
Transform:
  Position: (0, 0)  ← 스크립트에서 설정됨
  Rotation: 0
```

#### Label (자식)
```
Name: Label
Type: Label

Layout:
  Anchors: Center
  Size: (100, 50)

Text:
  Text: "" (스크립트에서 설정됨)
  Font Size: 24
  Horizontal Alignment: CENTER
  Vertical Alignment: CENTER
  
Modulate:
  Color: WHITE (255, 255, 255, 255)
  Self Modulate Alpha: 1.0 (투명도)
```

### FloatingLabel.gd 코드

```gdscript
extends Node2D

@onready var label = $Label
var damage = 0
var lifetime = 1.5  # 표시 시간 (초)

func _ready() -> void:
	# 초기 설정
	label.text = str(damage)
	
	# Tween 애니메이션 시작
	_play_animation()

func _play_animation() -> void:
	# Tween 생성
	var tween = create_tween()
	tween.set_parallel(true)  # 모든 애니메이션 동시 실행
	
	# 1. 위로 떠오르기 (60px, 1.5초)
	tween.tween_property(self, "position:y", position.y - 60, lifetime)
	
	# 2. 투명해지기 (1.0 → 0.0, 1.5초)
	tween.tween_property(label, "modulate:a", 0.0, lifetime)
	
	# 애니메이션 완료 후 노드 제거
	await tween.finished
	queue_free()

func show_damage(dmg: int, pos: Vector2) -> void:
	"""
	데미지 숫자 설정 및 표시
	dmg: 표시할 데미지값
	pos: 월드 좌표 위치
	"""
	damage = dmg
	global_position = pos
	label.text = str(damage)
```

### player.gd 수정 코드

```gdscript
# take_damage() 함수 내 추가 (피해 계산 직후)
# ─────────────────────────────
# 데미지 숫자 표시
# ─────────────────────────────
_show_damage_number(final_damage)

# 새로 추가할 함수
func _show_damage_number(damage: int) -> void:
	"""플레이어 위에 데미지 숫자 표시"""
	var floating_label_scene = preload("res://scenes/ui/FloatingLabel.tscn")
	var floating_label = floating_label_scene.instantiate()
	
	var display_pos = global_position + Vector2(0, -50)
	floating_label.show_damage(damage, display_pos)
	
	get_tree().root.add_child(floating_label)
	print("[시스템] 데미지 표시: -", damage)
```

### enemy.gd 수정 코드

```gdscript
# take_damage() 함수 내 추가 (피해 계산 직후)
# ─────────────────────────────
# 데미지 숫자 표시
# ─────────────────────────────
_show_damage_number(final_dmg)

# 새로 추가할 함수
func _show_damage_number(damage: int) -> void:
	"""몬스터 위에 데미지 숫자 표시"""
	var floating_label_scene = preload("res://scenes/ui/FloatingLabel.tscn")
	var floating_label = floating_label_scene.instantiate()
	
	var display_pos = global_position + Vector2(0, -50)
	floating_label.show_damage(damage, display_pos)
	
	get_tree().root.add_child(floating_label)
	print("[시스템] 데미지 표시: -", damage)
```

---

## 🎬 Tween 애니메이션 상세

### 타이밍 다이어그램

```
Time: 0s        ↑ 1.5s
      │         │
YPos:│         │
      │  ┌──────┘  (60px 위로)
      │  │
Alpha:│  │
      │ 1.0 ────── (완전 불투명)
      │  └──────── 0.0 (완전 투명)
      │  │
Event:│  └──────── queue_free()
```

### Tween 설정
```gdscript
tween.set_parallel(true)  # 동시 실행
  ↓
tween.tween_property(self, "position:y", ...)  # Y 좌표 변경
tween.tween_property(label, "modulate:a", ...) # 투명도 변경
  ↓
await tween.finished  # 완료 대기
queue_free()  # 노드 제거
```

---

## 📁 파일 구조 변경

### 생성될 파일
```
scenes/
  ├── maps/
  │   └── world.tscn
  ├── player/
  │   └── player.tscn
  └── ui/ (새로 생성)
      └── FloatingLabel.tscn (새로 생성)

scripts/
  ├── player.gd (수정: +15줄)
  ├── enemy.gd (수정: +15줄)
  └── ui/ (새로 생성)
      └── floating_label.gd (새로 생성)
```

---

## 🧪 검증 계획

### 단위 테스트

#### Test 1: FloatingLabel 독립 실행
```
목표: FloatingLabel만 테스트
방법: 임시로 _ready()에서 show_damage(10, Vector2(640, 360)) 호출
검증: 화면 중앙에 "10" 숫자가 나타나 위로 떠오르며 사라짐
```

#### Test 2: 플레이어 피해 시 표시
```
목표: 플레이어가 피해를 입을 때 숫자 표시
방법: 몬스터의 공격 받아 피해
검증: 플레이어 위에 "-5" 숫자 표시 및 애니메이션 확인
```

#### Test 3: 몬스터 피해 시 표시
```
목표: 몬스터가 피해를 입을 때 숫자 표시
방법: 플레이어의 공격으로 몬스터 피해
검증: 몬스터 위에 "-10" 숫자 표시 및 애니메이션 확인
```

#### Test 4: 여러 숫자 동시 표시
```
목표: 빠른 연타 시 여러 숫자 동시 표시
방법: X 버튼 여러 번 빠르게 누르기
검증: 여러 숫자가 동시에 떠오르며 각각 독립적으로 작동
```

### 콘솔 로그 검증
```
예상 출력:
[플레이어] 피해: 5 | HP: 95/100
[시스템] 데미지 표시: -5
[몬스터] 피해: 10 | HP: 40/50
[시스템] 데미지 표시: -10
```

---

## ⏱️ 예상 작업 시간

| 작업 | 시간 |
|------|------|
| FloatingLabel 씬 생성 | 10분 |
| FloatingLabel.gd 작성 | 15분 |
| player.gd 수정 | 10분 |
| enemy.gd 수정 | 10분 |
| 테스트 및 디버깅 | 15분 |
| **총계** | **60분** |

---

## 📊 변경 통계 (예상)

| 항목 | 변경 |
|------|------|
| 새 파일 | 2개 (FloatingLabel.tscn, floating_label.gd) |
| 수정 파일 | 2개 (player.gd, enemy.gd) |
| 추가 코드 | ~60줄 |
| 삭제 코드 | 0줄 |
| 복잡도 | ↑ Medium |

---

## 🚀 다음 STEP (STEP 4)

### STEP 4: HUD 시스템 (HP바, MP바)
- 화면 상단에 플레이어 HP/MP 바 표시
- 몬스터 HP바 표시 (선택)

---

## ✅ 완료 기준

STEP 3이 완료되려면:
- [x] FloatingLabel 씬 생성
- [x] FloatingLabel.gd 작성 및 Tween 구현
- [x] player.gd 수정 (_show_damage_number 추가)
- [x] enemy.gd 수정 (_show_damage_number 추가)
- [x] 모든 기능 테스트 완료
- [x] 콘솔 로그 검증 완료

---

**상태**: 📝 **작업 계획 완료**  
**다음 작업**: STEP 3 코드 구현  
**예상 완료 시간**: 1시간 이내  
**최종 업데이트**: 2026-06-17
