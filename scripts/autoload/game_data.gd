extends Node
## 全局数值表：武器、道具、掉落、僵尸、波次。调平衡只需要改这里。

const MAX_WAVE := 15
## 商店情报最多列几种怪。
const PREVIEW_KINDS := 5
## 顺序决定数字键：第 N 把对应按键 N。
const WEAPON_ORDER: Array[String] = ["pistol", "shotgun", "smg", "sniper", "flamer", "grenade", "arc", "cryo", "boomerang"]
const MAX_WEAPON_LEVEL := 5
## 覆甲只按来源减伤。其余重武器、进化蓝焰和爆炸均为全额。
const ARMOR_MULT := {
	"smg": 0.20, "pistol": 0.45, "bullet": 0.20, "ice": 0.20,
	"arc": 0.70, "tick": 0.20, "burn": 0.20,
}
const REGEN_BREAK_TIME := 3.5
const REGEN_PHASE_LIMIT := 0.45
## 随身枪袋：开局 4 格（手枪、霰弹、冲锋占 3 格），商店扩容一次到 5 格。
const BASE_WEAPON_SLOTS := 4
const MAX_WEAPON_SLOTS := 5
const SLOT_COST := 220

const WEAPONS := {
	"pistol": {
		"name": "手枪", "damage": 15.0, "cooldown": 0.2, "mag": 12, "reload": 0.8,
		"spread": 1.5, "pellets": 1, "speed": 470.0, "life": 0.75, "knock": 55.0,
		"reserve": - 1, "pierce": 0, "shake": 0.14, "recoil": 2.0, "sfx": "pistol",
		"color": "#ffe9a0", "upgrade_cost": 50, "casing": "brass", "hint": "伤害射速提升，隔级穿透",
		"unlock_cost": 0, "start_reserve": -1,
	},
	"shotgun": {
		"name": "霰弹枪", "damage": 9.0, "cooldown": 0.62, "mag": 6, "reload": 1.25,
		"spread": 11.0, "pellets": 8, "speed": 420.0, "life": 0.36, "knock": 62.0,
		"reserve": 24, "pierce": 0, "shake": 0.42, "recoil": 4.0, "sfx": "shotgun",
		"color": "#ffc070", "upgrade_cost": 70, "casing": "red", "hint": "伤害提升，弹丸 +1", "big_flash": true,
		"unlock_cost": 0, "start_reserve": 18, "ammo_pack": 12, "ammo_cost": 35, "ammo_drop": 6,
	},
	"smg": {
		"name": "冲锋枪", "damage": 8.5, "cooldown": 0.072, "mag": 32, "reload": 1.1,
		"spread": 5.0, "pellets": 1, "speed": 500.0, "life": 0.62, "knock": 26.0,
		"reserve": 128, "pierce": 0, "shake": 0.1, "recoil": 1.5, "sfx": "smg",
		"color": "#fff2c0", "upgrade_cost": 70, "casing": "brass", "hint": "伤害提升，更稳更快",
		"unlock_cost": 0, "start_reserve": 96, "ammo_pack": 64, "ammo_cost": 35, "ammo_drop": 32,
	},
	# 下面六把要先在商店解锁。mode 决定开火逻辑，见 player.gd 的 _fire_mode
	"sniper": {
		"name": "狙击枪", "damage": 95.0, "cooldown": 1.15, "mag": 5, "reload": 1.7,
		"spread": 0.0, "pellets": 1, "speed": 0.0, "life": 0.0, "knock": 90.0,
		"reserve": 15, "pierce": 4, "shake": 0.6, "recoil": 6.0, "sfx": "sniper",
		"color": "#ff5040", "upgrade_cost": 90, "casing": "brass", "big_flash": true,
		"mode": "beam", "range": 520.0, "flash": "sniper",
		"desc": "高伤穿透多敌和障碍，激光瞄准", "hint": "伤害提升，多穿 1 个",
		"unlock_cost": 180, "start_reserve": 15, "ammo_pack": 10, "ammo_cost": 40, "ammo_drop": 2,
	},
	"flamer": {
		"name": "火焰喷射器", "damage": 3.2, "cooldown": 0.09, "mag": 80, "reload": 1.6,
		"spread": 0.0, "pellets": 1, "speed": 0.0, "life": 0.0, "knock": 0.0,
		"reserve": 160, "pierce": 0, "shake": 0.05, "recoil": 0.5, "sfx": "flamer",
		"color": "#ff9030", "upgrade_cost": 85, "flash": "flame",
		"mode": "flame", "range": 62.0, "cone": 26.0,
		"desc": "短距锥形持续烧伤，地面留火", "hint": "伤害提升，喷得更远",
		"unlock_cost": 200, "start_reserve": 160, "ammo_pack": 120, "ammo_cost": 40, "ammo_drop": 40,
	},
	"grenade": {
		"name": "榴弹发射器", "damage": 30.0, "cooldown": 0.9, "mag": 4, "reload": 1.8,
		"spread": 0.0, "pellets": 1, "speed": 0.0, "life": 0.0, "knock": 0.0,
		"reserve": 12, "pierce": 0, "shake": 0.35, "recoil": 4.5, "sfx": "launcher",
		"color": "#d0c070", "upgrade_cost": 100, "casing": "red", "big_flash": true, "flash": "smoke",
		"mode": "lob", "range": 190.0, "radius": 40.0,
		"desc": "抛物线落点爆炸，引爆炸药桶", "hint": "伤害提升，爆炸范围加大",
		"unlock_cost": 240, "start_reserve": 12, "ammo_pack": 8, "ammo_cost": 45, "ammo_drop": 2,
	},
	"arc": {
		"name": "电弧枪", "damage": 20.0, "cooldown": 0.26, "mag": 24, "reload": 1.3,
		"spread": 0.0, "pellets": 1, "speed": 0.0, "life": 0.0, "knock": 12.0,
		"reserve": 72, "pierce": 0, "shake": 0.16, "recoil": 1.5, "sfx": "arc",
		"color": "#90d0ff", "upgrade_cost": 90, "flash": "arc",
		"mode": "arc", "range": 150.0, "chain": 3, "jump": 64.0,
		"desc": "闪电在僵尸之间连跳", "hint": "伤害提升，多跳 1 次",
		"unlock_cost": 220, "start_reserve": 72, "ammo_pack": 48, "ammo_cost": 40, "ammo_drop": 12,
	},
	"cryo": {
		"name": "冰冻枪", "damage": 6.0, "cooldown": 0.12, "mag": 30, "reload": 1.2,
		"spread": 3.0, "pellets": 1, "speed": 300.0, "life": 0.5, "knock": 4.0,
		"reserve": 90, "pierce": 0, "shake": 0.05, "recoil": 0.8, "sfx": "cryo",
		"color": "#a8ecff", "upgrade_cost": 75, "flash": "cryo", "chill": 0.2,
		"desc": "减速再冻住，冻住的僵尸更吃伤害", "hint": "伤害提升，冻得更快",
		"unlock_cost": 160, "start_reserve": 90, "ammo_pack": 60, "ammo_cost": 35, "ammo_drop": 16,
	},
	"boomerang": {
		"name": "回旋镖", "damage": 26.0, "cooldown": 0.35, "mag": 1, "reload": 0.0,
		"spread": 0.0, "pellets": 1, "speed": 260.0, "life": 0.0, "knock": 40.0,
		"reserve": -1, "pierce": 0, "shake": 0.08, "recoil": 1.0, "sfx": "boomerang",
		"color": "#e0a050", "upgrade_cost": 70, "flash": "none",
		"mode": "boomerang", "range": 150.0, "returns": true,
		"desc": "飞出去再飞回来，往返都能穿透", "hint": "伤害提升，隔级多带一把",
		"unlock_cost": 150, "start_reserve": -1,
	},
}

## 武器进化：满级的枪满足 need 后在商店花 EVOLVE_COST 原地进化（同一把枪，不占枪袋），每种专克一类题。
## need.item 是要带着的道具，consume 是进化时扣几个（0 表示带着就行）；used 为 true 时本局用过这种道具也算；
## kills 是本局击杀 kinds 的累计数，够 count 也算。走 used 或 kills 的不扣道具。开火分支见 player._fire_mode。
const EVOLVE_COST := 50
const EVOLUTIONS := {
	"frost_mine": {
		"base": "cryo", "name": "冰封雷", "counter": "群体控场：尸潮、尖叫加速、再生",
		"desc": "冰弹留雷，片刻后炸开冻一圈", "need": {"item": "sticky", "consume": 1},
	},
	"saw_rang": {
		"base": "boomerang", "name": "锯刃回旋", "counter": "护盾兵正面、镜面女皇",
		"desc": "伤害 +25%，锯穿盾牌，镜子弹不回", "need": {"item": "damage", "consume": 0, "used": true},
	},
	"storm_rod": {
		"base": "arc", "name": "避雷针", "counter": "密集尸群、暴雨波",
		"desc": "首跳 +20%，湿身更痛，诱饵引雷", "need": {"item": "decoy", "consume": 1},
	},
	"thermite": {
		"base": "grenade", "name": "铝热榴弹", "counter": "覆甲巨像、坦克",
		"desc": "炸开留一圈久烧的火，打重甲 +20%", "need": {"item": "frag", "consume": 1, "used": true},
	},
	"puncturer": {
		"base": "sniper", "name": "穿甲狙击", "counter": "铁壁波、护盾兵、覆甲巨像",
		"desc": "穿盾不减伤，打重甲 +20%",
		"need": {"item": "sticky", "consume": 1, "kills": {"kinds": ["tank", "shielder", "colossus"], "count": 8}},
	},
	"twin_handgun": {
		"base": "pistol", "name": "双持手炮", "counter": "稳定输出：双发穿透清怪",
		"desc": "双发齐射，伤害 +25%，多穿 1 只", "need": {"item": "armor", "consume": 0, "used": true},
	},
	"dragon_breath": {
		"base": "shotgun", "name": "龙息霰弹", "counter": "再生坟主、贴脸尸潮",
		"desc": "弹丸附带燃烧与强击退，压制再生", "need": {"item": "frag", "consume": 1, "used": true},
	},
	"pulse_minigun": {
		"base": "smg", "name": "脉冲加特林", "counter": "高频压制、密集尸潮",
		"desc": "持续开火射速递增至 1.45 倍并强击退", "need": {"item": "speed", "consume": 0, "used": true},
	},
	"blue_furnace": {
		"base": "flamer", "name": "蓝焰熔炉", "counter": "覆甲巨像、坦克、再生坟主",
		"desc": "高温蓝焰无视覆甲，射程更远且留长火", "need": {"item": "inf_ammo", "consume": 0, "used": true},
	},
}
## 冰封雷：每只身上同时只挂一颗，FUSE 秒后在它身上炸开，半径内全体上冰，伤害是这发冰弹的倍数。
const FROST_MINE_FUSE := 0.6
const FROST_MINE_R := 30.0
const FROST_MINE_CHILL := 0.55
const FROST_MINE_DAMAGE := 1.5
## 锯刃回旋：伤害倍率；正面锯过盾牌时顺带磨掉的盾耐久（按这一下伤害的比例）。
const SAW_MULT := 1.25
const SAW_SHIELD_WEAR := 0.5
## 避雷针：首跳加成、湿身再乘的倍率；导电诱饵在射程内且大致在前方时电弧先打到诱饵，再从诱饵多连几跳。
const ROD_FIRST := 1.2
const ROD_WET := 1.25
const ROD_DECOY_CHAIN := 2
## 铝热榴弹：落点留几团火、每团烧多久，对坦克和覆甲 Boss 的加成。
const THERMITE_FIRES := 6
const THERMITE_FIRE_TIME := 6.0
const THERMITE_HEAVY := 1.2
## 穿甲狙击：打坦克、举盾的护盾兵和覆甲 Boss 的加成；穿盾也不再减半。
const PUNCTURE_MULT := 1.2

