class_name BlitzData
extends RefCounted

const MATCH_TARGET_SCORE := 14
const FIRST_DOWN_YARDS := 30.0
const FIELD_YARDS := 100.0
const HALFTIME_CHAOS_DURATION := 30.0

enum ArchetypeId {
	SPEEDSTER = 0,
	ENFORCER = 1,
	SHARPSHOOTER = 2,
	PLAYMAKER = 3,
	BLITZ_VIPER = 4,
	IRON_LEGEND = 5,
}

enum RelicId {
	PERMANENT_ON_FIRE = 0,
	EXPLOSIVE_TACKLES = 1,
	MAGNETIC_BALL = 2,
	TELEPORT_PASS = 3,
	GIANT_GOALPOSTS = 4,
	BUMPER_WALLS = 5,
}

enum DuoRelicId {
	SHOCKWAVE_BLITZ = 0,
	WARP_INFERNO = 1,
	PINBALL_FORTRESS = 2,
}

enum HalftimeChaosId {
	NONE = 0,
	GOLDEN_BALL = 1,
	LOW_GRAVITY = 2,
	BUMPER_TURF = 3,
}

enum CurseId {
	GLASS_CANNON = 0,
	SUDDEN_DEATH = 1,
	BLOOD_PACT = 2,
}

enum DifficultyId {
	ROOKIE = 0,
	PRO = 1,
	BLITZ = 2,
}

enum SecretTeamId {
	STANDARD = 0,
	CYBER_TITANS = 1,
	BONE_CRUSHERS = 2,
	SOLAR_FLARES = 3,
}

enum TrophyId {
	FIRST_WIN = 0,
	LONG_BOMB = 1,
	SACK_MASTER = 2,
	STREAK_KING = 3,
	HIGH_ROLLER = 4,
	CHAMPION = 5,
}

enum WeatherPreset {
	CLEAR = 0,
	NIGHT = 1,
	RAIN = 2,
	SNOW = 3,
}

enum OffensePlayId {
	DA_BOMB = 0,
	HAIL_MARY = 1,
	QB_SWEEP = 2,
	SLANT_BLITZ = 3,
	RB_OPTION = 4,
	TE_SEAM = 5,
	FLEA_FLICKER = 6,
	FOUR_VERTS = 7,
	HB_PASS = 8,
	STATUE_OF_LIBERTY = 9,
	SCREEN_PASS = 10,
	QUICK_SLANT = 11,
	DOUBLE_REVERSE = 12,
	SHOVEL_OPTION = 13,
}

enum DefensePlayId {
	MAN_BLITZ = 0,
	COVER_2_ZONE = 1,
	ALL_OUT_RUSH = 2,
	SPY_CONTAIN = 3,
	GOAL_LINE_STUFF = 4,
	PREVENT_DEEP = 5,
	ALL_OUT_ZERO = 6,
	ZONE_BLITZ = 7,
	GOAL_LINE_STAND = 8,
	ROBBER_TRAP = 9,
}

