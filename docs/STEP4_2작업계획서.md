# STEP 4: HUD 시스템 (HP/MP 바) - 작업 계획서

**작성일**: 2026년 6월 17일  
**목표**: 화면 상단에 플레이어의 HP/MP 상태를 실시간 표시  
**난이도**: ⭐⭐ (중간)  

---

## 📌 목표 정의

### 최종 결과
```
화면 좌상단에:
┌─────────────────────────────┐
│ HP: [███████░░░░░] 95/100   │
│ MP: [██████░░░░░░] 30/50    │
│ LV: 1  EXP: [████░░░░] 0/100│
└─────────────────────────────┘

실시간 업데이트:
- HP가 변하면 바 길이 실시간 변경
- MP가 변하면 바 길이 실시간 변경
- 레벨 변하면 LV 업데이트
- EXP 업데이트
```

### 예상 게임 플레이
```
게임 시작
  ↓
HUD 표시 (초기값)
  ↓
플레이어 피해 입음
  ↓
HP 바 감소 (실시간)
  ↓
몬스터 사망
  ↓
경험치 획득
  ↓
EXP 바 증가 및 LV 업데이트
```

---

## 📋 구현 범위

### 포함되는 작업
1. ✅ HUD 씬 생성 (CanvasLayer 기반)
2. ✅ HP 바 UI 구현
3. ✅ MP 바 UI 구현
4. ✅ 레벨/경험치 표시
5. ✅ 실시간 업데이트 로직

### 제외되는 작업
- 이름 표시 (향후)
- 방어력/공격력 표시 (향후)
- 애니메이션 (향후)

---

## 🔨 구현 계획

### TASK 1: HUD 씬 생성

#### 목표
CanvasLayer 기반의 HUD 시스템 생성

#### 파일
```
scenes/
  └── hud/
      └── HUD.tscn (새로 생성)
```

#### 씬 구조
```
HUD (CanvasLayer)
├── HPContainer (VBoxContainer)
│   ├── HPLabel (Label): "HP"
│   └── HPBar (ProgressBar): 0~100
├── MPContainer (VBoxContainer)
│   ├── MPLabel (Label): "MP"
│   └── MPBar (ProgressBar): 0~50
└── LevelContainer (VBoxContainer)
    ├── LevelLabel (Label): "LV: 1"
    └── ExpBar (ProgressBar): 0~100
```

#### 스크립트: `HUD.gd`

```gdscript
extends CanvasLayer

@onready var hp_bar = $VBoxContainer/HPContainer/HPBar
@onready var mp_bar = $VBoxContainer/MPContainer/MPBar
@onready var exp_bar = $VBoxContainer/LevelContainer/ExpBar
@onready var level_label = $VBoxContainer/LevelContainer/LevelLabel

@onready var game_manager = GameManager

func _ready() -> void:
	# 초기값 설정
	_update_hp_bar()
	_update_mp_bar()
	_update_exp_bar()
	_update_level_label()
	
	# GameManager 신호 연결
	game_manager.hp_changed.connect(_update_hp_bar)
	game_manager.mp_changed.connect(_update_mp_bar)
	game_manager.level_changed.connect(_on_level_changed)

func _process(delta: float) -> void:
	# 매 프레임 업데이트 (옵션)
	pass

func _update_hp_bar() -> void:
	hp_bar.max_value = game_manager.max_hp
	hp_bar.value = game_manager.hp

func _update_mp_bar() -> void:
	mp_bar.max_value = game_manager.max_mp
	mp_bar.value = game_manager.mp

func _update_exp_bar() -> void:
	exp_bar.max_value = game_manager.exp_to_level
	exp_bar.value = game_manager.current_exp

func _update_level_label() -> void:
	level_label.text = "LV: " + str(game_manager.level)

func _on_level_changed() -> void:
	_update_level_label()
	_update_exp_bar()
```

#### 특징
- CanvasLayer로 항상 화면 위에 표시
- GameManager 신호 기반 업데이트
- 실시간 동기화

---

### TASK 2: GameManager 신호 추가

#### 목표
HUD와 GameManager 간 신호 통신 구현

#### 변경 위치
`autoload/game_manager.gd`

#### 수정 내용

**이전**:
```gdscript
extends Node
# ... 변수들 ...
func _ready():
	# ...
```