## 冰冻和燃烧的数值。
const CHILL_SLOW := 0.5
const CHILL_SLOW_BOSS := 0.7
const CHILL_TIME := 1.8
const FREEZE_TIME := 1.8
const CHILL_VULN := 1.25
const FREEZE_VULN := 1.5
const BURN_DPS := 8.0
## 元素联动。湿身（下雨、踩酸液池、被酸雨溅到）时电弧伤害翻倍，和暴雨本身的电弧加成叠乘；
## 冻住时挨霰弹或狙击会碎冰：这一下多吃一半，同一枪的弹丸都算，然后解冻；
## 先燃后冻（烧着时上冰）会淬火：几秒内 Boss 的覆甲和护盾兵的盾都失效。
const WET_ARC := 2.0
const WET_HOLD := 0.6
const WET_SPLASH := 2.5
const SHATTER_BONUS := 0.5
const SHATTER_GRACE := 0.08
const QUENCH_TIME := 3.0

## 道具：按顺序排在快捷栏。pack 是商店一次买几个，max 是最多带几个，start 是开局自带。
const ITEM_ORDER: Array[String] = ["medkit", "armor", "frag", "sticky", "flash", "decoy", "ammo_crate", "inf_ammo", "speed", "damage", "nuke"]
const ITEMS := {
	"medkit": {"name": "医疗包", "desc": "生命 +50，战斗中随时用", "cost": 50, "pack": 1, "max": 5, "start": 1, "power": 50.0},
	"armor": {"name": "护甲板", "desc": "护甲 +50，先于生命扣", "cost": 65, "pack": 1, "max": 3, "start": 0, "power": 50.0},
	"frag": {"name": "手雷", "desc": "朝准星扔，落地爆炸", "cost": 40, "pack": 2, "max": 8, "start": 2, "power": 38.0, "radius": 44.0},
	"sticky": {"name": "粘性炸弹", "desc": "粘在僵尸身上，延时重伤", "cost": 35, "pack": 1, "max": 6, "start": 0, "power": 70.0, "radius": 40.0},
	"flash": {"name": "闪光弹", "desc": "大范围眩晕，Boss 只晕一下", "cost": 30, "pack": 1, "max": 5, "start": 0, "power": 2.6, "radius": 110.0},
	"decoy": {"name": "诱饵", "desc": "吸引附近僵尸，撑 8 秒", "cost": 40, "pack": 1, "max": 4, "start": 0, "power": 8.0, "radius": 170.0},
	"ammo_crate": {"name": "弹药箱", "desc": "全武器补满弹匣和备弹", "cost": 50, "pack": 1, "max": 3, "start": 0, "power": 3.0},
	"inf_ammo": {"name": "无限弹药", "desc": "10 秒内不耗弹不换弹", "cost": 70, "pack": 1, "max": 3, "start": 0, "power": 10.0},
	"speed": {"name": "速度药水", "desc": "12 秒内移速 +40%", "cost": 45, "pack": 1, "max": 3, "start": 0, "power": 12.0},
	"damage": {"name": "伤害药水", "desc": "12 秒内武器伤害 +60%", "cost": 60, "pack": 1, "max": 3, "start": 0, "power": 12.0},
	"nuke": {"name": "核弹", "desc": "每波限 1 次，清屏重创 Boss", "cost": 400, "pack": 1, "max": 2, "start": 0, "power": 1.0},
}
const THROW_RANGE := 160.0
const ARMOR_MAX := 100.0
const SPEED_BUFF := 1.4
const DAMAGE_BUFF := 1.6
## 道具已带满时捡到的折算金币。
const ITEM_OVERFLOW_COINS := 10

## 击杀掉落：按顺序掷一次，互斥。坦克概率翻倍，精英 1.5 倍，Boss 必掉。
const DROPS: Array[Dictionary] = [
	{"kind": "ammo", "chance": 0.04},
	{"kind": "med", "chance": 0.016},
	{"item": "frag", "chance": 0.014},
	{"item": "medkit", "chance": 0.007},
	{"item": "armor", "chance": 0.007},
	{"item": "sticky", "chance": 0.007},
	{"item": "flash", "chance": 0.007},
	{"item": "decoy", "chance": 0.005},
	{"item": "ammo_crate", "chance": 0.004},
	{"item": "speed", "chance": 0.004},
	{"item": "damage", "chance": 0.004},
	{"item": "inf_ammo", "chance": 0.003},
	{"item": "nuke", "chance": 0.0006},
]
const BOSS_DROPS: Array[String] = ["nuke", "damage", "inf_ammo", "armor", "ammo_crate"]
const ELITE_DROP_MULT := 1.5
## Boss 专属战利品：捡到立刻生效，整局有效。
const TROPHIES := {
	"heart": {"name": "屠夫之心", "desc": "生命上限 +25 并回满"},
	"serum": {"name": "母体血清", "desc": "毒雾和酸液伤害减半"},
	"crown": {"name": "尸王之冠", "desc": "分数 +3000"},
	"plating": {"name": "巨像甲片", "desc": "粘性炸弹伤害 +15%"},
	"ash": {"name": "坟主骨灰", "desc": "冰冻和燃烧多持续 0.5 秒"},
	"soil": {"name": "掘地晶石", "desc": "手雷、粘弹和榴弹对 Boss 伤害 +10%"},
	"shard": {"name": "镜面碎片", "desc": "镜面反弹的伤害再减半"},
	"magma_core": {"name": "熔岩核", "desc": "火焰与爆炸伤害 +15%"},
	"frost_heart": {"name": "永冻冰心", "desc": "寒冰减速与冰冻持续 +35%"},
	"volt_coil": {"name": "过载线圈", "desc": "电弧与炮塔射速 +15%"},
	"mech_chip": {"name": "机甲芯片", "desc": "换弹加速 15%、冲刺冷却 -15%"},
}
const TROPHY_HP := 25.0
const TROPHY_DOT := 0.5
const TROPHY_SCORE := 3000
const TROPHY_STICKY := 1.15
const TROPHY_STATUS_TIME := 0.5
const TROPHY_BLAST_BOSS := 1.1
const TROPHY_REFLECT := 0.5
const TROPHY_MAGMA_FIRE := 1.15
const TROPHY_FROST_MULT := 1.35
const TROPHY_VOLT_RATE := 1.15
const TROPHY_MECH_RELOAD := 0.85
const TROPHY_MECH_DASH := 0.85