const ARCHETYPES: Array[Dictionary] = [
	{
		"id": ArchetypeId.SPEEDSTER,
		"name": "SPEEDSTER",
		"role_tag": "RB / WR",
		"signature_name": "AFTERBURNER",
		"signature_desc": "BURST SPEED + TACKLE EVADE",
		"base_speed": 350.0,
		"turbo_speed": 540.0,
		"pass_speed": 680.0,
		"tackle_radius": 28.0,
		"tackle_force": 0.75,
		"catch_radius": 34.0,
		"signature_cooldown": 5.5,
		"signature_duration": 1.6,
		"color": Color8(56, 189, 248),
		"unlock_cost": 0,
	},
	{
		"id": ArchetypeId.ENFORCER,
		"name": "ENFORCER",
		"role_tag": "LB / FB",
		"signature_name": "SHOCKWAVE HIT",
		"signature_desc": "HEAVY TACKLE + KNOCKBACK",
		"base_speed": 285.0,
		"turbo_speed": 435.0,
		"pass_speed": 640.0,
		"tackle_radius": 42.0,
		"tackle_force": 1.60,
		"catch_radius": 30.0,
		"signature_cooldown": 6.0,
		"signature_duration": 1.2,
		"color": Color8(239, 68, 68),
		"unlock_cost": 0,
	},
	{
		"id": ArchetypeId.SHARPSHOOTER,
		"name": "SHARPSHOOTER",
		"role_tag": "QB",
		"signature_name": "LASER SPIRAL",
		"signature_desc": "HIGH-VELOCITY BULLET PASS",
		"base_speed": 300.0,
		"turbo_speed": 455.0,
		"pass_speed": 920.0,
		"tackle_radius": 30.0,
		"tackle_force": 0.85,
		"catch_radius": 36.0,
		"signature_cooldown": 4.5,
		"signature_duration": 2.0,
		"color": Color8(250, 204, 21),
		"unlock_cost": 0,
	},
	{
		"id": ArchetypeId.PLAYMAKER,
		"name": "PLAYMAKER",
		"role_tag": "WR / QB",
		"signature_name": "FIELD GENERAL",
		"signature_desc": "TEAM SPEED + CATCH BOOST",
		"base_speed": 325.0,
		"turbo_speed": 490.0,
		"pass_speed": 760.0,
		"tackle_radius": 33.0,
		"tackle_force": 1.00,
		"catch_radius": 42.0,
		"signature_cooldown": 4.0,
		"signature_duration": 2.2,
		"color": Color8(74, 222, 128),
		"unlock_cost": 0,
	},
	{
		"id": ArchetypeId.BLITZ_VIPER,
		"name": "BLITZ VIPER",
		"role_tag": "WR / KR",
		"signature_name": "SONIC JUKE",
		"signature_desc": "HYPER SPEED + TURBO REFILL",
		"base_speed": 365.0,
		"turbo_speed": 555.0,
		"pass_speed": 740.0,
		"tackle_radius": 30.0,
		"tackle_force": 0.90,
		"catch_radius": 40.0,
		"signature_cooldown": 4.8,
		"signature_duration": 1.8,
		"color": Color8(236, 72, 153),
		"unlock_cost": 25,
	},
	{
		"id": ArchetypeId.IRON_LEGEND,
		"name": "IRON LEGEND",
		"role_tag": "QB / LB",
		"signature_name": "TITAN PULSE",
		"signature_desc": "SHOCKWAVE + LASER SPIRAL",
		"base_speed": 310.0,
		"turbo_speed": 485.0,
		"pass_speed": 880.0,
		"tackle_radius": 40.0,
		"tackle_force": 1.50,
		"catch_radius": 36.0,
		"signature_cooldown": 5.0,
		"signature_duration": 1.8,
		"color": Color8(245, 158, 11),
		"unlock_cost": 40,
	},
]