**변경 후**:
```gdscript
extends Node

# ─────────────────────────────
# 신호 정의 (UI 업데이트 용)
# ─────────────────────────────
signal hp_changed
signal mp_changed
signal level_changed

# ... 기타 변수들 ...

func _ready():
	# ...
```

#### 신호 발생 위치

**hp_changed 신호**:
```gdscript
func take_damage(damage: int) -> void:
	# ... 데미지 처리 ...
	hp = max(0, hp - actual_damage)
	hp_changed.emit()  # ← 신호 발생
```

**mp_changed 신호**:
```gdscript
func use_mp(amount: int) -> void:
	# ... MP 사용 ...
	mp = max(0, mp - amount)
	mp_changed.emit()  # ← 신호 발생
```

**level_changed 신호**:
```gdscript
func _level_up() -> void:
	# ... 레벨업 처리 ...
	level += 1
	level_changed.emit()  # ← 신호 발생
```

---

### TASK 3: player.gd 수정

#### 목표
플레이어 HP 변경 시 신호 발생

#### 변경 위치
`scripts/player.gd` - take_damage() 함수

#### 수정 내용

**이전**:
```gdscript
func take_damage(damage: int) -> void:
	# ... 피해 처리 ...
	game_manager.hp = current_hp
```

**변경 후**:
```gdscript
func take_damage(damage: int) -> void:
	# ... 피해 처리 ...
	game_manager.hp = current_hp
	game_manager.hp_changed.emit()  # ← 신호 발생
```

#### 효과
- 플레이어가 피해를 입을 때마다 신호 발생
- HUD가 실시간으로 HP 바 업데이트

---

### TASK 4: HUD 실시간 업데이트

#### 업데이트 트리거

1. **HP 바 업데이트**:
   - 플레이어가 피해를 입을 때 (take_damage)
   - 플레이어가 회복할 때 (향후)

2. **MP 바 업데이트**:
   - 스킬 사용 시 (향후)
   - MP 회복 시 (향후)

3. **EXP 바 업데이트**:
   - 경험치 획득 시 (게임매니저)
   - 레벨업 시 (초기화)

---

## 📊 구현 상세 명세

### HUD 씬 구조 상세

#### CanvasLayer (루트)
```
Layer: 1 (UI 레이어)
Offset: (0, 0)
```

#### VBoxContainer (메인 컨테이너)
```
Type: VBoxContainer
Position: (10, 10)
Size: (300, 150)
Theme Overrides:
  constants:
    separation: 10
```

#### HPContainer (HP 섹션)
```
Type: VBoxContainer
Type: HBoxContainer (대체)

내용:
  - Label: "HP: " (고정)
  - ProgressBar (HP 바)
  - Label: "95/100" (동적)
```

#### HPBar (진행률 바)
```
Type: ProgressBar
Min Value: 0
Max Value: 100 (게임매니저에서 동적 설정)
Value: 95 (게임매니저에서 동적 설정)
Theme Override:
  colors:
    fill: GREEN (정상)
    background: DARK_GRAY
```

#### MPBar (MP 바)
```
Type: ProgressBar
Min Value: 0
Max Value: 50 (게임매니저에서 동적 설정)
Value: 30 (게임매니저에서 동적 설정)
Theme Override:
  colors:
    fill: BLUE
    background: DARK_GRAY
```

#### ExpBar (경험치 바)
```
Type: ProgressBar
Min Value: 0
Max Value: 100 (경험치 필요량)
Value: 25 (현재 경험치)
Theme Override:
  colors:
    fill: YELLOW
    background: DARK_GRAY
```

---

## 🎨 UI 디자인

### 색상 팔레트

| 요소 | 색상 | RGB | 용도 |
|------|------|-----|------|
| HP 바 | GREEN | (0, 255, 0) | 생명력 |
| MP 바 | BLUE | (0, 0, 255) | 마나 |
| EXP 바 | YELLOW | (255, 255, 0) | 경험치 |
| 배경 | DARK_GRAY | (64, 64, 64) | 바 배경 |
| 텍스트 | WHITE | (255, 255, 255) | 레이블 |

### 레이아웃

```
┌─────────────────────────────────┐
│ HP: [███████░░░░░░░░░░] 95/100  │
│ MP: [██████░░░░░░░░░░░░] 30/50  │
│ LV: 1                            │
│ EXP: [████░░░░░░░░░░░░░░] 25/100│
└─────────────────────────────────┘
```

