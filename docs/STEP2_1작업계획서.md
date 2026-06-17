# STEP 2: 몬스터 AI (플레이어 감지 & 추적) - 작업 계획서

**작성일**: 2026년 6월 17일  
**범위**: 몬스터 자동 감지, 추적, 공격 시스템 구현  
**목표**: 몬스터가 플레이어를 자동으로 추적하고 공격  

---

## 📊 현재 상태 분석

### ✅ STEP 1에서 구현된 부분
```
enemy.gd (현재 상태):
  ✅ 기본 스탯 (max_hp=50, attack_damage=5, move_speed=60)
  ✅ 중력 시스템 (_apply_gravity)
  ✅ 피격 처리 (take_damage with 회피율, 방어력)
  ✅ 경험치 보상 (_die)
  ✅ 노드 참조 준비 (player_ref 변수는 있으나 사용 안 함)
```

### ❌ STEP 2에서 구현할 부분
```
enemy.gd (부족한 부분):
  ❌ 플레이어 감지 시스템 (Area2D)
  ❌ 플레이어 자동 추적 로직
  ❌ 몬스터 공격 시스템
  ❌ 공격 쿨타임 관리
  ❌ 상태 변수 (is_chasing, attack_timer 등)
```

---

## 🎯 STEP 2 작업 목표

### 목표 1: 플레이어 감지 시스템 구현
**몬스터가 플레이어를 150px 범위에서 자동으로 감지**

```
구현 방법:
  1. _ready()에 DetectionArea (Area2D) 생성
  2. CollisionShape2D (CircleShape2D, 반지름 150) 추가
  3. 신호 연결: area_entered ↔ _on_detection_area_entered()
  4. 신호 연결: area_exited ↔ _on_detection_area_exited()
```

### 목표 2: 플레이어 자동 추적
**플레이어를 감지 후 자동으로 따라가기**

```
구현 방법:
  1. 플레이어 위치 계산 (player_ref.global_position.x)
  2. 거리 계산 (abs(player_pos - monster_pos))
  3. 공격 거리 (50px) 도달 시 멈춤
  4. 그 외에는 플레이어 방향으로 이동
```

### 목표 3: 몬스터 공격 시스템
**플레이어가 공격 거리 내에 있으면 공격**

```
구현 방법:
  1. 공격 거리 판정 (50px)
  2. 공격 쿨타임 (2초) 관리
  3. 쿨타임 만료 시 플레이어에게 damage 전달
  4. 플레이어 take_damage() 호출
```

---

## 📝 구체적인 작업 내용

### 작업 1: enemy.gd 변수 추가

#### 1-1. AI 파라미터 추가

**위치**: 추적 관련 섹션 (21~24줄)

**현재 코드**:
```gdscript
# ─────────────────────────────
# 추적 관련
# ─────────────────────────────
var player_ref = null
```

**변경 후**:
```gdscript
# ─────────────────────────────
# AI 파라미터
# ─────────────────────────────
var player_ref = null
var detection_range = 150.0    # 감지 거리
var attack_range = 50.0        # 공격 거리
var is_chasing = false         # 플레이어 추적 중인지 여부
var attack_cooldown = 2.0      # 공격 쿨타임 (초)
var attack_timer = 0.0         # 공격 쿨타임 카운터
```

---

### 작업 2: _ready() 함수 확장

#### 2-1. DetectionArea 생성

**위치**: _ready() 함수 (26~29줄)

**현재 코드**:
```gdscript
func _ready() -> void:
	# enemy 그룹에 추가 (플레이어 공격 감지용)
	add_to_group("enemy")
	_update_hp_label()
```

**변경 후**:
```gdscript
func _ready() -> void:
	# enemy 그룹에 추가 (플레이어 공격 감지용)
	add_to_group("enemy")
	_update_hp_label()
	
	# 플레이어 감지용 Area2D 생성
	_setup_detection_area()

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
```

---

### 작업 3: _physics_process() 함수 확장

#### 3-1. AI 로직 호출 추가

**위치**: _physics_process() 함수 (31~34줄)

**현재 코드**:
```gdscript
func _physics_process(delta: float) -> void:
	_apply_gravity(delta)
	move_and_slide()
```

**변경 후**:
```gdscript
func _physics_process(delta: float) -> void:
	_apply_gravity(delta)
	_ai_chase(delta)    # AI 추적 로직
	_ai_attack(delta)   # AI 공격 로직
	move_and_slide()
```

---

### 작업 4: 감지 콜백 함수 추가

#### 4-1. 플레이어 감지 시 콜백

**위치**: _update_hp_label() 함수 다음에 추가 (새로운 섹션)

```gdscript
# ─────────────────────────────
# AI 감지 시스템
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
```

---

### 작업 5: AI 추적 로직 함수 추가

#### 5-1. 플레이어 자동 추적

**위치**: _on_detection_area_exited() 다음에 추가 (새로운 섹션)

```gdscript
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
	
	# 디버그 로그 (옵션)
	# print("[몬스터] 추적 중... 거리: ", distance, "px")
```

---

### 작업 6: AI 공격 로직 함수 추가

#### 6-1. 몬스터 공격 시스템

**위치**: _ai_chase() 다음에 추가 (새로운 섹션)