const TEAMS: Array[Dictionary] = [
	{"id": 0, "name": "METRO VIPERS", "tendency": "BLITZ HEAVY", "tip": "FAST PASS RUSH - QUICK SLANTS", "is_boss": false, "defense_speed": 236.0, "tackle_radius": 25.0, "rush_mult": 1.15, "weather": WeatherPreset.NIGHT, "color": Color8(168, 85, 247)},
	{"id": 1, "name": "BAYOU GATORS", "tendency": "BALL HAWK", "tip": "HEAVY TACKLES - USE TURBO", "is_boss": false, "defense_speed": 244.0, "tackle_radius": 28.0, "rush_mult": 1.02, "weather": WeatherPreset.RAIN, "color": Color8(34, 197, 94)},
	{"id": 2, "name": "NEON SHARKS", "tendency": "LOCKDOWN ZONE", "tip": "TIGHT WR COVERAGE - SCRAMBLE", "is_boss": false, "defense_speed": 250.0, "tackle_radius": 25.5, "rush_mult": 0.98, "weather": WeatherPreset.RAIN, "color": Color8(6, 182, 212)},
	{"id": 3, "name": "CANYON BULLS", "tendency": "BLITZ HEAVY", "tip": "AGGRESSIVE LB - PASS TO WR2", "is_boss": false, "defense_speed": 258.0, "tackle_radius": 27.0, "rush_mult": 1.22, "weather": WeatherPreset.CLEAR, "color": Color8(249, 115, 22)},
	{"id": 4, "name": "FROST WOLVES", "tendency": "LOCKDOWN ZONE", "tip": "FAST CBS - BULLET PASSES", "is_boss": false, "defense_speed": 266.0, "tackle_radius": 26.5, "rush_mult": 1.06, "weather": WeatherPreset.SNOW, "color": Color8(147, 197, 253)},
	{"id": 5, "name": "STEEL HAWKS", "tendency": "BALL HAWK", "tip": "ELITE PURSUIT - JUKE INSIDE", "is_boss": false, "defense_speed": 272.0, "tackle_radius": 28.5, "rush_mult": 1.12, "weather": WeatherPreset.CLEAR, "color": Color8(148, 163, 184)},
	{"id": 6, "name": "GRIDIRON TITANS", "tendency": "BOSS JUGGERNAUT", "tip": "BOSS: CRUSHING RUSH + PURSUIT", "is_boss": true, "defense_speed": 286.0, "tackle_radius": 30.0, "rush_mult": 1.24, "weather": WeatherPreset.NIGHT, "color": Color8(239, 68, 68)},
	{"id": 7, "name": "MONSTAR FIVE", "tendency": "BOSS JUGGERNAUT", "tip": "BOSS: HYPER SPEED + LOCKDOWN", "is_boss": true, "defense_speed": 294.0, "tackle_radius": 29.0, "rush_mult": 1.18, "weather": WeatherPreset.NIGHT, "color": Color8(245, 158, 11)},
	{"id": 8, "name": "IRON STRIKERS", "tendency": "BOSS JUGGERNAUT", "tip": "BOSS: IRON WALL + HEAVY HITS", "is_boss": true, "defense_speed": 288.0, "tackle_radius": 31.0, "rush_mult": 1.26, "weather": WeatherPreset.SNOW, "color": Color8(244, 63, 94)},
]

const WEATHER_PRESETS: Array[Dictionary] = [
	{
		"id": WeatherPreset.CLEAR,
		"name": "CLEAR",
		"wind_x": 0.0,
		"ambient_color": Color(0.75, 0.84, 0.96),
		"ambient_energy": 0.95,
		"light_energy": 1.55,
		"fog_enabled": false,
		"fog_color": Color(0.65, 0.78, 0.95),
		"fog_density": 0.0,
	},
	{
		"id": WeatherPreset.NIGHT,
		"name": "NIGHT",
		"wind_x": 0.5,
		"ambient_color": Color(0.28, 0.34, 0.54),
		"ambient_energy": 0.65,
		"light_energy": 1.15,
		"fog_enabled": true,
		"fog_color": Color(0.08, 0.12, 0.22),
		"fog_density": 0.004,
	},
	{
		"id": WeatherPreset.RAIN,
		"name": "RAIN",
		"wind_x": 2.4,
		"ambient_color": Color(0.42, 0.52, 0.64),
		"ambient_energy": 0.75,
		"light_energy": 1.05,
		"fog_enabled": true,
		"fog_color": Color(0.24, 0.32, 0.44),
		"fog_density": 0.008,
	},
	{
		"id": WeatherPreset.SNOW,
		"name": "SNOW",
		"wind_x": -2.0,
		"ambient_color": Color(0.78, 0.86, 0.98),
		"ambient_energy": 0.90,
		"light_energy": 1.25,
		"fog_enabled": true,
		"fog_color": Color(0.68, 0.76, 0.88),
		"fog_density": 0.009,
	},
]

