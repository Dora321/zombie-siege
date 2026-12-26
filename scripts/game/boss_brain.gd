extends "res://scripts/game/zombie_brain.gd"
## Boss：按 GameData.BOSSES 的配置分阶段出招。血量跌到阈值就锁血换阶段，一刀也跳不过去。
## 所有招式都先蓄力亮危险提示，时间到才结算。
## 专属机制也在这里：覆甲（armored）、再生（regen）、钻地（burrow）、镜面反弹（reflect）。

const CHANGE_T := 1.8
const CHARGE_T := 1.0
const CHARGE_WARN := 0.8
const SLAM_R := 50.0
const SLAM_REACH := 84.0
const CHARGE_REACH := 240.0
const ROCK_REACH := 260.0
const FAN_REACH := 170.0
const WAVE_REACH := 150.0
const FAR := 260.0
const MINION_CAP := 6
const FROST_AURA_GAP := 3.5
const FROST_AURA_R := 135.0
const EMP_R := 140.0
const EMP_BREAK := 180.0
const OVERHEAT_HITS := 15
## 连冲被闪光或霰弹打断后的硬直。
const BREAK_STUN := 0.8
const MOVE_WARN := {
	"charge": CHARGE_WARN, "charge2": CHARGE_WARN, "slam": 0.9, "rocks": 0.55, "storm": 0.7, "fog": 0.6,
	"fogring": 0.7, "fan": 0.6, "wave": 0.9, "call": 0.8, "elites": 1.0, "shield": 0.7, "scream": 0.9,
	"burrow": 0.5, "emerge_slam": 0.7, "reflect_aura": 1.0,
	"fire_orb": 1.35, "ice_orb": 1.35, "car_toss": 1.2, "bungee": 1.0, "emp_pulse": 1.2, "frost_ring": 0.9,
}
const SIGNATURE_MOVES := {
	"boss": ["car_toss"], "colossus": ["car_toss"], "plague": ["bungee"], "graveborn": ["ice_orb"],
	"burrowlord": ["bungee"], "mirror": ["fire_orb"], "overlord": ["bungee", "car_toss"],
	"frostlord": ["frost_ring"],
}
const SIGNATURE_LINES := {
	"fire_orb": "巨型火球！冰可熄灭", "ice_orb": "巨型冰球！火可融化",
	"car_toss": "接住这辆废车！", "bungee": "蹦极尸群，空降！", "emp_pulse": "电磁脉冲！炮塔休想开火！",
	"frost_ring": "炮塔们，集体冬眠！",
}
const ELEMENTAL_MOVE_LINES := {
	"magma": {"fire_orb": "滚烫的火球来了！冰可熄灭"},
	"frostlord": {"ice_orb": "尝尝我的冰球！火可融化"},
	"ironmech": {"car_toss": "借过！废车送上门！"},
}
const ELEMENTAL_EXPOSE_LINES := {
	"magma": "炉子熄了！", "frostlord": "谁把暖气打开了？",
	"voltking": "这回真跳闸了！", "ironmech": "散热风扇烧了！",
}
const BANTER := {
	"vanguard": ["让我先咬一口！", "再来一轮！"],
	"boss": ["今晚开席！", "我还没切够！"],
	"colossus": ["听见铁甲的声音了吗？", "裂了就裂了！"],
	"plague": ["孢子闻到活人了！", "再靠近一点！"],
	"graveborn": ["谁在踩我的墓？", "坟土还没凉呢！"],
	"burrowlord": ["小心你的脚下！", "地底还有动静！"],
	"mirror": ["看看你身后！", "每道裂缝都是一面镜子！"],
	"overlord": ["这座城归我了！", "听令，亡者！", "冰与火，听我号令！", "王冠是我的！"],
	"magma": ["谁点的熔岩外卖？", "炉门开了，站远点！", "上菜！烫嘴的！"],
	"frostlord": ["欢迎入住冷冻库！", "门关上，别漏冷气！", "今天全城放冰假！"],
	"voltking": ["哪座炮塔欠着电费？", "跳闸？那是我在热身！", "来，让你见识一下满电！"],
	"ironmech": ["铁幕上线！先试试你的火力！", "停车场征用了！", "散热风扇，转快点！"],
}
const EXPOSE_COLOR := Color("#ffe060")
## 钻在地下时，这些直射打不到它（子弹从土堆上飞过去）。
const DIRECT: Array[String] = ["bullet", "ice", "buckshot", "beam", "rang", "saw", "arc"]
## 镜面的克制：这些不看朝向（saw 是锯刃回旋，镜子弹不回）；直射从背后打进来也算。
const MIRROR_WEAK: Array[String] = ["arc", "blast", "tick", "blue_flame", "saw"]
const MIRROR_BACK: Array[String] = ["bullet", "ice", "buckshot", "beam"]
const BURROW_SPEED := 1.3
const BURROW_REACH := 400.0
## 地下离玩家这么近就出土砸人。
const EMERGE_REACH := 16.0
## 被爆炸、火或闪光逼出地面后的硬直。
const EMERGE_STUN := 1.0
const TRAIL_GAP := 0.2
const TRAIL_LIFE := 2.4
## 镜面：盾面转向玩家的速度，正面判定和护盾兵一样。出招蓄力时转得慢，这是绕后的窗口。
const MIRROR_TURN := 1.8
const MIRROR_CAST_TURN := 0.35
const MIRROR_FRONT := -0.28
const REFLECT_MULT := 0.25
const REFLECT_CAP := 12.0
const AURA_T := 1.5
const AURA_MULT := 0.5
const AURA_CAP := 20.0
const AURA_REACH := 260.0
## 机制日志的节流间隔，免得机器人日志被刷屏。
const NOTE_GAP := 5.0

var spec: Dictionary
var phases: Array
var phase := 0
var changing_t := 0.0
var shield := 0.0
var shield_max := 1.0
var moves_used := {}
var expose_t := 0.0