```gdscript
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
```

---

## 🔍 변경 요약

### enemy.gd 변경사항
| 항목 | 변경 전 | 변경 후 |
|------|--------|--------|
| 변수 추가 | ❌ | ✅ AI 파라미터 (감지, 추적, 공격 관련) |
| _ready() | 기본 초기화만 | ✅ DetectionArea 생성 추가 |
| _physics_process() | 중력만 | ✅ _ai_chase(), _ai_attack() 호출 추가 |
| 감지 콜백 | ❌ 없음 | ✅ _on_detection_area_entered/exited() |
| 추적 로직 | ❌ 없음 | ✅ _ai_chase() 함수 추가 |
| 공격 로직 | ❌ 없음 | ✅ _ai_attack(), _do_attack() 추가 |

---

## 📋 코드 구조도

```
enemy.gd 구조
├── 변수 선언
│   ├── 기본 스탯
│   ├── 노드 참조
│   └── AI 파라미터 ← 새로 추가
├── _ready()
│   └── _setup_detection_area() ← 새로 추가
├── _physics_process()
│   ├── _apply_gravity()
│   ├── _ai_chase() ← 새로 추가
│   ├── _ai_attack() ← 새로 추가
│   └── move_and_slide()
├── _apply_gravity()
├── take_damage()
├── _update_hp_label()
├── _die()
├── _setup_detection_area() ← 새로 추가
├── _on_detection_area_entered() ← 새로 추가
├── _on_detection_area_exited() ← 새로 추가
├── _ai_chase() ← 새로 추가
├── _ai_attack() ← 새로 추가
└── _do_attack() ← 새로 추가
```

---

## ✅ 검증 체크리스트

### 구현 후 확인사항
- [ ] 몬스터가 플레이어 150px 이내에서 감지
- [ ] 감지 후 "[몬스터] 플레이어 감지!" 메시지 출력
- [ ] 몬스터가 플레이어 방향으로 이동 시작
- [ ] 플레이어 50px 이내에 도달 시 몬스터 멈춤
- [ ] 2초마다 공격 시도 ("[몬스터] 공격!" 메시지)
- [ ] 플레이어가 범위 밖으로 나가면 감지 해제
- [ ] 플레이어 take_damage() 호출됨 (console에서 "[플레이어] 피해" 메시지)

### 게임 플레이 테스트
1. 게임 시작 후 플레이어 가까이 이동
2. 몬스터가 자동으로 따라오는지 확인
3. 플레이어가 몬스터에게 공격받는지 확인
4. 플레이어가 회피 또는 피해 입는지 확인
5. 플레이어가 몬스터를 처치한 후 경험치 획득 확인

---

## 💻 구현 순서

```
1. 변수 추가
   └─ AI 파라미터 (detection_range, attack_range 등)

2. _ready() 확장
   └─ _setup_detection_area() 함수 구현 및 호출

3. _physics_process() 확장
   └─ _ai_chase(), _ai_attack() 호출 추가

4. 감지 시스템
   ├─ _on_detection_area_entered() 구현
   └─ _on_detection_area_exited() 구현

5. AI 로직
   ├─ _ai_chase() 구현
   ├─ _ai_attack() 구현
   └─ _do_attack() 구현
```

---

## 📌 예상 결과

### 구현 후 게임 흐름
```
1. 게임 시작
   [몬스터] 감지 시스템 활성화 (범위: 150px)

2. 플레이어가 몬스터 150px 범위 진입
   [몬스터] 플레이어 감지! (Player)

3. 몬스터가 플레이어 쫓아감 (50px까지)
   몬스터 자동 이동 시작
   
4. 몬스터가 플레이어 50px 이내에 도달
   몬스터 멈춤, 공격 준비

5. 2초 후 첫 공격
   [몬스터] 공격! 데미지: 5
   [플레이어] 피해: 5 | HP: 95/100
   (또는 회피! 메시지)

6. 계속 2초마다 공격
   [몬스터] 공격! 데미지: 5
   [플레이어] 피해: 5 | HP: 90/100
   ...

7. 플레이어가 범위 벗어남
   [몬스터] 플레이어 감지 해제!
   몬스터 멈춤
```

---

## ⏰ 예상 작업 시간

- **변수 추가**: 5분
- **_ready() 함수 확장**: 15분
- **_physics_process() 수정**: 5분
- **감지 콜백 구현**: 15분
- **AI 로직 구현**: 20분
- **테스트 및 디버깅**: 20분

**총 예상 시간**: 1시간 20분 ~ 1시간 40분

---

## 💡 기술 포인트

### 1. Area2D 동적 생성
```gdscript
var detection_area = Area2D.new()
detection_area.add_child(collision)
```

### 2. 신호 연결 (Signal Connection)
```gdscript
detection_area.area_entered.connect(_on_detection_area_entered)
```

### 3. 거리 기반 상태 관리
```gdscript
if distance <= attack_range:  # 공격 거리
    # 멈춤
elif distance <= detection_range:  # 감지 범위
    # 추적
else:  # 범위 밖
    # 대기
```

---

**상태**: 작업 계획서 완성, 구현 준비 완료  
**다음 단계**: 위 계획에 따라 enemy.gd 수정 진행
