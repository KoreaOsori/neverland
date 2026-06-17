extends CanvasLayer
# ─────────────────────────────────────────────────
# HUD 스크립트
# 플레이어 HP/MP/EXP/LV 실시간 표시
# ─────────────────────────────────────────────────

@onready var hp_bar = $VBoxContainer/HPContainer/HPBar
@onready var hp_label = $VBoxContainer/HPContainer/HPValueLabel
@onready var mp_bar = $VBoxContainer/MPContainer/MPBar
@onready var mp_label = $VBoxContainer/MPContainer/MPValueLabel
@onready var level_label = $VBoxContainer/LevelContainer/LevelLabel
@onready var exp_bar = $VBoxContainer/LevelContainer/ExpBar
@onready var exp_label = $VBoxContainer/LevelContainer/ExpValueLabel

@onready var game_manager = GameManager

func _ready() -> void:
	# ─────────────────────────────
	# 초기값 설정
	# ─────────────────────────────
	_update_hp_bar()
	_update_mp_bar()
	_update_exp_bar()
	_update_level_label()
	
	# ─────────────────────────────
	# GameManager 신호 연결
	# ─────────────────────────────
	game_manager.hp_changed.connect(_update_hp_bar)
	game_manager.mp_changed.connect(_update_mp_bar)
	game_manager.level_changed.connect(_on_level_changed)
	
	print("[HUD] 초기화 완료")

# ─────────────────────────────────────────────────
# HP 바 업데이트
# ─────────────────────────────────────────────────
func _update_hp_bar() -> void:
	hp_bar.max_value = game_manager.max_hp
	hp_bar.value = game_manager.hp
	hp_label.text = str(game_manager.hp) + "/" + str(game_manager.max_hp)

# ─────────────────────────────────────────────────
# MP 바 업데이트
# ─────────────────────────────────────────────────
func _update_mp_bar() -> void:
	mp_bar.max_value = game_manager.max_mp
	mp_bar.value = game_manager.mp
	mp_label.text = str(game_manager.mp) + "/" + str(game_manager.max_mp)

# ─────────────────────────────────────────────────
# EXP 바 업데이트
# ─────────────────────────────────────────────────
func _update_exp_bar() -> void:
	exp_bar.max_value = game_manager.exp_to_next
	exp_bar.value = game_manager.exp
	exp_label.text = str(game_manager.exp) + "/" + str(game_manager.exp_to_next)

# ─────────────────────────────────────────────────
# 레벨 라벨 업데이트
# ─────────────────────────────────────────────────
func _update_level_label() -> void:
	level_label.text = "LV: " + str(game_manager.level)

# ─────────────────────────────────────────────────
# 레벨 변경 시 콜백
# ─────────────────────────────────────────────────
func _on_level_changed() -> void:
	_update_level_label()
	_update_exp_bar()
	print("[HUD] 레벨 업데이트: LV ", game_manager.level)