var _gap := 2.2
var _act := ""
var _act_t := 0.0
var _last := ""
var _chain := 0
var _enter := ""
var _guard := 1.0
# _brace 记录连冲或电磁脉冲蓄力时吃到的原始击退。
var _breakable := false
var _brace := 0.0
var _frost_aura_t := FROST_AURA_GAP
var _rapid_hits := 0
var _lane: Variant = null
var _cast_zone: Variant = null
# 配了 once 的招式本阶段放过没有
var _phase_used := {}
# 机制统计，死时打进机器人日志；_notes 记每类日志上次打印的时间
var stats := {}
var _clock := 0.0
var _notes := {}
var _text_t := 0.0
var _counter_tip_shown := false
var _orb_dir := Vector2.DOWN
# 再生
var _regen_shown := 0.0
var _regen_state := ""
var _regen_ticks := 0
var _regen_pause := 0.0
var _phase_healed := 0.0
# 钻地：_trail 是地下走过的土堆，出土后慢慢消失
var _burrow_t := 0.0
var _burrow_start := 0.0
var _trail: Array = []
var _trail_t := 0.0
# 镜面：盾面朝向和反射光环剩余时间
var face := Vector2.DOWN
var aura_t := 0.0


func setup(z: Variant) -> void:
	redraw = true
	spec = GameData.BOSSES[z.kind]
	phases = spec["phases"]
	if z.kind == "voltking":
		shield_max = z.max_hp * float(spec["shield"])
	_apply_phase(z)
	_banter(z)


func info(z: Variant = null) -> Dictionary:
	return {"title": spec["title"], "phase": phase, "count": phases.size(), "name": phases[phase]["name"], "shield": shield / shield_max if shield > 0.0 else 0.0, "status": status(z)}


## 血条旁边的状态字：地下、淬火、再生、反弹。
func status(z: Variant = null) -> String:
	if expose_t > 0.0:
		return "破防！易伤×1.8"
	if underground():
		return "在地下"
	if z != null:
		match z.kind:
			"magma":
				return "淬火脆化" if z.quenched() else "熔岩护壳"
			"frostlord":
				return "冰壳融化" if z.burning() else "极寒光环"
			"voltking":
				return "蓄电过载"
			"ironmech":
				return "防爆力场 %d/%d" % [_rapid_hits, OVERHEAT_HITS]
	if z != null and z.quenched() and has_armor(z):
		return "淬火破甲"
	if aura_t > 0.0:
		return "反弹光环"
	if _regen_state == "on":
		return "再生中"
	if _regen_state == "off":
		return "再生被压住"
	return ""


## 阶段切换和护盾期间打不动，HUD 和飘字都要用到。
func untouchable() -> bool:
	return changing_t > 0.0


func guarded() -> bool:
	return _guard < 1.0


func underground() -> bool:
	return _burrow_t > 0.0


## 钻在地下时炮塔和雷达都看不到它，只剩土堆和黄圈。
func cloaked() -> bool:
	return underground()


## 有甲（覆甲巨像裸核之前）；淬火期间甲照样在，只是减伤不生效。
func has_armor(_z: Variant) -> bool:
	return bool(spec.get("armored", false)) and not bool(phases[phase].get("bare", false))


func _armored(z: Variant) -> bool:
	return has_armor(z) and not z.quenched()


func _count(key: String, amount := 1.0) -> void:
	stats[key] = float(stats.get(key, 0.0)) + amount


## 同一类机制日志 NOTE_GAP 秒内只打一条。
func _note(key: String, text: String) -> void:
	if _clock - float(_notes.get(key, -INF)) < NOTE_GAP:
		return
	_notes[key] = _clock
	Harness.note(text)


func _say(z: Variant, text: String, color: Color, force := false) -> void:
	if _text_t > 0.0 and not force:
		return
	_text_t = 1.2
	z.game.fx.text(z.position + Vector2(0, -z.center_h * 2.0 - 8.0), text, color)


func _banter(z: Variant) -> void:
	if Harness.automated():
		return
	var lines: Array = BANTER.get(z.kind, [])
	if not lines.is_empty():
		_say(z, String(lines[mini(phase, lines.size() - 1)]), Color("#ffd0a0"))


func _counter_tip(z: Variant, ready: bool, title: String, sub: String, color: Color) -> void:
	if not ready or _counter_tip_shown or Harness.automated():
		return
	_counter_tip_shown = true
	z.game.hud.event_warn(title, sub, 3.6, color)


func _apply_phase(z: Variant) -> void:
	var p: Dictionary = phases[phase]
	z._speed_mult = float(p.get("speed", 1.0))
	z.set_tint(Color(String(p.get("tint", "#ffffff"))))
	_guard = 1.0


## src 是伤害来源，脚本直接扣血是空串。
func absorb(z: Variant, amount: float, src := "", weapon_id := "") -> float:
	if changing_t > 0.0:
		return 0.0
	if underground():
		if DIRECT.has(src):
			return 0.0
		_force_out(z, {"blast": "爆炸", "tick": "火焰", "blue_flame": "火焰"}.get(src, "重击"))
	# 反噬固定扣最大生命值的 6%，仍走同一套阶段锁。
	if src == "orb_backlash":
		return _phase_damage(z, amount)
	if expose_t > 0.0:
		amount *= 1.8
	else:
		amount *= _elemental_multiplier(z, src)
	# 护盾先全额吸收，只有打到本体的部分受覆甲影响。
	if shield > 0.0:
		var soaked := minf(shield, amount)
		shield -= soaked
		amount -= soaked
		if shield <= 0.0:
			shield = 0.0
			_regen_pause = GameData.REGEN_BREAK_TIME
			z.game.fx.debris(z.center(), "wall")
			z.game.fx.text(z.position + Vector2(0, -z.center_h * 2.0 - 8.0), "护盾破了", Color("#c0ff80"))
			Sfx.play("shield_break", 0.0)
		if amount <= 0.0:
			return 0.0
	if expose_t <= 0.0 and _armored(z):
		var source := weapon_id if src == "bullet" and weapon_id != "" else src
		var mult := float(GameData.ARMOR_MULT.get(source, 1.0))
		if mult < 1.0:
			amount *= mult
			_count("armor")
			if z.cue("叮", z.CUE_DING) and weapon_id != "":
				z.game.hud.armor_ding()
			_note("armor", "%s 覆甲减伤（累计 %d 次，来源 %s）" % [spec["title"], int(stats["armor"]), source])
	return _phase_damage(z, amount * _guard)