## 僵尸属性：hit_r 是子弹判定半径，center 是身体中心离脚底的高度。
## desc 和 tip 是图鉴文案，weak 是弱点短标签（/ 分隔，图鉴和商店情报都用），is_boss 的配置在 BOSSES。
const ZOMBIES := {
	"walker": {
		"name": "普通僵尸", "hp": 35.0, "speed": 28.0, "damage": 7.5, "attack_cd": 0.95,
		"coins": 3, "score": 10, "hit_r": 6.0, "center": 7.0, "knock_res": 0.0, "aggro": 85.0,
		"blood": "#8c1c1c", "desc": "速度慢，数量多", "tip": "手枪和炮塔就能处理",
	},
	"runner": {
		"name": "快跑僵尸", "hp": 18.0, "speed": 64.0, "damage": 5.5, "attack_cd": 0.55,
		"coins": 3, "score": 15, "hit_r": 5.5, "center": 6.0, "knock_res": 0.0, "aggro": 130.0,
		"weak": "冲锋枪", "blood": "#8c1c1c", "desc": "血薄跑得快，老远就盯上你", "tip": "冲锋枪扫，别被围",
	},
	"tank": {
		"name": "坦克僵尸", "hp": 250.0, "speed": 19.0, "damage": 24.0, "attack_cd": 1.25,
		"coins": 14, "score": 60, "hit_r": 11.0, "center": 11.0, "knock_res": 0.85, "aggro": 90.0,
		"weak": "狙击/粘弹/炸药桶", "blood": "#6e1414", "desc": "血厚不吃击退，拆墙伤害翻倍", "tip": "集火，引去炸药桶",
	},
	"exploder": {
		"name": "自爆僵尸", "hp": 27.0, "speed": 40.0, "damage": 44.0, "attack_cd": 1.0,
		"coins": 6, "score": 25, "hit_r": 8.0, "center": 8.0, "knock_res": 0.2, "aggro": 110.0,
		"blood": "#7f9c20", "desc": "碰到东西 0.5 秒后爆炸", "tip": "远距离打死，还能炸到同类",
	},
	"spitter": {
		"name": "喷吐僵尸", "hp": 37.0, "speed": 25.0, "damage": 9.5, "attack_cd": 2.4,
		"coins": 6, "score": 30, "hit_r": 6.0, "center": 7.0, "knock_res": 0.0, "aggro": 150.0,
		"blood": "#4c8a2a", "range": 135.0, "desc": "远程吐酸越过围墙，留下酸液池", "tip": "优先击杀，别站在酸液里",
	},
	"stalker": {
		"name": "潜伏者", "hp": 48.0, "speed": 41.0, "damage": 27.0, "attack_cd": 1.4,
		"coins": 8, "score": 45, "hit_r": 5.5, "center": 8.0, "knock_res": 0.1, "aggro": 260.0,
		"blood": "#4a2a6a", "melee": 0.4, "elite": true,
		"desc": "半透明摸到身边，现身后猛扑一口", "tip": "留意地上的扭曲，一闪红就冲刺躲开",
	},
	"shielder": {
		"name": "护盾兵", "hp": 75.0, "speed": 24.0, "damage": 12.0, "attack_cd": 1.1,
		"coins": 10, "score": 45, "hit_r": 7.0, "center": 9.0, "knock_res": 0.7, "aggro": 120.0,
		"weak": "绕后/爆炸/火焰/电弧/眩晕", "blood": "#8c1c1c", "shield": 70.0, "elite": true,
		"desc": "盾牌挡下正面子弹，盾转得慢", "tip": "绕后，或用爆炸、火焰、电弧、眩晕",
	},
	"splitter": {
		"name": "分裂体", "hp": 84.0, "speed": 26.0, "damage": 10.0, "attack_cd": 1.0,
		"coins": 7, "score": 35, "hit_r": 9.0, "center": 9.0, "knock_res": 0.3, "aggro": 90.0,
		"weak": "榴弹/电弧/火焰", "blood": "#6a9c30", "split": 3, "elite": true,
		"desc": "死后裂成 2~3 只快跑的小怪", "tip": "留一发范围武器收拾小怪",
	},
	"splitling": {
		"name": "分裂小怪", "hp": 14.0, "speed": 54.0, "damage": 4.0, "attack_cd": 0.7,
		"coins": 1, "score": 4, "hit_r": 4.5, "center": 4.0, "knock_res": 0.0, "aggro": 130.0,
		"blood": "#6a9c30", "desc": "分裂体死后的碎块", "tip": "一枪一只",
	},
	"summoner": {
		"name": "召唤者", "hp": 62.0, "speed": 22.0, "damage": 7.0, "attack_cd": 1.2,
		"coins": 12, "score": 60, "hit_r": 6.5, "center": 10.0, "knock_res": 0.1, "aggro": 170.0,
		"weak": "狙击/集火本体", "blood": "#5a2a8a", "elite": true,
		"desc": "躲在远处吟唱，把小鬼叫到你身边", "tip": "直接打它，它一死小鬼全散",
	},
	"imp": {
		"name": "小鬼", "hp": 14.0, "speed": 46.0, "damage": 4.0, "attack_cd": 0.8,
		"coins": 1, "score": 3, "hit_r": 4.5, "center": 5.0, "knock_res": 0.0, "aggro": 170.0,
		"blood": "#5a2a8a", "desc": "召唤者叫来的骷髅", "tip": "看到紫圈就走开",
	},
	"screamer": {
		"name": "尖叫者", "hp": 52.0, "speed": 32.0, "damage": 6.0, "attack_cd": 1.0,
		"coins": 10, "score": 50, "hit_r": 6.0, "center": 9.0, "knock_res": 0.1, "aggro": 150.0,
		"weak": "眩晕/冰冻/集火", "blood": "#8c1c4c", "elite": true,
		"desc": "尖叫让周围僵尸加速冲向你或基地", "tip": "蓄力时发抖，趁机打断或击杀",
	},
	"balloon": {
		"name": "气球僵尸", "hp": 40.0, "speed": 33.0, "damage": 18.0, "attack_cd": 2.6,
		"coins": 9, "score": 40, "hit_r": 9.0, "center": 28.0, "knock_res": 0.0, "aggro": 190.0,
		"weak": "冲锋枪/电弧", "blood": "#8c1c1c", "flying": true, "elite": true,
		"desc": "飘过围墙，在头顶投下毒弹", "tip": "打爆气球会摔下一只半血僵尸",
	},
	"vanguard": {
		"name": "裂颚先锋", "hp": 420.0, "speed": 26.0, "damage": 22.0, "attack_cd": 1.2,
		"coins": 60, "score": 250, "hit_r": 10.0, "center": 11.0, "knock_res": 0.9, "aggro": 140.0,
		"weak": "任意枪/侧闪后还手", "blood": "#7a1818", "is_boss": true,
		"desc": "屠夫的小号，会冲撞和重砸", "tip": "不用换枪，先学会躲开再还手",
	},
	"boss": {
		"name": "屠夫", "hp": 900.0, "speed": 22.0, "damage": 33.0, "attack_cd": 1.3,
		"coins": 140, "score": 600, "hit_r": 15.0, "center": 15.0, "knock_res": 0.96, "aggro": 140.0,
		"weak": "霰弹/闪光弹", "blood": "#6e1414", "is_boss": true,
	},
	"colossus": {
		"name": "覆甲巨像", "hp": 1100.0, "speed": 18.0, "damage": 32.0, "attack_cd": 1.5,
		"coins": 180, "score": 900, "hit_r": 16.0, "center": 16.0, "knock_res": 0.97, "aggro": 140.0,
		"weak": "霰弹/狙击/榴弹/回旋镖/粘弹", "blood": "#5a4a3a", "is_boss": true,
		"desc": "一身厚甲，小口径子弹几乎打不动", "tip": "手枪和冲锋枪伤害低，换霰弹、狙击、榴弹或回旋镖",
	},
	"plague": {
		"name": "瘟疫母体", "hp": 1350.0, "speed": 20.0, "damage": 28.0, "attack_cd": 1.5,
		"coins": 240, "score": 1200, "hit_r": 16.0, "center": 15.0, "knock_res": 0.97, "aggro": 150.0,
		"weak": "榴弹/火焰/电弧", "blood": "#5e8a20", "is_boss": true,
	},
	"graveborn": {
		"name": "再生坟主", "hp": 1500.0, "speed": 19.0, "damage": 30.0, "attack_cd": 1.4,
		"coins": 280, "score": 1400, "hit_r": 15.0, "center": 15.0, "knock_res": 0.97, "aggro": 150.0,
		"weak": "冰冻/火焰", "blood": "#4a5a32", "is_boss": true,
		"desc": "持续回血，每阶段最多回复总生命的 45%", "tip": "先用冰或火压住再生，再集火",
	},
	"burrowlord": {
		"name": "掘地领主", "hp": 1600.0, "speed": 24.0, "damage": 32.0, "attack_cd": 1.3,
		"coins": 320, "score": 1700, "hit_r": 15.0, "center": 13.0, "knock_res": 0.97, "aggro": 160.0,
		"weak": "榴弹/手雷/火焰/闪光弹", "blood": "#6a4a2a", "is_boss": true,
		"desc": "钻进地下时子弹打不到，出土就是一记重砸", "tip": "往土堆扔爆炸、喷火或闪光，把它逼出来",
	},
	"mirror": {
		"name": "镜面女皇", "hp": 1800.0, "speed": 21.0, "damage": 30.0, "attack_cd": 1.3,
		"coins": 380, "score": 2000, "hit_r": 14.0, "center": 17.0, "knock_res": 0.97, "aggro": 160.0,
		"weak": "绕后/榴弹/电弧/火焰", "blood": "#5a3a6a", "is_boss": true,
		"desc": "身前的镜子把子弹和狙击弹回来", "tip": "绕到背后，或用榴弹、电弧、火焰",
	},
	"overlord": {
		"name": "尸王", "hp": 2700.0, "speed": 23.0, "damage": 36.0, "attack_cd": 1.3,
		"coins": 500, "score": 3000, "hit_r": 18.0, "center": 20.0, "knock_res": 0.98, "aggro": 170.0,
		"weak": "榴弹/火焰/电弧", "blood": "#4a2a6a", "is_boss": true,
	},
	"magma": {
		"name": "熔岩领主", "hp": 1750.0, "speed": 22.0, "damage": 34.0, "attack_cd": 1.3,
		"coins": 340, "score": 1850, "hit_r": 16.0, "center": 18.0, "knock_res": 0.97, "aggro": 165.0,
		"resist": "火焰/燃烧", "weak": "寒冰/淬火/碎冰", "blood": "#c04a18", "is_boss": true,
		"desc": "火焰抗性 75%，滚出巨型火球与熔岩重砸", "tip": "用冰冻枪或冰霜塔直接淬火脆化，冰灭炎球可破防",
	},
	"frostlord": {
		"name": "极寒暴君", "hp": 1800.0, "speed": 20.0, "damage": 32.0, "attack_cd": 1.3,
		"coins": 350, "score": 1900, "hit_r": 16.0, "center": 18.0, "knock_res": 0.97, "aggro": 165.0,
		"resist": "寒冰/减速", "weak": "火焰/爆炸/龙息", "blood": "#40a8d8", "is_boss": true,
		"desc": "寒冰抗性 75% 且冻结周围炮塔，滚出巨型冰球", "tip": "用喷火器、龙息霰弹或榴弹点燃融化，火融冰球可破防",
	},
	"voltking": {
		"name": "雷暴巨兽", "hp": 1680.0, "speed": 26.0, "damage": 33.0, "attack_cd": 1.2,
		"coins": 360, "score": 1950, "hit_r": 15.0, "center": 17.0, "knock_res": 0.96, "aggro": 170.0,
		"resist": "电弧/磁暴(吸电回盾)", "weak": "狙击/霰弹/回旋镖/闪光", "blood": "#7850d8", "is_boss": true,
		"desc": "吸收电弧伤害并回盾，蓄力局部电磁脉冲瘫痪炮塔", "tip": "切物理穿透输出；闪光或贴脸霰弹打断脉冲可反向超频炮塔",
	},
	"ironmech": {
		"name": "铁幕机甲", "hp": 1950.0, "speed": 19.0, "damage": 35.0, "attack_cd": 1.35,
		"coins": 390, "score": 2100, "hit_r": 17.0, "center": 19.0, "knock_res": 0.98, "aggro": 165.0,
		"resist": "爆炸/重狙单发", "weak": "电弧/冲锋枪高频连射", "blood": "#586478", "is_boss": true,
		"desc": "防爆装甲大幅减免爆炸与重狙，投掷废车砸阵地", "tip": "用电弧枪过载，或冲锋枪/机枪塔高频连射 15 发烧毁力场破防",
	},
}