---

## 🔄 신호 및 업데이트 흐름

### HP 업데이트 흐름

```
플레이어가 피해 입음
    ↓
player.take_damage(damage)
    ↓
game_manager.hp -= damage
game_manager.hp_changed.emit()
    ↓
HUD._update_hp_bar()
    ↓
hp_bar.value = game_manager.hp
    ↓
ProgressBar 렌더링 (화면에 반영)
```

### 경험치/레벨 업데이트 흐름

```
몬스터 사망
    ↓
game_manager.gain_exp(25)
    ↓
current_exp += 25
    ↓
if current_exp >= exp_to_level:
    _level_up()
    level_changed.emit()
    ↓
HUD._on_level_changed()
    ↓
level_label 업데이트
exp_bar 리셋
```

---

## 📁 파일 구조 변경

### 생성될 파일
```
scenes/
  ├── hud/ (새로 생성)
  │   └── HUD.tscn (새로 생성)
  └── ...

scripts/
  ├── hud/ (새로 생성)
  │   └── hud.gd (새로 생성)
  └── ...
```

### 수정될 파일
```
autoload/
  └── game_manager.gd (신호 추가)

scripts/
  ├── player.gd (신호 발생 추가)
  └── enemy.gd (불변)
```

---

## 🧪 검증 계획

### 단위 테스트

#### Test 1: HUD 초기 표시
```
목표: 게임 시작 시 HUD 표시
방법: 게임 실행
검증: 
  - HP 바가 초기값 100으로 표시
  - MP 바가 초기값 50으로 표시
  - LV 1 표시
  - EXP 바가 0으로 표시
```

#### Test 2: HP 바 실시간 업데이트
```
목표: 플레이어 피해 시 HP 바 감소
방법: 몬스터의 공격을 받아 피해
검증:
  - HP 바가 실시간 감소
  - 수치 "95/100" → "90/100" 등 변경
```

#### Test 3: 경험치 바 업데이트
```
목표: 몬스터 처치 시 경험치 바 증가
방법: 몬스터 사망
검증:
  - EXP 바 증가
  - 경험치 누적
```

#### Test 4: 레벨업 표시
```
목표: 충분한 경험치 획득 시 레벨 변경
방법: 경험치를 필요량 이상 획득
검증:
  - "LV: 1" → "LV: 2" 변경
  - EXP 바 리셋
```

### 콘솔 로그 검증
```
예상 출력:
[HUD] 초기화 완료
[GameManager] HP 변경: 100 → 95
[HUD] HP 바 업데이트: 95/100
[GameManager] 경험치 획득: +25
[GameManager] 레벨업! LV: 1 → 2
```

---

## ⏱️ 예상 작업 시간

| 작업 | 시간 |
|------|------|
| HUD 씬 생성 | 15분 |
| HUD.gd 작성 | 20분 |
| GameManager 신호 추가 | 10분 |
| player.gd 수정 | 5분 |
| 테스트 및 디버깅 | 20분 |
| **총계** | **70분** |

---

## 📊 변경 통계 (예상)

| 항목 | 변경 |
|------|------|
| 새 파일 | 2개 (HUD.tscn, hud.gd) |
| 수정 파일 | 2개 (game_manager.gd, player.gd) |
| 추가 코드 | ~80줄 |
| 삭제 코드 | 0줄 |
| 신호 정의 | 3개 (hp_changed, mp_changed, level_changed) |
| 복잡도 | ↑ Medium |

---

## 🎯 완료 기준

STEP 4가 완료되려면:
- [x] HUD 씬 생성
- [x] HUD.gd 작성
- [x] GameManager 신호 정의 추가
- [x] player.gd 신호 발생 추가
- [x] 모든 기능 테스트 완료
- [x] 실시간 업데이트 확인

---

## 🚀 다음 STEP (STEP 5)

### STEP 5: 아이템 시스템
- 몬스터 사망 시 아이템 드롭
- 아이템 아이콘 표시
- 플레이어 습득 로직

---

**상태**: 📝 **작업 계획 완료**  
**다음 작업**: STEP 4 코드 구현  
**예상 완료 시간**: 1시간 15분  
**최종 업데이트**: 2026-06-17