const RELICS: Array[Dictionary] = [
	{"id": RelicId.PERMANENT_ON_FIRE, "name": "PERMANENT ON FIRE", "tag": "SPEED + TURBO", "desc1": "+18% MOVE SPEED", "desc2": "MAX TURBO ALWAYS ON", "color": Color8(249, 115, 22)},
	{"id": RelicId.EXPLOSIVE_TACKLES, "name": "EXPLOSIVE TACKLES", "tag": "BLAST + STUN", "desc1": "BLAST ON CONTACT (1/PLAY)", "desc2": "+50% SIG SHOCKWAVE", "color": Color8(239, 68, 68)},
	{"id": RelicId.MAGNETIC_BALL, "name": "MAGNETIC BALL", "tag": "CATCH + HOMING", "desc1": "+65% CATCH RADIUS", "desc2": "PASSES CURVE TO WR", "color": Color8(56, 189, 248)},
	{"id": RelicId.TELEPORT_PASS, "name": "TELEPORT PASS", "tag": "INSTANT WARP", "desc1": "PASSES WARP TO WR", "desc2": "ZERO FLIGHT TIME", "color": Color8(168, 85, 247)},
	{"id": RelicId.GIANT_GOALPOSTS, "name": "GIANT GOALPOSTS", "tag": "90YD GOAL + PTS", "desc1": "TD AT 90 YARD LINE", "desc2": "+2 BONUS TD POINTS", "color": Color8(250, 204, 21)},
	{"id": RelicId.BUMPER_WALLS, "name": "BUMPER WALLS", "tag": "PINBALL TURF", "desc1": "PASSES BOUNCE SIDELINES", "desc2": "CARRIER WALL BOOST", "color": Color8(74, 222, 128)},
]

const DUO_RELICS: Array[Dictionary] = [
	{"id": DuoRelicId.SHOCKWAVE_BLITZ, "first": RelicId.EXPLOSIVE_TACKLES, "second": RelicId.MAGNETIC_BALL, "name": "SHOCKWAVE BLITZ", "desc": "190PX BLAST + MAGNET CATCH", "color": Color8(244, 63, 94)},
	{"id": DuoRelicId.WARP_INFERNO, "first": RelicId.PERMANENT_ON_FIRE, "second": RelicId.TELEPORT_PASS, "name": "WARP INFERNO", "desc": "TELEPORT IGNITES +30% SPD", "color": Color8(245, 158, 11)},
	{"id": DuoRelicId.PINBALL_FORTRESS, "first": RelicId.GIANT_GOALPOSTS, "second": RelicId.BUMPER_WALLS, "name": "PINBALL FORTRESS", "desc": "FAST SIG + 10PT TDS", "color": Color8(34, 211, 238)},
]

const HALFTIME_CHAOS: Array[Dictionary] = [
	{"id": HalftimeChaosId.NONE, "name": "NONE", "tag": "", "desc": "", "color": Color8(148, 163, 184)},
	{"id": HalftimeChaosId.GOLDEN_BALL, "name": "GOLDEN BALL 2X PTS", "tag": "2X TD POINTS", "desc": "TOUCHDOWNS SCORE DOUBLE FOR 30S", "color": Color8(250, 204, 21)},
	{"id": HalftimeChaosId.LOW_GRAVITY, "name": "LOW GRAVITY", "tag": "FLOATY + SPEED", "desc": "LONG PASS HANGTIME + 20% SPEED", "color": Color8(56, 189, 248)},
	{"id": HalftimeChaosId.BUMPER_TURF, "name": "BUMPER TURF", "tag": "PINBALL CHAOS", "desc": "SIDELINE BOUNCE + DEF KNOCKBACK", "color": Color8(74, 222, 128)},
]

const CURSES: Array[Dictionary] = [
	{"id": CurseId.GLASS_CANNON, "name": "2X SCORE / NO TURBO REGEN", "reward": "REWARD: 2X TOUCHDOWN POINTS", "risk": "CURSE: TURBO NEVER REGENERATES", "color": Color8(244, 63, 94)},
	{"id": CurseId.SUDDEN_DEATH, "name": "SUDDEN DEATH OVERTIME", "reward": "REWARD: +25% SPEED + 1-SCORE WIN", "risk": "CURSE: ANY DEF SCORE ENDS MATCH", "color": Color8(245, 158, 11)},
	{"id": CurseId.BLOOD_PACT, "name": "BLITZ FRENZY PACT", "reward": "REWARD: +30% PASS + 3 TD PTS", "risk": "CURSE: DEFENSE +35% FASTER", "color": Color8(168, 85, 247)},
]

