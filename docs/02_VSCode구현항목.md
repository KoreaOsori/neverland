# 네버랜드 프로젝트 - VSCode 구현 가능 항목 분석

**작성일**: 2026년 6월 16일  
**카테고리**: VSCode 코드 환경에서 구현 가능한 지원 시스템

---

## 🎯 개요

Godot 게임 개발 중에 **VSCode 코드 환경**에서 구현할 수 있는 지원 시스템들을 정리합니다.  
이들은 게임 로직과 별도로 **개발 워크플로우를 개선**하고 **게임 밸런싱을 효율화**하는 도구입니다.

---

## 📊 1. 게임 데이터 정의 시스템

### 1.1 JSON 기반 게임 설정 파일

**목적**: 게임의 모든 설정값을 외부에서 관리  
**위치**: `data/game_config.json`

```json
{
  "player": {
    "base_stats": {
      "max_hp": 100,
      "max_mp": 50,
      "str": 5,
      "dex": 5,
      "int": 5,
      "luk": 5
    },
    "stat_formulas": {
      "hp_per_str": 10,
      "attack_base": 10,
      "attack_per_str": 2,
      "defense_per_str": 1,
      "speed_base": 200,
      "speed_per_dex": 5
    },
    "level_up": {
      "base_exp_required": 100,
      "exp_multiplier": 1.4,
      "stat_gain_per_level": 1
    }
  },
  "enemies": {
    "goblin": {
      "max_hp": 50,
      "attack": 5,
      "speed": 60,
      "exp_reward": 25,
      "gold_reward": 10
    }
  },
  "combat": {
    "player_attack_cooldown": 0.5,
    "player_attack_damage": 10,
    "critical_chance_base": 5.0,
    "evasion_base": 3.0
  }
}
```

**구현 위치**: VSCode에서 JSON 파일 생성 및 관리

---

### 1.2 몬스터 데이터 베이스 (CSV/JSON)

**목적**: 게임에 등장할 모든 몬스터의 스탯을 정의  
**위치**: `data/enemies.json` 또는 `data/enemies.csv`

#### JSON 형식
```json
{
  "enemies": [
    {
      "id": "goblin",
      "name": "고블린",
      "max_hp": 50,
      "attack": 5,
      "defense": 1,
      "speed": 60,
      "exp_reward": 25,
      "gold_reward": 10,
      "detection_range": 150,
      "attack_range": 50,
      "attack_cooldown": 2.0
    },
    {
      "id": "goblin_warrior",
      "name": "고블린 전사",
      "max_hp": 80,
      "attack": 10,
      "defense": 3,
      "speed": 80,
      "exp_reward": 50,
      "gold_reward": 25,
      "detection_range": 200,
      "attack_range": 60,
      "attack_cooldown": 1.5
    }
  ]
}
```

---

### 1.3 아이템 데이터베이스

**목적**: 게임에 나올 모든 아이템 정의  
**위치**: `data/items.json`

```json
{
  "items": [
    {
      "id": "health_potion",
      "name": "체력 물약",
      "type": "consumable",
      "effect": "heal",
      "value": 30,
      "price": 50
    },
    {
      "id": "sword_iron",
      "name": "철검",
      "type": "weapon",
      "attack_bonus": 10,
      "price": 100
    }
  ]
}
```

---

### 1.4 스테이지/맵 데이터

**목적**: 각 스테이지의 몬스터 배치, 난이도 정의  
**위치**: `data/stages.json`

```json
{
  "stages": [
    {
      "id": 1,
      "name": "숲",
      "difficulty": 1,
      "enemies": [
        {
          "enemy_id": "goblin",
          "spawn_position": [100, 300],
          "quantity": 3
        }
      ],
      "boss": null
    }
  ]
}
```

---

## 🔧 2. 게임 밸런싱 도구

### 2.1 스탯 시뮬레이터 (Python/Node.js)

**목적**: 플레이어와 몬스터의 전투를 시뮬레이션하여 밸런싱 확인  
**위치**: `tools/stat_simulator.py`

