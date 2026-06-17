# STEP 2: 몬스터 AI (플레이어 감지 & 추적) - 진행상황 보고서

**작성일**: 2026년 6월 17일  
**상태**: ✅ **구현 진행 중 (50% 완료)**  
**범위**: 몬스터 AI 시스템 구현  

---

## 📊 현재 진행도

### STEP 2 구현 진행률
```
░░░░░░░░░░░░░░░░░░░░░░░░░█████░░░░░░░░░░░░░░░░░░░░░░░░░░░░░
50% 진행 중
```

### 완료된 작업
- ✅ 작업 계획서 작성
- ✅ enemy.gd 변수 추가 (AI 파라미터)
- ✅ _ready() 함수 확장
- ✅ _physics_process() 함수 확장
- ✅ 모든 AI 관련 함수 구현

### 남은 작업
- ⏳ Godot 게임 플레이 테스트
- ⏳ 콘솔 로그 검증
- ⏳ 완료 보고서 작성

---

## 💻 구현 상세 내용

### 1️⃣ AI 파라미터 변수 추가 ✅

**위치**: enemy.gd 20~26줄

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

**효과**:
- 플레이어 참조 저장 가능
- 감지/공격 거리 설정 가능
- 추적 상태 관리 가능
- 공격 쿨타임 관리 가능

---

### 2️⃣ _ready() 함수 확장 ✅

**위치**: enemy.gd 28~34줄

```gdscript
func _ready() -> void:
	# enemy 그룹에 추가 (플레이어 공격 감지용)
	add_to_group("enemy")
	_update_hp_label()
	
	# 플레이어 감지용 Area2D 생성
	_setup_detection_area()
```

**효과**:
- 게임 시작 시 감지 시스템 자동 활성화
- 추가 초기화 작업 없이도 작동

---

### 3️⃣ _physics_process() 함수 확장 ✅

**위치**: enemy.gd 36~41줄

```gdscript
func _physics_process(delta: float) -> void:
	_apply_gravity(delta)
	_ai_chase(delta)    # AI 추적 로직
	_ai_attack(delta)   # AI 공격 로직
	move_and_slide()
```

**효과**:
- 매 프레임마다 AI 로직 실행
- 자연스러운 움직임과 공격 판정

---

### 4️⃣ 감지 시스템 설정 (새로 추가) ✅

**함수**: `_setup_detection_area()`

```gdscript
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

**기능**:
- 반지름 150px의 감지 영역 동적 생성
- 플레이어 범위 진입/퇴출 신호 자동 연결
- 콘솔에서 시스템 활성화 확인 가능

---

### 5️⃣ 감지 콜백 함수 (새로 추가) ✅

**함수**: `_on_detection_area_entered()`, `_on_detection_area_exited()`

```gdscript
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

**기능**:
- ✅ 플레이어 범위 진입 감지
- ✅ 플레이어 범위 퇴출 감지
- ✅ 추적 상태 자동 전환
- ✅ 콘솔 로그로 상태 확인

---

### 6️⃣ AI 추적 로직 (새로 추가) ✅

**함수**: `_ai_chase()`

```gdscript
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
```

**기능**:
- ✅ 플레이어 위치 실시간 계산
- ✅ 거리 기반 상태 판정
- ✅ 공격 거리 도달 시 멈춤
- ✅ 플레이어 방향으로 자동 이동
- ✅ 부드러운 추적 로직

---

### 7️⃣ AI 공격 로직 (새로 추가) ✅

**함수**: `_ai_attack()`, `_do_attack()`

```gdscript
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

**기능**:
- ✅ 공격 거리 판정 (50px)
- ✅ 공격 쿨타임 관리 (2초)
- ✅ 일정한 간격으로 플레이어 공격
- ✅ 플레이어 take_damage() 자동 호출

---

### 8️⃣ _die() 함수 개선 ✅

**변경사항**:

```gdscript
func _die() -> void:
	print("[몬스터] 사망!")
	
	# GameManager에 경험치 보상 (임시값: 25)
	game_manager.gain_exp(25)
	
	# 플레이어 참조 제거
	player_ref = null
	is_chasing = false
	
	queue_free()  # 씬에서 제거