## Boss 的阶段表。at 是进入该阶段的血量比例，moves 是招式池，enter 是一进阶段就放的招。
## 招式实现见 boss_brain.gd。trophy 可以没有（小 Boss 只掉道具）。
## break 是连冲 charge2 蓄力时能吃的霰弹击退总量（不打 knock_res 的折扣），攒够就被打断并硬直。
## once 里的招式每个阶段只放一次。下面几项是各 Boss 的专属机制，见 boss_brain.gd：
## armored 覆甲按 ARMOR_MULT 减伤，阶段 bare 取消；
## regen 每秒回复的最大生命比例（挂冰或着火时停）；burrow 钻地秒数范围；reflect 正面反弹子弹。
const BOSSES := {
	"vanguard": {
		"title": "裂颚先锋", "warn": "红色通道是冲撞路线，红圈是重砸，侧向闪开", "drops": ["armor", "ammo_crate"], "slam_scale": 0.9,
		"phases": [
			{"at": 1.0, "name": "裂颚", "sub": "", "speed": 1.0, "gap": [2.4, 3.2], "moves": ["charge", "slam"]},
			{"at": 0.45, "name": "狂奔", "sub": "跑得更快，冲完还会再冲一次", "speed": 1.3, "gap": [1.6, 2.3], "rocks": 2, "tint": "#ffc0a0",
				"enter": "charge", "moves": ["charge2", "rocks"]},
		],
	},
	"boss": {
		"title": "屠夫", "warn": "看到红色通道就侧向闪开", "trophy": "heart", "drops": ["armor", "ammo_crate", "damage"],
		"phases": [
			{"at": 1.0, "name": "屠刀", "sub": "", "speed": 1.0, "gap": [2.2, 3.1], "rocks": 3, "moves": ["charge", "slam", "rocks"]},
			{"at": 0.5, "name": "狂怒", "sub": "连冲蓄力时，用闪光弹或霰弹枪贴脸打断它", "speed": 1.35, "gap": [1.4, 2.1], "rocks": 5, "tint": "#ffa8a0",
				"enter": "call", "call": ["runner", "runner", "exploder"], "break": 300.0, "moves": ["charge2", "slam", "rocks", "call"]},
		],
	},
	"colossus": {
		"title": "覆甲巨像", "warn": "手枪和冲锋枪打甲伤害低，换霰弹、狙击或榴弹", "trophy": "plating",
		"drops": ["sticky", "ammo_crate", "armor"], "shield": 0.16, "slam_scale": 1.2, "armored": true,
		"phases": [
			{"at": 1.0, "name": "外壳", "sub": "", "speed": 1.0, "gap": [2.0, 2.8], "rocks": 3, "moves": ["rocks", "slam", "charge"]},
			{"at": 0.6, "name": "裂甲", "sub": "甲裂开了，先用榴弹、火或电打破护盾", "speed": 1.0, "gap": [1.6, 2.4], "rocks": 3, "tint": "#e0d0c0",
				"enter": "shield", "call": ["tank"], "moves": ["rocks", "slam", "call"]},
			{"at": 0.3, "name": "裸核", "sub": "装甲脱落，什么枪都打得动了", "speed": 1.4, "gap": [1.2, 1.8], "tint": "#ffb090", "bare": true,
				"moves": ["charge2", "wave", "slam"]},
		],
	},
	"plague": {
		"title": "瘟疫母体", "warn": "毒雾会缓慢掉血，离开绿圈", "trophy": "serum", "drops": ["medkit", "inf_ammo", "armor"], "shield": 0.16,
		"phases": [
			# 第 8 波和酸雨同场，第一阶段不放毒雾，免得地上的圈分不清
			{"at": 1.0, "name": "孢子", "sub": "", "speed": 1.0, "gap": [2.0, 3.0], "rocks": 2, "call": ["splitling", "splitling", "spitter"], "moves": ["fan", "call", "rocks"]},
			{"at": 0.55, "name": "脓盾", "sub": "先打破绿色护盾，再打本体", "speed": 0.9, "gap": [1.6, 2.4], "tint": "#d8ffa0",
				"enter": "shield", "call": ["splitter", "spitter", "screamer"], "moves": ["fogring", "fog", "fan", "shield", "call"]},
		],
	},
	"graveborn": {
		"title": "再生坟主", "warn": "冰火压制回血，破盾后暂停再生 3.5 秒", "trophy": "ash",
		"drops": ["ammo_crate", "medkit"], "shield": 0.1, "regen": 0.025,
		"phases": [
			{"at": 1.0, "name": "腐土", "sub": "", "speed": 1.0, "gap": [2.0, 2.8], "rocks": 3, "call": ["walker", "walker", "walker"],
				"moves": ["call", "rocks", "slam"]},
			{"at": 0.55, "name": "冻土·焦土", "sub": "维持冰或火，别让它回血", "speed": 1.0, "gap": [1.5, 2.2], "tint": "#c8e0b0",
				"enter": "shield", "moves": ["fogring", "fan", "shield"]},
			{"at": 0.25, "name": "崩坟", "sub": "再生更快了，冰火别断，一口气打完", "speed": 1.15, "gap": [1.2, 1.8], "tint": "#b0d890", "regen": 0.03,
				"call": ["walker", "walker", "runner"], "moves": ["wave", "storm", "call"]},
		],
	},
	"burrowlord": {
		"title": "掘地领主", "warn": "黄圈和土堆是它在地下，子弹打不到；用爆炸、火或闪光逼它出土", "trophy": "soil",
		"drops": ["frag", "ammo_crate", "armor"], "slam_scale": 1.1, "burrow": [2.5, 4.0],
		"phases": [
			{"at": 1.0, "name": "潜伏", "sub": "", "speed": 1.0, "gap": [2.2, 3.0], "rocks": 2, "moves": ["burrow", "emerge_slam", "rocks"]},
			{"at": 0.6, "name": "地裂", "sub": "冲击波贴地扫来，冲刺能穿过去", "speed": 1.1, "gap": [1.6, 2.3], "tint": "#e8d0a0",
				"moves": ["wave", "storm", "burrow"]},
			{"at": 0.3, "name": "塌方", "sub": "钻地更频繁，还叫来了潜伏者", "speed": 1.2, "gap": [1.2, 1.8], "tint": "#ffc080",
				"enter": "call", "call": ["stalker", "stalker"], "burrow": [1.4, 2.2], "moves": ["burrow", "emerge_slam", "storm"]},
		],
	},
	"mirror": {
		"title": "镜面女皇", "warn": "正面的子弹和狙击会被弹回来，绕后或用榴弹、电弧、火焰", "trophy": "shard",
		"drops": ["armor", "ammo_crate", "frag"], "shield": 0.12, "reflect": true,
		"phases": [
			{"at": 1.0, "name": "镜面", "sub": "", "speed": 1.0, "gap": [1.9, 2.7], "rocks": 4, "moves": ["fan", "rocks", "slam"]},
			{"at": 0.55, "name": "裂镜", "sub": "先清护盾兵，再用爆炸破盾", "speed": 1.0, "gap": [1.5, 2.2], "tint": "#d8d0ff",
				"enter": "shield", "call": ["shielder"], "moves": ["shield", "fog", "call", "wave"]},
			{"at": 0.25, "name": "万镜", "sub": "红环亮起时任何直射都会弹回，只打范围伤害", "speed": 1.1, "gap": [1.2, 1.7], "tint": "#ffb0d0",
				"moves": ["reflect_aura", "fan", "wave"]},
		],
	},
	"overlord": {
		"title": "尸王", "warn": "这是最后一战，它会用尽所有手段", "trophy": "crown", "final": true, "drops": ["nuke", "damage", "armor"], "shield": 0.1, "slam_scale": 1.25,
		"elites": ["stalker", "shielder", "splitter", "summoner", "screamer", "balloon"],
		"phases": [
			# 开局就会张一次薄盾，逼玩家早点掏出榴弹、火和电
			{"at": 1.0, "name": "围城", "sub": "", "speed": 1.0, "gap": [2.0, 3.0], "rocks": 5, "once": ["shield"], "moves": ["charge", "slam", "rocks", "shield"]},
			{"at": 0.75, "name": "亡者号令", "sub": "精英活着时本体大幅减伤，先清精英", "speed": 1.0, "gap": [1.9, 2.8], "rocks": 5, "guard": 0.4, "tint": "#d8c0ff",
				"enter": "elites", "moves": ["elites", "charge", "rocks", "wave"]},
			{"at": 0.5, "name": "瘟疫之息", "sub": "毒雾、护盾和全场尖叫", "speed": 1.1, "gap": [1.6, 2.3], "tint": "#d0ffb0",
				"enter": "shield", "moves": ["fog", "fan", "fogring", "scream", "wave", "shield"]},
			{"at": 0.25, "name": "末日狂暴", "sub": "落石如雨，别停下", "speed": 1.4, "gap": [1.1, 1.8], "rocks": 7, "tint": "#ff9090",
				"enter": "storm", "moves": ["charge2", "storm", "wave", "slam", "elites", "fog"]},
		],
	},
	"magma": {
		"title": "熔岩领主", "warn": "抗火焰！用冰冻枪或冰霜塔直接淬火脆化，冰灭炎球可破防", "trophy": "magma_core",
		"drops": ["ammo_crate", "armor", "medkit"], "shield": 0.14, "slam_scale": 1.15, "element": "fire",
		"phases": [
			{"at": 1.0, "name": "熔壳", "sub": "抗火怕冰，寒冰命中即刻淬火脆化", "speed": 1.0, "gap": [2.0, 2.8], "rocks": 3,
				"moves": ["fire_orb", "slam", "rocks"]},
			{"at": 0.6, "name": "喷发", "sub": "用冰熄灭巨型火球可触发 3 秒破防", "speed": 1.12, "gap": [1.5, 2.2], "rocks": 4, "tint": "#ffaa70",
				"enter": "fire_orb", "call": ["exploder", "runner"], "moves": ["fire_orb", "wave", "slam", "call"]},
			{"at": 0.28, "name": "赤核", "sub": "高温狂暴！寒冰与碎冰双倍重伤", "speed": 1.25, "gap": [1.2, 1.8], "rocks": 5, "tint": "#ff7850",
				"enter": "shield", "moves": ["fire_orb", "storm", "wave", "slam"]},
		],
	},
	"frostlord": {
		"title": "极寒暴君", "warn": "抗寒冰且冻结周边炮塔！换喷火、龙息或榴弹融化破防", "trophy": "frost_heart",
		"drops": ["frag", "ammo_crate", "armor"], "shield": 0.18, "slam_scale": 1.1, "element": "ice",
		"phases": [
			{"at": 1.0, "name": "霜甲", "sub": "抗冰怕火，点燃可融化极寒光环并解冻炮塔", "speed": 1.0, "gap": [2.0, 2.8], "rocks": 2,
				"moves": ["ice_orb", "fan", "slam"]},
			{"at": 0.58, "name": "冰封", "sub": "用火焰或爆炸融爆冰球可触发 3 秒破防", "speed": 1.08, "gap": [1.5, 2.2], "tint": "#b0f0ff",
				"enter": "shield", "call": ["tank", "spitter"], "moves": ["ice_orb", "shield", "wave", "call"]},
			{"at": 0.25, "name": "永冬", "sub": "寒潮来袭，保持火焰灼烧压制冰盾", "speed": 1.18, "gap": [1.2, 1.8], "tint": "#88e0ff",
				"enter": "ice_orb", "moves": ["ice_orb", "wave", "fan", "storm"]},
		],
	},
	"voltking": {
		"title": "雷暴巨兽", "warn": "吸收电弧回盾且瘫痪炮塔！换狙击、霰弹或回旋镖破核", "trophy": "volt_coil",
		"drops": ["flash", "ammo_crate", "damage"], "shield": 0.14, "slam_scale": 1.0, "element": "volt",
		"phases": [
			{"at": 1.0, "name": "蓄电", "sub": "切勿用电弧打它，物理狙击/霰弹/回旋镖克制", "speed": 1.05, "gap": [1.9, 2.6],
				"moves": ["charge", "emp_pulse", "wave"]},
			{"at": 0.58, "name": "磁暴", "sub": "打断脉冲或连冲可反向超频我方全部炮塔 5 秒", "speed": 1.2, "gap": [1.5, 2.1], "tint": "#c8b0ff",
				"enter": "emp_pulse", "break": 280.0, "moves": ["emp_pulse", "charge2", "bungee", "wave"]},
			{"at": 0.28, "name": "天雷", "sub": "高机动雷霆连冲，闪光弹一击破防", "speed": 1.32, "gap": [1.2, 1.7], "tint": "#b090ff",
				"enter": "bungee", "break": 260.0, "moves": ["charge2", "emp_pulse", "bungee", "storm"]},
		],
	},
	"ironmech": {
		"title": "铁幕机甲", "warn": "防爆抗重狙！用电弧过载，或冲锋枪高频连射 15 发烧毁力场", "trophy": "mech_chip",
		"drops": ["inf_ammo", "armor", "ammo_crate"], "shield": 0.16, "slam_scale": 1.2, "element": "mech",
		"phases": [
			{"at": 1.0, "name": "铁幕", "sub": "抗爆炸与单发重伤；电弧 2 倍过载、高频连射破场", "speed": 1.0, "gap": [2.0, 2.8], "rocks": 3,
				"moves": ["car_toss", "slam", "rocks"]},
			{"at": 0.58, "name": "压制", "sub": "连射 15 发或电弧扫射即可烧毁力场触发 3 秒破防", "speed": 1.08, "gap": [1.5, 2.2], "rocks": 4, "tint": "#b8c8e0",
				"enter": "shield", "call": ["shielder", "tank"], "moves": ["car_toss", "shield", "call", "wave"]},
			{"at": 0.25, "name": "过载", "sub": "全弹发射！冲锋枪与电弧塔全力倾泻", "speed": 1.2, "gap": [1.2, 1.8], "rocks": 5, "tint": "#ffc890",
				"enter": "car_toss", "moves": ["car_toss", "storm", "wave", "slam"]},
		],
	},
}