const OFFENSE_PLAYS: Array[Dictionary] = [
	{
		"id": OffensePlayId.DA_BOMB,
		"name": "DA BOMB",
		"tag": "DEEP",
		"desc": "POST + CORNER + DRAG",
		"color": Color8(249, 115, 22),
		"routes": {
			1: [Vector2(0.0, 14.0), Vector2(9.0, 34.0)],
			2: [Vector2(0.0, 12.0), Vector2(-10.0, 30.0)],
			3: [Vector2(14.0, 7.0), Vector2(20.0, 14.0)],
			4: [Vector2(-4.0, 5.0), Vector2(0.0, 18.0)],
		},
	},
	{
		"id": OffensePlayId.HAIL_MARY,
		"name": "HAIL MARY",
		"tag": "BOMB",
		"desc": "ALL STREAK TO ENDZONE",
		"color": Color8(250, 204, 21),
		"routes": {
			1: [Vector2(2.0, 22.0), Vector2(2.0, 46.0)],
			2: [Vector2(-2.0, 22.0), Vector2(-2.0, 46.0)],
			3: [Vector2(4.0, 20.0), Vector2(4.0, 44.0)],
			4: [Vector2(-7.0, 6.0), Vector2(-7.0, 28.0)],
		},
	},
	{
		"id": OffensePlayId.QB_SWEEP,
		"name": "QB SWEEP",
		"tag": "RUN",
		"desc": "WIDE CLEAROUT + BLOCK",
		"color": Color8(74, 222, 128),
		"routes": {
			1: [Vector2(-5.0, 12.0), Vector2(-5.0, 26.0)],
			2: [Vector2(-9.0, 10.0), Vector2(-14.0, 22.0)],
			3: [Vector2(-10.0, 6.0), Vector2(-12.0, 16.0)],
			4: [Vector2(-12.0, 3.0), Vector2(-12.0, 22.0)],
		},
	},
	{
		"id": OffensePlayId.SLANT_BLITZ,
		"name": "SLANT BLITZ",
		"tag": "QUICK",
		"desc": "FAST SLANTS + SEAM",
		"color": Color8(56, 189, 248),
		"routes": {
			1: [Vector2(0.0, 4.0), Vector2(14.0, 18.0)],
			2: [Vector2(0.0, 4.0), Vector2(-14.0, 18.0)],
			3: [Vector2(0.0, 16.0), Vector2(0.0, 32.0)],
			4: [Vector2(7.0, 4.0), Vector2(12.0, 14.0)],
		},
	},
	{
		"id": OffensePlayId.RB_OPTION,
		"name": "RB OPTION",
		"tag": "TRICK",
		"desc": "RB WHEEL + CROSSERS",
		"color": Color8(236, 72, 153),
		"routes": {
			1: [Vector2(0.0, 10.0), Vector2(14.0, 22.0)],
			2: [Vector2(0.0, 10.0), Vector2(-14.0, 22.0)],
			3: [Vector2(4.0, 6.0), Vector2(12.0, 16.0)],
			4: [Vector2(10.0, 2.0), Vector2(12.0, 26.0)],
		},
	},
	{
		"id": OffensePlayId.TE_SEAM,
		"name": "TE SEAM",
		"tag": "MID",
		"desc": "TE SPLIT + OUT ROUTES",
		"color": Color8(168, 85, 247),
		"routes": {
			1: [Vector2(0.0, 12.0), Vector2(-7.0, 14.0)],
			2: [Vector2(0.0, 12.0), Vector2(7.0, 14.0)],
			3: [Vector2(4.0, 12.0), Vector2(4.0, 34.0)],
			4: [Vector2(-4.0, 4.0), Vector2(-8.0, 12.0)],
		},
	},
	{
		"id": OffensePlayId.FLEA_FLICKER,
		"name": "FLEA FLICKER",
		"tag": "TRICK",
		"desc": "DEEP DOUBLE POSTS",
		"color": Color8(244, 63, 94),
		"routes": {
			1: [Vector2(4.0, 8.0), Vector2(12.0, 38.0)],
			2: [Vector2(-4.0, 8.0), Vector2(-12.0, 38.0)],
			3: [Vector2(-6.0, 6.0), Vector2(8.0, 24.0)],
			4: [Vector2(-3.0, -2.0), Vector2(6.0, 14.0)],
		},
	},
	{
		"id": OffensePlayId.FOUR_VERTS,
		"name": "FOUR VERTS",
		"tag": "DEEP",
		"desc": "4 VERTICAL STREAKS",
		"color": Color8(34, 211, 238),
		"routes": {
			1: [Vector2(0.0, 18.0), Vector2(0.0, 42.0)],
			2: [Vector2(0.0, 18.0), Vector2(0.0, 42.0)],
			3: [Vector2(2.0, 16.0), Vector2(2.0, 40.0)],
			4: [Vector2(-2.0, 12.0), Vector2(-2.0, 36.0)],
		},
	},
	{
		"id": OffensePlayId.HB_PASS,
		"name": "HB PASS",
		"tag": "TRICK",
		"desc": "RB SWING + DEEP BOMB",
		"color": Color8(244, 63, 94),
		"routes": {
			1: [Vector2(0.0, 14.0), Vector2(12.0, 38.0)],
			2: [Vector2(0.0, 14.0), Vector2(-10.0, 36.0)],
			3: [Vector2(3.0, 10.0), Vector2(3.0, 30.0)],
			4: [Vector2(10.0, -3.0), Vector2(14.0, 12.0)],
		},
	},
	{
		"id": OffensePlayId.STATUE_OF_LIBERTY,
		"name": "STATUE LIBERTY",
		"tag": "TRICK",
		"desc": "FAKE PASS + RB COUNTER",
		"color": Color8(236, 72, 153),
		"routes": {
			1: [Vector2(6.0, 10.0), Vector2(14.0, 26.0)],
			2: [Vector2(4.0, 12.0), Vector2(10.0, 28.0)],
			3: [Vector2(-6.0, 8.0), Vector2(-12.0, 20.0)],
			4: [Vector2(-6.0, -4.0), Vector2(-14.0, 18.0)],
		},
	},
	{
		"id": OffensePlayId.SCREEN_PASS,
		"name": "SCREEN PASS",
		"tag": "QUICK",
		"desc": "RB SLIP + WR BLOCKS",
		"color": Color8(74, 222, 128),
		"routes": {
			1: [Vector2(2.0, 8.0), Vector2(4.0, 16.0)],
			2: [Vector2(-4.0, 6.0), Vector2(-8.0, 14.0)],
			3: [Vector2(0.0, 12.0), Vector2(8.0, 24.0)],
			4: [Vector2(-8.0, -2.0), Vector2(-12.0, 16.0)],
		},
	},
	{
		"id": OffensePlayId.QUICK_SLANT,
		"name": "QUICK SLANT",
		"tag": "QUICK",
		"desc": "DOUBLE SLANT + FLARE",
		"color": Color8(56, 189, 248),
		"routes": {
			1: [Vector2(0.0, 3.0), Vector2(12.0, 15.0)],
			2: [Vector2(0.0, 3.0), Vector2(-12.0, 15.0)],
			3: [Vector2(-2.0, 6.0), Vector2(10.0, 12.0)],
			4: [Vector2(8.0, 1.0), Vector2(14.0, 10.0)],
		},
	},
	{
		"id": OffensePlayId.DOUBLE_REVERSE,
		"name": "DBL REVERSE",
		"tag": "TRICK",
		"desc": "WR REVERSE + POST",
		"color": Color8(245, 158, 11),
		"routes": {
			1: [Vector2(0.0, 12.0), Vector2(-10.0, 34.0)],
			2: [Vector2(-12.0, -4.0), Vector2(-16.0, 24.0)],
			3: [Vector2(-4.0, 6.0), Vector2(-10.0, 18.0)],
			4: [Vector2(8.0, -2.0), Vector2(12.0, 14.0)],
		},
	},
	{
		"id": OffensePlayId.SHOVEL_OPTION,
		"name": "SHOVEL OPTION",
		"tag": "TRICK",
		"desc": "UNDERHAND POP + WHEEL",
		"color": Color8(168, 85, 247),
		"routes": {
			1: [Vector2(2.0, 16.0), Vector2(6.0, 36.0)],
			2: [Vector2(-2.0, 16.0), Vector2(-6.0, 36.0)],
			3: [Vector2(-5.0, 2.0), Vector2(4.0, 16.0)],
			4: [Vector2(10.0, 2.0), Vector2(14.0, 28.0)],
		},
	},
]