## 元素和力场抗性先于护盾结算，护盾与本体按相同倍率承伤。
func _elemental_multiplier(z: Variant, src: String) -> float:
	match z.kind:
		"magma":
			if src in ["tick", "blue_flame", "burn"]:
				var color := Color("#ff8844")
				_count("fire_resist")
				z.cue("抗性！", color)
				_counter_tip(z, int(stats["fire_resist"]) >= 4, "火焰抗性！", "换冰冻枪、冰霜塔或冷媒核心淬火破壳", color)
				return 0.25
			if src == "ice":
				z.cue("克制！", Color("#70f0ff"))
				return 2.0
			if z.quenched():
				return 1.6
		"frostlord":
			if src == "ice":
				var color := Color("#90e8ff")
				z.cue("抗性！", color)
				_counter_tip(z, true, "寒冰抗性！", "换喷火器、龙息霰弹、榴弹或燃烧枪口融化", color)
				return 0.25
			if src in ["tick", "blue_flame", "blast"]:
				z.cue("克制！", Color("#ff9840"))
				return 2.0
		"voltking":
			if src == "arc":
				var color := Color("#c896ff")
				shield = minf(shield_max, shield + shield_max * 0.04)
				z.cue("吸电！", color)
				_counter_tip(z, true, "吸收电弧！", "换狙击、霰弹或回旋镖，闪光打断脉冲可超频炮塔", color)
				return 0.20
			if src in ["beam", "buckshot", "rang", "saw"]:
				z.cue("克制！", Color("#ffe060"))
				return 1.6
		"ironmech":
			if src == "blast":
				var color := Color("#a0b4c8")
				z.cue("防爆！", color)
				_counter_tip(z, true, "防爆力场！", "换电弧枪过载，或冲锋枪/机枪塔高频连射 15 发破防", color)
				return 0.25
			if src in ["beam", "rang"]:
				z.cue("力场偏折", Color("#a0b4c8"))
				return 0.50
			if src == "arc":
				z.cue("过载！", Color("#80e8ff"))
				_add_rapid_hits(z, 3)
				return 2.0
			if src in ["bullet", "ice", "tick", "blue_flame", "buckshot"]:
				_add_rapid_hits(z, 1)
	return 1.0


func _add_rapid_hits(z: Variant, hits: int) -> void:
	_rapid_hits += hits
	if _rapid_hits >= OVERHEAT_HITS:
		_rapid_hits = 0
		trigger_expose(z, 3.0, "力场过热崩溃！")


func _phase_damage(z: Variant, amount: float) -> float:
	if phase + 1 < phases.size():
		var floor_hp: float = float(phases[phase + 1]["at"]) * z.max_hp
		if z.hp - amount <= floor_hp:
			amount = maxf(z.hp - floor_hp, 0.0)
			_begin_change(z)
	return amount


## 覆甲被霰弹、狙击、榴弹、回旋镖打出满额（淬火时什么都算满额）；镜面被电弧、爆炸、火焰或从背后打中。
func weak_hit(z: Variant, src: String, dir: Vector2) -> bool:
	if has_armor(z) and src != "" and (not GameData.ARMOR_MULT.has(src) or z.quenched()):
		_count("weak")
		return true
	if bool(spec.get("reflect", false)) and (MIRROR_WEAK.has(src) or (MIRROR_BACK.has(src) and dir.dot(face) >= MIRROR_FRONT)):
		_count("weak")
		return true
	return false


func _begin_change(z: Variant) -> void:
	phase += 1
	_phase_healed = 0.0
	_regen_shown = 0.0
	_regen_ticks = 0
	changing_t = CHANGE_T
	_act = ""
	_chain = 0
	_breakable = false
	_phase_used.clear()
	aura_t = 0.0
	_surface(z)
	_cancel_warning(z)
	z._charge_t = 0.0
	z._pose = -1
	shield = 0.0
	_apply_phase(z)
	_enter = String(phases[phase].get("enter", ""))
	z.flash_warn(CHANGE_T)
	z.game.on_boss_phase(z, phases[phase], phase, phases.size())
	_banter(z)


func trigger_expose(z: Node2D, seconds := 3.0, reason := "破防！") -> void:
	if z.dead:
		return
	var fresh := expose_t <= 0.0
	expose_t = maxf(expose_t, seconds)
	_surface(z)
	_act = ""
	_chain = 0
	_breakable = false
	aura_t = 0.0
	_cancel_warning(z)
	z._end_charge()
	z._pose = -1
	if changing_t <= 0.0:
		z._warn_t = 0.0
	z._knock = Vector2.ZERO
	z.game.fx.ring(z.center(), z.hit_r + 16.0, 0.4, EXPOSE_COLOR)
	z.game.fx.spark(z.center())
	if fresh:
		_count("exposed")
		if not Harness.automated():
			_say(z, reason + String(ELEMENTAL_EXPOSE_LINES.get(z.kind, "全力输出！")), EXPOSE_COLOR, true)
		_note("exposed", "%s %s" % [spec["title"], reason])


func counter_backlash(z: Variant) -> void:
	z.take_damage(z.max_hp * 0.06, Vector2.ZERO, 0.0, true, "orb_backlash")
	if not z.dead:
		trigger_expose(z, 3.0, "冰火反制破防！")


func counter_cast(z: Variant, element: String) -> bool:
	if not ((_act == "fire_orb" and element == "ice") or
			(_act == "ice_orb" and (element == "fire" or element == "blast"))):
		return false
	Sfx.play("shield_break")
	_count("orb_cancel")
	counter_backlash(z)
	return true


func on_stun(z: Variant, charging := false) -> void:
	if underground():
		_force_out(z, "闪光")
		return
	# 被晕打断蓄力，闪光弹是正经的反制手段
	if _act == "emp_pulse":
		_interrupt(z, "闪光")
	elif _breakable and (_act != "" or (charging and z.kind == "voltking")):
		_interrupt(z, "闪光")
	elif charging or _act == "charge" or _act == "charge2" or SIGNATURE_LINES.has(_act):
		trigger_expose(z, 2.0, "打断破防！")
	_act = ""
	_chain = 0
	z._pose = -1
	_cancel_warning(z)