## 特殊波的数值：酸雨每隔几秒落几滴。
const ACID_RAIN_GAP := 2.8
const ACID_RAIN_COUNT := 4
const ACID_RAIN_DAMAGE := 12.0
## Boss 在场时酸雨变稀：间隔乘这个倍数，每轮少落一滴。
const ACID_RAIN_BOSS_GAP := 1.5

## 三张地图。布局见 map_layouts.gd（废墟街区在 world_map.gd 里程序生成）。
## coins 开局金币，base_scale 基地受伤系数，group 一批僵尸从同一方向来的数量（越小越容易被包抄），
## group_grow 每隔几波多一只，look_gain 和 look_limit 控制镜头往准星方向看多远，
## count_scale 普通僵尸数量倍率（精英和 Boss 不变），spawn_pace 出怪间隔倍率（越小越密）。
const MAP_ORDER: Array[String] = ["ruins", "parking", "alley", "subway"]
const MAPS := {
	"ruins": {
		"name": "废墟街区", "tag": "攻守均衡", "ground": "grass", "tint": "#ffffff", "mini": "#14210f",
		"desc": ["完整的围墙和四条大路，树和废车能挡子弹。", "僵尸一批批从一个方向来，攻守均衡。", "第一次玩选这里。"],
		"coins": 130, "base_scale": 0.31, "count_scale": 1.0, "spawn_pace": 1.0, "group": [3, 5], "group_grow": 2, "look_gain": 0.2, "look_limit": 160.0,
		"preview": {"floor": "#4e7a3c", "road": "#3c3e46", "solid": "#2c3a22", "prop": "#2e5226"},
	},
	"parking": {
		"name": "露天停车场", "tag": "开阔易被包抄 · 尸群更多", "ground": "asphalt", "tint": "#fff4e0", "mini": "#23232a",
		"desc": ["障碍少，视线开阔，镜头能看得更远，枪线通畅。", "只有四角矮墙，僵尸不断换方向，很容易被包抄。", "尸群更多，基地也更不经打，要四面都照顾到。"],
		"coins": 120, "base_scale": 0.53, "count_scale": 1.15, "spawn_pace": 0.85, "group": [1, 2], "group_grow": 6, "look_gain": 0.42, "look_limit": 260.0,
		"preview": {"floor": "#44464e", "road": "#44464e", "solid": "#26262c", "prop": "#a8a498"},
	},
	"alley": {
		"name": "窄巷迷宫", "tag": "狭窄适合卡位 · 开局多 20 金币", "ground": "cobble", "tint": "#dce6ff", "mini": "#191c26",
		"desc": ["楼房夹着两三格宽的巷子，僵尸排成长队来。", "一座炮塔卡住路口就很值，手雷和电弧也打得满。", "但小心被前后堵死，跑之前先看小地图。"],
		"coins": 150, "base_scale": 0.3, "count_scale": 0.88, "spawn_pace": 1.05, "group": [4, 7], "group_grow": 2, "look_gain": 0.2, "look_limit": 160.0,
		"preview": {"floor": "#6a645c", "road": "#6a645c", "solid": "#2a2833", "prop": "#4a7a58"},
	},
	"subway": {
		"name": "地铁站台", "tag": "高压电网 · 南北双通道", "ground": "concrete", "tint": "#d8e2f0", "mini": "#1a202c",
		"summary": "南北站台双通道，两道高压电网，炸药桶每波补充。",
		"desc": ["南北站台各有一道高压电网，两只僵尸同时进入就会放电。", "利用列车挡住侧面进攻，站台上的炸药桶每波补充。"],
		"coins": 135, "base_scale": 0.36, "count_scale": 1.04, "spawn_pace": 0.96, "group": [3, 5], "group_grow": 3, "look_gain": 0.25, "look_limit": 184.0,
		"preview": {"floor": "#424c5a", "road": "#202832", "solid": "#293241", "prop": "#788da2", "safety": "#d7b449"},
	},
}

## 危险等级 0~5：0 是原版难度。每级僵尸血量 +10%、伤害 +6%、金币 +5%、分数倍率 +0.1；
## 2 级起出现精英的波每种精英多 1 只，4 级起多 2 只。通关危险 N-1 才解锁 N（Save.max_danger）。
const MAX_DANGER := 5
## 契约：开局前可叠加勾选，每个加一点分数倍率。效果见 player.setup、shop_catalog、spawn_count 和 zombie。
const CONTRACT_ORDER: Array[String] = ["no_smg", "no_turret", "glass", "swarm", "regen"]
const CONTRACTS := {
	"no_smg": {"name": "禁冲锋枪", "desc": "开局没有冲锋枪，商店也不卖", "mult": 0.3},
	"no_turret": {"name": "禁炮塔", "desc": "不能放炮塔", "mult": 0.2},
	"glass": {"name": "玻璃大炮", "desc": "最大生命 ×0.7", "mult": 0.25},
	"swarm": {"name": "尸潮契约", "desc": "普通僵尸数量 ×1.2", "mult": 0.2},
	"regen": {"name": "不灭", "desc": "僵尸 3 秒没挨打就回血，冰火压得住", "mult": 0.3},
}
const GLASS_HP := 0.7
const SWARM_COUNT := 1.2
## 不灭契约：普通僵尸多久没挨打开始回血、每秒回最大生命的比例。Boss 不回。
const REGEN_DELAY := 3.0
const REGEN_RATE := 0.04

## 随机事件。slot 为 weather 的持续整波、开打前预警；slot 为 incident 的是波中或波前的一次性事件。
## skip 列出不触发的波次：第 11 波「黑夜降临」不再叠夜战，第 12 波「断电之夜」不再叠电磁干扰。
## 第 8、12 波已有特殊天气，不叠 weather；Boss 波要看清红圈，只可能有补给空投。规则见 event_allowed。
const EVENT_ORDER: Array[String] = ["night", "storm", "fog", "airdrop", "vanguard", "emp"]
const EVENTS := {
	"night": {
		"name": "夜战", "slot": "weather", "color": "#a8b4ff", "min_wave": 3, "skip": [11],
		"sub": "只看得清身边和准星处；僵尸加速，但金币 +25%", "chip": "僵尸快 金币多",
		"zombie_speed": 1.18, "coin_mult": 1.25, "tint": "#c8d0ff",
	},
	"storm": {
		"name": "暴雨", "slot": "weather", "color": "#80c8ff", "min_wave": 2,
		"sub": "都走得慢，水洼打滑，爆炸变小；电弧枪伤害 +35%", "chip": "水洼滑 电弧强",
		"zombie_speed": 0.92, "player_speed": 0.88, "splash": 0.75, "arc": 1.35, "pool_decay": 1.8, "tint": "#c0d4e8",
	},
	"fog": {
		"name": "大雾", "slot": "weather", "color": "#d0d8d8", "min_wave": 3,
		"sub": "看不远，炮塔射程变短；僵尸也更难发现你", "chip": "僵尸难发现你",
		"aggro": 0.65, "turret_range": 0.7, "tint": "#e8ecec",
	},
	"airdrop": {
		"name": "补给空投", "slot": "incident", "color": "#ffe060", "min_wave": 2, "warn_t": 3.0,
		"sub": "运输机飞过，地图边缘有补给箱，限时去捡！", "chip": "去捡补给箱",
	},
	"vanguard": {
		"name": "先遣尸群", "slot": "incident", "color": "#ff9070", "min_wave": 4, "warn_t": 1.5,
		"sub": "有一小撮僵尸提前摸过来了，从%s来，本波总数不变", "chip": "",
	},
	"emp": {
		"name": "电磁干扰", "slot": "incident", "skip": [13], "color": "#70e8ff", "min_wave": 4, "warn_t": 3.0,
		"sub": "炮塔和雷达快要失灵了，靠你顶一会儿，恢复后炮塔过载", "chip": "炮塔停火 雷达失灵",
	},
}
const EVENT_WEATHER_CHANCE := 0.4
const EVENT_INCIDENT_CHANCE := 0.55
## 补给箱：落地后能留多久，开箱给多少钱。
const CRATE_LIFE := 25.0
const CRATE_COINS := 35
const CRATE_COINS_PER_WAVE := 7
const CRATE_ITEMS: Array[String] = ["medkit", "armor", "frag", "sticky", "flash", "decoy", "ammo_crate", "inf_ammo", "speed", "damage"]
## 水洼：玩家打滑（加速度倍率），僵尸踩水再慢一点。
const WET_TRACTION := 0.22
const WET_ZOMBIE_SPEED := 0.8
## 电磁干扰：停火多久，之后过载多久、射速倍率。
const EMP_JAM_TIME := 9.0
const EMP_OVERCLOCK_TIME := 5.0
const EMP_OVERCLOCK_RATE := 0.6
## 先遣尸群：从本波队列里提前放多少只，倒计时加长多少秒。
const VANGUARD_COUNT := 6
const VANGUARD_EXTRA_TIME := 3.0