const DEFENSE_PLAYS: Array[Dictionary] = [
	{
		"id": DefensePlayId.MAN_BLITZ,
		"name": "MAN BLITZ",
		"tag": "BLITZ",
		"desc": "TIGHT MAN + 1 RUSHER",
		"color": Color8(239, 68, 68),
		"diagram": "blitz_man",
	},
	{
		"id": DefensePlayId.COVER_2_ZONE,
		"name": "COVER 2",
		"tag": "ZONE",
		"desc": "2 DEEP SAFETIES",
		"color": Color8(56, 189, 248),
		"diagram": "cover_2",
	},
	{
		"id": DefensePlayId.ALL_OUT_RUSH,
		"name": "ALL-OUT RUSH",
		"tag": "HEAVY",
		"desc": "3 RUSHERS AT QB",
		"color": Color8(249, 115, 22),
		"diagram": "all_out",
	},
	{
		"id": DefensePlayId.SPY_CONTAIN,
		"name": "SPY CONTAIN",
		"tag": "SPY",
		"desc": "CONTAIN QB SCRAMBLES",
		"color": Color8(168, 85, 247),
		"diagram": "spy",
	},
	{
		"id": DefensePlayId.GOAL_LINE_STUFF,
		"name": "GOAL STUFF",
		"tag": "STUFF",
		"desc": "STACK BOX + JAM WRS",
		"color": Color8(244, 63, 94),
		"diagram": "all_out",
	},
	{
		"id": DefensePlayId.PREVENT_DEEP,
		"name": "PREVENT",
		"tag": "DEEP",
		"desc": "3 DEEP SHELL COVERAGE",
		"color": Color8(74, 222, 128),
		"diagram": "cover_2",
	},
	{
		"id": DefensePlayId.ALL_OUT_ZERO,
		"name": "ALL-OUT ZERO",
		"tag": "ZERO",
		"desc": "5-MAN BLITZ / NO SAFETY",
		"color": Color8(239, 68, 68),
		"diagram": "all_out_zero",
	},
	{
		"id": DefensePlayId.ZONE_BLITZ,
		"name": "ZONE BLITZ",
		"tag": "EXOTIC",
		"desc": "LB BLITZ + DL DROP ZONE",
		"color": Color8(34, 211, 238),
		"diagram": "zone_blitz",
	},
	{
		"id": DefensePlayId.GOAL_LINE_STAND,
		"name": "GOAL LINE STAND",
		"tag": "STUFF",
		"desc": "HEAVY BOX + PRESS MAN",
		"color": Color8(245, 158, 11),
		"diagram": "goal_line",
	},
	{
		"id": DefensePlayId.ROBBER_TRAP,
		"name": "ROBBER TRAP",
		"tag": "EXOTIC",
		"desc": "UNDERNEATH SPY + DEEP 2",
		"color": Color8(236, 72, 153),
		"diagram": "robber",
	},
]