**기능**:
- 플레이어 vs 몬스터 전투 시뮬레이션
- 승률, 평균 데미지, 전투 시간 계산
- 여러 시나리오 테스트

```python
# 예시 구조
class CombatSimulator:
    def simulate_combat(player_stats, enemy_stats):
        # 전투 반복 시뮬레이션
        # 데미지 계산, 크리티컬, 회피 등 적용
        # 결과 반환
        pass
```

---

### 2.2 경험치 밸런싱 계산기

**목적**: 레벨업 곡선 설계  
**위치**: `tools/exp_calculator.py`

```python
# 레벨 1~50까지 필요 경험치 계산
# 기하급수적 성장, 정수 반올림
```

---

## 📝 3. 문서 생성 자동화

### 3.1 게임 설명서 제너레이터

**목적**: JSON 데이터에서 게임 설명서 자동 생성  
**위치**: `tools/doc_generator.py`

**생성 대상**:
- 몬스터 도감
- 아이템 목록
- 스탯 계산 공식 설명

---

### 3.2 변경 이력 추적

**목적**: 게임 밸런싱 변경 사항 기록  
**위치**: `docs/CHANGELOG.md`

```markdown
## [v0.2.0] - 2026-06-16
### Added
- 몬스터 AI (플레이어 추적)
### Changed
- 고블린 HP 50 → 60
- 플레이어 초기 공격력 10 → 12
```

---

## 📊 4. 데이터 변환 및 마이그레이션 도구

### 4.1 CSV to JSON 컨버터

**목적**: 스프레드시트 기반 데이터를 게임에서 사용 가능한 JSON으로 변환  
**위치**: `tools/csv_to_json.py`

---

### 4.2 버전 관리 스크립트

**목적**: 게임 버전 업데이트 시 데이터 마이그레이션  
**위치**: `tools/migrate.py`

---

## 📈 5. 개발 워크플로우 지원

### 5.1 빠른 테스트 설정 생성기

**목적**: 게임 테스트용 초기 설정 생성  
**위치**: `tools/test_config_generator.py`

**생성 옵션**:
- 클리어된 플레이어 캐릭터
- 풀 장비 플레이어
- 테스트용 스테이지 지정

---

### 5.2 게임 로그 분석기

**목적**: 게임 플레이 데이터 분석  
**위치**: `tools/log_analyzer.py`

**분석 항목**:
- 플레이 시간
- 사용된 아이템
- 사망 위치/원인
- 경험치 획득 효율

---

## 📋 6. 추천 VSCode 확장 & 도구

### 프로젝트 관리
- **JSON**: JSON 파일 검증
- **CSV Editor**: 데이터 시트 편집
- **YAML**: 설정 파일 관리

### 개발 지원
- **Python**: 유틸리티 스크립트 작성
- **Node.js**: 데이터 변환 도구

---

## 🎯 우선순위별 구현 계획

### Phase 1 (필수)
1. ✅ `data/game_config.json` - 게임 설정 파일
2. ✅ `data/enemies.json` - 몬스터 데이터베이스
3. ✅ `data/items.json` - 아이템 데이터베이스

### Phase 2 (중요)
4. 📄 `tools/stat_simulator.py` - 전투 시뮬레이터
5. 📄 `tools/exp_calculator.py` - 경험치 계산기
6. 📄 `docs/CHANGELOG.md` - 변경 이력 추적

### Phase 3 (보조)
7. 📄 `tools/csv_to_json.py` - 데이터 변환기
8. 📄 `tools/log_analyzer.py` - 로그 분석기

---

## 💡 구현 시 장점

1. **게임과 분리된 개발**: Godot 재시작 없이 설정 변경
2. **효율적 밸런싱**: 수식으로 대량 스탯 계산
3. **팀 협업 용이**: JSON/CSV는 버전 관리가 쉬움
4. **자동화**: 반복적인 계산/생성 작업 자동화
5. **문서화**: 게임 데이터에서 설명서 자동 생성

---

**다음 보고서**: 03_개발로드맵_상세.md (STEP별 구현 계획)