## 手工设计的 15 波节奏：偶数波打 Boss，奇数波是普通波，第 15 波尸王终局；第 8、12 波是特殊波。
## 八道 Boss：裂颚先锋 2、屠夫 4、覆甲巨像 6、瘟疫母体 8（酸雨）、再生坟主 10、掘地领主 12（断电）、镜面女皇 14、尸王 15。
const WAVES := [
	{"name": "先头部队", "walker": 10},
	{"name": "裂颚先锋", "walker": 6, "runner": 2, "vanguard": 1, "hint": "红色通道是冲撞路线，红圈是重砸，看到就侧向闪开"},
	{"name": "毒液来袭", "walker": 12, "runner": 4, "spitter": 3},
	{"name": "屠夫现身", "walker": 6, "runner": 4, "exploder": 1, "boss": 1},
	{"name": "会爆炸的家伙", "walker": 13, "runner": 5, "spitter": 2, "exploder": 4, "splitter": 2},
	{"name": "覆甲巨像", "walker": 8, "runner": 4, "tank": 1, "colossus": 1, "hint": "先燃后冻可淬火破甲，短时间内所有武器都能打出全伤害"},
	{"name": "铁壁", "walker": 14, "runner": 7, "spitter": 3, "tank": 2, "shielder": 3},
	{"name": "瘟疫酸雨", "walker": 12, "runner": 6, "spitter": 4, "exploder": 2, "splitter": 3, "plague": 1, "special": "acid_rain", "hint": "酸雨里瘟疫母体来了：红圈落酸液，绿圈是毒雾"},
	{"name": "火药桶", "walker": 14, "runner": 10, "exploder": 10, "tank": 2, "summoner": 2},
	{"name": "再生坟主", "walker": 12, "runner": 6, "spitter": 2, "exploder": 2, "graveborn": 1, "hint": "先挂上冰或火压住再生，再集火"},
	{"name": "黑夜降临", "walker": 28, "runner": 16, "spitter": 5, "exploder": 6, "tank": 3, "screamer": 3, "balloon": 2},
	{"name": "断电之夜", "walker": 18, "runner": 12, "spitter": 5, "exploder": 5, "tank": 4, "shielder": 4, "stalker": 6, "burrowlord": 1, "special": "blackout",
		"hint": "土堆和黄圈是掘地领主，断电时更难发现——用榴弹、火或闪光逼它出土"},
	{"name": "尸潮", "hint": "两波尸潮，中间抓紧换弹", "walker": 34, "runner": 21, "spitter": 5, "exploder": 6, "tank": 4, "splitter": 4, "balloon": 4, "screamer": 2},
	{"name": "镜面女皇", "walker": 14, "runner": 10, "spitter": 4, "exploder": 4, "mirror": 1, "hint": "别正面点射，绕后或用榴弹、电弧、火焰"},
	{"name": "最终围城", "walker": 22, "runner": 16, "spitter": 5, "exploder": 6, "tank": 3, "shielder": 3, "stalker": 3, "overlord": 1},
]

const ENDLESS_BOSSES: Array[String] = [
	"colossus", "mother", "magma", "frostlord", "grave", "voltking", "burrower", "ironmech", "empress", "butcher",
]
## 无尽波的 Boss 名称映射到现有僵尸种类，沿用原本的素材和阶段配置。
const ENDLESS_BOSS_SPAWN := {
	"colossus": "colossus", "mother": "plague", "grave": "graveborn", "burrower": "burrowlord",
	"empress": "mirror", "butcher": "boss", "king": "overlord",
	"magma": "magma", "frostlord": "frostlord", "voltking": "voltking", "ironmech": "ironmech",
}


func weapon_stats(id: String, level: int) -> Dictionary:
	var s: Dictionary = WEAPONS[id].duplicate()
	var l := level - 1
	s["level"] = level
	s["damage"] = float(s["damage"]) * (1.0 + 0.24 * l)
	s["cooldown"] = float(s["cooldown"]) * pow(0.94, l)
	s["reload"] = float(s["reload"]) * pow(0.92, l)
	s["mag"] = roundi(int(s["mag"]) * (1.0 + 0.2 * l))
	match id:
		"pistol":
			s["pierce"] = l / 2
		"shotgun":
			s["pellets"] = int(s["pellets"]) + l
		"smg":
			s["spread"] = float(s["spread"]) * pow(0.88, l)
		"sniper":
			s["pierce"] = int(s["pierce"]) + l
		"flamer":
			s["range"] = float(s["range"]) + 6.0 * l
		"grenade":
			s["radius"] = float(s["radius"]) + 3.0 * l
		"arc":
			s["chain"] = int(s["chain"]) + l
		"cryo":
			s["chill"] = float(s["chill"]) + 0.03 * l
		"boomerang":
			s["mag"] = 1 + l / 2
			s["range"] = float(s["range"]) + 10.0 * l
	return s


## 这把枪能进化成什么，没有返回空串。
func evolution_of(weapon: String) -> String:
	for id: String in EVOLUTIONS.keys():
		if EVOLUTIONS[id]["base"] == weapon:
			return id
	return ""


## level 为 0 表示还没解锁，这时返回解锁价。
func upgrade_cost(id: String, level: int) -> int:
	if level <= 0:
		return int(WEAPONS[id]["unlock_cost"])
	return int(WEAPONS[id]["upgrade_cost"]) * level


## 掷一次击杀掉落，返回掉落表里的一项，没掉东西返回空字典。
func roll_drop(zombie_kind: String) -> Dictionary:
	if is_boss(zombie_kind):
		return {"item": BOSS_DROPS[randi() % BOSS_DROPS.size()]}
	var mult := 2.0 if zombie_kind == "tank" else 1.0
	if bool(ZOMBIES[zombie_kind].get("elite", false)):
		mult = ELITE_DROP_MULT
	var roll := randf()
	for entry: Dictionary in DROPS:
		roll -= float(entry["chance"]) * mult
		if roll < 0.0:
			return entry
	return {}


## 把一波的配置展开成乱序的出怪队列；Boss 压轴在队列中段之后出现。
func build_spawn_queue(wave: int) -> Array[String]:
	var cfg: Dictionary = WAVES[clampi(wave - 1, 0, WAVES.size() - 1)]
	var queue: Array[String] = []
	var counts: Dictionary = wave_spawn_counts(cfg, wave)
	for kind: String in ZOMBIES.keys():
		if is_boss(kind):
			continue
		for i in int(counts.get(kind, 0)):
			queue.append(kind)
	queue.shuffle()
	for kind: String in BOSSES.keys():
		for i in int(cfg.get(kind, 0)):
			var at := queue.size() / 2 + i * 12
			queue.insert(mini(at, queue.size()), kind)
	return queue


func endless_hp_mult(wave: int) -> float:
	return 1.0 if wave <= MAX_WAVE else pow(1.13, float(wave - MAX_WAVE))


func endless_speed_mult(wave: int) -> float:
	return minf(1.4, 1.0 + 0.025 * float(maxi(wave - MAX_WAVE, 0)))


func endless_boss_kinds(wave: int) -> Array[String]:
	if wave <= MAX_WAVE:
		return []
	if wave % 5 == 0:
		return ["king"]
	if wave % 2 != 0:
		return []
	var round_index := (wave - MAX_WAVE - 1) / 2
	var first := round_index % ENDLESS_BOSSES.size()
	var offset := 1 + (round_index / ENDLESS_BOSSES.size()) % (ENDLESS_BOSSES.size() - 1)
	return [ENDLESS_BOSSES[first], ENDLESS_BOSSES[(first + offset) % ENDLESS_BOSSES.size()]]