## 霰弹的击退 Boss 几乎不吃，但连冲蓄力时按原始击退累计，攒够就打断。
func on_buckshot(z: Variant, knock: float) -> void:
	if _act == "emp_pulse":
		on_emp_hit(z, knock, "霰弹")
		return
	if not _breakable or _act == "":
		return
	_brace += knock
	if _brace >= float(phases[phase]["break"]):
		_interrupt(z, "霰弹")
		z.stun(BREAK_STUN)


func on_emp_hit(z: Variant, knock: float, by: String) -> void:
	if _act != "emp_pulse":
		return
	_brace += knock
	if _brace >= EMP_BREAK:
		_interrupt(z, by)


func _interrupt(z: Variant, by: String) -> void:
	var emp := _act == "emp_pulse"
	if emp:
		# 危险区可能已在这一帧先于 Boss 的动作计时结算。
		if not z.game.hazards.zones.has(_cast_zone):
			return
		trigger_expose(z, 3.0, "脉冲短路破防！")
	else:
		trigger_expose(z, 2.0, "打断破防！")
	if z.kind == "voltking" and z.game.has_method("overclock_all_turrets"):
		z.game.overclock_all_turrets(5.0)
	z._stun_t = maxf(z._stun_t, BREAK_STUN)
	Sfx.play("shield_break", 0.0)
	Harness.note("%s 的%s被%s打断（第 %d 阶段）" % [spec["title"], "电磁脉冲" if emp else "连冲", by, phase + 1])


## 只取消这次蓄力的区域，已抛出的落石等独立结算。
func _cancel_warning(z: Variant) -> void:
	if _cast_zone != null:
		z.game.hazards.zones.erase(_cast_zone)
		_cast_zone = null
	if _lane != null:
		z.game.hazards.lanes.erase(_lane)
		_lane = null


func on_die(z: Variant) -> void:
	_cancel_warning(z)
	if not stats.is_empty():
		var parts: Array[String] = []
		for key: String in stats.keys():
			parts.append("%s=%d" % [key, roundi(float(stats[key]))])
		Harness.note("%s 机制统计：%s" % [spec["title"], " ".join(parts)])
	z.game.dismiss_minions(z)
	z.game.on_boss_down(z)


## 不受晕眩影响、每帧都走的计时：再生、反射光环、土堆、镜面转向。
func tick(z: Variant, dt: float) -> void:
	_clock += dt
	_text_t -= dt
	aura_t -= dt
	if changing_t <= 0.0:
		expose_t = maxf(expose_t - dt, 0.0)
	# 号令护甲：叫来的精英还活着，本体就很难打动。
	if phases[phase].has("guard"):
		_guard = float(phases[phase]["guard"]) if _minions(z) > 0 else 1.0
	var flash := expose_t > 0.0 and int(_clock * 12.0) % 2 == 0
	z.body.self_modulate = Color(1.7, 0.95, 0.35) if flash else Color.WHITE
	_tick_regen(z, dt)
	if z.kind == "frostlord" and not z.burning() and expose_t <= 0.0 and changing_t <= 0.0:
		_frost_aura_t -= dt
		if _frost_aura_t <= 0.0:
			_frost_aura_t += FROST_AURA_GAP
			if _has_turret_near(z, FROST_AURA_R):
				if z.game.has_method("freeze_turrets_near"):
					z.game.freeze_turrets_near(z.position, FROST_AURA_R, 2.5)
				z.game.fx.frost(z.center())
				z.game.fx.ring(z.position, FROST_AURA_R, 0.35, Color(0.55, 0.9, 1.0, 0.38))
	if underground():
		_counter_tip(z, _clock - _burrow_start > 2.2 and not stats.has("forced_out"),
			"钻入地下！", "用爆炸、火焰或闪光弹逼它出土", Color("#ffba78"))
	var i := _trail.size() - 1
	while i >= 0:
		_trail[i]["t"] = float(_trail[i]["t"]) - dt
		if float(_trail[i]["t"]) <= 0.0:
			_trail.remove_at(i)
		i -= 1
	if bool(spec.get("reflect", false)) and not z.incapacitated():
		var player: Variant = z.game.player
		var want: Vector2 = z.position.direction_to(player.position if player.alive else z.game.base.position)
		var turn := MIRROR_TURN * (MIRROR_CAST_TURN if _act != "" else 1.0) * dt
		face = face.rotated(clampf(face.angle_to(want), -turn, turn))


## 再生坟主：没挂冰也没着火时按比例回血，最多回到本阶段的上限，跨不回上一阶段。
func _tick_regen(z: Variant, dt: float) -> void:
	var rate := float(phases[phase].get("regen", spec.get("regen", 0.0)))
	if rate <= 0.0:
		return
	var remaining: float = z.max_hp * GameData.REGEN_PHASE_LIMIT - _phase_healed
	_regen_pause = maxf(_regen_pause - dt, 0.0)
	if remaining <= 0.0001 or _regen_pause > 0.0 or z._chill_t > 0.0 or z._burn_t > 0.0:
		_regen_state = "off"
		_regen_ticks = 0
		_count("regen_blocked_s", dt)
		_note("regen_off", "%s 再生暂停，本阶段还能回复 %d 血" % [spec["title"], roundi(remaining)])
		return
	_regen_state = "on"
	var cap: float = float(phases[phase]["at"]) * z.max_hp
	if changing_t > 0.0 or expose_t > 0.0 or z.hp >= cap:
		return
	var gain: float = minf(rate * z.max_hp * dt, minf(cap - z.hp, remaining))
	_phase_healed += gain
	z.hp += gain
	_count("regen_hp", gain)
	_regen_shown += gain
	if _regen_shown >= 15.0:
		z.game.fx.number(z.center() + Vector2(randf_range(-4, 4), -10), roundi(_regen_shown), Color("#80ff70"))
		_regen_shown = 0.0
		_regen_ticks += 1
		_counter_tip(z, _regen_ticks >= 3, "正在再生！", "用冰冻枪、喷火器或龙息霰弹压制回血", Color("#80ff70"))
		_note("regen_on", "%s 在再生（累计回了 %d 血）" % [spec["title"], roundi(float(stats["regen_hp"]))])