static func get_archetype(id: int) -> Dictionary:
	if id < 0 or id >= ARCHETYPES.size():
		return ARCHETYPES[0]
	return ARCHETYPES[id]

static func get_team(id: int) -> Dictionary:
	if id < 0 or id >= TEAMS.size():
		return TEAMS[0]
	return TEAMS[id]

static func get_relic(id: int) -> Dictionary:
	if id < 0 or id >= RELICS.size():
		return RELICS[0]
	return RELICS[id]

static func get_duo_relic(id: int) -> Dictionary:
	if id < 0 or id >= DUO_RELICS.size():
		return DUO_RELICS[id]
	return DUO_RELICS[id]

static func get_offense_play(id: int) -> Dictionary:
	if id < 0 or id >= OFFENSE_PLAYS.size():
		return OFFENSE_PLAYS[0]
	return OFFENSE_PLAYS[id]

static func get_defense_play(id: int) -> Dictionary:
	if id < 0 or id >= DEFENSE_PLAYS.size():
		return DEFENSE_PLAYS[0]
	return DEFENSE_PLAYS[id]

const DIFFICULTIES: Array[Dictionary] = [
	{"id": DifficultyId.ROOKIE, "name": "ROOKIE", "def_speed_mult": 0.85, "rush_mult": 0.85, "desc": "RELAXED PASS RUSH & COVERAGE"},
	{"id": DifficultyId.PRO, "name": "PRO", "def_speed_mult": 1.00, "rush_mult": 1.00, "desc": "BALANCED ARCADE CHALLENGE"},
	{"id": DifficultyId.BLITZ, "name": "BLITZ", "def_speed_mult": 1.18, "rush_mult": 1.20, "desc": "RELENTLESS BLITZ & BIG HITS"},
]