## 每波都有所有精英类型，杂兵占多数，远程与重型敌人的数量增长较慢。
func build_endless_queue(wave: int, rng: RandomNumberGenerator) -> Array[String]:
	var queue: Array[String] = []
	if wave <= MAX_WAVE:
		return queue
	var cfg := _endless_spawn_config(wave)
	var counts: Dictionary = wave_spawn_counts(cfg, wave)
	for kind: String in cfg.keys():
		if is_boss(kind):
			continue
		for i in int(counts.get(kind, 0)):
			queue.append(kind)
	for i in range(queue.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var kind := queue[i]
		queue[i] = queue[j]
		queue[j] = kind
	# 出怪从队尾取。两位 Boss 错开几批出现，场上仍会重叠。
	var boss_index := 0
	for kind: String in endless_boss_kinds(wave):
		queue.insert(queue.size() / 2 - boss_index * 8, String(ENDLESS_BOSS_SPAWN[kind]))
		boss_index += 1
	return queue


func _endless_spawn_config(wave: int) -> Dictionary:
	var extra := wave - MAX_WAVE
	var cfg := {
		"walker": 28 + extra, "runner": 19 + extra, "spitter": 6 + extra / 3,
		"exploder": 7 + extra / 3, "tank": 3 + extra / 4,
	}
	var elite_index := 0
	for kind: String in ZOMBIES.keys():
		if bool(ZOMBIES[kind].get("elite", false)):
			cfg[kind] = 2 + (extra + elite_index) / 6
			elite_index += 1
	for kind: String in endless_boss_kinds(wave):
		cfg[ENDLESS_BOSS_SPAWN[kind]] = 1
	return cfg


## 一波里某种杂兵出几只。当前地图的 count_scale 和尸潮契约只缩放普通僵尸；
## 精英是逐波设计好的，只有高危险等级给已有的精英加只数。
## 第 6 波起中后期加压。第 1-5 波保持原样。
func midlate_count_mult(wave: int) -> float:
	if wave < 6:
		return 1.0
	var capped := mini(wave, MAX_WAVE)
	return 1.15 + 0.10 * float(capped - 6) / float(MAX_WAVE - 6)


func midlate_hp_mult(wave: int) -> float:
	if wave < 6:
		return 1.0
	var capped := mini(wave, MAX_WAVE)
	return 1.10 + 0.10 * float(capped - 6) / float(MAX_WAVE - 6)


func midlate_boss_hp_mult(wave: int) -> float:
	return 1.15 if wave >= 6 else 1.0


## 按波次放大普通怪（含精英）数量，Boss 不计入。用最大余数法，保证总数接近目标倍率。
func wave_spawn_counts(cfg: Dictionary, wave: int) -> Dictionary:
	var counts := {}
	var kinds: Array[String] = []
	var total := 0
	for kind: String in ZOMBIES.keys():
		if is_boss(kind):
			continue
		var c := spawn_count(cfg, kind)
		if c > 0:
			counts[kind] = c
			kinds.append(kind)
			total += c
	var mult := midlate_count_mult(wave)
	if mult <= 1.0 or total <= 0:
		return counts
	var target := roundi(float(total) * mult)
	var floors := {}
	var fracs: Array = []
	var used := 0
	for kind: String in kinds:
		var exact := float(counts[kind]) * mult
		var base := int(floor(exact))
		floors[kind] = base
		used += base
		fracs.append([exact - float(base), kind])
	fracs.sort_custom(func(a: Array, b: Array) -> bool:
		if not is_equal_approx(float(a[0]), float(b[0])):
			return float(a[0]) > float(b[0])
		return String(a[1]) < String(b[1])
	)
	var i := 0
	while used < target and not fracs.is_empty():
		var kind: String = String(fracs[i % fracs.size()][1])
		floors[kind] = int(floors[kind]) + 1
		used += 1
		i += 1
	return floors


func spawn_count(cfg: Dictionary, kind: String) -> int:
	var count := int(cfg.get(kind, 0))
	if bool(ZOMBIES[kind].get("elite", false)):
		if count > 0:
			count += danger_extra_elites(Save.danger)
	else:
		var scale := float(MAPS[Save.map_id]["count_scale"])
		if Save.contracts.has("swarm"):
			scale *= SWARM_COUNT
		count = roundi(count * scale)
	return count


## 商店情报：这一波叫什么、提示、有哪些怪（最多 5 项，多的并成「其他」）、Boss 是谁。
## 有弱点标签的怪（精英、坦克）优先列出，普通杂兵按数量补齐。
func wave_preview(wave: int) -> Dictionary:
	var cfg: Dictionary = _endless_spawn_config(wave) if wave > MAX_WAVE else WAVES[clampi(wave - 1, 0, WAVES.size() - 1)]
	var boss_kind := ""
	var all: Array = []
	var counts: Dictionary = wave_spawn_counts(cfg, wave)
	for kind: String in ZOMBIES.keys():
		if is_boss(kind):
			if cfg.has(kind):
				boss_kind = kind
			continue
		var n := int(counts.get(kind, 0))
		if n > 0:
			all.append({"id": kind, "name": short_name(kind), "count": n, "weak": String(ZOMBIES[kind].get("weak", ""))})
	var ranked := all.duplicate()
	ranked.sort_custom(func(a, b):
		if (a["weak"] != "") != (b["weak"] != ""):
			return a["weak"] != ""
		return int(a["count"]) > int(b["count"]))
	var kinds: Array = []
	if ranked.size() <= PREVIEW_KINDS:
		kinds = ranked
	else:
		kinds = ranked.slice(0, PREVIEW_KINDS - 1)
		var rest := 0
		for e: Dictionary in ranked.slice(PREVIEW_KINDS - 1):
			rest += int(e["count"])
		kinds.append({"id": "other", "name": "其他", "count": rest, "weak": ""})
	# 显示时按图鉴顺序排，「其他」放最后
	var order: Array = ZOMBIES.keys()
	kinds.sort_custom(func(a, b): return (order.find(a["id"]) if a["id"] != "other" else 999) < (order.find(b["id"]) if b["id"] != "other" else 999))
	return {"name": wave_name(wave), "hint": wave_hint(wave), "kinds": kinds, "boss_kind": boss_kind}


## 情报栏里的短名：去掉「僵尸」后缀，Boss 用称号。
func short_name(kind: String) -> String:
	if BOSSES.has(kind):
		return String(BOSSES[kind]["title"])
	return String(ZOMBIES[kind]["name"]).trim_suffix("僵尸")


func weakness(kind: String) -> String:
	return String(ZOMBIES[kind].get("weak", ""))


func boss_resist(kind: String) -> String:
	if ZOMBIES.has(kind) and String(ZOMBIES[kind].get("resist", "")) != "":
		return String(ZOMBIES[kind]["resist"])
	if kind == "colossus":
		return "手枪/冲锋枪"
	if kind == "mirror":
		return "正面直射"
	if kind == "burrowlord":
		return "钻地免直射"
	return ""


func danger_hp_mult(d: int) -> float:
	return 1.0 + 0.1 * d


func danger_damage_mult(d: int) -> float:
	return 1.0 + 0.06 * d


func danger_coin_mult(d: int) -> float:
	return 1.0 + 0.05 * d


func danger_score_mult(d: int) -> float:
	return 1.0 + 0.1 * d


func danger_extra_elites(d: int) -> int:
	return floori(d / 2.0)


func contract_mult(list: Array) -> float:
	var m := 1.0
	for id: String in list:
		m += float(CONTRACTS[id]["mult"])
	return m


## 结算分数的总倍率：危险倍率 × 契约倍率。
func run_mult(d: int, list: Array) -> float:
	return danger_score_mult(d) * contract_mult(list)


## 倍率写成「×1.8」「×2.25」「×2」，去掉多余的 0。
func mult_text(m: float) -> String:
	return "×" + _short_num(m)


func _short_num(x: float) -> String:
	return ("%.2f" % x).rstrip("0").rstrip(".")


func danger_desc(d: int) -> String:
	if d <= 0:
		return "危 0：原版难度"
	var line := "危 %d：僵尸血量 ×%s 伤害 ×%s 金币 ×%s" % [d, _short_num(danger_hp_mult(d)), _short_num(danger_damage_mult(d)), _short_num(danger_coin_mult(d))]
	if danger_extra_elites(d) > 0:
		line += " 精英各 +%d" % danger_extra_elites(d)
	return line


func is_boss(kind: String) -> bool:
	return bool(ZOMBIES[kind].get("is_boss", false))


func wave_special(wave: int) -> String:
	return String(WAVES[clampi(wave - 1, 0, WAVES.size() - 1)].get("special", ""))


func wave_hint(wave: int) -> String:
	return String(WAVES[clampi(wave - 1, 0, WAVES.size() - 1)].get("hint", ""))


func wave_name(wave: int) -> String:
	if wave > MAX_WAVE:
		return "无尽围城"
	return String(WAVES[clampi(wave - 1, 0, WAVES.size() - 1)]["name"])


func hp_scale(wave: int) -> float:
	return 1.0 + (wave - 1) * 0.065


func damage_scale(wave: int) -> float:
	return 1.0 + (wave - 1) * 0.04


func speed_scale(wave: int) -> float:
	return 1.0 + (wave - 1) * 0.013


func spawn_interval(wave: int) -> float:
	return maxf(0.58, 1.58 - wave * 0.07) * float(MAPS[Save.map_id]["spawn_pace"])


func wave_bonus(wave: int) -> int:
	return 88 + wave * 29


func boss_wave(wave: int) -> bool:
	if wave > MAX_WAVE:
		return not endless_boss_kinds(wave).is_empty()
	var cfg: Dictionary = WAVES[clampi(wave - 1, 0, WAVES.size() - 1)]
	for kind: String in BOSSES.keys():
		if cfg.has(kind):
			return true
	return false


## 这一波能不能触发这个事件，避开和特殊波、Boss 波重复或冲突的组合。
func event_allowed(id: String, wave: int) -> bool:
	var spec: Dictionary = EVENTS[id]
	if wave < int(spec["min_wave"]) or (spec.get("skip", []) as Array).has(wave):
		return false
	if boss_wave(wave):
		return id == "airdrop"
	if wave_special(wave) != "":
		return spec["slot"] != "weather" and id != "emp"
	return true


# ---------------------------------------------------------------------------
# Sprint 3：肉鸽三选一天赋、多兵种炮塔、五大幸存者职业与 Boss 连战
# ---------------------------------------------------------------------------

const PERK_ORDER: Array[String] = [
	"dash_arc", "dash_reset", "reload_nova", "last_stand",
	"ricochet", "blast_suit", "turret_sync", "turret_nova",
	"auto_repair", "vamp_armor", "gold_magnet", "overclock",
	"chain_bounce", "shatter_blast", "reload_fire", "crit_pierce",
	"quench_surge", "greed_pact",
]
const PERKS := {
	"dash_arc": {
		"name": "雷霆冲刺", "tag": "冲刺", "color": "#80e0ff",
		"desc": "冲刺瞬间向周围释放连锁电弧，麻痹并灼伤尸群",
	},
	"dash_reset": {
		"name": "疾风追猎", "tag": "冲刺", "color": "#70f0c8",
		"desc": "每次击杀减少冲刺冷却 0.28 秒，越战越灵活",
	},
	"reload_nova": {
		"name": "换弹震波", "tag": "射击", "color": "#ffd070",
		"desc": "开始换弹时释放环形震波，击退并震伤贴脸僵尸",
	},
	"last_stand": {
		"name": "孤注一掷", "tag": "射击", "color": "#ff8860",
		"desc": "弹匣最后 25% 子弹伤害 +60%，暴击金光爆发",
	},
	"ricochet": {
		"name": "贯穿弹头", "tag": "射击", "color": "#ffe880",
		"desc": "所有实弹额外穿透 +1 只僵尸且伤害 +12%",
	},
	"blast_suit": {
		"name": "防爆装甲", "tag": "爆破", "color": "#ff9a50",
		"desc": "免疫自己的手雷与榴弹自伤，且爆炸伤害 +15%",
	},
	"turret_sync": {
		"name": "火力共振", "tag": "防线", "color": "#88f098",
		"desc": "你开火时场上所有炮塔射速 +25%，火力叠加",
	},
	"turret_nova": {
		"name": "自爆防线", "tag": "防线", "color": "#ff6a6a",
		"desc": "炮塔被摧毁时触发大范围闪光眩晕与高伤自爆",
	},
	"auto_repair": {
		"name": "维修无人机", "tag": "防线", "color": "#78d8ff",
		"desc": "每 4 秒自动修复基地 +10 血及最残受损围墙与炮塔",
	},
	"vamp_armor": {
		"name": "嗜血护甲", "tag": "生存", "color": "#c8d8f0",
		"desc": "每击杀 10 只僵尸恢复 5 点护甲，持久续航",
	},
	"gold_magnet": {
		"name": "黄金磁铁", "tag": "经济", "color": "#ffe060",
		"desc": "拾取范围翻倍，且连杀达到 10 以上时金币 +30%",
	},
	"overclock": {
		"name": "肾上腺素", "tag": "生存", "color": "#e0a0ff",
		"desc": "移动速度 +12%，所有武器换弹速度加快 25%",
	},
	"chain_bounce": {
		"name": "弹射弹头", "tag": "射击", "color": "#ffd868",
		"desc": "实弹命中后向附近敌人弹射 1 次（65%伤害），射速 -12%",
	},
	"shatter_blast": {
		"name": "碎冰爆裂", "tag": "联动", "color": "#78f0ff",
		"desc": "触发「碎冰」时引发冰霜爆裂，溅射冻结周围僵尸",
	},
	"reload_fire": {
		"name": "换弹火环", "tag": "联动", "color": "#ff8844",
		"desc": "开始换弹时脚下释放火环点燃贴脸僵尸，可配合寒冰淬火",
	},
	"crit_pierce": {
		"name": "穿甲暴击", "tag": "射击", "color": "#ffe870",
		"desc": "实弹 20% 概率暴击（伤害 ×1.55）并大幅穿透覆甲减伤",
	},
	"quench_surge": {
		"name": "淬火超载", "tag": "联动", "color": "#ffaa60",
		"desc": "触发「淬火」时额外造成 45 点爆发伤害并回复 4 点护甲",
	},
	"greed_pact": {
		"name": "贪婪契约", "tag": "经济", "color": "#ffcf48",
		"desc": "击杀金币 +35%，但生命上限 -15（高风险高回报）",
	},
}


func roll_perks(owned: Array[String], rng: RandomNumberGenerator, count := 3, allowed: Array[String] = []) -> Array[String]:
	var source: Array[String] = allowed if not allowed.is_empty() else PERK_ORDER
	var pool: Array[String] = []
	for id: String in source:
		if PERKS.has(id) and not owned.has(id):
			pool.append(id)
	var out: Array[String] = []
	while out.size() < count and not pool.is_empty():
		var idx := rng.randi_range(0, pool.size() - 1)
		out.append(pool[idx])
		pool.remove_at(idx)
	return out


const WIRE_COST := 35
const MAX_WIRES := 8
const WIRE_MAX_HP := 120.0
const WIRE_SLOW := 0.55
const WIRE_DPS := 6.0

const TURRET_ORDER: Array[String] = ["mg", "frost", "flame", "mortar", "tesla"]
const TURRET_TYPES := {
	"mg": {
		"name": "机枪炮塔", "short": "机枪", "cost_mult": 1.0, "range_base": 118.0, "range_step": 16.0,
		"color": "#a0f0ff", "desc": "高射速单体连射，稳定收割跑怪与破盾",
	},
	"frost": {
		"name": "冰霜炮塔", "short": "冰霜", "cost_mult": 1.15, "range_base": 106.0, "range_step": 14.0,
		"color": "#7ce8ff", "desc": "发射寒冰弹减速冻结，触发炮塔易伤联动",
	},
	"flame": {
		"name": "火焰炮塔", "short": "喷火", "cost_mult": 1.15, "range_base": 86.0, "range_step": 10.0,
		"color": "#ff8844", "desc": "短距扇形喷火持续点燃，配合冰霜触发淬火破甲",
	},
	"mortar": {
		"name": "迫击炮塔", "short": "迫击炮", "cost_mult": 1.3, "range_base": 164.0, "range_step": 18.0,
		"color": "#ffb050", "desc": "无视围墙抛射范围爆炸，清群且逼钻地出土",
	},
	"tesla": {
		"name": "磁暴电塔", "short": "电塔", "cost_mult": 1.25, "range_base": 122.0, "range_step": 14.0,
		"color": "#c896ff", "desc": "释放连跳电弧压制尸群，暴雨湿身伤害翻倍",
	},
}


const HERO_UNLOCK := {
	"demo": "wave_5",
	"hunter": "synergy_20",
}
const PERK_UNLOCK := {
	"crit_pierce": "airdrop_3",
	"greed_pact": "perk_5",
}

const HERO_ORDER: Array[String] = ["captain", "engineer", "elemental", "demo", "hunter"]
const HEROES := {
	"captain": {
		"name": "特警队长", "hp": 100.0, "tint": "#ffffff",
		"desc": "经典均衡：标准 100 生命，手枪/霰弹/冲锋齐备",
	},
	"engineer": {
		"name": "战地工程师", "hp": 90.0, "tint": "#a8f0b8",
		"desc": "炮塔造价 -25%、上限 +2、修墙 -40%，开局多 40 金币",
	},
	"elemental": {
		"name": "元素特工", "hp": 95.0, "tint": "#a8e4ff",
		"desc": "自带冰冻枪与粘弹，冰火持续 +0.6 秒，元素伤害 +20%",
	},
	"demo": {
		"name": "爆破专家", "hp": 105.0, "tint": "#ffc4a0",
		"desc": "自带榴弹枪与 2 颗手雷，爆炸范围 +20%，自伤减半",
	},
	"hunter": {
		"name": "暗影猎手", "hp": 85.0, "tint": "#e0b8ff",
		"desc": "自带回旋镖，移速 +15%，冲刺冷却缩短 40%",
	},
}


const BOSS_RUSH_ORDER: Array[String] = [
	"vanguard", "boss", "magma", "colossus", "frostlord", "plague",
	"voltking", "graveborn", "ironmech", "burrowlord", "mirror", "overlord",
]
const BOSS_RUSH_START_COINS := 360


func boss_rush_wave_count() -> int:
	return BOSS_RUSH_ORDER.size()


func boss_rush_wave_name(wave: int) -> String:
	var idx := clampi(wave - 1, 0, BOSS_RUSH_ORDER.size() - 1)
	var kind := BOSS_RUSH_ORDER[idx]
	return "连战 · %s" % String(BOSSES[kind]["title"])


func build_boss_rush_queue(wave: int, rng: RandomNumberGenerator) -> Array[String]:
	var idx := clampi(wave - 1, 0, BOSS_RUSH_ORDER.size() - 1)
	var boss_kind := BOSS_RUSH_ORDER[idx]
	var q: Array[String] = [boss_kind]
	var escort_count := 4 + idx
	var escorts: Array[String] = ["walker", "runner"]
	if idx >= 2:
		escorts.append("spitter")
	if idx >= 4:
		escorts.append("shielder")
	if idx >= 6:
		escorts.append("screamer")
	for _i in escort_count:
		q.append(escorts[rng.randi_range(0, escorts.size() - 1)])
	return q


# ---------------------------------------------------------------------------
# Sprint 4：成就勋章墙、每日挑战与火力全开常量
# ---------------------------------------------------------------------------

const OVERDRIVE_MAX := 100.0
const OVERDRIVE_DURATION := 6.0

const ACHIEVEMENT_ORDER: Array[String] = [
	"first_blood", "wave_5", "first_clear", "danger_3",
	"endless_20", "boss_rush_clear", "gunsmith", "evolve_one",
	"overdrive_go", "combo_30", "slayer_300", "turret_baron",
	"quench_hit", "shatter_hit", "no_turret_win", "full_squad",
	"synergy_20", "airdrop_3", "perk_5", "evo_boss",
]
const ACHIEVEMENTS := {
	"first_blood": {"name": "初战告捷", "desc": "击杀第一只僵尸", "color": "#a8e090"},
	"wave_5": {"name": "稳住防线", "desc": "单局守过第 5 波尸潮", "color": "#80d8ff", "reward": "解锁职业：爆破专家"},
	"first_clear": {"name": "黎明撤离", "desc": "通关全部 15 波并击败尸王", "color": "#ffe060"},
	"danger_3": {"name": "绝境求生", "desc": "在危险等级 3 及以上通关", "color": "#ff9050"},
	"endless_20": {"name": "无尽守望", "desc": "无尽模式坚持到达第 20 波", "color": "#ff70a0"},
	"boss_rush_clear": {"name": "斩首专家", "desc": "通关全部 12 场 Boss 连战模式", "color": "#ff6050"},
	"gunsmith": {"name": "枪械大师", "desc": "为同一把武器装满 3 个配件", "color": "#80f0ff"},
	"evolve_one": {"name": "终极改造", "desc": "成功进化任意一把满级武器", "color": "#70f0c8"},
	"overdrive_go": {"name": "火力全开", "desc": "首次蓄满并触发狂暴时刻", "color": "#ffd850"},
	"combo_30": {"name": "势不可挡", "desc": "单局达成 30 连杀以上", "color": "#ffb040"},
	"slayer_300": {"name": "尸潮收割", "desc": "单局累计击杀 300 只僵尸", "color": "#e090ff"},
	"turret_baron": {"name": "钢铁防线", "desc": "同场部署至少 6 座炮塔", "color": "#90f0a0"},
	"quench_hit": {"name": "热胀冷缩", "desc": "触发「淬火」元素联动破甲", "color": "#90e8ff"},
	"shatter_hit": {"name": "碎冰重击", "desc": "用霰弹或狙击触发「碎冰」", "color": "#a8f0ff"},
	"no_turret_win": {"name": "孤胆英雄", "desc": "携带「禁炮塔」契约通关", "color": "#ffc070"},
	"full_squad": {"name": "全员出击", "desc": "使用至少 3 个不同职业完成对局", "color": "#d0b0ff"},
	"synergy_20": {"name": "元素宗师", "desc": "单局触发 20 次元素联动（湿身/碎冰/淬火）", "color": "#78f0ff", "reward": "解锁职业：暗影猎手"},
	"airdrop_3": {"name": "空投猎手", "desc": "累计抢下 3 次限时战术空投", "color": "#ffe060", "reward": "解锁改装：穿甲暴击"},
	"perk_5": {"name": "构筑成型", "desc": "单局集齐至少 5 个改装词条", "color": "#ffb870", "reward": "解锁改装：贪婪契约"},
	"evo_boss": {"name": "专克斩首", "desc": "使用任意进化武器亲手击杀 Boss", "color": "#ff8090"},
}


func daily_config(date_str := "") -> Dictionary:
	var day := date_str if date_str != "" else Time.get_date_string_from_system()
	var seed_val := int(day.replace("-", "").to_int())
	if seed_val <= 0:
		seed_val = 20261125
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val * 2654435761
	var mid: String = MAP_ORDER[rng.randi_range(0, MAP_ORDER.size() - 1)]
	var hid: String = HERO_ORDER[rng.randi_range(0, HERO_ORDER.size() - 1)]
	var pool: Array[String] = CONTRACT_ORDER.duplicate()
	var picked: Array[String] = []
	for _i in 2:
		if pool.is_empty():
			break
		var idx := rng.randi_range(0, pool.size() - 1)
		picked.append(pool[idx])
		pool.remove_at(idx)
	picked.sort_custom(func(a, b): return CONTRACT_ORDER.find(a) < CONTRACT_ORDER.find(b))
	return {
		"date": day,
		"seed": seed_val,
		"map_id": mid,
		"hero_id": hid,
		"danger": 1,
		"contracts": picked,
	}