## 镜面女皇：正面的子弹和狙击弹回去，反射光环期间连背后的直射也弹。返回 true 表示这一发被弹掉了。
func reflect_shot(z: Variant, dir: Vector2, damage: float, src: String, from_player: bool) -> bool:
	if not bool(spec.get("reflect", false)) or changing_t > 0.0 or expose_t > 0.0 or z.incapacitated() or not DIRECT.has(src) or src == "arc" or src == "saw":
		return false
	var aura := aura_t > 0.0
	if not aura and (src == "rang" or dir.dot(face) >= MIRROR_FRONT):
		return false
	var player: Variant = z.game.player
	z.game.fx.spark(z.center() - dir * float(z.hit_r))
	Sfx.play("shield_block", -4.0, 0.15)
	if from_player and player.alive:
		var back: float = minf(damage * (AURA_MULT if aura else REFLECT_MULT), AURA_CAP if aura else REFLECT_CAP) * float(player.reflect_mult)
		player.take_damage(back, z.center())
		_count("reflect_player")
		_counter_tip(z, int(stats["reflect_player"]) >= 3, "正面反伤！", "绕后射击，或用电弧、火焰、爆炸攻击", Color("#d0f0ff"))
	_count("reflect")
	_say(z, "弹回来了！", Color("#d0f0ff"))
	_note("reflect", "%s %s弹回了%s（累计 %d 次）" % [spec["title"], "用光环" if aura else "正面", src, int(stats["reflect"])])
	return true


func _dig_in(z: Variant) -> void:
	var range_t: Array = phases[phase].get("burrow", spec["burrow"])
	_burrow_t = randf_range(float(range_t[0]), float(range_t[1]))
	_burrow_start = _clock
	_trail_t = 0.0
	z.burrowed = true
	z.body.visible = false
	z.shadow.visible = false
	z.game.fx.dust(z.position, 14)
	Sfx.play("rock_fall", -2.0)
	_count("burrow")
	_note("burrow", "%s 钻进地下（%.1f 秒）" % [spec["title"], _burrow_t])


## 看 burrowed 而不是计时：计时自然走完时 _burrow_t 已经扣到 0，再看计时就会留在地下隐身。
func _surface(z: Variant) -> void:
	if not z.burrowed:
		return
	_burrow_t = 0.0
	z.burrowed = false
	z.body.visible = true
	z.shadow.visible = true
	z.game.fx.dust(z.position, 16)
	z.game.add_shake(0.4)
	Sfx.play("wall_break", -2.0)


## 地下挨了爆炸、火或闪光：强行出土，硬直一下，这是打它的窗口。
func _force_out(z: Variant, by: String) -> void:
	if not underground():
		return
	_surface(z)
	_act = ""
	z._pose = -1
	z.stun(EMERGE_STUN)
	_count("forced_out")
	z.game.fx.text(z.position + Vector2(0, -z.center_h * 2.0 - 8.0), "逼出来了！", Color("#ffe060"))
	Harness.note("%s 被%s逼出地面（第 %d 次）" % [spec["title"], by, int(stats["forced_out"])])


## 地下赶路：看得见玩家就直奔玩家，否则顺着流场走；前面是墙就在墙边出土。
func _burrow_dir(z: Variant, player_ok: bool) -> Vector2:
	var map: Variant = z.map
	if player_ok and map.line_clear(z.position, z.game.player.position, map.BLOCK_ZOMBIE):
		return z.position.direction_to(z.game.player.position)
	var nxt: int = map.next_cell[map.cell_of(z.position)]
	if nxt < 0:
		return z.position.direction_to(z.game.base.position)
	if map.blocks(nxt, map.BLOCK_ZOMBIE):
		return Vector2.ZERO
	return z.position.direction_to(map.cell_center(nxt))


func winding_up_charge() -> bool:
	return _act in ["charge", "charge2"]


func finish_charge(z: Variant) -> void:
	z._end_charge()
	if _chain > 0 and not z.dead and changing_t <= 0.0:
		_chain -= 1
		_begin_move(z, "charge", true)


func decide(z: Variant, dt: float, player_ok: bool) -> Variant:
	if changing_t > 0.0:
		changing_t -= dt
		z._lunge = Vector2(randf_range(-1.5, 1.5), randf_range(-1.0, 1.0))
		return Vector2.ZERO
	if expose_t > 0.0:
		return Vector2.ZERO
	if _enter != "":
		var enter := _enter
		_enter = ""
		_begin_move(z, enter)
		return Vector2.ZERO
	if underground():
		_burrow_t -= dt
		_trail_t -= dt
		if _trail_t <= 0.0:
			_trail_t = TRAIL_GAP
			_trail.append({"pos": z.position, "t": TRAIL_LIFE})
		var dir := _burrow_dir(z, player_ok)
		var close: bool = player_ok and z.position.distance_to(z.game.player.position) < EMERGE_REACH
		if _burrow_t <= 0.0 or close or dir == Vector2.ZERO:
			_surface(z)
			_begin_move(z, "emerge_slam")
			return Vector2.ZERO
		z._speed_mult = float(phases[phase].get("speed", 1.0)) * BURROW_SPEED
		return dir
	if z._charge_t > 0.0:
		return z._charge_dir
	if _act != "":
		_act_t -= dt
		if _act_t <= 0.0:
			var act := _act
			_cast_zone = null
			_act = ""
			z._pose = -1
			_fire_move(z, act, player_ok)
			if z._charge_t > 0.0:
				return z._charge_dir
		return Vector2.ZERO
	_gap -= dt
	if _gap <= 0.0:
		var next := _pick(z, player_ok)
		if next == "":
			_gap = 0.35
		else:
			_begin_move(z, next)
			var range_gap: Array = phases[phase]["gap"]
			_gap = randf_range(float(range_gap[0]), float(range_gap[1]))
			return Vector2.ZERO
	# 隔得太远就赶路，不让玩家干等
	var mult := float(phases[phase].get("speed", 1.0))
	if player_ok and z.position.distance_to(z.game.player.position) > FAR:
		mult *= 1.6
	z._speed_mult = mult
	return null


func _minions(z: Variant) -> int:
	var n := 0
	for other: Variant in z.game.zombies:
		if other.master == z:
			n += 1
	return n


func _has_turret_near(z: Variant, radius: float) -> bool:
	for turret: Variant in z.game.turrets:
		if turret.alive and z.position.distance_squared_to(turret.position) <= radius * radius:
			return true
	return false