static func get_difficulty(id: int) -> Dictionary:
	if id < 0 or id >= DIFFICULTIES.size():
		return DIFFICULTIES[1]
	return DIFFICULTIES[id]

const SECRET_TEAMS: Array[Dictionary] = [
	{"id": SecretTeamId.STANDARD, "name": "STANDARD SQUAD", "desc": "ARCHETYPE DEFAULT JERSEY", "color": Color8(148, 163, 184), "speed_bonus": 0.0, "pass_bonus": 0.0, "tackle_bonus": 0.0, "unlock_cost": 0},
	{"id": SecretTeamId.CYBER_TITANS, "name": "CYBER TITANS", "desc": "+25 SPD / +40 PASS", "color": Color8(34, 211, 238), "speed_bonus": 25.0, "pass_bonus": 40.0, "tackle_bonus": 0.0, "unlock_cost": 20},
	{"id": SecretTeamId.BONE_CRUSHERS, "name": "BONE CRUSHERS", "desc": "+35% TACKLE FORCE", "color": Color8(226, 232, 240), "speed_bonus": 0.0, "pass_bonus": 0.0, "tackle_bonus": 0.35, "unlock_cost": 30},
	{"id": SecretTeamId.SOLAR_FLARES, "name": "SOLAR FLARES", "desc": "+30 SPD / +60 PASS / +15% HIT", "color": Color8(251, 146, 60), "speed_bonus": 30.0, "pass_bonus": 60.0, "tackle_bonus": 0.15, "unlock_cost": 40},
]

static func get_secret_team(id: int) -> Dictionary:
	if id < 0 or id >= SECRET_TEAMS.size():
		return SECRET_TEAMS[0]
	return SECRET_TEAMS[id]

const TROPHIES: Array[Dictionary] = [
	{"id": TrophyId.FIRST_WIN, "name": "FIRST VICTORY", "desc": "WIN YOUR FIRST MATCH", "color": Color8(74, 222, 128)},
	{"id": TrophyId.LONG_BOMB, "name": "LONG BOMB", "desc": "SCORE A 60+ YARD TOUCHDOWN", "color": Color8(56, 189, 248)},
	{"id": TrophyId.SACK_MASTER, "name": "SACK MASTER", "desc": "RECORD 3+ SACKS IN ONE MATCH", "color": Color8(239, 68, 68)},
	{"id": TrophyId.STREAK_KING, "name": "STREAK KING", "desc": "REACH A 3-GAME WIN STREAK", "color": Color8(249, 115, 22)},
	{"id": TrophyId.HIGH_ROLLER, "name": "HIGH ROLLER", "desc": "SCORE 28+ POINTS IN ONE MATCH", "color": Color8(168, 85, 247)},
	{"id": TrophyId.CHAMPION, "name": "BLITZ CHAMPION", "desc": "WIN A FULL 4-ROUND TOURNAMENT", "color": Color8(250, 204, 21)},
]

static func get_trophy(id: int) -> Dictionary:
	if id < 0 or id >= TROPHIES.size():
		return TROPHIES[0]
	return TROPHIES[id]

static func get_weather_preset(id: int) -> Dictionary:
	if id < 0 or id >= WEATHER_PRESETS.size():
		return WEATHER_PRESETS[0]
	return WEATHER_PRESETS[id]