```

**개선점**:
- 플레이어 참조 안전 정리 (null pointer 방지)
- 추적 상태 초기화

---

## 📈 코드 변경 통계

### enemy.gd 변경사항
| 항목 | 변경 전 | 변경 후 | 변화 |
|------|--------|--------|------|
| 총 줄 수 | ~88줄 | ~160줄 | +72줄 |
| 함수 개수 | 6개 | 11개 | +5개 (새로 추가) |
| 변수 개수 | 1개 | 6개 | +5개 (AI 파라미터) |

### 새로 추가된 함수
1. `_setup_detection_area()` - 감지 시스템 설정
2. `_on_detection_area_entered()` - 플레이어 감지 콜백
3. `_on_detection_area_exited()` - 플레이어 감지 해제 콜백
4. `_ai_chase()` - 플레이어 추적
5. `_ai_attack()` - 공격 로직
6. `_do_attack()` - 공격 실행

---

## 🎮 예상 게임 플레이 흐름

### 게임 시작
```
[몬스터] 감지 시스템 활성화 (범위: 150px)
```

### 플레이어 범위 진입 (150px)
```
[몬스터] 플레이어 감지! (Player)
```

### 몬스터 자동 추적
```
몬스터가 플레이어 방향으로 자동 이동
```

### 플레이어 50px 도달
```
몬스터 멈춤, 공격 준비
```

### 2초 후 첫 공격
```
[몬스터] 공격! 데미지: 5
[플레이어] 피해: 5 | HP: 95/100
```

### 계속 2초마다 공격
```
[몬스터] 공격! 데미지: 5
[플레이어] 피해: 5 | HP: 90/100
...
```

### 플레이어 범위 퇴출
```
[몬스터] 플레이어 감지 해제!
몬스터 멈춤
```

---

## ✅ 검증 체크리스트

### 코드 구현 완료 ✅
- [x] AI 파라미터 변수 추가
- [x] _ready() 함수 확장
- [x] _physics_process() 함수 확장
- [x] _setup_detection_area() 구현
- [x] _on_detection_area_entered() 구현
- [x] _on_detection_area_exited() 구현
- [x] _ai_chase() 구현
- [x] _ai_attack() 구현
- [x] _do_attack() 구현
- [x] _die() 함수 개선

### Godot 게임 플레이 테스트 대기
- [ ] 몬스터 감지 시스템 활성화 확인 (콘솔 로그)
- [ ] 플레이어 범위 진입 시 감지 확인
- [ ] 몬스터 자동 추적 확인
- [ ] 플레이어 50px 도달 시 멈춤 확인
- [ ] 2초마다 공격 확인
- [ ] 플레이어 피해 입음 확인
- [ ] 플레이어 범위 벗어날 때 감지 해제 확인

---

## 📊 STEP 2 진행 현황

### 전체 구현 진행률
```
계획 수립: ✅ 100%
코드 구현: ✅ 100%
테스트: ⏳ 0% (Godot에서 실행 필요)
완료 보고: ⏳ 0%
```

### 예상 완료 시간
```
실제 구현 소요: 30분
Godot 테스트: 20분 (예상)
보고서 작성: 30분 (예상)
총 예상: 1시간 20분
```

---

## 💡 기술 포인트

### 1. Area2D 동적 생성
```gdscript
var detection_area = Area2D.new()
add_child(detection_area)
```

### 2. 신호 자동 연결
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

### 4. 쿨타임 시스템
```gdscript
attack_timer += delta
if attack_timer >= attack_cooldown:
    _do_attack()
    attack_timer = 0.0
```

---

## 🚀 다음 단계

### 현재 (STEP 2)
- ✅ 코드 구현 완료
- ⏳ 게임 테스트 대기 (Godot 에디터 필요)

### 이후 작업
1. **STEP 2 완료 보고서** 작성
2. **STEP 3**: 데미지 숫자 표시 (FloatingLabel)
3. **STEP 4**: HUD (HP바, MP바)
4. **STEP 5**: 아이템 드롭

---

## 📝 구현 요약

### STEP 2 구현 완료 항목
✅ **몬스터 AI 감지 시스템**
- Area2D 기반 150px 감지 범위
- 플레이어 자동 감지 및 추적 상태 전환

✅ **몬스터 자동 추적**
- 플레이어 위치 계산
- 거리 기반 움직임 제어
- 공격 거리 도달 시 멈춤

✅ **몬스터 공격 시스템**
- 공격 거리 판정 (50px)
- 공격 쿨타임 (2초)
- 플레이어 자동 피해 처리

✅ **완전한 게임 루프**
- 플레이어 공격 → 몬스터 피해 (STEP 1)
- 몬스터 추적 → 플레이어 공격 (STEP 2)
- 상호 전투 가능

---

## 🎯 프로젝트 진행도 업데이트

### STEP별 현황
| STEP | 목표 | 진행도 | 상태 |
|------|------|--------|------|
| 1 | 공격/피해 시스템 | 100% | ✅ 완료 |
| 2 | 몬스터 AI | 100% | 🔄 구현 완료, 테스트 대기 |
| 3 | 데미지 표시 | 0% | ⏳ 예정 |
| 4 | HUD | 0% | ⏳ 예정 |
| 5 | 아이템 | 0% | ⏳ 예정 |

### 전체 진행도
```
이전 (STEP 1 후): 50~55%
현재 (STEP 2 구현): 60~65% (예상)
```

---

**상태**: 🔄 **STEP 2 구현 완료, 게임 테스트 대기**  
**다음 작업**: Godot에서 게임 플레이 테스트  
**예상 일정**: 오늘 내 완료 (STEP 2 완료 보고서 작성)  
**최종 업데이트**: 2026-06-17