## 当前位置能放的招里挑一个，不连续重复。
func _pick(z: Variant, player_ok: bool) -> String:
	var options: Array[String] = []
	var moves: Array = phases[phase]["moves"]
	var d: float = z.position.distance_to(z.game.player.position) if player_ok else INF
	for m: String in moves:
		if _can_use(z, m, d):
			options.append(m)
	if phase >= 1:
		var signatures: Array = SIGNATURE_MOVES.get(z.kind, [])
		if z.kind == "overlord" and phase >= 2:
			signatures = ["ice_orb", "fire_orb"] + signatures
		var debut := ""
		for m: String in signatures:
			if _can_use(z, m, d):
				options.append(m)
				if debut == "" and not moves_used.has(m):
					debut = m
		# 常规招式后，优先展示本场还没用过的招牌招式。
		if debut != "" and not SIGNATURE_LINES.has(_last):
			return debut
	if options.size() > 1:
		options.erase(_last)
	if options.is_empty():
		return ""
	return options[randi() % options.size()]


func _can_use(z: Variant, move: String, d: float) -> bool:
	if (phases[phase].get("once", []) as Array).has(move) and _phase_used.has(move):
		return false
	match move:
		"charge", "charge2":
			return d < CHARGE_REACH
		"slam":
			return d < SLAM_REACH
		"rocks", "storm", "fog":
			return d < ROCK_REACH or z.position.distance_to(z.game.base.position) < ROCK_REACH * 0.7
		"fogring":
			return d < ROCK_REACH and z.game.hazards.clouds.size() < 6
		"fan":
			return d < FAN_REACH
		"wave":
			return d < WAVE_REACH
		"call", "elites":
			return _minions(z) < MINION_CAP and z.game.zombies.size() < z.game.MAX_ALIVE
		"shield":
			return shield <= 0.0
		"scream":
			return z.game.zombies.size() > 1
		"burrow":
			return d < BURROW_REACH
		"emerge_slam":
			return d < SLAM_REACH
		"reflect_aura":
			return d < AURA_REACH and aura_t <= 0.0
		"fire_orb", "ice_orb":
			return z.position.distance_to(_orb_target(z, move)) <= 300.0
		"car_toss":
			return d <= ROCK_REACH or z.position.distance_to(z.game.base.position) <= ROCK_REACH
		"bungee":
			return _minions(z) <= MINION_CAP - 2 and z.game.zombies.size() < z.game.MAX_ALIVE
		"emp_pulse":
			return d <= EMP_R or _has_turret_near(z, EMP_R)
		"frost_ring":
			return d < WAVE_REACH or _has_turret_near(z, WAVE_REACH)
	return false


## 蓄力开始：亮红圈和闪光，招式的落点此时就定了，玩家有时间躲。
## follow 表示这是连冲的第二段蓄力。
func _begin_move(z: Variant, move: String, follow := false) -> void:
	_cancel_warning(z)
	var warn: float = MOVE_WARN[move]
	_act = move
	_act_t = warn
	_last = move
	moves_used[move] = true
	_phase_used[move] = true
	_breakable = phases[phase].has("break") and (move == "charge2" or follow)
	_brace = 0.0
	z.flash_warn(warn)
	z._pose = 2
	var hazards: Variant = z.game.hazards
	var move_lines: Dictionary = ELEMENTAL_MOVE_LINES.get(z.kind, {})
	var line := String(move_lines.get(move, SIGNATURE_LINES.get(move, "")))
	if line != "":
		if not Harness.automated():
			var color := Color("#ffe080")
			if z.kind == "frostlord" or move == "ice_orb":
				color = Color("#a8f4ff")
			elif move == "emp_pulse":
				color = Color("#c896ff")
			_say(z, line, color, move == "emp_pulse")
		_note(move, "%s：%s" % [spec["title"], line])
	match move:
		"fire_orb", "ice_orb":
			_orb_dir = z.position.direction_to(_orb_target(z, move))
			if _orb_dir == Vector2.ZERO:
				_orb_dir = face
			Sfx.play("cryo" if move == "ice_orb" else "charge_warn", -3.0)
		"charge", "charge2":
			if move == "charge2":
				_chain = 1
			var player: Variant = z.game.player
			z._charge_dir = z.position.direction_to(player.position if player.alive else z.game.base.position)
			if z._charge_dir == Vector2.ZERO:
				z._charge_dir = Vector2.RIGHT
			_lane = hazards.lane(z.position, z._charge_dir, z.charge_speed() * CHARGE_T, z.charge_radius() * 2.0, warn)
			if z.game.wave == 2 and not z.game.boss_rush:
				z.game.hud.tip_once("charge", "侧向冲刺躲开红框" if Mobile.is_touch() else "按空格侧向冲刺，躲开红框")
			Sfx.play("charge_warn", 0.0)
		"slam":
			_cast_zone = hazards.slam(z.position, SLAM_R * float(spec.get("slam_scale", 1.0)), z._damage * 1.2, warn, z)
			Sfx.play("charge_warn", -2.0)
		"wave":
			# 掘地领主用高对比黄圈，断电时也看得清。
			_cast_zone = hazards.warn_ring(z.position, 34.0, warn, z, "dig" if spec.has("burrow") else "")
			Sfx.play("charge_warn", 0.0)
		"frost_ring":
			_cast_zone = hazards.frost_ring(z.position, WAVE_REACH, warn, z._damage * 0.7, z)
			Sfx.play("cryo", -3.0)
		"emp_pulse":
			_cast_zone = hazards.emp_pulse(z.position, EMP_R, warn, z)
			Sfx.play("charge_warn", -2.0)
		"shield":
			z.game.fx.ring(z.center(), 36.0, warn, Color("#a0ff70"))
			Sfx.play("summon", -2.0)
		"call", "elites":
			z.game.fx.ring(z.center(), 40.0, warn, Color("#c070ff"))
			Sfx.play("summon", 0.0)
		"scream":
			z.game.fx.ring(z.center(), 200.0, warn, Color("#ff5070"))
			Sfx.play("charge_warn", -2.0)
		"burrow":
			_cast_zone = hazards.warn_ring(z.position, 24.0, warn, z, "dig")
			z.game.fx.dust(z.position, 8)
			Sfx.play("rock_fall", -6.0)
		"emerge_slam":
			_cast_zone = hazards.slam(z.position, SLAM_R * float(spec.get("slam_scale", 1.0)), z._damage * 1.3, warn, z, "dig")
			Sfx.play("charge_warn", 0.0)
		"reflect_aura":
			z.game.fx.ring(z.center(), 30.0, warn, Color("#ff4060"))
			Sfx.play("charge_warn", -2.0)
		_:
			Sfx.play("charge_warn", -6.0)


func _aim_point(z: Variant) -> Vector2:
	var player: Variant = z.game.player
	if player != null and player.alive and z.position.distance_to(player.position) < ROCK_REACH:
		return player.position
	return z.game.base.position + Vector2(0, -8)


func _orb_target(z: Variant, move: String) -> Vector2:
	var player: Variant = z.game.player
	if player != null and player.alive and z.position.distance_to(player.position) <= 300.0:
		return player.position
	var target: Vector2 = z.game.base.position + Vector2(0, -8)
	return _crowded_turret_point(z, target, 1) if move == "ice_orb" else target


func _crowded_turret_point(z: Variant, fallback: Vector2, minimum: int) -> Vector2:
	var target := fallback
	var best := minimum - 1
	for turret: Variant in z.game.turrets:
		if not turret.alive or z.position.distance_to(turret.position) > ROCK_REACH:
			continue
		var count := 0
		for neighbor: Variant in z.game.turrets:
			if neighbor.alive and turret.position.distance_to(neighbor.position) < 30.0:
				count += 1
		if count > best:
			best = count
			target = turret.position
	return target


func _fire_move(z: Variant, move: String, player_ok: bool) -> void:
	var game: Variant = z.game
	var hazards: Variant = game.hazards
	var aim := _aim_point(z)
	match move:
		"fire_orb", "ice_orb":
			var start: Vector2 = z.position + _orb_dir * (z.hit_r + 4.0)
			hazards.spawn_orb(move, start, _orb_dir, 64.0 + phase * 12.0, z._damage * 1.15, z)
			Sfx.play("throw")
		"car_toss":
			var target := _crowded_turret_point(z, aim, 2)
			hazards.drop_car(target, 1.5, z._damage * 1.7, z)
			Sfx.play("throw")
		"bungee":
			var count := mini(3 if phase >= 2 else 2, MINION_CAP - _minions(z))
			var kinds := ["runner", "exploder", "shielder"]
			for i in count:
				var at := aim + Vector2.from_angle(z.position.angle_to_point(aim) + i * TAU / count) * 29.0
				hazards.bungee_drop(at, 1.6, kinds[(i + phase - 1) % kinds.size()], z)
			Sfx.play("summon")
		"charge", "charge2":
			z._charge_t = CHARGE_T
			Sfx.play("boss_roar", -1.0)
			game.add_shake(0.5)
			game.fx.dust(z.position, 10)
		"slam":
			z._lunge = Vector2(0, 4)
		"rocks":
			var count := int(phases[phase].get("rocks", 3))
			var lead: Vector2 = game.player.velocity * 0.5 if player_ok else Vector2.ZERO
			for i in count:
				var at: Vector2 = aim + lead + (Vector2.ZERO if i == 0 else Vector2.from_angle(TAU * i / maxf(count - 1, 1.0)) * 34.0)
				hazards.rock(at, z._damage * 0.8, 1.0 + i * 0.12, z.center(), z)
			Sfx.play("throw", 0.0)
		"storm":
			for i in 11:
				var at: Vector2 = aim + Vector2.from_angle(randf() * TAU) * randf_range(0.0, 90.0)
				hazards.rock(at, z._damage * 0.7, 0.8 + i * 0.22, null, z)
			Sfx.play("boss_roar", -3.0)
		"fog":
			var lead: Vector2 = game.player.velocity * 0.8 if player_ok else Vector2.ZERO
			hazards.fog(aim, 32.0, 6.0, z)
			hazards.fog(aim + lead + Vector2(randf_range(-40, 40), randf_range(-30, 30)), 26.0, 6.0, z)
			Sfx.play("fog_hiss", 0.0)
		"fogring":
			for i in 6:
				hazards.fog(z.position + Vector2.from_angle(TAU * i / 6.0) * 78.0, 26.0, 5.0, z)
			Sfx.play("fog_hiss", 0.0)
		"fan":
			var base_a: float = z.position.angle_to_point(aim)
			var reach: float = minf(z.position.distance_to(aim), 170.0)
			for i in 5:
				var a: float = base_a + (i - 2) * 0.3
				game.bullets.spit(z.center(), z.position + Vector2.from_angle(a) * reach, z._damage * 0.5)
			Sfx.play("spit", 0.0)
		"wave":
			hazards.shockwave(z.position, 190.0, 150.0, z._damage * 0.7)
			Sfx.play("slam", 0.0)
			game.add_shake(0.5)
		"call":
			_summon(z, phases[phase]["call"])
		"elites":
			var pool: Array = spec["elites"].duplicate()
			pool.shuffle()
			_summon(z, pool.slice(0, 3))
		"shield":
			shield_max = z.max_hp * float(spec.get("shield", 0.15))
			shield = shield_max
			Sfx.play("armor", 0.0)
		"scream":
			Sfx.play("scream", 2.0)
			game.add_shake(0.5)
			game.rally(z.position, 260.0, 5.0, z)
		"burrow":
			_dig_in(z)
		"emerge_slam":
			z._lunge = Vector2(0, 4)
			game.add_shake(0.3)
		"reflect_aura":
			aura_t = AURA_T
			Sfx.play("armor", 0.0)
			_count("aura")
			Harness.note("%s 张开反射光环（第 %d 次）" % [spec["title"], int(stats["aura"])])


func _summon(z: Variant, kinds: Array) -> void:
	var n := kinds.size()
	for i in n:
		var at: Vector2 = z.position + Vector2.from_angle(TAU * i / n + randf() * 0.4) * randf_range(36.0, 56.0)
		z.game.hazards.spawn_circle(String(kinds[i]), at, z, 0.8)


func draw(z: Variant) -> void:
	var mid := Vector2(0, -z.center_h)
	var r: float = z.hit_r + 6.0
	_draw_trail(z)
	if underground():
		_draw_mound(z)
		return
	if expose_t > 0.0:
		var pulse := sin(_clock * 15.0) * 0.5 + 0.5
		z.draw_circle(mid, r + 2.0, Color(1.0, 0.28, 0.1, 0.18 + pulse * 0.2))
		z.draw_arc(mid, r + pulse * 3.0, 0.0, TAU, 28, EXPOSE_COLOR, 2.0)
		z.draw_rect(Rect2(mid - Vector2(2, 2), Vector2(4, 4)), EXPOSE_COLOR)
	elif bool(spec.get("reflect", false)):
		_draw_mirror(z, mid)
	if _act == "fire_orb" or _act == "ice_orb":
		var at: Vector2 = mid + _orb_dir * (z.hit_r + 8.0)
		var progress := 1.0 - _act_t / float(MOVE_WARN[_act])
		z.game.hazards.draw_element_orb(z, at.round(), lerpf(5.0, 13.0, progress), _act, _clock * 8.0)
	if z.quenched() and (has_armor(z) or z.kind == "magma"):
		# 淬火：甲缝里往外冒白汽
		var k := int(Time.get_ticks_msec() / 90) % 8
		for j in 3:
			var at := Vector2(-6 + j * 6, -z.center_h * 2.0 + 2.0 - float((k + j * 3) % 8)).round()
			z.draw_rect(Rect2(at, Vector2(2, 1)), Color(0.92, 0.94, 1.0, 0.8))
	if _regen_state == "on" and z.hp < z.max_hp:
		# 头顶往上冒的绿色小十字
		var k := int(Time.get_ticks_msec() / 120) % 6
		for j in 2:
			var at := Vector2(-5 + j * 9, -z.center_h * 2.0 - 2.0 - float((k + j * 3) % 6) * 1.5).round()
			z.draw_rect(Rect2(at + Vector2(-1, 0), Vector2(3, 1)), Color("#80ff70"))
			z.draw_rect(Rect2(at + Vector2(0, -1), Vector2(1, 3)), Color("#80ff70"))
	if changing_t > 0.0:
		z.draw_arc(mid, r + changing_t * 10.0, 0.0, TAU, 28, Color(1.0, 0.9, 0.5, 0.9), 2.0)
	if shield > 0.0:
		var pulse := sin(Time.get_ticks_msec() * 0.008) * 0.5 + 0.5
		z.draw_circle(mid, r, Color(0.5, 1.0, 0.3, 0.12 + pulse * 0.1))
		z.draw_arc(mid, r, 0.0, TAU, 28, Color("#b0ff70"), 1.0)
	elif guarded():
		z.draw_arc(mid, r, 0.0, TAU, 28, Color(0.8, 0.5, 1.0, 0.7), 1.0)


## 断电时土堆和黄圈要更亮：颜色超过 1 再被全局变暗，结果仍然显眼。
func _glow(z: Variant) -> float:
	return 2.1 if GameData.wave_special(z.game.wave) == "blackout" else 1.0


func _bright(c: Color, k: float) -> Color:
	return Color(c.r * k, c.g * k, c.b * k, c.a)


func _draw_trail(z: Variant) -> void:
	var k := _glow(z)
	for m: Dictionary in _trail:
		var fade := clampf(float(m["t"]) / TRAIL_LIFE, 0.0, 1.0)
		var at: Vector2 = (m["pos"] - z.position).round()
		z.draw_rect(Rect2(at + Vector2(-3, -1), Vector2(6, 2)), Color(0.42, 0.3, 0.18, 0.75 * fade))
		z.draw_rect(Rect2(at + Vector2(-2, -2), Vector2(3, 1)), _bright(Color(0.95, 0.82, 0.25, 0.8 * fade), k))


## 地下的样子：一个拱起的土包，外面一圈跳动的黄圈。
func _draw_mound(z: Variant) -> void:
	var k := _glow(z)
	var w: float = z.hit_r + 3.0
	var pulse := sin(Time.get_ticks_msec() * 0.012) * 0.5 + 0.5
	z.draw_circle(Vector2.ZERO, w, Color(0.3, 0.2, 0.12, 0.85))
	z.draw_circle(Vector2(-2, -2), w * 0.6, Color(0.5, 0.36, 0.22, 0.9))
	for j in 5:
		var a := float(j) * 1.3 + _clock * 2.0
		z.draw_rect(Rect2((Vector2(cos(a), sin(a) * 0.6) * w * 0.7).round(), Vector2(2, 1)), Color(0.66, 0.5, 0.32))
	z.draw_arc(Vector2.ZERO, w + 5.0 + pulse * 3.0, 0.0, TAU, 28, _bright(Color(1.0, 0.86, 0.15, 0.9), k), 1.0)
	z.draw_arc(Vector2.ZERO, w + 2.0, 0.0, TAU, 28, _bright(Color(1.0, 0.95, 0.5, 0.5), k), 1.0)


## 身前一面镜子，朝向就是会反弹的正面；光环期间整个人罩着红光。
func _draw_mirror(z: Variant, mid: Vector2) -> void:
	var side := face.orthogonal()
	var at: Vector2 = mid + face * (z.hit_r + 3.0)
	var glint := int(Time.get_ticks_msec() / 70) % 15 - 7
	var dim: bool = z.incapacitated()
	for j in range(-6, 7):
		var p: Vector2 = (at + side * j).round()
		z.draw_rect(Rect2(p - Vector2(1, 1), Vector2(3, 3)), Color("#3a3050"))
	for j in range(-5, 6):
		var p: Vector2 = (at + side * j).round()
		var c := Color("#f8fcff") if j == glint and not dim else (Color("#6c7488") if dim else Color("#b8e8ff"))
		z.draw_rect(Rect2(p, Vector2(1, 1)), c)
	if aura_t > 0.0:
		var pulse := sin(Time.get_ticks_msec() * 0.02) * 0.5 + 0.5
		z.draw_circle(mid, z.hit_r + 9.0, Color(1.0, 0.25, 0.35, 0.1 + pulse * 0.08))
		z.draw_arc(mid, z.hit_r + 9.0, 0.0, TAU, 28, Color("#ff5070"), 1.0)
