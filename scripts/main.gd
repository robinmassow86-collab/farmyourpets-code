extends Node2D
## Farm Your Pets - Farmspiel mit Pets, die man anbaut und die beim Farmen helfen.
## Grafiken: Sunnyside World von Daniel Diggle (siehe CREDITS.md).
## Alles wird 1:1 in 16x16-Kacheln gezeichnet; die Fenstergröße skaliert das Bild
## (Basisauflösung 640x360, Kamera folgt dem Bauern).

const HudScript := preload("res://scripts/hud.gd")
const Looks := preload("res://scripts/looks.gd")
const HatData := preload("res://scripts/hat_data.gd")

const TEX_TILESET := preload("res://assets/sunnyside/tileset.png")
const TEX_HOUSE := preload("res://assets/sunnyside/cottage.png")
const TEX_TREE1 := preload("res://assets/sunnyside/tree_01_strip4.png")
const TEX_TREE2 := preload("res://assets/sunnyside/tree_02_strip4.png")
const TEX_SOIL_DRY := preload("res://assets/sunnyside/crops/soil_00.png")
const TEX_SOIL_WET := preload("res://assets/sunnyside/crops/soil_01.png")
const TEX_EGG := preload("res://assets/sunnyside/crops/egg.png")
const TEX_COW := preload("res://assets/sunnyside/cow_strip4.png")
const TEX_CHICKEN := preload("res://assets/sunnyside/chicken_01_strip4.png")
const TEX_PIG := preload("res://assets/sunnyside/pig_01_strip4.png")
const TEX_SHEEP := preload("res://assets/sunnyside/sheep_01_strip4.png")
const TEX_DUCK := preload("res://assets/sunnyside/duck_01_strip4.png")
const TEX_CRATE := preload("res://assets/sunnyside/crops/crate_base.png")
const TEX_CAMPFIRE := preload("res://assets/campfire.png")
const TEX_FIRE := preload("res://assets/sunnyside/vfx_spr_deco_fire_02_strip4.png")
const TEX_SMOKE := preload("res://assets/sunnyside/vfx_chimneysmoke_01_strip30.png")
const TEX_GLINT := preload("res://assets/sunnyside/vfx_spr_deco_glint_01_strip6.png")
const TEX_CHAT := preload("res://assets/sunnyside/ui/expression_chat.png")
const TEX_GULL := preload("res://assets/sunnyside/bird_01_strip4.png")
const TEX_MUSH_R := preload("res://assets/sunnyside/mushroom_red_01_strip4.png")
const TEX_MUSH_B := preload("res://assets/sunnyside/mushroom_blue_01_strip4.png")
const WildScript := preload("res://scripts/wildlife.gd")
const AmbientScript := preload("res://scripts/ambient.gd")
const InteriorScript := preload("res://scripts/interior.gd")
const DungeonScript := preload("res://scripts/dungeon.gd")
const VfxScript := preload("res://scripts/vfx.gd")
const TownScript := preload("res://scripts/town.gd")
const WerkScript := preload("res://scripts/werkhof.gd")
const PetCareScript := preload("res://scripts/petcare.gd")
const HeroScript := preload("res://scripts/hero.gd")
const GearScript := preload("res://scripts/gear.gd")
const KlassenScript := preload("res://scripts/klassen.gd")
const ItemsScript := preload("res://scripts/items.gd")
const VaultScript := preload("res://scripts/vault.gd")
const GRUFT_POS := Vector2(92 * 16 + 8, 36 * 16)
const GRUFT_NEED := 2

const T := 16
const W := 150
const FH := 64      # Höhe von Hof und Wald; darunter liegt der lange Stadtteil
const H := 168
const VW := 640.0
const VH := 360.0

const G_GRASS := 0
const G_PATH := 1
const G_WATER := 2

const S_GRASS := 0
const S_TILLED := 1
const S_PLANTED := 2
const S_GROWN := 3

const START_PATCH := Rect2i(38, 31, 11, 6)
const PONDS := [[74.0, 14.0, 10.0, 6.0], [12.0, 42.0, 6.0, 4.5], [80.0, 46.0, 7.0, 5.0]]
const ZONES := [
	{"n": "quarry", "c": Vector2(80, 40), "r": 9.0},
	{"n": "quarry", "c": Vector2(10, 12), "r": 8.0},
	{"n": "meadow", "c": Vector2(30, 11), "r": 9.0},
	{"n": "meadow", "c": Vector2(84, 28), "r": 7.0},
	{"n": "grove", "c": Vector2(12, 30), "r": 8.0},
	{"n": "grove", "c": Vector2(60, 8), "r": 7.0},
	{"n": "berry", "c": Vector2(27, 52), "r": 6.0},
	{"n": "berry", "c": Vector2(66, 54), "r": 5.0},
]
const DECOR_HP := {"ftree": 5, "tree1": 4, "tree2": 5, "pine": 4, "apple": 5, "stump": 2, "log": 4, "bush2": 2,
		"berry_r": 2, "berry_o": 2, "rock": 2, "boulder": 8, "mushroom": 1, "bush": 1, "flower": 1,
		"box": 1, "stove": 1, "shop": 1, "shopx": 1}
const WOOD_DROP := {"ftree": 4, "tree1": 4, "tree2": 5, "pine": 3, "apple": 4, "stump": 2, "log": 3, "bush2": 1,
		"berry_r": 1, "berry_o": 1}
const STONE_DROP := {"rock": 3, "boulder": 8}
const AXE_KINDS := ["ftree", "tree1", "tree2", "pine", "apple", "stump", "log", "bush2", "berry_r", "berry_o"]
var FORAGE_PRICE := {"pfifferling": 24, "steinpilz": 32, "trueffel": 130, "obst": 10, "pilz": 14, "forelle": 18, "karpfen": 30, "goldfisch": 90, "stiefel": 2,
		"frischei": 12, "milch": 22, "juwel": 45, "perle": 60, "brotlaib": 130, "konserve": 120, "wolle": 38, "stoff": 160, "kaese": 85, "honig": 60, "fleisch": 16}
var FISH_NAMES := {"forelle": "Forelle", "karpfen": "Karpfen", "goldfisch": "Goldfisch", "stiefel": "alter Stiefel"}
const TREE_VAR := [Color(1, 1, 1), Color(0.9, 1.08, 0.9), Color(1.12, 1.0, 0.84), Color(0.84, 1.0, 1.1)]
const ROCK_TINT := [Color(1, 1, 1), Color(1.1, 1.0, 0.88), Color(0.88, 1.05, 0.9)]
const BUSH2_RECTS := [Rect2(788, 22, 24, 21), Rect2(816, 65, 16, 15)]
const BERRY_RECTS := {"berry_r": Rect2(788, 54, 24, 21), "berry_o": Rect2(788, 86, 24, 21)}
const PINE_RECT := Rect2(833, 61, 14, 35)
const SHOP_TILE := Vector2i(115, 34)
const OLD_SAVE := "user://savegame.json"
var SAVE_PATH := "user://save_1.json"
static var cur_slot := 1
const SLOTS := 3
const HAIRS := ["bowlhair", "curlyhair", "longhair", "mophair", "shorthair", "spikeyhair"]
const HAIR_NAMES := ["Schüsselschnitt", "Locken", "Langhaar", "Wuschelkopf", "Kurzhaar", "Stachelhaar"]
const QUESTS := [
	{"text": "Ernte 5 Feldfrüchte", "stat": "ernte", "amount": 5, "coins": 30, "seed": "radieschen", "seed_n": 5},
	{"text": "Fälle 3 Bäume", "stat": "baeume", "amount": 3, "coins": 40, "seed": "", "seed_n": 0},
	{"text": "Baue 3 Steine ab", "stat": "steine", "amount": 3, "coins": 40, "seed": "", "seed_n": 0},
	{"text": "Säe 10 Samen", "stat": "gesaet", "amount": 10, "coins": 25, "seed": "kohl", "seed_n": 3},
	{"text": "Sammle 5 Pilze, Beeren oder Äpfel", "stat": "gesammelt", "amount": 5, "coins": 50, "seed": "", "seed_n": 0},
	{"text": "Koche ein Gericht am Lagerfeuer", "stat": "gekocht", "amount": 1, "coins": 60, "seed": "", "seed_n": 0},
	{"text": "Kaufe ein Werkzeug-Upgrade", "stat": "upgrades", "amount": 1, "coins": 80, "seed": "", "seed_n": 0},
	{"text": "Brüte ein Haustier aus (Pet-Ei)", "stat": "pets_total", "amount": 1, "coins": 100, "seed": "kartoffel", "seed_n": 5, "abs": true},
	{"text": "Ernte 30 Feldfrüchte", "stat": "ernte", "amount": 30, "coins": 150, "seed": "rote_bete", "seed_n": 6},
	{"text": "Verdiene 400 Münzen durch Verkaufen", "stat": "verkauft", "amount": 400, "coins": 120, "seed": "", "seed_n": 0},
	{"text": "Halte 4 Haustiere", "stat": "pets_total", "amount": 4, "coins": 200, "seed": "kuerbis", "seed_n": 4, "abs": true},
	{"text": "Ernte 100 Feldfrüchte", "stat": "ernte", "amount": 100, "coins": 400, "seed": "", "seed_n": 0},
	{"text": "Fange 3 Fische (E am Wasser)", "stat": "gefangen", "amount": 3, "coins": 90, "seed": "", "seed_n": 0},
	{"text": "Fange einen Goldfisch", "stat": "gold", "amount": 1, "coins": 300, "seed": "", "seed_n": 0},
]
const SHOP_AREA := Rect2i(47, 24, 8, 4)
const UPGRADE_COST := [{"coins": 80, "wood": 6, "stone": 4}, {"coins": 240, "wood": 14, "stone": 10}]
const BOOT_COST := [{"coins": 150, "wood": 0, "stone": 0}, {"coins": 400, "wood": 0, "stone": 0}]
const TOOL_DESC := {"hoe": "pflügt %d Felder in einer Reihe", "can": "gießt %d Felder in einer Reihe",
		"axe": "Schaden %d pro Schlag (Bäume, Stämme)", "pick": "Schaden %d pro Schlag (Steine, Felsen)"}
const MAX_LIGHTS := 24
const LIGHT_COMMON := """
uniform vec4 tint = vec4(1.0, 1.0, 1.0, 0.0);
uniform float night_amount = 0.0;
uniform vec3 night_col = vec3(0.2, 0.26, 0.5);
uniform float ray_amount = 0.0;
uniform float time_s = 0.0;
uniform float cam_x = 0.0;
uniform float fog_amount = 0.0;
uniform vec2 cam_pos = vec2(0.0);
uniform float cloud_amount = 0.0;
float ch21(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float cvn(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(ch21(i), ch21(i + vec2(1.0, 0.0)), f.x), mix(ch21(i + vec2(0.0, 1.0)), ch21(i + vec2(1.0, 1.0)), f.x), f.y);
}
uniform vec3 fog_col = vec3(0.5, 0.6, 1.0);
uniform int light_count = 0;
uniform vec4 lights[24];
uniform vec4 light_cols[24];

void lights_at(vec2 p, out vec3 soft, out vec3 core) {
	soft = vec3(0.0);
	core = vec3(0.0);
	for (int i = 0; i < 24; i++) {
		if (i >= light_count) {
			break;
		}
		float fl = 1.0 + 0.05 * sin(time_s * 9.0 + float(i) * 5.3) + 0.03 * sin(time_s * 17.0 + float(i) * 2.1);
		float r = lights[i].z * fl;
		float d = distance(p, lights[i].xy);
		float f = clamp(1.0 - d / r, 0.0, 1.0);
		f = f * f * (3.0 - 2.0 * f);
		soft += light_cols[i].rgb * f * lights[i].w;
		core += light_cols[i].rgb * f * f * lights[i].w;
	}
}
"""
const POST_SHADER := """
shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform float bloom = 0.55;
uniform float threshold = 0.62;
uniform float sat = 1.08;
uniform float contrast = 1.04;
uniform vec3 grade = vec3(1.0, 1.0, 1.0);
uniform vec3 shadow_tint = vec3(0.0, 0.0, 0.0);
uniform float tilt = 0.0;        // Tilt-Shift-Unschärfe oben und unten (Diorama-Look)
uniform float grain = 0.012;     // feines Filmkorn
uniform float vig = 0.18;        // Vignette
uniform vec3 warm = vec3(1.0);   // Lichter-Tönung (warm am Tag, kühl nachts)
uniform float time_p = 0.0;

float h12(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 px = SCREEN_PIXEL_SIZE * (1.0 / SCREEN_PIXEL_SIZE.y / 360.0);
	vec3 c = texture(screen_tex, uv).rgb;
	// Tilt-Shift: Bildrand oben/unten weich unscharf, Mitte gestochen scharf
	float tb = smoothstep(0.5, 1.0, abs(uv.y - 0.52) * 2.0) * tilt;
	if (tb > 0.01) {
		vec3 acc = c;
		float wsum = 1.0;
		for (int i = 0; i < 12; i++) {
			float a = float(i) * 0.5236;
			float r = (i % 2 == 0) ? 1.0 : 2.1;
			vec2 o = vec2(cos(a), sin(a)) * px * r * tb * 2.2;
			acc += texture(screen_tex, uv + o).rgb;
			wsum += 1.0;
		}
		c = acc / wsum;
	}
	// Bloom in zwei Radien (weich und breit)
	vec3 b = vec3(0.0);
	for (int i = 0; i < 12; i++) {
		float a = float(i) * 0.5236 + 0.26;
		float r = (i % 2 == 0) ? 4.0 : 9.0;
		vec3 s1 = texture(screen_tex, uv + vec2(cos(a), sin(a)) * px * r).rgb;
		float l1 = dot(s1, vec3(0.299, 0.587, 0.114));
		b += s1 * max(l1 - threshold, 0.0) / (1.0 - threshold) * ((i % 2 == 0) ? 1.0 : 0.6);
	}
	b /= 9.6;
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(vec3(l), c, sat);
	c = (c - 0.5) * contrast + 0.5;
	c *= grade;
	// Split-Toning: Schatten kühl/getönt, Lichter warm
	c += shadow_tint * (1.0 - smoothstep(0.0, 0.45, l));
	c = mix(c, c * warm, smoothstep(0.45, 1.0, l));
	c += b * bloom;
	// sanftes Abrollen der Lichter (filmisch statt hart abgeschnitten)
	vec3 cf = c * (2.51 * c + 0.03) / (c * (2.43 * c + 0.59) + 0.14);
	c = mix(c, cf, 0.28);
	// Vignette
	vec2 vv = (uv - 0.5) * vec2(1.15, 1.0);
	c *= 1.0 - smoothstep(0.35, 0.95, length(vv)) * vig;
	// Filmkorn
	c += (h12(uv * 1000.0 + time_p * 13.7) - 0.5) * grain;
	COLOR = vec4(clamp(c, 0.0, 1.0), 1.0);
}
"""
const LIGHT_MUL := "shader_type canvas_item;\nrender_mode blend_mul;\n" + LIGHT_COMMON + """
void fragment() {
	vec2 p = UV * vec2(640.0, 360.0);
	vec3 amb = mix(vec3(1.0), night_col, night_amount);
	amb *= mix(vec3(1.0), tint.rgb, clamp(tint.a * 3.0, 0.0, 0.55));
	vec3 soft;
	vec3 core;
	lights_at(p, soft, core);
	vec3 m = clamp(amb + soft * 0.62, 0.0, 1.0 - night_amount * 0.22);
	float v = smoothstep(0.3, 1.0, length((UV - 0.5) * vec2(1.2, 1.0)));
	m *= 1.0 - v * (0.1 + night_amount * 0.28);
	vec2 w = p - vec2(320.0, 180.0) + cam_pos;
	// Wolkenschatten: weiche, unregelmäßige Flecken, die langsam über das Land ziehen
	vec2 cq = (w + vec2(-time_s * 9.0, time_s * 3.0)) / 150.0;
	float cn = cvn(cq) * 0.55 + cvn(cq * 2.1 + 7.3) * 0.3 + cvn(cq * 4.3 - 2.1) * 0.15;
	float cl = smoothstep(0.48, 0.72, cn);
	m *= 1.0 - cl * cloud_amount * 0.2;
	COLOR = vec4(m, 1.0);
}
"""
const LIGHT_ADD := "shader_type canvas_item;\nrender_mode blend_add;\n" + LIGHT_COMMON + """
void fragment() {
	vec2 p = UV * vec2(640.0, 360.0);
	vec3 soft;
	vec3 core;
	lights_at(p, soft, core);
	vec3 g = core * (0.03 + night_amount * 0.16) * vec3(1.0, 0.85, 0.75);
	float u = p.x * 0.8 - p.y * 0.6 - cam_x * 0.25;
	float b = smoothstep(0.25, 1.0, 0.5 + 0.5 * sin(u * 0.034 + time_s * 0.12));
	b *= 0.55 + 0.45 * sin(u * 0.013 - time_s * 0.07);
	float fall = clamp(1.0 - (UV.x * 0.55 + UV.y * 0.95) / 1.15, 0.0, 1.0);
	g += vec3(1.0, 0.9, 0.62) * ray_amount * 0.1 * b * fall;
	float n = 0.5 + 0.5 * sin(p.x * 0.021 + time_s * 0.35 + 2.0 * sin(p.y * 0.031 + time_s * 0.21));
	n *= 0.5 + 0.5 * sin(p.y * 0.017 - time_s * 0.27 + p.x * 0.011);
	g += fog_col * fog_amount * n * 0.11 * (0.35 + (soft.r + soft.g + soft.b) * 0.65);
	COLOR = vec4(g, 1.0);
}
"""
const CLEAR := Rect2i(17, 22, 54, 38)
const HOUSE_TILES := Rect2i(40, 18, 6, 5)
const HOUSE_POS := Vector2(648, 281)
## Fläche, auf der früher das große Haus stand - wird zum Garten
const OLD_HOUSE_AREA := Rect2i(39, 8, 15, 10)
## Angelsteg am großen Teich (läuft vom Nordufer ins Wasser)
const DOCK_RECT := Rect2i(73, 8, 3, 4)

const WALK_SPEED := 78.0
const RUN_SPEED := 118.0
const DAY_LENGTH := 120.0  # interne Tageslänge; echte Dauer über day_speed
const DAY_MINUTES := [2, 5, 8, 12]
const MENU_ORDER := [0, 1, 2, 11, 13, 3, 16, 5, 10, 6, 7, 8, 14, 4, 12, 9]
var day_len_i := 1
const SEASON_DAYS := 10
const SEASONS := ["Frühling", "Sommer", "Herbst", "Winter"]
const GRASS_MODS := [Color(1.0, 1.0, 1.0), Color(1.08, 1.02, 0.88), Color(1.35, 0.95, 0.6), Color(0.95, 1.0, 1.1)]
var TEX_FTREE: Array = []
const TREE_MODS := [Color(1.0, 1.0, 1.0), Color(0.95, 1.05, 0.92), Color(1.55, 0.95, 0.5), Color(0.85, 0.95, 1.1)]

const GRASS_PLAIN := [Vector2i(80, 48), Vector2i(96, 48), Vector2i(80, 32), Vector2i(96, 32)]
const GRASS_DECO := [Vector2i(16, 32), Vector2i(32, 32), Vector2i(48, 32), Vector2i(64, 32)]
const DIRT_CELLS := [Vector2i(144, 112), Vector2i(160, 112), Vector2i(176, 112), Vector2i(144, 128), Vector2i(160, 128)]
const WATER_CELLS := [Vector2i(192, 304), Vector2i(208, 320)]
const BUSH_CELLS := [Vector2i(432, 16), Vector2i(448, 16), Vector2i(464, 16), Vector2i(480, 16),
		Vector2i(432, 64), Vector2i(448, 64)]
const FLOWER_CELLS := [Vector2i(496, 16), Vector2i(496, 32), Vector2i(496, 48),
		Vector2i(544, 16), Vector2i(544, 32), Vector2i(544, 48)]
const ROCK_CELLS := [Vector2i(496, 64), Vector2i(544, 64)]
const STUMP_CELLS := [Vector2i(496, 80), Vector2i(512, 80)]

const ANIM_FRAMES := {"idle": 9, "walk": 8, "run": 8, "water": 5, "doing": 8, "dig": 13, "axe": 10, "attack": 10,
		"jump": 9, "mining": 10, "waiting": 9, "hurt": 8, "casting": 15, "roll": 10,
		"hammer": 23, "caught": 10, "faint": 13, "carry": 8, "reel": 13, "swim": 12}
const ANIM_FPS := {"idle": 6.0, "walk": 10.0, "run": 12.0, "water": 10.0, "doing": 12.0, "dig": 14.0, "axe": 14.0, "attack": 22.0,
		"jump": 18.0, "mining": 16.0, "waiting": 7.0, "hurt": 14.0, "casting": 22.0, "roll": 18.0,
		"hammer": 14.0, "caught": 10.0, "faint": 9.0, "carry": 8.0, "reel": 12.0, "swim": 10.0}
## Natürliche Deko blockiert den Spieler nicht mehr (Bäume, Steine, Büsche ...)
const PASSABLE_DECOR := ["ftree", "tree1", "tree2", "pine", "apple", "stump", "log", "bush2", "berry_r", "berry_o",
		"rock", "boulder", "mushroom", "bush", "flower"]
const JUMP_TIME := 0.5
const JUMP_H := 13.0

const TOOLS := [
	{"id": "hoe", "name": "Hacke", "icon": "shovel"},
	{"id": "can", "name": "Gießkanne", "icon": "water"},
	{"id": "axe", "name": "Axt", "icon": "axe"},
	{"id": "pick", "name": "Spitzhacke", "icon": "pickaxe"},
]
const SEED_VIS := 14   # so viele Saat-Plätze sind gleichzeitig zu sehen (blättert mit der Auswahl)
const HB_W := 30.0
const HB_H := 34.0
const BOX_TILE := Vector2i(46, 24)
const STOVE_TILE := Vector2i(37, 24)
var RECIPES := [
	{"id": "chips", "name": "Kartoffelchips", "icon": "78_potatochips_bowl", "need": {"kartoffel": 1}, "sell": 24},
	{"id": "pommes", "name": "Pommes", "icon": "45_frenchfries_dish", "need": {"kartoffel": 2}, "sell": 45},
	{"id": "dumplings", "name": "Kohl-Teigtaschen", "icon": "37_dumplings_dish", "need": {"kohl": 2}, "sell": 38},
	{"id": "sandwich", "name": "Radieschen-Sandwich", "icon": "93_sandwich_dish", "need": {"radieschen": 2, "kohl": 1}, "sell": 60},
	{"id": "burrito", "name": "Gemüse-Burrito", "icon": "19_burrito_dish", "need": {"karotte": 1, "kartoffel": 1, "kohl": 1}, "sell": 70},
	{"id": "pizza", "name": "Gemüse-Pizza", "icon": "82_pizza_dish", "need": {"kohl": 1, "karotte": 1, "radieschen": 1}, "sell": 80},
	{"id": "suppe", "name": "Rote-Bete-Suppe", "icon": "87_ramen", "need": {"rote_bete": 2, "karotte": 1}, "sell": 85},
	{"id": "brot", "name": "Sonnenblumenbrot", "icon": "66_loafbread_dish", "need": {"sonnenblume": 2}, "sell": 90},
	{"id": "curry", "name": "Kürbis-Curry", "icon": "33_curry_dish", "need": {"kuerbis": 1, "karotte": 1}, "sell": 95},
	{"id": "kuchen", "name": "Kürbiskuchen", "icon": "06_apple_pie_dish", "need": {"kuerbis": 2}, "sell": 110},
	{"id": "donut", "name": "Kartoffel-Donut", "icon": "n_donut", "need": {"kartoffel": 2}, "sell": 65},
	{"id": "kekse", "name": "Sonnenblumen-Kekse", "icon": "n_kekse", "need": {"sonnenblume": 2}, "sell": 75},
	{"id": "pudding", "name": "Kürbis-Pudding", "icon": "n_pudding", "need": {"kuerbis": 1, "karotte": 1}, "sell": 90},
	{"id": "brownie", "name": "Rote-Bete-Brownie", "icon": "n_brownie", "need": {"rote_bete": 2}, "sell": 100},
	{"id": "karottenkuchen", "name": "Karottenkuchen", "icon": "n_karottenkuchen", "need": {"karotte": 3}, "sell": 120},
	{"id": "tiramisu", "name": "Kürbis-Tiramisu", "icon": "n_tiramisu", "need": {"kuerbis": 2, "sonnenblume": 1}, "sell": 140},
	{"id": "rotersaft", "name": "Rote-Bete-Saft", "icon": "n_rotersaft", "need": {"rote_bete": 1, "karotte": 1}, "sell": 70},
	{"id": "gruenwasser", "name": "Grünkohl-Wasser", "icon": "n_gruenwasser", "need": {"gruenkohl": 2}, "sell": 70},
	{"id": "tee", "name": "Pastinaken-Tee", "icon": "n_tee", "need": {"pastinake": 1}, "sell": 55},
	{"id": "kakao", "name": "Kürbis-Kakao", "icon": "n_kakao", "need": {"kuerbis": 1}, "sell": 60},
	{"id": "obstkuchen", "name": "Obstkuchen", "icon": "n_obstkuchen", "need": {"f:obst": 3}, "sell": 70},
	{"id": "apfelsaft", "name": "Apfelsaft", "icon": "n_apfelsaft", "need": {"f:obst": 2}, "sell": 40},
	{"id": "smoothie", "name": "Beeren-Smoothie", "icon": "n_smoothie", "need": {"f:obst": 2, "f:milch": 1}, "sell": 75},
	{"id": "milchglas", "name": "Frische Milch", "icon": "n_milch", "need": {"f:milch": 1}, "sell": 25},
	{"id": "wildsteak", "name": "Wildsteak", "icon": "96_steak_dish", "need": {"f:fleisch": 2}, "sell": 70},
	{"id": "speck", "name": "Knuspriger Speck", "icon": "14_bacon_dish", "need": {"f:fleisch": 1}, "sell": 34},
	{"id": "fleischbaellchen", "name": "Pilz-Fleischbällchen", "icon": "70_meatball_dish", "need": {"f:fleisch": 1, "f:pilz": 2}, "sell": 75},
	{"id": "wildbraten", "name": "Wildbraten mit Kürbis", "icon": "86_roastedchicken_dish", "need": {"f:fleisch": 3, "kuerbis": 1}, "sell": 150},
	{"id": "pilzsuppe", "name": "Pilzragout", "icon": "95_steak", "need": {"f:pilz": 3}, "sell": 60},
	{"id": "lachs", "name": "Forellenteller", "icon": "89_salmon_dish", "need": {"f:forelle": 1}, "sell": 50},
	{"id": "sushi", "name": "Sushi vom Goldfisch", "icon": "98_sushi_dish", "need": {"f:goldfisch": 1}, "sell": 160},
	{"id": "trueffelpasta", "name": "Trüffelpasta", "icon": "94_spaghetti", "need": {"f:trueffel": 1}, "sell": 240},
	{"id": "steinpilzpfanne", "name": "Waldpilz-Pfanne", "icon": "86_roastedchicken_dish", "need": {"f:steinpilz": 1, "f:pfifferling": 1}, "sell": 110},
	{"id": "frischkaese", "name": "Frischkäse", "icon": "n_frischkaese", "need": {"f:milch": 2}, "sell": 55},
	{"id": "bergkaese", "name": "Bergkäse", "icon": "n_bergkaese", "need": {"f:milch": 3}, "sell": 90},
	{"id": "raeucherkaese", "name": "Räucherkäse", "icon": "n_raeucherkaese", "need": {"f:milch": 3, "f:pilz": 1}, "sell": 105},
	{"id": "kaeseplatte", "name": "Käseplatte mit Obst", "icon": "n_kaeseplatte", "need": {"f:milch": 2, "f:obst": 2}, "sell": 120},
	{"id": "latte", "name": "Blumenkohl-Latte", "icon": "n_latte", "need": {"blumenkohl": 2}, "sell": 95},
	{"id": "tomatensuppe", "name": "Tomatensuppe", "icon": "04_bowl", "need": {"tomate": 2, "zwiebel": 1}, "sell": 80},
	{"id": "spaghetti", "name": "Spaghetti mit Tomatensoße", "icon": "94_spaghetti", "need": {"tomate": 2, "weizen": 1}, "sell": 130},
	{"id": "popcorn", "name": "Popcorn", "icon": "84_popcorn_bowl", "need": {"mais": 2}, "sell": 70},
	{"id": "nachos", "name": "Nachos mit Paprika", "icon": "72_nacho_dish", "need": {"mais": 1, "paprika": 1, "tomate": 1}, "sell": 110},
	{"id": "taco", "name": "Gemüse-Taco", "icon": "100_taco_dish", "need": {"mais": 1, "paprika": 1, "zwiebel": 1}, "sell": 105},
	{"id": "omelett", "name": "Lauch-Omelett", "icon": "74_omlet_dish", "need": {"lauch": 1, "f:frischei": 2}, "sell": 75},
	{"id": "erdbeerkuchen", "name": "Erdbeertorte", "icon": "91_strawberrycake_dish", "need": {"erdbeere": 3, "f:milch": 1}, "sell": 150},
	{"id": "ratatouille", "name": "Ratatouille", "icon": "01_dish", "need": {"aubergine": 1, "paprika": 1, "tomate": 1}, "sell": 125},
	{"id": "brokkoliauflauf", "name": "Brokkoli-Auflauf", "icon": "68_macncheese_dish", "need": {"brokkoli": 2, "f:milch": 1}, "sell": 95},
	# Bäckerei und Hof-Erzeugnisse (Cakes, Desserts): Eier, Milch, Käse aus Gehegen und Werkhof
	{"id": "kaesekuchen", "name": "Käsekuchen", "icon": "ds_cheesecake", "need": {"f:kaese": 1, "f:frischei": 2, "weizen": 1}, "sell": 260},
	{"id": "kaesebrot", "name": "Käsebrot", "icon": "93_sandwich_dish", "need": {"f:brotlaib": 1, "f:kaese": 1}, "sell": 250},
	{"id": "karamelltorte", "name": "Karamelltorte", "icon": "cake_karamell", "need": {"weizen": 1, "f:milch": 2, "f:frischei": 1}, "sell": 190},
	{"id": "zitronentorte", "name": "Zitronentorte", "icon": "cake_zitrone", "need": {"f:frischei": 2, "f:obst": 2, "f:milch": 1}, "sell": 140},
	{"id": "regenbogentorte", "name": "Regenbogentorte", "icon": "cake_regenbogen", "need": {"weizen": 2, "f:frischei": 3, "f:milch": 2, "erdbeere": 1}, "sell": 420},
	{"id": "karottentorte", "name": "Karotten-Sahnetorte", "icon": "cake_karotte", "need": {"karotte": 2, "f:frischei": 1, "f:milch": 1}, "sell": 130},
	{"id": "erdbeersahne", "name": "Erdbeer-Sahnetorte", "icon": "cake_erdbeer", "need": {"erdbeere": 2, "f:frischei": 1, "f:milch": 2}, "sell": 175},
	{"id": "zimtschnecke", "name": "Zimtschnecken", "icon": "ds_zimt", "need": {"weizen": 1, "f:milch": 1, "f:frischei": 1}, "sell": 150},
	{"id": "vanillepudding", "name": "Vanillepudding", "icon": "ds_pudding", "need": {"f:milch": 2, "f:frischei": 1}, "sell": 95},
	{"id": "schokoerdbeeren", "name": "Schoko-Erdbeeren", "icon": "ds_schokoerdbeere", "need": {"erdbeere": 2, "f:milch": 1}, "sell": 120},
	{"id": "honigkuchen", "name": "Honigkuchen", "icon": "cake_karamell", "need": {"f:honig": 2, "weizen": 1, "f:frischei": 1}, "sell": 230},
	{"id": "honigmilch", "name": "Heiße Honigmilch", "icon": "ds_pudding", "need": {"f:honig": 1, "f:milch": 1}, "sell": 120},
	{"id": "strauss", "name": "Blumenstrauß", "icon": "fl_strauss", "need": {"rose": 1, "tulpe": 1, "margerite": 1}, "sell": 120},
	{"id": "butterkekse", "name": "Butterkekse", "icon": "ds_cookies", "need": {"f:frischei": 1, "f:milch": 1, "sonnenblume": 1}, "sell": 90},
]
const WOOD_PRICE := 3
const STONE_PRICE := 4
const PLAYER_FRAME := Vector2(96, 64)
## Spielfigur: Bilder in doppelter Auflösung (tools/make_hd_player.py), gezeichnet 25 % größer
const PLAYER_HD := 2.0
const PLAYER_SCALE := 1.25
const PLAYER_ANCHOR := Vector2(48, 39)

const CREDIT_LINES := [
	"CREDITS",
	"",
	"Buch-Oberfläche (Guide, Erfolge): Complete UI Book Styles Pack - TravelBookLite",
	"Neue Gegner und Bosse: Monsters Creatures Fantasy, Evil Wizard 2, Flying Demon, Free Enemies",
	"Möbel in den Stadthäusern: Pixel Lands Interiors - Trislin",
	"Regen- und Schnee-Shader: Brian Smith (steampunkdemon.itch.io), MIT",
	"Menü-, Ernte- und Auftragsklänge: Cozy Farm UI Sounds Lite (CC0 u. a. Kenney)",
	"Holzsteg: Cute Fantasy (Kenmi)",
	"Verschneite Fichten: Pixel Art Spruce Tree Pack - Snow Edition",
	"Bodentexturen: Free Pixel Tiles Pack",
	"Lichtsäule bei Belohnungen: Holy VFX",
	"Portal-Shader: nach BinbunVFX Portal VFX",
	"Schwertskelette: Skeletons Free Pack",
	"Zerbrechliche Töpfe: Breakable Pots",
	"Reitpferd: Pixel Horse",
	"Oberfläche: Free Hologram Interface - Wenrexa",
	"Zauber: Pixel Magic Effects - Foozle (lordfitoi)",
	"Raumstation-Tiles: TileSet v1.0 (Weltraum-Paket)",
	"Toaster Bot, Outer Buddies (Alien-Soldat), Aliens aus 2D Space Shooter",
	"Geschütze: SciFi Buildings · Sounds: Nintendo SFX · Hologramme nach Godot Hologram FX",
	"Zauber-, Trank- und RPG-Symbole: Wenrexa",
	"Sprechblasen der Stadtbewohner: Pipoya Popup Emotes",
	"Herbst- und Winterdeko: Halloween Pack, Christmas Free Stuff",
	"Totenkopf- und Säure-Geschosse: Dark VFX und Acid VFX",
	"Kleine Vögel am Hof: Tiny Farm Pack - Vryell",
	"Mondhöhle: Goblin und Skelett, Schwert-Animation - Sunnyside World (Daniel Diggle)",
	"Waffen- und Juwelen-Icons - Raven Fantasy Icons",
	"Musik: Light-/Night-Ambient-, Ambient- und Action-Pack (mp3-Paket)",
	"Tag, Nacht, Stadt, Höhle, Boss und Fanfaren",
	"Weitere Stücke: Generic Old West Audio - Vacaroxa",
	"Höhlen-Tiles, Fackeln, Feuerschalen, Vasen, Gold: craftpix.net Free Dungeon Pack",
	"Knochen, Gräber, Ruinen, Thron: craftpix.net Free Undead Tileset",
	"Schleim, Ratte, Fledermaus, Mimic, Feuerwurm: Monsters Creatures Fantasy 2 / Fire Worm - Luiz Melo",
	"Wolf, Wildschwein, Bär, Reh, Hase, Fuchs: Minifolks Forest Animals - LYASeeK",
	"Unterwasserwelt (Taucher, Fische, Minen, Korallen, Ruinen): Underwater Diving - ansimuz",
	"Animierte Truhen: Animated Chests (Free-Pack von itch.io)",
	"Fässer und Kisten mit Bruch-Animation: Destructible Objects Sprite Sheet",
	"Neue Waffen-Icons: 32x32 Pixel Weapons (Free)",
	"Frostwächter: Frost Guardian FREE (chierit)",
	"Schmied: FREE Blacksmith 2D Pixel Art (CraftPix)",
	"Kobold-Krieger: FREE Kobold Warrior 2D Pixel Art (CraftPix)",
	"Kristalle, Pilze, Feuertor: Free Top-Down Cave Objects (CraftPix)",
	"Blut-Effekte: NEw pack blood (im Menü abschaltbar)",
	"Schriften: Nunito und Fredoka (SIL Open Font License)",
	"Lava und Wasserbecken: Super Retro World Dungeon Pack - Gif, Noiracide, Romi",
	"Große Effekte (Explosion, Wirbel, Ringe, Sternenpuff): VFX Free Pack",
	"Marktstände: Super Retro World Market Pack (CC-BY)",
	"Lagerfeuer: Super Retro World Exterior Pack - Gif (@gif_not_jif)",
	"Effekte (Feuer, Treffer, Portal, Funken): Free Pixel Effects Pack - Davit Masia / CodeManu (gemeinfrei)",
	"Licht und Nebel: eigene Shader",
	"Guide-Buch: eigene Zeichnung, Farben angelehnt an Paper UI System",
	"",
	"Sunnyside World - Daniel Diggle (danieldiggle.itch.io/sunnyside)",
	"Welt, Bauer, Tiere, Gemüse, Haus, Bäume, Oberfläche",
	"",
	"Pixel Food - Ghostpixxells (Gerichte und Kochen)",
	"Paper UI System - Humble Pixel (Menü-Papier)",
	"Schrift Jersey 10 - Soft Type Project (SIL Open Font License)",
	"Rahmen, Bänder und Symbole der Oberfläche: eigene Pixelgrafik",
	"Katzen: AllCatsDemo (Free-Pack von itch.io)",
	"Hausinneres: Modern Interiors Free - LimeZu (nicht kommerziell)",
	"Stadthäuser, Zäune, Blumen: Cute Fantasy Free - Kenmi (nicht kommerziell)",
	"Laternen, Bänke, Briefkästen: Super Retro Ranch - Gif (Free Tier, nicht kommerziell)",
	"Scheune, Hühnerstall, Gewächshaus, Brunnen: eigene Pixelgrafik",
	"Musik und Wetterstimmung: eigene Komposition (synthetisch erzeugt)",
	"",
	"400 Sounds Pack / 96 Extra SFX - Soundeffekte (Free-Packs von itch.io)",
	"",
	"Godot Engine - MIT-Lizenz",
	"",
	"[Esc] zurück",
]

var CROPS := {
	"karotte": {"name": "Karotte", "file": "carrot", "grow": 20.0, "price": 2, "sell": 6, "seasons": [0, 2]},
	"radieschen": {"name": "Radieschen", "file": "radish", "grow": 24.0, "price": 3, "sell": 9, "seasons": [0, 1]},
	"kartoffel": {"name": "Kartoffel", "file": "potato", "grow": 32.0, "price": 5, "sell": 15, "seasons": [0, 2]},
	"rote_bete": {"name": "Rote Bete", "file": "beetroot", "grow": 36.0, "price": 6, "sell": 18, "seasons": [1, 2]},
	"kohl": {"name": "Kohl", "file": "cabbage", "grow": 28.0, "price": 4, "sell": 12, "seasons": [0, 2]},
	"kuerbis": {"name": "Kürbis", "file": "pumpkin", "grow": 50.0, "price": 10, "sell": 32, "seasons": [2]},
	"sonnenblume": {"name": "Sonnenblume", "file": "sunflower", "grow": 44.0, "price": 8, "sell": 26, "seasons": [1]},
	"ei": {"name": "Pet-Ei", "file": "", "grow": 60.0, "price": 25, "sell": 0, "seasons": [0, 1, 2, 3]},
	"fei": {"name": "Fantasy-Ei", "file": "", "grow": 90.0, "price": 0, "sell": 0, "seasons": [0, 1, 2, 3], "rare": true},
	"blumenkohl": {"name": "Blumenkohl", "file": "cauliflower", "grow": 56.0, "price": 0, "sell": 85, "seasons": [0, 2], "rare": true},
	"gruenkohl": {"name": "Grünkohl", "file": "kale", "grow": 40.0, "price": 0, "sell": 60, "seasons": [2, 3], "rare": true},
	"pastinake": {"name": "Pastinake", "file": "parsnip", "grow": 34.0, "price": 0, "sell": 52, "seasons": [0, 2, 3], "rare": true},
	"weizen": {"name": "Weizen", "file": "wheat", "grow": 48.0, "price": 28, "sell": 55, "seasons": [1, 2]},
	# Neue Feldfrüchte (Super Retro Ranch Wachstum, Vegetables-Symbole)
	"erdbeere": {"name": "Erdbeere", "file": "strawberry", "grow": 30.0, "price": 6, "sell": 20, "seasons": [0, 1]},
	"zwiebel": {"name": "Zwiebel", "file": "onion", "grow": 26.0, "price": 4, "sell": 13, "seasons": [0, 2]},
	"brokkoli": {"name": "Brokkoli", "file": "broccoli", "grow": 36.0, "price": 6, "sell": 19, "seasons": [0, 2, 3]},
	# Blumen (Tiny Garden Pack): bringen Farbe auf den Hof und mehr Honig für die Bienen
	"rose": {"name": "Rose", "file": "fl_rose", "grow": 40.0, "price": 9, "sell": 30, "seasons": [0, 1], "flower": true},
	"lilie": {"name": "Feuerlilie", "file": "fl_lilie", "grow": 36.0, "price": 8, "sell": 26, "seasons": [1]},
	"margerite": {"name": "Margerite", "file": "fl_margerite", "grow": 24.0, "price": 4, "sell": 13, "seasons": [0, 1, 2]},
	"hortensie": {"name": "Hortensie", "file": "fl_hortensie", "grow": 44.0, "price": 10, "sell": 34, "seasons": [1, 2]},
	"hyazinthe": {"name": "Hyazinthe", "file": "fl_hyazinthe", "grow": 30.0, "price": 6, "sell": 20, "seasons": [0]},
	"orchidee": {"name": "Orchidee", "file": "fl_orchidee", "grow": 55.0, "price": 14, "sell": 48, "seasons": [1, 2]},
	"tulpe": {"name": "Tulpe", "file": "fl_tulpe", "grow": 26.0, "price": 5, "sell": 16, "seasons": [0]},
	"tomate": {"name": "Tomate", "file": "tomato", "grow": 38.0, "price": 7, "sell": 22, "seasons": [1]},
	"paprika": {"name": "Paprika", "file": "pepper", "grow": 44.0, "price": 8, "sell": 26, "seasons": [1, 2]},
	"aubergine": {"name": "Aubergine", "file": "eggplant", "grow": 42.0, "price": 8, "sell": 25, "seasons": [1]},
	"mais": {"name": "Mais", "file": "corn", "grow": 46.0, "price": 9, "sell": 28, "seasons": [1, 2]},
	"lauch": {"name": "Lauch", "file": "leek", "grow": 34.0, "price": 5, "sell": 16, "seasons": [2, 3]},
}
var CROP_KEYS := ["karotte", "radieschen", "kartoffel", "rote_bete", "kohl", "kuerbis", "sonnenblume", "ei", "fei",
		"blumenkohl", "gruenkohl", "pastinake", "weizen", "erdbeere", "zwiebel", "brokkoli", "tomate", "paprika", "aubergine", "mais", "lauch", "margerite", "tulpe", "hyazinthe", "rose", "lilie", "hortensie", "orchidee"]
var WEAPONS := {
	"rost": {"name": "Altes Schwert", "dmg": 2.0, "reach": 26.0, "wide": false, "icon": 0, "col": Color(0.85, 0.88, 0.95), "glow": 0.0,
		"desc": "Solide, aber ohne Zauber."},
	"rubin": {"name": "Rubindolch", "dmg": 3.0, "reach": 24.0, "wide": false, "icon": 1, "col": Color(1.0, 0.35, 0.3), "glow": 0.6,
		"desc": "Glüht rot und schlägt hart zu."},
	"mond": {"name": "Mondsichel", "dmg": 4.0, "reach": 32.0, "wide": true, "icon": 2, "col": Color(0.9, 0.95, 1.0), "glow": 0.85,
		"desc": "Trifft alle Gegner rundherum."},
	"smaragd": {"name": "Smaragdklinge", "dmg": 5.0, "reach": 30.0, "wide": false, "icon": 3, "col": Color(0.4, 1.0, 0.55), "glow": 1.0,
		"desc": "Heilt dich, wenn ein Gegner fällt."},
	"stahl": {"name": "Stahlschwert", "dmg": 3.0, "reach": 27.0, "wide": false, "icon": 4, "col": Color(0.8, 0.85, 0.95), "glow": 0.2,
		"desc": "Gut ausbalanciert, schnell geschwungen.", "tier": 0},
	"eisspeer": {"name": "Eisspeer", "dmg": 3.0, "reach": 40.0, "wide": false, "icon": 5, "col": Color(0.6, 0.95, 1.0), "glow": 0.7,
		"desc": "Sehr lange Reichweite.", "tier": 1},
	"hammer": {"name": "Bauernhammer", "dmg": 4.0, "reach": 24.0, "wide": true, "icon": 6, "col": Color(0.95, 0.8, 0.55), "glow": 0.0,
		"desc": "Schwer - trifft alles rundherum.", "tier": 1},
	"frost": {"name": "Frostklinge", "dmg": 5.0, "reach": 29.0, "wide": false, "icon": 7, "col": Color(0.55, 0.9, 1.0), "glow": 0.8,
		"desc": "Kaltes Leuchten, harter Schnitt.", "tier": 1},
	"schatten": {"name": "Schattenschwert", "dmg": 6.0, "reach": 28.0, "wide": false, "icon": 8, "col": Color(0.55, 0.5, 1.0), "glow": 0.9,
		"desc": "Aus der Tiefe der Mondhöhle.", "tier": 2},
	"drachenspeer": {"name": "Drachenspeer", "dmg": 5.0, "reach": 44.0, "wide": false, "icon": 9, "col": Color(1.0, 0.4, 0.25), "glow": 0.9,
		"desc": "Glühende Spitze, riesige Reichweite.", "tier": 2},
	"flamme": {"name": "Flammenschwert", "dmg": 7.0, "reach": 30.0, "wide": false, "icon": 10, "col": Color(1.0, 0.45, 0.2), "glow": 1.0,
		"desc": "Brennt heller als jede Fackel.", "tier": 2},
	"sternen": {"name": "Sternenklinge", "dmg": 8.0, "reach": 32.0, "wide": true, "icon": 11, "col": Color(0.45, 1.0, 0.9), "glow": 1.0,
		"desc": "Legendär: trifft rundherum und leuchtet wie die Sterne.", "tier": 3},
}
var WEAPON_ORDER := ["rost", "stahl", "rubin", "eisspeer", "hammer", "mond", "frost", "smaragd", "schatten", "drachenspeer",
		"flamme", "sternen"]
const TOOL_GLOW := [Color(0, 0, 0, 0), Color(0.45, 0.8, 1.0), Color(1.0, 0.8, 0.3)]

var PET_TYPES := [
	{"name": "Ente", "role": "giessen", "label": "Gießer", "tex": TEX_DUCK,
		"frame": 16, "anchor": Vector2(8, 13), "speed": 64.0, "mult": 1},
	{"name": "Huhn", "role": "saeen", "label": "Säer", "tex": TEX_CHICKEN,
		"frame": 32, "anchor": Vector2(16, 27), "speed": 56.0, "mult": 1},
	{"name": "Schwein", "role": "ernten", "label": "Ernter", "tex": TEX_PIG,
		"frame": 32, "anchor": Vector2(16, 27), "speed": 52.0, "mult": 1},
	{"name": "Schaf", "role": "saeen", "label": "Säer", "tex": TEX_SHEEP,
		"frame": 32, "anchor": Vector2(16, 27), "speed": 46.0, "mult": 1},
	{"name": "Kuh", "role": "ernten", "label": "Ernter x2", "tex": TEX_COW,
		"frame": 32, "anchor": Vector2(16, 27), "speed": 40.0, "mult": 2},
]
var PET_POOL := [0, 0, 1, 1, 2, 3, 4]
## Fantasy-Pets (Tiny Creatures, tools/make_fpets.py): schlüpfen aus Fantasy-Eiern, arbeiten auf mehreren Feldern zugleich
const FANTASY_PETS := [
	["wasserelf", "Wasserelementar", "giessen", "Gießer x3", 70.0, 3],
	["eisdrache", "Eisdrache", "giessen", "Gießer x2, schnell", 90.0, 2],
	["blattdrache", "Blattdrache", "saeen", "Säer x2", 80.0, 2],
	["fee", "Fee", "saeen", "Säer x3", 66.0, 3],
	["einhorn", "Einhorn", "ernten", "Ernter x3", 64.0, 3],
	["pegasus", "Pegasus", "ernten", "Ernter x2, schnell", 96.0, 2],
	["feuerdrache", "Feuerdrache", "ernten", "Ernter x2, Wärme", 76.0, 2],
	["goldgreif", "Goldgreif", "ernten", "Ernter x2, findet Münzen", 80.0, 2],
]

var ground: Array = []
var gvar: Array = []
var solid: Array = []
var tiles: Array = []
var crop_type: Array = []
var growth: Array = []
var watered: Array = []
var decor: Array = []

var crop_tex: Dictionary = {}
var player_tex: Dictionary = {}
var player_base: Dictionary = {}
var look: Array = [0, 0, 0, 0]   # Haut, Haarfarbe, Kleidung, Akzent (Indizes in looks.gd)
var look_row := 0
var wear: Array = [-1, -1]   # Hut, Brille (Index, -1 = keine)
var _wear_tex: Dictionary = {}
var look_dirty := false
var hair := "spikeyhair"

var cam: Camera2D
var hud

const SPAWN := Vector2(696, 520)

var player := SPAWN
var face := Vector2(0, 1)
var face_left := false
var moving := false
var jump_t := 0.0          # > 0 = in der Luft
var jump_dir := Vector2.ZERO
var land_t := 0.0          # Stauch-Effekt nach der Landung
var idle_t := 0.0
var aim_mouse := false
var _dust_t := 0.0
var running := false
var act_anim := ""
var act_t := 0.0
var anim_t := 0.0
var player_anim_t := 0.0

var coins := 15
var seeds := {}
var harvest_inv := {}
var dishes := {}
var eat_buff := 0.0
var cook_msg := ""
var sound_count := 0
var wood := 0
var stone := 0
var fx: Array = []
var menu_open := false
var menu_page := "main"
var menu_sel := 0
var selected := 0
var pets: Array = []
var pet_counter := 0

var day := 1
var day_time := 0.0
var season := 0
var year := 1
var day_in_season := 1
var parts: Array = []
var shaking: Array = []
var shake_t := 0.0
var pad_mode := false
var guide_cat := 0
var _pad_t := 0.0

var wild
var forage := {"pfifferling": 0, "steinpilz": 0, "trueffel": 0, "obst": 0, "pilz": 0, "forelle": 0, "karpfen": 0, "goldfisch": 0, "stiefel": 0, "frischei": 0, "juwel": 0, "milch": 0, "perle": 0, "brotlaib": 0, "konserve": 0, "wolle": 0, "stoff": 0, "kaese": 0, "honig": 0, "fleisch": 0}
var town
var werk
var pc
var hero
var gear                 # Aufwerten, Sockel, Flügel, Beute-Drachen (gear.gd)
var klassen              # Klassen und Fertigkeiten (klassen.gd)
var combat_bar := false  # Kampfleiste (Angriff, Fertigkeiten, Tränke) statt Werkzeugleiste - Tab wechselt
var _combat_area := false
var move_to := Vector2.INF      # Maus-Laufen: Ziel
var click_tgt := {}             # angeklicktes Ziel: {"k": "mob"/"obj", "o": Dictionary, "hits": int}
var aim_override := Vector2.INF # Zielen auf ein angeklicktes Ziel statt auf die Maus
var _mm_hold := false           # linke Maustaste wird für Maus-Laufen gehalten
var _mm_stuck := 0.0
var dodge_t := 0.0
var dodge_dir := Vector2.ZERO
var dodge_cd := 0.0
var vlt                        # Lagertruhe im Haus
var gadgets := {}              # Arbeitsgeräte: id -> Stufe
var shrooms := {}              # Pilz-Sammelalbum: id -> gefundene Anzahl
var gad_t := {}
var TEX_TREE_AUT: Texture2D = null
var TEX_BIRCH: Array = []
var amb
var rain_rect: ColorRect
var snow_rect: ColorRect
var _demo_tree := -1
var TEX_GATE: Texture2D = null
var gruft = null
var place_mode := ""        # "" / "build:<id>" / "fence"
var _gruft_hidden: Array = []
var dlg: Dictionary = {}
var shop_mode := "shop"
var _zone_name := ""
var area := "farm"
var ret_dun_sub := 1
var cine := {}
var ach_page := 0
## Kamerafahrt zum geöffneten Portal: {t, from, to, burst}
var pcam := {}
var trans_len := 2.0
var trans_kind := ""
var stall                   # begehbare Ställe (scripts/stall.gd)
var tame                    # gezähmte Monster und Begleiter (scripts/tame.gd)
var wildnis                 # unendliche Wildnis (scripts/wildnis.gd)
var portal_scrolls := 0     # Portal-Schriftrollen (Lagerfeuer mit dem Portalstein am Haus verbinden)
var wgate := Vector2i(-1, -1)    # Waldtor zur Wildnis am Südrand des Hofs
var wstone := Vector2i(-1, -1)   # Portalstein am Haus
var _wild_spots_tried := false
var ranch_gate := Vector2i(-1, -1)   # Tor zum Monsterhof (Kachel), entsteht beim ersten gezähmten Monster
var stall_ret := Vector2.ZERO
var trans_t := -1.0
var trans_to := ""
var fish_state := 0
var fish_t := 0.0
var fish_tile := Vector2i.ZERO
var fish_anchor := Vector2.ZERO
var fish_pick := ""         # Fisch, der gerade beißt
var fish_ph := 0.0          # Minispiel: Phase des Zeigers
var fish_zone := 0.5        # Mitte des grünen Bereichs (0-1)
var fish_tries := 2
var fish_log := {}          # Fisch-Album: id -> {"n": gefangen, "max": größter in cm}
var tool_lv := {"hoe": 1, "can": 1, "axe": 1, "pick": 1}
var boots := 0
var worked: Array = []
var occ := {}
var stats := {}
var quest_i := 0
var quest_base := 0
var _save_t := 0.0
var _no_save := false
var merch_tex: Texture2D
var music_on := true
var music_lv := 3
const MUSIC_LV_NAMES := ["aus", "leise", "mittel", "laut"]
const MUSIC_LV_DB := [-80.0, -27.0, -21.0, -15.0]
var _mvar: Dictionary = {}
var _mcat := ""
var _music: AudioStreamPlayer
var _music_track := ""
var music_streams := {}
var jingles := {}
var _jingle: AudioStreamPlayer
var _duck_t := 0.0
var _audio_chk := 3.0
var blood_on := true
var light_mat: ShaderMaterial
var gfx_tilt := false         # Unschärfe oben/unten: entfernt
var glow_mat: ShaderMaterial
var post_mat: ShaderMaterial
var vfx
var hitstop := 0.0
var force_zombie := false
var diver_tex := {}
var force_rain := false
var whirl_pos := Vector2.ZERO
var portal_fx: Node2D
## Waffen-Aufwertung beim Schmied: +0 bis +15, jede Stufe +40 % Schaden
var wlv: Dictionary = {}
const WLV_MAX := 20
## Tränke (Wenrexa Potions): Heilung, Energie, Schutz
var potions := {"heil": 0, "energie": 0, "schutz": 0}
var shield_t := 0.0
const POTIONS := {
	"heil": {"name": "Heiltrank", "desc": "Füllt 3 Herzen wieder auf", "price": 40, "icon": "potion_red", "key": "H"},
	"energie": {"name": "Energietrank", "desc": "Füllt die Zauber-Energie sofort auf", "price": 30, "icon": "potion_blue", "key": "J"},
	"schutz": {"name": "Schutztrank", "desc": "10 Sekunden lang nur halber Schaden", "price": 60, "icon": "potion_green", "key": "K"},
}
const POTION_ORDER := ["heil", "energie", "schutz"]
static var skip_title := false
static var open_coop := false    # vom Titelbild "Online-Koop": nach dem Laden gleich die Koop-Seite öffnen
var title_open := false
var title_sel := 0
var title_confirm := false
var title_t := 0.0
var mana := 100.0
const SPELL_COST := 45.0
const WEAPON_SPELL := {"rubin": "fire", "flamme": "fire", "drachenspeer": "fire", "frost": "water", "eisspeer": "water",
	"smaragd": "earth", "hammer": "earth", "mond": "tornado", "sternen": "tornado", "schatten": "portal"}
const SPELL_NAMES := {"fire": "Feuerball", "water": "Wasserkugel (verlangsamt)", "earth": "Erdstacheln", "tornado": "Wirbelsturm",
	"portal": "Schattenportal (zieht Gegner an)", "wind": "Windklinge"}
var deep_max := 1
var deep_cp := 1
var ach_done: Array = []
var ach_pop: Array = []
var _ach_t := 3.0
var folk
var chests_no_weapon := 0
# Pferd (Pixel Horse Pack): kaufen beim Händler, mit E auf- und absteigen
var has_horse := false
var horse_col := "brown"
var horse_pos := Vector2.ZERO
var riding := false
var horse_t := 0.0
var horse_rear := 0.0
var horse_left := false
var _hoof_t := 0.0
var horse_tex: Dictionary = {}
const HORSE_COLS := {"brown": "Fuchs", "black": "Rappe", "white": "Schecke"}
const HORSE_DESC := {"brown": "braunes Fell", "black": "schwarzes Fell", "white": "weiß gescheckt"}
const HORSE_PRICE := 250
const HORSE_SWAP := 60
var decor_edit := false
var edit_tab := 0
var edit_page := 0
var seasonal
var flashes: Array = []
var water_fx: Node2D
var gcache: Node2D       # Boden-Zwischenspeicher (flüssiges Laufen)
var cv: CanvasItem       # Zeichenfläche für Boden-Funktionen (self oder ein Boden-Stück)
var whirl_area := "farm"
var whirl_day := -1
## Meteorit: fällt manchmal nachts auf den Hof und öffnet ein Portal zur Alien-Raumstation
var meteor_day := -1
var meteor_pos := Vector2.ZERO
var meteor_t := 99.0
var meteor_roll := -1
var meteor_seen := false
var no_rain := false
var _rain_player: AudioStreamPlayer
var _lightning_t := 0.0
var stove_pos := Vector2.ZERO
var sleep_t := 0.0
var interior
var indoor := false
var outdoor_pos := Vector2.ZERO
var dungeon
var dun := false
var hp := 10
var hp_max := 10
var inv_t := 0.0
var weapons: Array = ["rost"]
var weapon := "rost"
var dig_spots := {}
var banner := {}
var _aura_t := 0.0
var _cave_t := 0.0
var _moon_note := -1
var sun_sk := 0.0
var sun_len := 0.4
var shadow_a := 0.2

var message := ""
var message_time := 0.0

var sfx: Dictionary = {}
var _players: Array = []
var _step_t := 0.0
var _step_n := 0
var _bird_t := 10.0

var _demo_frame := -1
var _smoke_frames := -1
var _smoke_ok := true


func _ready() -> void:
	for fp in FANTASY_PETS:
		PET_TYPES.append({"name": fp[1], "role": fp[2], "label": fp[3], "tex": load("res://assets/pets/fp_%s.png" % fp[0]),
				"frame": 16, "anchor": Vector2(8, 14), "speed": fp[4], "mult": fp[5], "fantasy": fp[0]})
	WEAPONS.merge(ItemsScript.weapon_dict())
	for oid in ItemsScript.ORE_ORDER:
		forage[oid] = 0
	for fid in ItemsScript.FISH_ORDER:
		forage[fid] = int(forage.get(fid, 0))
		FORAGE_PRICE[fid] = int(ItemsScript.FISH[fid][2])
		FISH_NAMES[fid] = str(ItemsScript.FISH[fid][0])
	RECIPES.append_array(ItemsScript.FISH_RECIPES)
	BUFF_OF.merge(ItemsScript.FISH_BUFFS)
	for tid in ItemsScript.TROPIC_ORDER:
		forage[tid] = 0
		FORAGE_PRICE[tid] = int(ItemsScript.TROPICS[tid][1])
	RECIPES.append_array(ItemsScript.TROPIC_RECIPES)
	BUFF_OF.merge(ItemsScript.TROPIC_BUFFS)
	WEAPON_ORDER.append_array(ItemsScript.weapon_ids())
	vlt = VaultScript.new()
	vlt.setup(self)
	var n := W * H
	tiles.resize(n)
	tiles.fill(S_GRASS)
	crop_type.resize(n)
	crop_type.fill("")
	growth.resize(n)
	growth.fill(0.0)
	watered.resize(n)
	watered.fill(false)
	for key in CROP_KEYS:
		seeds[key] = 0
		harvest_inv[key] = 0
	for r in RECIPES:
		dishes[r["id"]] = 0
	seeds["karotte"] = 8
	_load_textures()
	_load_sounds()
	_fix_audio()
	var cur: Texture2D = load("res://assets/ui/cursor.png")
	var cur_h: Texture2D = load("res://assets/ui/cursor_hand.png")
	if cur != null:
		Input.set_custom_mouse_cursor(cur, Input.CURSOR_ARROW, Vector2(1, 1))
	if cur_h != null:
		Input.set_custom_mouse_cursor(cur_h, Input.CURSOR_POINTING_HAND, Vector2(11, 1))
	town = TownScript.new()
	town.g = self
	_gen_world()
	wild = WildScript.new()
	wild.setup(self)
	amb = AmbientScript.new()
	amb.g = self
	pc = PetCareScript.new()
	pc.setup(self)
	hero = HeroScript.new()
	hero.setup(self)
	gear = GearScript.new()
	gear.setup(self)
	klassen = KlassenScript.new()
	klassen.setup(self)
	add_child(klassen)
	interior = InteriorScript.new()
	interior.setup(self)
	stall = preload("res://scripts/stall.gd").new()
	stall.setup(self)
	tame = preload("res://scripts/tame.gd").new()
	tame.setup(self)
	wildnis = preload("res://scripts/wildnis.gd").new()
	wildnis.setup(self)
	werk = WerkScript.new()
	werk.setup(self)
	dungeon = DungeonScript.new()
	dungeon.setup(self)

	for dan in ["idle", "swim", "rush", "hurt"]:
		diver_tex[dan] = load("res://assets/sea/diver_%s.png" % dan)
	for hc in HORSE_COLS.keys():
		for ha in ["idle", "run", "raise"]:
			horse_tex["%s_%s" % [hc, ha]] = load("res://assets/horse/horse_%s_%s.png" % [hc, ha])
	folk = preload("res://scripts/townsfolk.gd").new()
	folk.setup(self)
	seasonal = preload("res://scripts/season.gd").new()
	seasonal.setup(self)
	water_fx = preload("res://scripts/water_fx.gd").new()
	water_fx.setup(self)
	add_child(water_fx)
	cv = self
	gcache = preload("res://scripts/ground_cache.gd").new()
	gcache.setup(self)
	add_child(gcache)
	var holo := preload("res://scripts/holo_fx.gd").new()
	holo.setup(self)
	add_child(holo)
	portal_fx = preload("res://scripts/portal_fx.gd").new()
	portal_fx.setup(self)
	add_child(portal_fx)
	vfx = VfxScript.new()
	vfx.setup(self)
	add_child(vfx)
	cam = Camera2D.new()
	_apply_cam_limits_to(cam)
	# Weiche Kamera ohne Pixel-Rundung: verhindert das Ruckeln/Zittern bei hohen Bildraten
	cam.position_smoothing_enabled = true
	cam.position_smoothing_speed = 9.0
	cam.position = player
	add_child(cam)
	cam.make_current()

	var llayer := CanvasLayer.new()
	llayer.layer = 1
	var lrect := ColorRect.new()
	lrect.size = Vector2(VW, VH)
	lrect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	light_mat = ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = LIGHT_MUL
	light_mat.shader = sh
	lrect.material = light_mat
	llayer.add_child(lrect)
	var grect := ColorRect.new()
	grect.size = Vector2(VW, VH)
	grect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	glow_mat = ShaderMaterial.new()
	var sh2 := Shader.new()
	sh2.code = LIGHT_ADD
	glow_mat.shader = sh2
	grect.material = glow_mat
	llayer.add_child(grect)
	# Nachbearbeitung: Bloom, Farbabstimmung, Vignette (liest das fertige Bild)
	var prect := ColorRect.new()
	prect.size = Vector2(VW, VH)
	prect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	post_mat = ShaderMaterial.new()
	var sh3 := Shader.new()
	sh3.code = POST_SHADER
	post_mat.shader = sh3
	prect.material = post_mat
	llayer.add_child(prect)
	add_child(llayer)
	# Regen- und Schneeschauer (Rain and Snow Shader von Brian Smith, MIT)
	var wlayer := CanvasLayer.new()
	wlayer.layer = 1
	rain_rect = ColorRect.new()
	rain_rect.size = Vector2(VW, VH)
	rain_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rain_rect.color = Color(0, 0, 0, 0)   # sonst ist die Grundfarbe weiß und der Shader deckt alles ab
	var rm := ShaderMaterial.new()
	rm.shader = load("res://assets/shaders/rain_trail.gdshader")
	rm.set_shader_parameter("rain_amount", 110.0)
	rm.set_shader_parameter("near_rain_length", 0.16)
	rm.set_shader_parameter("far_rain_length", 0.07)
	rm.set_shader_parameter("near_rain_width", 0.9)
	rm.set_shader_parameter("far_rain_width", 0.45)
	rm.set_shader_parameter("rain_color", Color(0.72, 0.82, 1.0, 1.0))
	rm.set_shader_parameter("base_rain_speed", 0.9)
	rm.set_shader_parameter("additional_rain_speed", 0.5)
	rm.set_shader_parameter("slant", 0.18)
	rain_rect.material = rm
	rain_rect.visible = false
	wlayer.add_child(rain_rect)
	snow_rect = ColorRect.new()
	snow_rect.size = Vector2(VW, VH)
	snow_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	snow_rect.color = Color(0, 0, 0, 0)
	var sm := ShaderMaterial.new()
	sm.shader = load("res://assets/shaders/rain_snow.gdshader")
	sm.set_shader_parameter("rain_amount", 150.0)
	sm.set_shader_parameter("near_rain_length", 0.022)
	sm.set_shader_parameter("far_rain_length", 0.012)
	sm.set_shader_parameter("near_rain_width", 1.0)
	sm.set_shader_parameter("far_rain_width", 0.6)
	sm.set_shader_parameter("rain_color", Color(1.0, 1.0, 1.0, 1.0))
	sm.set_shader_parameter("base_rain_speed", 0.07)
	sm.set_shader_parameter("additional_rain_speed", 0.05)
	sm.set_shader_parameter("slant", 0.12)
	snow_rect.material = sm
	snow_rect.visible = false
	wlayer.add_child(snow_rect)
	add_child(wlayer)
	_setup_music()

	var layer := CanvasLayer.new()
	layer.layer = 2
	hud = HudScript.new()
	hud.game = self
	var blur := preload("res://scripts/blur_fx.gd").new()
	blur.hud = hud
	layer.add_child(blur)
	layer.add_child(hud)
	add_child(layer)

	var dargs := OS.get_cmdline_user_args()
	title_open = not skip_title and not dargs.has("--smoke") and (not dargs.has("--demo") or OS.get_environment("DEMO_TITLE") != "")
	skip_title = false
	# alter Einzelspeicherstand wird zu Platz 1
	if FileAccess.file_exists(OLD_SAVE) and not FileAccess.file_exists(slot_path(1)):
		DirAccess.rename_absolute(ProjectSettings.globalize_path(OLD_SAVE), ProjectSettings.globalize_path(slot_path(1)))
	SAVE_PATH = slot_path(cur_slot)
	if Coop.is_guest() and not Coop.world.is_empty():
		title_open = false
		_no_save = dargs.has("--smoke") or dargs.has("--demo")
		_load_dict(_coop_merged())
	elif dargs.has("--smoke") or dargs.has("--demo"):
		_no_save = true
	elif not title_open:
		_load_game()
	else:
		_no_save = true
	_garden_old_house()
	_gh_setup()
	_clear_area(Rect2i(BOARD_TILE.x - 2, BOARD_TILE.y - 2, 5, 5))
	solid[BOARD_TILE.y * W + BOARD_TILE.x] = true
	if orders.is_empty():
		gen_orders()
	_clear_area(Rect2i(DOCK_RECT.position.x - 1, DOCK_RECT.position.y - 3, DOCK_RECT.size.x + 2, 7))
	pc.fix_strays()
	_coop_cfg_load()
	# Täglicher Bonus (nicht in Tests/Demos und nicht auf dem Titelbild)
	if not title_open and not _no_save and OS.get_environment("DEMO") == "" and not OS.get_cmdline_user_args().has("--smoke"):
		var dly: String = gear.daily_check()
		if dly != "":
			get_tree().create_timer(1.5).timeout.connect(func() -> void:
				_say(dly)
				play_jingle("complete")
				fxe("daily", player))
	if open_coop and not title_open:
		open_coop = false
		menu_open = true
		menu_page = "coop"
		Coop.scan(true)

	_gen_dig_spots()
	if OS.get_cmdline_user_args().has("--smoke"):
		no_rain = true
	if OS.get_cmdline_user_args().has("--smoke"):
		_smoke_test()
	elif OS.get_cmdline_user_args().has("--demo"):
		_demo_frame = 0
		music_on = false


func _load_textures() -> void:
	for key in CROP_KEYS:
		var file: String = CROPS[key]["file"]
		if file == "":
			continue
		var list: Array = []
		for s in range(1, 6):
			list.append(load("res://assets/sunnyside/crops/%s_%02d.png" % [file, s]))
		crop_tex[key] = list
	merch_tex = load("res://assets/sunnyside/player_longhair_idle.png")
	for anim in ANIM_FRAMES.keys():
		player_base[anim] = load("res://assets/sunnyside/hd/player_%s_%s.png" % [hair, "attackbody" if anim == "attack" else anim])
	_apply_look(true)


## Farben anwenden: im Editor nur die Vorschau (idle), den Rest erst nach dem Schließen (look_dirty).
func _apply_look(full: bool) -> void:
	var ac: Array = hero.armor_cols() if hero != null else [null, null, null]
	var ak := "%s|%s|%s" % [str(ac[0]), str(ac[1]), str(ac[2])]
	for anim in ANIM_FRAMES.keys():
		if full or anim == "idle":
			var bt: Texture2D = player_base[anim]
			var at: Texture2D = Looks.armor(bt, hair, ac, "%s|%s" % [bt.resource_path, ak])
			player_tex[anim] = Looks.recolor(at, look, "%s|%s" % [bt.resource_path, ak])
	look_dirty = not full


func _load_sounds() -> void:
	for n in ["dig", "water", "plant", "harvest", "buy", "step1", "step2", "bird", "hatch", "select", "nope", "chop", "stone", "menu",
			"laser", "boom", "robohit", "powerup", "coin", "back", "confirm", "quest", "bell", "hover", "levelup", "page", "book_open", "thunder"]:
		sfx[n] = load("res://assets/sounds/%s.wav" % n)
	# Cozy Farm UI Sounds LITE (walrussoundqueen): Hofarbeit, Tiere, Laden, Morgen
	for cz in ["hoe_till_01", "seed_plant_01", "water_crops_01", "harvest_pluck_01", "chicken_cluck", "cow_moo", "shop_door_bell",
			"morning_jingle", "gift_love", "item_pickup_01", "quest_complete", "coins_collect", "tool_select_watering_can", "dialogue_blip_01"]:
		sfx["cz_" + cz] = load("res://assets/sounds/cozy/%s.ogg" % cz)
	# Schritte je Untergrund (JDSherbert Footstep Foley Pack)
	for sname in ["grass", "gravel", "wood", "stone", "snow", "metal", "sand", "foliage"]:
		for k in [1, 2]:
			sfx["fs_%s_%d" % [sname, k]] = load("res://assets/sounds/steps/%s_%d.ogg" % [sname, k])
	# Natürliche Klangvarianten (400 Sounds Pack, 96 Extra SFX): ersetzen die alten 8-Bit-Töne, zufällig gewählt
	for grp in SFX_VARS.keys():
		sfx_var[grp] = []
		for k in int(SFX_VARS[grp]):
			sfx_var[grp].append(load("res://assets/sounds/v/%s_%d.ogg" % [grp, k]))
	for i in 12:
		var ap := AudioStreamPlayer.new()
		add_child(ap)
		_players.append(ap)


## Tonausgabe absichern: Standardgerät, nichts stumm (Windows wechselt sonst manchmal ins Leere).
func _fix_audio() -> void:
	if AudioServer.get_output_device_list().has("Default") and AudioServer.output_device != "Default":
		AudioServer.output_device = "Default"
	for b in AudioServer.bus_count:
		AudioServer.set_bus_mute(b, false)
	AudioServer.set_bus_volume_db(0, 0.0)


var sfx_var := {}
var _last_var := {}
const SFX_VARS := {"select": 4, "hover": 2, "nope": 3, "menu": 3, "back": 3, "confirm": 3, "stone": 5, "chop": 5, "harvest": 4,
	"hatch": 4, "buy": 3, "coin": 3, "page": 2, "boom": 3, "powerup": 3, "water": 3, "dig": 2, "plant": 3, "robohit": 5,
	"laser": 4, "levelup": 2, "quest": 2, "bird": 1, "bell": 2, "book_open": 1, "step1": 2, "step2": 2, "thunder": 1}


func _play(sound: String, vol: float = 0.0, pitch: float = 1.0) -> void:
	if sfx_var.has(sound) and (sfx_var[sound] as Array).size() > 0:
		var arr: Array = sfx_var[sound]
		var k: int = randi() % arr.size()
		if arr.size() > 1 and k == int(_last_var.get(sound, -1)):
			k = (k + 1) % arr.size()
		_last_var[sound] = k
		sfx["~" + sound] = arr[k]
		sound = "~" + sound
		vol -= 3.0
		pitch *= randf_range(0.94, 1.06)
	if not sfx.has(sound):
		return
	sound_count += 1
	if _demo_frame >= 0:
		print("DEMO play %s at frame %d" % [sound, _demo_frame])
	for p in _players:
		var ap: AudioStreamPlayer = p
		if not ap.playing:
			ap.stream = sfx[sound]
			ap.volume_db = vol
			ap.pitch_scale = pitch
			ap.play()
			return
	# alle belegt: den am längsten laufenden Ton ersetzen
	var oldest: AudioStreamPlayer = _players[0]
	for p2 in _players:
		var a2: AudioStreamPlayer = p2
		if a2.get_playback_position() > oldest.get_playback_position():
			oldest = a2
	oldest.stream = sfx[sound]
	oldest.volume_db = vol
	oldest.pitch_scale = pitch
	oldest.play()


func _process(delta: float) -> void:
	_sync_slots()
	if gruft2d and dun and not menu_open and pcam.is_empty():
		gruft_t += delta
	if not gruft_result.is_empty():
		gruft_result["show"] = float(gruft_result["show"]) + delta
		if float(gruft_result["show"]) > 12.0:
			gruft_result = {}
	if look_dirty and not menu_open:
		_apply_look(true)
	if hitstop > 0.0:
		hitstop -= delta
		delta *= 0.15
	if _demo_frame >= 0:
		_demo_step()
	if _smoke_frames >= 0:
		_smoke_frames += 1
		if _smoke_frames > 8:
			if _smoke_ok:
				print("SMOKE OK")
			get_tree().quit()
			return

	if gruft != null:
		_update_music(delta)
		return
	_save_t += delta
	if _save_t > 45.0:
		_save_t = 0.0
		_save_game()
	_update_music(delta)
	_update_lighting()
	if not ach_pop.is_empty():
		ach_pop[0]["t"] = float(ach_pop[0]["t"]) + delta
		if float(ach_pop[0]["t"]) > 4.0:
			ach_pop.pop_front()
	_ach_t -= delta
	if _ach_t <= 0.0:
		_ach_t = 2.0
		_check_achievements()
	if not banner.is_empty():
		banner["t"] = float(banner["t"]) + delta
		if float(banner["t"]) > 3.6:
			banner = {}
	if title_open:
		if _demo_frame >= 0:
			_demo_step()
		anim_t += delta
		title_t += delta
		slot_t += delta
		day_time = DAY_LENGTH * 0.42
		wild.update(delta)
		var tp := Vector2(980.0 + sin(title_t * 0.04) * 330.0, 330.0 + sin(title_t * 0.06 + 1.0) * 110.0)
		cam.position = tp
		queue_redraw()
		hud.queue_redraw()
		return
	if trans_t >= 0.0:
		trans_t += delta
		anim_t += delta
		if trans_to != "" and trans_t >= 0.45:
			_set_area(trans_to)
			trans_to = ""
		if trans_t >= trans_len:
			trans_t = -1.0
		queue_redraw()
		hud.queue_redraw()
		return
	if menu_open:
		_pad_nav(delta)
		queue_redraw()
		hud.queue_redraw()
		return
	if decor_edit:
		anim_t += delta
		queue_redraw()
		hud.queue_redraw()
		return

	if not cine.is_empty():
		cine["t"] = float(cine["t"]) + delta
		if float(cine["t"]) > float((cine["lines"] as Array).size()) * 3.0 + 0.6:
			cine = {}
	if not pcam.is_empty():
		_pcam_update(delta)
		return
	if not dlg.is_empty():
		dlg["t"] = float(dlg["t"]) + delta
		anim_t += delta
		queue_redraw()
		hud.queue_redraw()
		return

	anim_t += delta
	horse_t += delta
	folk.update(delta)
	pc.update(delta)
	hero.update(delta)
	gear.update(delta)
	werk.update(delta)
	horse_rear = maxf(0.0, horse_rear - delta)
	_update_player(delta)
	tame.update(delta)
	_update_storm(delta)
	if dun:
		_update_dungeon(delta)
		return
	_hold_farm(delta)
	if not _wild_spots_tried and area == "farm" and not title_open:
		_wild_spots_tried = true
		_place_wild_spots()
	if area == "wild":
		wildnis.update(delta)
	elif area == "stall":
		stall.update(delta)
		if player.y > stall.ORIGIN.y + stall.rh - 2.0:
			leave_stall()
	elif area == "glass":
		if player.y > (GH.end.y - 1) * T + 6:
			leave_gh()
	elif not indoor and _no_save_trans():
		var want_area := "town" if player.x >= 96.0 * T else "farm"
		if want_area != area:
			area = want_area
			_apply_cam_limits_to(cam)
	elif not indoor:
		if area == "farm" and player.x > 93.0 * T:
			_start_trans("town")
		elif area == "town" and player.x < 98.0 * T:
			_start_trans("farm")
		elif area == "town":
			exit_cd = maxf(0.0, exit_cd - delta)
			if player.y > 160.0 * T and player.x > 108.0 * T and player.x < 138.0 * T:
				_exit_try("shore", player + Vector2(0, -56))
			elif player.x > 148.3 * T and player.y > 12.0 * T and player.y < 24.0 * T:
				_exit_try("desert", player + Vector2(-56, 0))
	_fish_update(delta)
	_update_audio(delta)
	_update_fx(delta)
	eat_buff = maxf(0.0, eat_buff - delta)
	_buff_tick(delta)
	sleep_t = maxf(0.0, sleep_t - delta)

	day_time += delta * DAY_LENGTH / (float(DAY_MINUTES[day_len_i]) * 60.0)
	if day_time >= DAY_LENGTH and Coop.is_guest():
		day_time = DAY_LENGTH - 0.01
	if day_time >= DAY_LENGTH:
		day_time = 0.0
		_new_day()
	if moon_open() and _moon_note != day:
		_moon_note = day
		_say("Vollmond! Im Osten öffnet sich die Mondhöhle")
		_play("hatch", -4.0)
	if moon_open() and area == "farm" and not indoor and player.distance_to(town.CAVE_POS) < 320.0:
		_cave_t -= delta
		if _cave_t <= 0.0:
			_cave_t = 0.09
			_puff(town.CAVE_POS + Vector2(randf_range(-14.0, 14.0), -6.0), Color(0.6, 0.7, 1.0, 0.9),
					Vector2(randf_range(-6.0, 6.0), randf_range(-26.0, -10.0)), 1.2, 1.6, -1.0)

	_grow_tick(delta)
	_gadget_tick(delta)
	_update_pets(delta)
	wild.update(delta)
	amb.update(delta)
	_brush_update()
	_meteor_update(delta)

	if message_time > 0.0:
		message_time -= delta
		if message_time <= 0.0:
			message = ""

	if indoor:
		interior.update()
		cam.position = interior.center().round()
	else:
		cam.position = player
	if cam.get_screen_center_position().distance_to(cam.get_target_position()) > 160.0:
		cam.reset_smoothing()
	shake_t = maxf(0.0, shake_t - delta)
	cam.offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)).round() * (shake_t * 6.0) if shake_t > 0.0 else Vector2.ZERO
	queue_redraw()
	hud.queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if gruft != null:
		return
	if menu_open and menu_page == "coop" and hud.coop_edit != "" and event is InputEventKey and event.pressed:
		_coop_type(event)
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var kc: int = event.keycode
		if kc == KEY_F11 or (kc == KEY_ENTER and event.alt_pressed):
			toggle_fullscreen()
			return
	if event is InputEventJoypadButton and event.pressed:
		pad_mode = true
		var jb: int = event.button_index
		var jk := -1
		if jb == JOY_BUTTON_A:
			jk = KEY_E
		elif jb == JOY_BUTTON_B:
			jk = KEY_ESCAPE if menu_open else KEY_F
		elif jb == JOY_BUTTON_RIGHT_STICK or jb == JOY_BUTTON_LEFT_STICK:
			jk = KEY_SPACE
		elif jb == JOY_BUTTON_X:
			jk = KEY_B
		elif jb == JOY_BUTTON_Y:
			jk = KEY_I
		elif jb == JOY_BUTTON_LEFT_SHOULDER:
			jk = KEY_Q
		elif jb == JOY_BUTTON_RIGHT_SHOULDER:
			jk = KEY_R
		elif jb == JOY_BUTTON_START:
			jk = KEY_ESCAPE
		elif jb == JOY_BUTTON_BACK:
			jk = KEY_G
		elif menu_open and jb == JOY_BUTTON_DPAD_UP:
			jk = KEY_W
		elif menu_open and jb == JOY_BUTTON_DPAD_DOWN:
			jk = KEY_S
		elif menu_open and jb == JOY_BUTTON_DPAD_LEFT:
			jk = KEY_A
		elif menu_open and jb == JOY_BUTTON_DPAD_RIGHT:
			jk = KEY_D
		if jk >= 0:
			_on_key(jk)
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and menu_open and hud.drag_input(event):
		return
	if event is InputEventKey and event.pressed and not event.echo:
		pad_mode = false
		_on_key(event.physical_keycode)
	elif event is InputEventMouseButton and event.pressed and title_open:
		if event.button_index == MOUSE_BUTTON_LEFT:
			var th: Dictionary = hud.hit_at(event.position)
			if not th.is_empty() and th["t"] == "title":
				title_sel = int(th["i"])
				_title_key(KEY_E)
			elif not th.is_empty() and th["t"] == "tdel":
				title_sel = int(th["i"])
				_slot_delete(int(th["i"]))
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			_title_key(KEY_ESCAPE)
	elif event is InputEventMouseButton and event.pressed:
		if decor_edit and not menu_open:
			_edit_mouse(event)
		elif menu_open or not dlg.is_empty() or not cine.is_empty():
			_ui_mouse(event)
		else:
			_on_mouse(event)


## Maus in Menüs, Guide, Shop, Dialog: Klick auf die Fläche unter dem Zeiger.
func _ui_mouse(event: InputEventMouseButton) -> void:
	var mb: int = event.button_index
	if mb == MOUSE_BUTTON_WHEEL_UP:
		_on_key(KEY_W)
		return
	if mb == MOUSE_BUTTON_WHEEL_DOWN:
		_on_key(KEY_S)
		return
	if mb == MOUSE_BUTTON_RIGHT:
		_on_key(KEY_ESCAPE)
		return
	if mb != MOUSE_BUTTON_LEFT:
		return
	var h: Dictionary = hud.hit_at(event.position)
	if not h.is_empty():
		ui_click(h)


# ---------------------------------------------------------------- Startbildschirm

var title_page := "main"
var slot_del := -1


func slot_path(n: int) -> String:
	return "user://save_%d.json" % n


## Kurzinfo eines Speicherplatzes (leer = {})
func slot_info(n: int) -> Dictionary:
	var pth := slot_path(n)
	if not FileAccess.file_exists(pth):
		return {}
	var f := FileAccess.open(pth, FileAccess.READ)
	if f == null:
		return {}
	var d: Variant = JSON.parse_string(f.get_as_text())
	if typeof(d) != TYPE_DICTIONARY:
		return {"broken": true}
	var dd: Dictionary = d
	var dy := int(dd.get("day", 1))
	var info := {"day": dy, "season": ((dy - 1) / SEASON_DAYS) % 4, "dis": (dy - 1) % SEASON_DAYS + 1,
		"year": (dy - 1) / (SEASON_DAYS * 4) + 1, "coins": int(dd.get("coins", 0)), "depth": int(dd.get("deep_max", 1)),
		"pets": (dd.get("pets", []) as Array).size(), "hair": str(dd.get("hair", "bowlhair")),
		"ach": (dd.get("ach", []) as Array).size(), "time": int(dd.get("saved_at", 0)), "horse": bool(dd.get("horse", false))}
	return info


func title_items() -> Array:
	var l: Array = []
	if title_page == "slots":
		for n in SLOTS:
			l.append(["slot", str(n + 1)])
		l.append(["back", "Zurück"])
		return l
	l.append(["play", "Spielen"])
	l.append(["coop", "Online-Koop"])
	l.append(["full", "Vollbild: %s" % ("an" if is_fullscreen() else "aus")])
	l.append(["quit", "Beenden"])
	return l


func _title_key(key: int) -> void:
	var items := title_items()
	if key == KEY_W or key == KEY_UP or key == KEY_A or key == KEY_LEFT:
		title_sel = (title_sel + items.size() - 1) % items.size()
		slot_del = -1
		_play("select", -10.0)
	elif key == KEY_S or key == KEY_DOWN or key == KEY_D or key == KEY_RIGHT:
		title_sel = (title_sel + 1) % items.size()
		slot_del = -1
		_play("select", -10.0)
	elif key == KEY_X or key == KEY_DELETE:
		if title_page == "slots" and title_sel < SLOTS:
			_slot_delete(title_sel)
	elif key == KEY_E or key == KEY_ENTER or key == KEY_SPACE or key == KEY_KP_ENTER:
		var id: String = items[clampi(title_sel, 0, items.size() - 1)][0]
		match id:
			"play", "coop":
				open_coop = id == "coop"
				title_page = "slots"
				title_sel = 0
				title_t = maxf(title_t, 1.5)
				slot_t = 0.0
				_play("menu", -4.0)
			"slot":
				_play_slot(title_sel)
			"back":
				title_page = "main"
				title_sel = 0
				open_coop = false
				_play("menu", -6.0)
			"full":
				toggle_fullscreen()
				_play("select", -6.0)
			"quit":
				get_tree().quit()
	elif key == KEY_ESCAPE:
		slot_del = -1
		if title_page == "slots":
			title_page = "main"
			title_sel = 0
			open_coop = false


var slot_t := 0.0


func _play_slot(n: int) -> void:
	cur_slot = n + 1
	skip_title = true
	_play("hatch", -6.0, 1.2)
	get_tree().reload_current_scene()


func _slot_delete(n: int) -> void:
	if slot_info(n + 1).is_empty():
		return
	if slot_del != n:
		slot_del = n
		_play("nope", -8.0)
		return
	DirAccess.remove_absolute(ProjectSettings.globalize_path(slot_path(n + 1)))
	slot_del = -1
	_play("stone", -6.0, 0.8)


func _start_from_title() -> void:
	title_open = false
	_apply_cam_limits_to(cam)
	cam.position = player
	cam.reset_smoothing()
	_play("hatch", -6.0, 1.2)
	hud._intro = 0.0


func ui_hover(h: Dictionary) -> void:
	if title_open and not h.is_empty() and (h["t"] == "title" or h["t"] == "tdel"):
		if title_sel != int(h["i"]):
			title_sel = int(h["i"])
			slot_del = -1
			_play("select", -14.0, 1.2)
		return
	if h.is_empty() or not menu_open:
		return
	var t: String = h["t"]
	var i: int = h["i"]
	if (t == "menu" or t == "row" or t == "cgrid") and menu_sel != i:
		menu_sel = i
		_play("select", -14.0, 1.2)


func ui_click(h: Dictionary) -> void:
	var t: String = h["t"]
	var i: int = h["i"]
	match t:
		"coop_host":
			Coop.host()
		"coop_stop", "coop_leave":
			Coop.leave()
		"coop_found":
			var ips: Array = Coop.found.keys()
			if i < ips.size():
				hud.coop_ip = str(ips[i])
				Coop.join(str(ips[i]))
		"coop_goto":
			coop_goto(i)
		"coop_name":
			hud.coop_edit = "name"
		"coop_ip":
			hud.coop_edit = "ip"
		"coop_join":
			hud.coop_edit = ""
			_coop_cfg_save()
			Coop.join(hud.coop_ip)
		"maptab":
			hud.map_wild = i == 1
			_play("select", -6.0)
		"dlg":
			_dlg_key(KEY_E)
		"dlgc":
			if _dlg_choice_ready():
				_dlg_pick(i)
		"vtab":
			vlt.tab = i
			vlt.sel = 0
			_play("select", -6.0)
		"vst":
			var vr: Array = vlt.rows_vault(vlt.tab)
			if i < vr.size():
				vlt.withdraw(str(vr[i]["k"]), 999999 if Input.is_key_pressed(KEY_SHIFT) else 1)
		"vpk":
			var pr: Array = vlt.rows_pack(vlt.tab)
			if i < pr.size():
				vlt.deposit(str(pr[i]["k"]), 999999 if Input.is_key_pressed(KEY_SHIFT) else 1)
		"vall":
			var mv: int = vlt.deposit_all(-1)
			_say("%d Sorten sortiert eingelagert" % mv if mv > 0 else "Nichts zum Einlagern")
		"menu", "row":
			menu_sel = i
			_menu_key(KEY_E)
		"cgrid":
			menu_sel = i
			_play("select", -8.0)
		"cookbtn":
			_cook(menu_sel)
		"ftab":
			if i == 3:
				shop_mode = "smith"
				menu_page = "shop"
				menu_sel = 0
			elif hud.forge_anim < 0.0:
				hud.forge_tab = i
			_play("select", -6.0)
		"fk":
			if hud.forge_anim < 0.0:
				hud.forge_sel = i
				_play("select", -8.0)
		"fgo":
			hud.forge_start()
		"fopt":
			if i == 0:
				hud.forge_schutz = not hud.forge_schutz
			else:
				hud.forge_glueck = not hud.forge_glueck
			_play("select", -6.0)
		"fsock":
			var fk2: Array = hud.forge_keys()
			if hud.forge_sel < fk2.size() and gear.remove_gem(str(fk2[hud.forge_sel]), i):
				_play("stone", -6.0, 1.6)
				_save_game()
		"fgem":
			var fk3: Array = hud.forge_keys()
			if hud.forge_sel < fk3.size():
				var fkey: String = fk3[hud.forge_sel]
				var gl: Array = hud.forge_gem_list(fkey)
				if i < gl.size() and gear.have(str(gl[i])) > 0 and gear.insert_gem(fkey, str(gl[i])):
					_play("powerup", -8.0, 1.5)
					_ring(player, gear.col_of(str(gl[i])), 0.5, 3.0, 30.0)
					_save_game()
		"fcomb":
			var gt: String = gear.GEM_ORDER[i / 3]
			if gear.combine(gt, i % 3):
				_say("%s verschmolzen!" % gear.name_of("%s:%d" % [gt, i % 3 + 1]))
				_play("powerup", -6.0, 1.3)
				_save_game()
		"fhatch":
			var got: String = gear.hatch()
			if got != "":
				_say("Ein %s ist geschlüpft! (Inventar -> Kostüm)" % gear.PETS[got][0])
				play_jingle("victory")
				fxe("hatch", player)
				_save_game()
		"klasse":
			if klassen.choose(str(klassen.ORDER[i])):
				hud.klasse_switch = false
				hud.klasse_sel = 0
		"kswitch":
			hud.klasse_switch = not hud.klasse_switch
			_play("select", -8.0)
		"kskill":
			hud.klasse_sel = i
			_play("select", -12.0)
		"klearn":
			klassen.learn(str(klassen.skills()[i]["id"]))
		"kbar":
			klassen.set_bar(i, str(klassen.skills()[hud.klasse_sel]["id"]))
			_play("select", -6.0, 1.2)
		"kceq":
			klassen.equip_card(str(klassen.skills()[hud.klasse_sel]["id"]), i)
		"kcmb":
			klassen.combine(str(klassen.skills()[hud.klasse_sel]["id"]), i)
		"kcoff":
			klassen.unequip_card(str(klassen.skills()[hud.klasse_sel]["id"]))
		"kreset":
			klassen.reset_skills()
		"cbar":
			if i == 0:
				basic_attack()
			elif i <= 6:
				klassen.use_slot(i - 1)
			elif i == 7:
				drink("heil")
			elif i == 8:
				drink("energie")
			else:
				use_home_scroll()
		"cwing":
			var wid: String = gear.WING_ORDER[i]
			if gear.wings_owned.has(wid):
				gear.wing = "" if gear.wing == wid else wid
				_play("powerup", -8.0, 1.4)
			else:
				_play("nope", -8.0)
		"cpet":
			var pid: String = gear.PET_ORDER[i]
			if gear.pets_owned.has(pid):
				gear.pet = "" if gear.pet == pid else pid
				gear.pet_p = player + Vector2(-14, -18)
				_play("select", -6.0, 1.4)
			else:
				_play("nope", -8.0)
		"close":
			if menu_page == "look" or menu_page == "guide" or menu_page == "inventory" or menu_page == "cooking" \
					or menu_page == "shop" or menu_page == "petcare" or menu_page == "map" or menu_page == "held" or menu_page == "vault" \
					or menu_page == "forge" or menu_page == "kostuem" or menu_page == "klasse":
				menu_open = false
				_play("menu", -4.0)
			else:
				_menu_key(KEY_ESCAPE)
		"tab":
			menu_page = TABS[i]
			menu_sel = maxi(0, HAIRS.find(hair)) if menu_page == "look" else 0
			_play("select", -6.0)
		"gcat":
			guide_cat = i
			menu_sel = 0
			_play("page", -6.0, 0.9)
		"wwpn":
			_cycle_weapon(1)
			_say("Waffe: %s" % str(WEAPONS[weapon]["name"]))
		"gitem":
			menu_sel = i
			_play("page", -8.0, randf_range(0.95, 1.08))
		"aprev":
			ach_page = maxi(0, ach_page - 1)
			_play("page", -6.0, 0.95)
		"anext":
			ach_page += 1
			_play("page", -6.0, 0.95)
		"gprev":
			_menu_key(KEY_W)
		"gnext":
			_menu_key(KEY_S)
		"look_prev":
			look_step(i, -1)
		"look_next":
			look_step(i, 1)
		"look_row":
			look_row = i
		"icat":
			hud.inv_cat = i
			menu_sel = 0
			_play("select", -8.0)
		"islot":
			menu_sel = i
			_play("select", -12.0)
		"look_ok":
			_menu_key(KEY_E)
		"pcare":
			pc.care(i)
		"hstat":
			hero.add_stat(str(hero.STAT_ORDER[i]))
		"hslot":
			var sln: String = hero.SLOTS[i]
			if hero.equip[sln] != "":
				hero.take_off(sln)
				_play("select", -6.0)
		"hown":
			var oi := 0
			for aid in hero.ARMOR_ORDER:
				if hero.owned.has(aid):
					if oi == i:
						hero.wear(aid)
						break
					oi += 1
		"wup":
			hero.move_weapon(str(weapons[i]), -1)
		"wdn":
			hero.move_weapon(str(weapons[i]), 1)
		"wsto":
			hero.store_weapon(str(weapons[i]))
		"wtake":
			hero.take_weapon(str(hero.stored[i]))


func _no_save_trans() -> bool:
	return _demo_frame >= 0 or _smoke_frames >= 0


func _on_key(key: int) -> void:
	if title_open:
		_title_key(key)
		return
	if true:
		if not pcam.is_empty():
			if key == KEY_ESCAPE or key == KEY_E or key == KEY_SPACE or key == KEY_ENTER:
				_pcam_end()
			return
		if not cine.is_empty():
			if key == KEY_ESCAPE or key == KEY_E or key == KEY_SPACE or key == KEY_ENTER:
				cine = {}
			return
		if not dlg.is_empty():
			_dlg_key(key)
			return
		if menu_open:
			_menu_key(key)
			return
		if decor_edit:
			_edit_key(key)
			return
		if key == KEY_R and indoor and interior.mode == "home":
			start_edit()
			return
		if area == "wild" and wildnis.build_key(key):
			return
		if area == "wild" and key == KEY_P:
			wildnis.toggle_build()
			return
		if place_mode != "":
			if key == KEY_ESCAPE or key == KEY_P:
				_end_build()
			elif build_open and key >= KEY_1 and key <= KEY_9:
				var ci: Array = build_cat_items()
				if key - KEY_1 < ci.size():
					build_pick(int(ci[key - KEY_1]))
			elif build_open and key == KEY_Q:
				build_cat_set(build_cat - 1)
			elif build_open and (key == KEY_E or key == KEY_TAB):
				build_cat_set(build_cat + 1)
			return
		if key == KEY_P:
			start_place()
			return
		if key == KEY_T and not dun and not indoor:
			fertilize()
			return
		if key == KEY_ESCAPE:
			_open_menu("main")
		elif key == KEY_I:
			_open_menu("inventory")
		elif key == KEY_TAB:
			toggle_bar()
		elif key == KEY_G:
			_open_menu("guide")
		elif key == KEY_C:
			_open_menu("credits")
		elif key == KEY_E:
			aim_mouse = false
			_interact()
		elif key == KEY_SPACE:
			if dun or area == "wild":
				dodge()
			else:
				jump()
		elif key == KEY_V:
			gesture()
		elif key == KEY_M:
			if not dun:
				menu_open = true
				menu_page = "map"
				hud.map_wild = area == "wild"
				_play("menu", -6.0)
		elif key == KEY_N:
			_cycle_music()
			_say("Musik: %s" % MUSIC_LV_NAMES[music_lv])
		elif key == KEY_B:
			if not dun:
				_buy_seed()
		elif (dun or area == "wild") and key == KEY_H:
			drink("heil")
		elif (dun or area == "wild") and key == KEY_J:
			drink("energie")
		elif (dun or area == "wild") and key == KEY_K:
			drink("schutz")
		elif key == KEY_Z:
			use_home_scroll()
		elif combat_bar and key == KEY_1:
			basic_attack()
		elif combat_bar and key >= KEY_2 and key <= KEY_7:
			klassen.use_slot(key - KEY_2)
		elif combat_bar and key == KEY_8:
			drink("heil")
		elif combat_bar and key == KEY_9:
			drink("energie")
		elif combat_bar and key == KEY_0:
			use_home_scroll()
		elif key == KEY_F:
			if dun:
				cast_special()
			else:
				_eat()
		elif key == KEY_Q:
			if dun or combat_bar:
				_cycle_weapon(-1)
			else:
				_select_slot((selected + num_slots() - 1) % num_slots())
		elif key == KEY_X and area == "wild":
			_cycle_weapon(1)
			_say("Waffe: %s" % str(WEAPONS[weapon]["name"]))
		elif key == KEY_R or key == KEY_X:
			if dun or combat_bar:
				_cycle_weapon(1)
			else:
				_select_slot((selected + 1) % num_slots())
		elif key >= KEY_1 and key <= KEY_9:
			if dun:
				_equip_weapon(key - KEY_1)
			else:
				_select_slot(key - KEY_1)
		elif key == KEY_0:
			_select_slot(9)
		elif key == KEY_MINUS:
			_select_slot(10)
		elif key == KEY_EQUAL:
			_select_slot(11)


func _on_mouse(event: InputEvent) -> void:
	if place_mode != "" and event is InputEventMouseButton:
		var mbb: InputEventMouseButton = event
		if build_open and mbb.pressed and (mbb.button_index == MOUSE_BUTTON_WHEEL_UP or mbb.button_index == MOUSE_BUTTON_WHEEL_DOWN):
			var ci2: Array = build_cat_items()
			var pos2: int = ci2.find(build_sel)
			pos2 = (pos2 + (1 if mbb.button_index == MOUSE_BUTTON_WHEEL_DOWN else -1) + ci2.size()) % ci2.size()
			build_pick(int(ci2[pos2]))
			return
		if build_open and mbb.pressed and mbb.button_index == MOUSE_BUTTON_LEFT:
			var hb: Dictionary = hud.hit_at(get_viewport().get_mouse_position())
			if str(hb.get("t", "")) == "bpal":
				build_pick(int(hb["i"]))
				return
			if str(hb.get("t", "")) == "bcat":
				build_cat_set(int(hb["i"]))
				return
		_place_mouse(event)
		return
	if area == "wild" and wildnis.build_on and event is InputEventMouseButton:
		var wb: InputEventMouseButton = event
		if wb.pressed and (wb.button_index == MOUSE_BUTTON_WHEEL_UP or wb.button_index == MOUSE_BUTTON_WHEEL_DOWN):
			wildnis.build_wheel(1 if wb.button_index == MOUSE_BUTTON_WHEEL_DOWN else -1)
			return
		if wb.pressed and wb.button_index == MOUSE_BUTTON_LEFT:
			var hb2: Dictionary = hud.hit_at(wb.position)
			if str(hb2.get("t", "")) == "wbpal":
				wildnis.build_sel = int(hb2["i"])
				_play("select", -10.0)
		return
	if true:
		var mb: int = event.button_index
		if mb == MOUSE_BUTTON_WHEEL_UP and combat_bar:
			_cycle_weapon(-1)
		elif mb == MOUSE_BUTTON_WHEEL_DOWN and combat_bar:
			_cycle_weapon(1)
		elif mb == MOUSE_BUTTON_WHEEL_UP:
			_select_slot((selected + num_slots() - 1) % num_slots())
		elif mb == MOUSE_BUTTON_WHEEL_DOWN:
			_select_slot((selected + 1) % num_slots())
		elif mb == MOUSE_BUTTON_RIGHT and dun:
			pass  # rechte Maustaste halten = blocken (hero.gd)
		elif mb == MOUSE_BUTTON_LEFT:
			var m: Vector2 = event.position
			if combat_bar and _bar_click(m):
				return
			if dun:
				var wh: Dictionary = hud.hit_at(m)
				if not wh.is_empty() and wh["t"] == "wslot":
					_equip_weapon(int(wh["i"]))
					return
				if not wh.is_empty() and wh["t"] == "potion":
					drink(str(POTION_ORDER[int(wh["i"])]))
					return
				if not wh.is_empty() and wh["t"] == "skill":
					cast_special()
					return
			var qh: Dictionary = hud.hit_at(m)
			if not qh.is_empty() and qh["t"] == "qtoggle":
				hud.quest_open = not hud.quest_open
				_play("hover", -6.0)
				return
			var hit := -1 if dun else _slot_at(m)
			if hit >= 0:
				_select_slot(hit)
			else:
				aim_mouse = true
				_interact()


## Schnellleiste: Werkzeuge + nur das Saatgut, das man hat (dazu das gerade gewählte, auch wenn leer).
var sel_seed := ""
var seed_off := 0


func seed_view() -> Array:
	var out: Array = []
	for k in CROP_KEYS:
		if int(seeds.get(k, 0)) > 0 or k == sel_seed:
			out.append(k)
	return out


func num_slots() -> int:
	return TOOLS.size() + seed_view().size()


func seed_vis() -> int:
	return mini(seed_view().size(), SEED_VIS)


## Gilt die Auswahl noch? (Saat aufgebraucht, neue Saat gekauft) - hält die Auswahl am selben Saatgut
func _sync_slots() -> void:
	var nt := TOOLS.size()
	var view := seed_view()
	if selected >= nt:
		var idx := view.find(sel_seed)
		if idx < 0:
			selected = clampi(selected, 0, nt + view.size() - 1)
			sel_seed = str(view[selected - nt]) if selected >= nt else ""
		else:
			selected = nt + idx
	else:
		sel_seed = ""
	var vis := mini(view.size(), SEED_VIS)
	seed_off = clampi(seed_off, 0, maxi(0, view.size() - vis))
	if selected >= nt:
		var si := selected - nt
		if si < seed_off:
			seed_off = si
		elif si >= seed_off + vis:
			seed_off = si - vis + 1


## Position eines Slots: Werkzeuge links, Saatgut daneben; nicht sichtbare Saat-Plätze liegen außerhalb
func _slot_rect(n: int) -> Rect2:
	var nt := TOOLS.size()
	var vis := seed_vis()
	var gap := 10.0 if n >= nt else 0.0
	var x0 := (VW - (float(nt + vis) * 20.0 - 2.0 + 10.0)) * 0.5
	var pos := n if n < nt else nt + (n - nt - seed_off)
	if n >= nt and (n - nt < seed_off or n - nt >= seed_off + vis):
		return Rect2(-100, -100, 0, 0)
	return Rect2(x0 + float(pos) * 20.0 + gap, VH - 23.0, 18.0, 18.0)


func _pad_nav(delta: float) -> void:
	_pad_t -= delta
	var jx := Input.get_joy_axis(0, JOY_AXIS_LEFT_X)
	var jy := Input.get_joy_axis(0, JOY_AXIS_LEFT_Y)
	if absf(jx) < 0.6 and absf(jy) < 0.6:
		_pad_t = 0.0
		return
	if _pad_t > 0.0:
		return
	pad_mode = true
	_pad_t = 0.2
	if absf(jy) >= absf(jx):
		_menu_key(KEY_S if jy > 0.0 else KEY_W)
	else:
		_menu_key(KEY_D if jx > 0.0 else KEY_A)


func _slot_at(m: Vector2) -> int:
	for n in num_slots():
		if _slot_rect(n).has_point(m):
			return n
	return -1


func _select_slot(s: int) -> void:
	if s < 0 or s >= num_slots():
		return
	if s != selected:
		_play("select", -6.0)
	selected = s
	var view := seed_view()
	sel_seed = str(view[s - TOOLS.size()]) if s >= TOOLS.size() else ""
	_sync_slots()


func _tool_id(s: int) -> String:
	if s < TOOLS.size():
		return TOOLS[s]["id"]
	return ""


func _slot_seed_key(s: int) -> String:
	var view := seed_view()
	if s >= TOOLS.size() and s - TOOLS.size() < view.size():
		return str(view[s - TOOLS.size()])
	return ""


func _open_menu(page: String) -> void:
	_save_game()
	menu_open = true
	menu_page = page
	menu_sel = 0
	_play("menu", -4.0)


func _cycle_music() -> void:
	music_lv = (music_lv + 3) % 4  # laut -> mittel -> leise -> aus -> laut
	music_on = music_lv > 0


# ---------------------------------------------------------------- Haus einrichten

func start_edit() -> void:
	decor_edit = true
	edit_tab = 0 if not interior.store_list().is_empty() else 1
	edit_page = 0
	cam.position = interior.center() + Vector2(0.0, 24.0)
	_play("menu", -4.0)


func end_edit() -> void:
	interior.edit_cancel()
	decor_edit = false
	cam.position = interior.center()
	if interior.blocked(player):
		player = interior.spawn()
	_save_game()
	_say("Schön eingerichtet!")
	_play("menu", -4.0)


func _edit_key(key: int) -> void:
	if (key == KEY_R or key == KEY_T) and not interior.held.is_empty():
		if interior.rotate_held():
			_play("select", -8.0, 1.3)
		else:
			_say("Das lässt sich nicht drehen")
		return
	if key == KEY_ESCAPE or key == KEY_R:
		if not interior.held.is_empty():
			interior.edit_cancel()
			_play("select", -8.0)
		else:
			end_edit()
	elif key == KEY_X or key == KEY_DELETE or key == KEY_BACKSPACE:
		_edit_store()
	elif key == KEY_1 or key == KEY_2 or key == KEY_3:
		edit_tab = key - KEY_1
		edit_page = 0
	elif key == KEY_A or key == KEY_LEFT:
		edit_page = maxi(0, edit_page - 1)
	elif key == KEY_D or key == KEY_RIGHT:
		edit_page += 1


func _edit_store() -> void:
	if interior.held.is_empty():
		return
	if interior.edit_store():
		_say("Ins Lager gelegt")
		_play("select", -6.0)
	else:
		_say("Das brauchst du - nur verschieben, nicht wegräumen")
		_play("nope", -6.0)


func _edit_mouse(event: InputEventMouseButton) -> void:
	var mb: int = event.button_index
	if mb == MOUSE_BUTTON_RIGHT:
		if not interior.held.is_empty():
			interior.edit_cancel()
			_play("select", -8.0)
		return
	if mb == MOUSE_BUTTON_WHEEL_UP:
		edit_page = maxi(0, edit_page - 1)
		return
	if mb == MOUSE_BUTTON_WHEEL_DOWN:
		edit_page += 1
		return
	if mb != MOUSE_BUTTON_LEFT:
		return
	var h: Dictionary = hud.hit_at(event.position)
	if not h.is_empty():
		_edit_ui(h)
		return
	var res: String = interior.edit_click(get_global_mouse_position())
	if res == "pick":
		_play("select", -4.0, 1.2)
	elif res == "place":
		_play("plant", -2.0)
		_puff(get_global_mouse_position(), Color(1.0, 0.95, 0.8, 0.7), Vector2(0, -10), 0.4, 2.0, -1.0)
	elif res == "nope":
		_play("nope", -8.0)


func _edit_ui(h: Dictionary) -> void:
	var t: String = h["t"]
	var i: int = h["i"]
	match t:
		"etab":
			edit_tab = i
			edit_page = 0
			_play("select", -8.0)
		"epage":
			edit_page = maxi(0, edit_page + i)
			_play("select", -10.0)
		"edone":
			end_edit()
		"efloor":
			interior.floor_i = (interior.floor_i + i + interior.FLOORS.size()) % interior.FLOORS.size()
			_play("select", -6.0)
		"ewall":
			interior.wall_i = (interior.wall_i + i + interior.WALLS.size()) % interior.WALLS.size()
			_play("select", -6.0)
		"eslot":
			if edit_tab == 0:
				var lst: Array = interior.store_list()
				if i < lst.size() and interior.take_from_store(str(lst[i])):
					_play("select", -4.0, 1.2)
			else:
				var e: Array = interior.FURN_SHOP[i]
				var c: int = e[2]
				var w: int = e[3]
				if coins < c or wood < w:
					_say("Dafür fehlt dir noch etwas (%d Münzen%s)" % [c, (", %d Holz" % w) if w > 0 else ""])
					_play("nope", -6.0)
				else:
					coins -= c
					wood -= w
					interior.furn_inv[e[0]] = int(interior.furn_inv.get(e[0], 0)) + 1
					_stat_add("furniture", 1)
					_say("Tom hat dir %s gebracht - liegt im Lager" % str(e[1]))
					_play("buy")


func audio_info() -> String:
	return "Ton: %s | stumm: %s | Töne: %d | Musik: %s %s %d dB" % [
			AudioServer.output_device, str(AudioServer.is_bus_mute(0)), sound_count,
			"an" if music_on else "aus", _music_track, int(_music.volume_db)]


## Reiseziele: Freischaltung über Aufgaben (stat/need), Admin schaltet alles frei
const Story := preload("res://scripts/story.gd")
var story_i := {}      # Kette -> Schritt (== Länge: abgeschlossen)
var story_taken := {}  # Kette -> Auftrag angenommen
var story_flags := {}


const TRAVEL := [
	{"id": "forest", "name": "Wildwald", "hint": "Ernte 20 Feldfrüchte", "stat": "ernte", "need": 20, "area": "forest"},
	{"id": "shore", "name": "Seeufer", "hint": "Story: Das stille Ufer", "chain": "seeufer", "area": "shore"},
	{"id": "cave", "name": "Mondhöhle", "hint": "Besiege 10 Monster", "stat": "kills", "need": 10, "area": "dungeon"},
	{"id": "desert", "name": "Wüste", "hint": "Story: Die verlorene Karawane", "chain": "wueste", "area": "desert"},
	{"id": "graveyard", "name": "Friedhof", "hint": "Baue deine Farm aus (6 Aufträge)", "stat": "@quest", "need": 6, "area": "graveyard"},
	{"id": "sea", "name": "Versunkene Tiefe", "hint": "Story: Der Ruf der Tiefe", "chain": "tiefe", "area": "sea"},
	{"id": "gruft", "name": "Uralte Gruft", "hint": "Story: Das Siegel der Gruft", "chain": "gruft", "area": "gruft"},
	{"id": "space", "name": "Raumstation", "hint": "Story: Sterne über Sonnental", "chain": "station", "area": "space"},
]
var admin_on := false
var gruft_best: Array = []   # Bestzeiten der Gruft (Sekunden, aufsteigend, max. 10)
var gruft_portal := false   # Siegelstein aus der Gruft: Portal am Hof
var ret_area := ""
var ret_pos := Vector2.ZERO
var exit_cd := 0.0


func _travel_entry(id: String) -> Dictionary:
	for t in TRAVEL:
		if t["id"] == id:
			return t
	return {}


## Ausgang am Kartenrand / Tor: prüft Freischaltung, merkt den Rückweg
func _exit_try(id: String, back: Vector2) -> void:
	if exit_cd > 0.0 or trans_t >= 0.0:
		return
	var t := _travel_entry(id)
	if not travel_ok(t):
		var pr := travel_progress(t)
		_say("Noch gesperrt: %s" % str(pr[2]))
		_play("nope", -6.0)
		player = back
		exit_cd = 3.0
		return
	ret_area = area
	ret_pos = back
	_start_trans(str(t["area"]))


func travel_ok(t: Dictionary) -> bool:
	if admin_on:
		return true
	if t.has("chain"):
		return story_done(str(t["chain"]))
	return ach_value(str(t["stat"])) >= int(t["need"])


## Fortschritt (aktuell, nötig) und Hinweistext für die Reise-Seite
func travel_progress(t: Dictionary) -> Array:
	if t.has("chain"):
		var cid: String = t["chain"]
		var c: Dictionary = Story.CHAINS[cid]
		var n: int = c["steps"].size()
		if not story_gate_ok(cid):
			return [0, n, str(c["gate"]["hint"])]
		var st: Dictionary = c["steps"][mini(int(story_i.get(cid, 0)), n - 1)]
		return [int(story_i.get(cid, 0)), n, "Sprich mit %s (%s)" % [str(town.NPCS[st["npc"]]["name"]), str(c["name"])]]
	return [mini(ach_value(str(t["stat"])), int(t["need"])), int(t["need"]), str(t["hint"])]


# ---------------------------------------------------------------- Story-Questreihen

func story_done(cid: String) -> bool:
	return int(story_i.get(cid, 0)) >= Story.CHAINS[cid]["steps"].size()


func story_gate_ok(cid: String) -> bool:
	var g: Dictionary = Story.CHAINS[cid]["gate"]
	if g.has("chain") and not story_done(str(g["chain"])):
		return false
	for rq in g.get("reqs", []):
		if ach_value(str(rq[0])) < int(rq[1]):
			return false
	return true


## Aktiver Schritt dieses Bewohners (cid, Schritt) oder leer
func story_for(npc: String) -> Array:
	for cid in Story.CHAINS.keys():
		if story_done(cid) or not story_gate_ok(cid):
			continue
		var si: int = int(story_i.get(cid, 0))
		var st: Dictionary = Story.CHAINS[cid]["steps"][si]
		if str(st["npc"]) == npc:
			return [cid, si]
	return []


func story_have(need: Dictionary, cid: String = "") -> int:
	var v := ach_value(str(need["stat"]))
	if bool(need.get("rel", false)) and cid != "":
		v -= int(story_flags.get("_b_" + cid, 0))
	return maxi(0, v)


func _story_accept(cid: String) -> void:
	var c: Dictionary = Story.CHAINS[cid]
	var si: int = int(story_i.get(cid, 0))
	var need: Dictionary = c["steps"][si]["need"]
	story_flags["_b_" + cid] = ach_value(str(need["stat"]))
	story_taken[cid] = true
	_say("Auftrag angenommen")
	_play("confirm", -4.0)
	if si == 0 and c.has("cine_in"):
		cine_start(str(c["kind"]), c["cine_in"])


## 0 = nichts, 1 = neuer Auftrag, 2 = abgabebereit, 3 = läuft
func story_state(npc: String) -> int:
	var sf := story_for(npc)
	if sf.is_empty():
		return 0
	var cid: String = sf[0]
	var st: Dictionary = Story.CHAINS[cid]["steps"][sf[1]]
	if not bool(story_taken.get(cid, false)):
		return 1
	if story_have(st["need"], cid) >= int(st["need"]["n"]):
		return 2
	return 3


func _story_talk(npc: String) -> bool:
	var sf := story_for(npc)
	if sf.is_empty():
		return false
	var cid: String = sf[0]
	var st: Dictionary = Story.CHAINS[cid]["steps"][sf[1]]
	var stt := story_state(npc)
	var lines: Array = []
	var choices: Array = []
	var after := ""
	if stt == 1:
		lines = (st["offer"] as Array).duplicate()
		if st.has("choice"):
			choices = st["choice"]["opts"]
		after = "s_accept"
	elif stt == 2:
		lines = (st["done"] as Array).duplicate()
		if st.has("pick"):
			choices = st["pick"]["opts"]
		after = "s_turnin"
	else:
		lines = [str(st["ask"]), "Du hast schon %d von %d." % [mini(story_have(st["need"], cid), int(st["need"]["n"])), int(st["need"]["n"])]]
	dlg = {"npc": npc, "lines": lines, "i": 0, "t": 0.0, "after": after, "choices": choices, "sel": 0, "cid": cid}
	_play("menu", -6.0)
	return true


func _story_set(opt: Dictionary) -> void:
	var sets: Dictionary = opt.get("set", {})
	for k in sets.keys():
		story_flags[k] = sets[k]


func _story_turnin(npc: String, opt: Dictionary) -> void:
	var sf := story_for(npc)
	if sf.is_empty():
		return
	var cid: String = sf[0]
	var c: Dictionary = Story.CHAINS[cid]
	var st: Dictionary = c["steps"][sf[1]]
	var need: Dictionary = st["need"]
	if story_have(need, cid) < int(need["n"]):
		return
	var gain: int = int(st.get("coins", 0)) + int(opt.get("coins", 0))
	# Entscheidungen verändern Belohnungen
	if int(story_flags.get("fiona", 0)) == -1 and cid == "seeufer" and int(sf[1]) == 0:
		gain += 40
	if int(story_flags.get("bruno", 0)) == -1 and cid == "wueste" and int(sf[1]) == 0:
		gain += 60
	coins += gain
	story_taken[cid] = false
	story_i[cid] = int(sf[1]) + 1
	_stat_add("auftraege", 1)
	hero.gain_xp(40 + int(sf[1]) * 20)
	var msg := "Auftrag erledigt: +%d Münzen" % gain
	if story_done(cid):
		msg = "%s abgeschlossen! %s ist freigeschaltet (Menü > Reisen)" % [str(c["name"]), str(c["area"])]
		play_jingle("complete")
		if c.has("cine_out"):
			cine_start(str(c["kind"]), c["cine_out"])
	_say(msg)
	fxe("story", player)
	_play("buy")
	_save_game()


## Kommentar eines Bewohners nach früheren Entscheidungen (leer, wenn keiner passt)
func story_chatter(npc: String) -> String:
	var list: Array = Story.CHATTER.get(npc, [])
	var ok: Array = []
	for e in list:
		if story_flags.has(e["f"]) and story_flags[e["f"]] == e["v"]:
			ok.append(str(e["t"]))
	if ok.is_empty():
		return ""
	return ok[randi() % ok.size()]



func _travel_go(i: int) -> void:
	if i < 0 or i >= TRAVEL.size():
		menu_sel = 0
		return
	var t: Dictionary = TRAVEL[i]
	if not travel_ok(t):
		_say("Noch gesperrt: %s" % t["hint"])
		_play("nope", -6.0)
		return
	if dun or indoor or area == "gruft":
		_say("Reise nur von draußen aus (Hof oder Stadt)")
		_play("nope", -6.0)
		return
	menu_open = false
	_play("menu", -4.0)
	ret_area = area
	ret_pos = player
	if str(t["area"]) == "gruft":
		start_gruft()
	else:
		_start_trans(str(t["area"]))


## Testmodus: schaltet alle Gebiete, Waffen, Werkzeuge und Ebenen frei
func _admin_unlock() -> void:
	admin_on = true
	deep_max = maxi(deep_max, 30)
	deep_cp = maxi(deep_cp, 30)
	coins = maxi(coins, 50000)
	for wid in WEAPON_ORDER:
		if not _has_weapon(wid):
			if weapons.size() < hero.MAX_ACTIVE:
				weapons.append(wid)
			else:
				hero.stored.append(wid)
	for tid in tool_lv.keys():
		tool_lv[tid] = maxi(int(tool_lv[tid]), 3)
	hp_max = maxi(hp_max, 20)
	hp = hp_max
	for cid in Story.CHAINS.keys():
		story_i[cid] = Story.CHAINS[cid]["steps"].size()
	_check_achievements()
	_say("Admin: alle Gebiete, Waffen und Werkzeuge freigeschaltet")
	_play("hatch", -2.0)


func _menu_items() -> Array:
	return ["Weiter", "Inventar", "Guide-Buch", "Aussehen", "Credits", "Musik: %s" % MUSIC_LV_NAMES[music_lv],
			"Vollbild: %s" % ("an" if is_fullscreen() else "aus"), "Blut-Effekte: %s" % ("an" if blood_on else "aus"),
			"Ton testen", "Spiel beenden", "Tageslänge: %d Min" % DAY_MINUTES[day_len_i], "Erfolge", "Zum Hauptmenü",
			"Reisen", "Admin: %s" % ("an" if admin_on else "freischalten"), "Tiefenunschärfe: %s" % ("an" if gfx_tilt else "aus"),
			"Online-Koop" + (": aktiv" if Coop.active() else "")]


func is_fullscreen() -> bool:
	var m := DisplayServer.window_get_mode()
	return m == DisplayServer.WINDOW_MODE_FULLSCREEN or m == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN


func toggle_fullscreen() -> void:
	if is_fullscreen():
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		DisplayServer.window_set_size(Vector2i(1280, 720))
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)


const TABS := ["inventory", "held", "klasse", "kostuem", "guide", "look"]
const GUIDE_CATS := ["Pflanzen", "Tiere", "Werkzeuge", "Gebäude", "Stadt", "Wildnis", "Tipps", "Monster", "Pilze", "Fische"]


func guide_list(cat: int) -> Array:
	var out: Array = []
	if cat == 0:
		# Saisonkalender: was wann wächst, Erntefest am letzten Tag
		var sn := ["Frühling", "Sommer", "Herbst", "Winter"]
		for si in 4:
			var names := PackedStringArray()
			for key2 in CROP_KEYS:
				if is_egg(key2) or bool(CROPS[key2].get("rare", false)):
					continue
				if (CROPS[key2]["seasons"] as Array).has(si):
					names.append(str(CROPS[key2]["name"]))
			var lines: Array = []
			var row := ""
			for nm in names:
				if row.length() + nm.length() > 46:
					lines.append(row)
					row = ""
				row += ("" if row == "" else ", ") + nm
			if row != "":
				lines.append(row)
			if names.is_empty():
				lines.append("Draußen wächst nichts - aber im Gewächshaus alles.")
			lines.append("Tag %d: Erntefest am Bestellbrett." % SEASON_DAYS if si != 3 else "Bienen ruhen, Obstbäume tragen nicht.")
			out.append({"t": "Kalender: %s%s" % [sn[si], "  (jetzt)" if si == season else ""], "icon": "", "lines": lines})
		for key in CROP_KEYS:
			if is_egg(key):
				continue
			var info: Dictionary = CROPS[key]
			if bool(info.get("rare", false)):
				out.append({"t": info["name"], "icon": "seed:" + key, "lines": [
					"Seltene Pflanze. Samen nur aus Fundstellen und Truhen.",
					"Jahreszeit: %s" % season_text(key),
					"Wächst in %d Sekunden, aber nur wenn gegossen." % int(info["grow"]),
					"Verkauf: %d Münzen pro Stück." % int(info["sell"])]})
				continue
			out.append({"t": info["name"], "icon": "seed:" + key, "lines": [
				"Jahreszeit: %s" % season_text(key),
				"Wächst in %d Sekunden, aber nur wenn gegossen." % int(info["grow"]),
				"Samen kosten %d Münzen (Händler oder Taste B)." % int(info["price"]),
				"Verkauf: %d Münzen pro Stück." % int(info["sell"]),
				"Außerhalb der Jahreszeit gehen Pflanzen ein."]})
	elif cat == 1:
		out.append({"t": "Pet-Ei", "icon": "seed:ei", "lines": [
			"Anbauen wie ein Samen und gießen.",
			"Nach dem Wachsen schlüpft ein Haustier.",
			"Haustiere arbeiten selbstständig auf dem Feld."]})
		for pt in PET_TYPES:
			var role: String = pt["role"]
			var what := "Gießt gepflanzte Felder."
			if role == "saeen":
				what = "Sät Samen auf gepflügte Felder."
			elif role == "ernten":
				what = "Erntet reife Pflanzen."
			out.append({"t": pt["name"], "icon": "pet:" + str(pt["name"]), "lines": [
				"Aufgabe: %s" % pt["label"], what,
				"Tempo: %d" % int(pt["speed"]),
				("Fantasy-Pet: schlüpft nur aus Fantasy-Eiern (Hüter, Truhen) und schafft mehrere Felder auf einmal." if pt.has("fantasy")
				else ("Kuh: erntet doppelt." if pt["mult"] == 2 else "Mehrere Tiere arbeiten parallel."))]})
	elif cat == 2:
		for t in TOOLS:
			var tid: String = t["id"]
			out.append({"t": t["name"], "icon": t["icon"], "lines": [
				"Aktuell Stufe %d von 3." % int(tool_lv[tid]),
				"Wirkung: " + (TOOL_DESC[tid] % int(tool_lv[tid])),
				"Verbessern beim Händler (Münzen, Holz, Stein)."]})
		out.append({"t": "Angel", "icon": "", "lines": [
			"Am Wasser E drücken, auf den Biss warten,",
			"dann sofort noch einmal E. Fische beim Händler verkaufen."]})
	elif cat == 3:
		out.append({"t": "Wohnhaus", "icon": "", "lines": [
			"Haustür: E zum Betreten.",
			"Herd: kochen. Bett: schlafen (ab Nachmittag).",
			"Badewanne: Tempo-Bonus. Spiegel: Aussehen."]})
		for id in town.BUILD_ORDER:
			var bi: Dictionary = town.BUILD_INFO[id]
			var status := "Gebaut." if bool(town.built[id]) else "Noch nicht gebaut: %d Münzen, %d Holz, %d Stein." % [
					int(bi["coins"]), int(bi["wood"]), int(bi["stone"])]
			out.append({"t": bi["name"], "icon": "town:" + ("greenhouse" if id == "glass" else id),
					"lines": [bi["desc"], status, "Bauen: Werkbank in Toms Tischlerei (Stadt)."]})
		out.append({"t": "Baumodus (Taste P)", "icon": "", "lines": [
			"Auf dem Hof P drücken: unten erscheint die Bauleiste.",
			"Zaun (1 Holz), Weg (1 Stein), Vogelscheuche (2 Stoff, 5 Holz: +20 % Wachstum im Umkreis).",
			"Gehege für Schafe, Schweine und Kühe sowie alle Hofgebäude direkt kaufen und setzen.",
			"Linksklick baut, Rechtsklick reißt ab. Kleine Steine und Büsche werden weggeräumt."]})
		out.append({"t": "Tiergehege", "icon": "item:wolle", "lines": [
			"Mit E am Gehege füttern: 3 Feldfrüchte. Satte Tiere zeigen Herzchen.",
			"Am Morgen: Schafe geben Wolle, Kühe Milch, Schweine finden Trüffel."]})
		out.append({"t": "Gewächshaus von innen", "icon": "town:greenhouse", "lines": [
			"Mit E an der Tür hinein. 4 Beete, alles wächst zu jeder Jahreszeit und schneller.",
			"Die Gießanlage an der Rückwand gießt einmal am Tag alle Beete."]})
		out.append({"t": "Werkhof", "icon": "item:kaese_gouda", "lines": [
			"Backofen (Weizen -> Brot), Konservenfabrik, Alchemie-Labor,",
			"Nähtisch (3 Wolle -> Stoff), Käserei (2 Milch -> Käse), Komposter (3 Früchte -> 2 Dünger).",
			"Dünger mit T aufs Feld: 50 % schneller und mehr Ernte, öfter Silber- und Gold-Qualität."]})
		out.append({"t": "Bestellbrett", "icon": "", "lines": [
			"Neben deinem Haus: jeden Morgen 3 Bestellungen aus Sonnental.",
			"Mit E am Brett liefern - das bringt deutlich mehr als der Händler."]})
	elif cat == 4:
		out.append({"t": "Sonnental", "icon": "", "lines": [
			"Die Stadt liegt östlich vom Hof, immer der Straße nach.",
			"In den Häusern wohnen Bewohner mit Aufträgen.",
			"Ein gelbes ! über der Tür: neuer Auftrag.",
			"Ein grünes ?: du kannst abgeben."]})
		for h in town.HOUSES:
			var hid: String = h["id"]
			var nd: Dictionary = town.NPCS[hid]
			var qd: Dictionary = town.quest_of(hid)
			var ql := "Alle Aufträge erledigt."
			if not qd.is_empty():
				ql = "%s (%d/%d)" % [qd["text"], mini(town.have_of(qd), int(qd["n"])), int(qd["n"])]
				if not bool(town.npc_taken.get(hid, false)):
					ql = "Neuer Auftrag: " + str(qd["text"])
			var hl := "%d von 10 Herzen" % hearts(hid)
			var lv: Array = LOVES.get(hid, [])
			var lvn := PackedStringArray()
			for lk in lv:
				var lks: String = lk
				if lks.begins_with("c:"):
					lvn.append(str(CROPS[lks.substr(2)]["name"]))
				elif lks.begins_with("f:"):
					lvn.append(forage_name(lks.substr(2)))
				else:
					for rr in RECIPES:
						if rr["id"] == lks.substr(2):
							lvn.append(str(rr["name"]))
			out.append({"t": "%s - %s" % [nd["name"], h["name"]], "icon": "", "lines": [str(nd["title"]), ql,
					"Freundschaft: %s" % hl, "Mag besonders: %s" % ", ".join(lvn),
					"Geburtstag: %s %d%s" % [SEASONS[int(BIRTHDAYS[hid][0])], int(BIRTHDAYS[hid][1]), " - HEUTE!" if birthday_today(hid) else ""]]})
	elif cat == 5:
		out.append({"t": "Die Wildnis", "icon": "", "lines": [
			"Durch das Waldtor am Südrand des Hofs geht es in die Wildnis.",
			"Sie ist unendlich groß und entsteht beim Laufen immer weiter.",
			"Wälder, Seen, Blumenwiesen, Felsen und Sümpfe: Holz, Stein, Erz,",
			"Pilze, Beeren, Samen und Schatztruhen - je weiter weg, desto besser.",
			"Lagerplätze: Feuer entzünden, Truhe ist mit der Haustruhe verbunden.",
			"Portal-Schriftrolle (Händler, Schatztruhen) verbindet einen Lagerplatz",
			"mit dem Portalstein am Haus: hin und zurück teleportieren.",
			"Tiere (Rehe, Hasen, Füchse) geben Fleisch. Tagsüber Wölfe, Wespen, Schleime,",
			"nachts Skelette und Geister. Boss-Nester bewachen Schätze und Schriftrollen.",
			"Höhleneingänge: Höhle, Goblin-Höhle, Spinnenhöhle und ganz selten legendäre Höhlen.",
			"Taste P in der Wildnis: bauen wie in Minecraft (Böden, Wände, Tür, Fenster, Fackel,",
			"Zaun, Truhe, Bett, Dach). Linksklick setzen, Rechtsklick abbauen.",
			"Weit draußen (ab ca. 70 Feldern) liegen seltene Gebiete: Schneefeld mit Eiskristallen",
			"und Schneemännern, Herbstwald mit Laubhaufen und Wildkürbissen, ganz weit draußen der",
			"Pilzwald mit Riesenpilzen, die nachts leuchten. Am Lagerfeuer kannst du Fleisch braten.",
			"Türen im Haus öffnest und schließt du mit E - geschlossen kommt kein Monster durch.",
			"Lagerplätze: %d · verbunden: %d · weiteste Strecke: %d Felder" % [wildnis.fires.size(), wildnis.portal_list().size(), wildnis.far_tiles]]})
		out.append({"t": "Vollmond", "icon": "", "lines": [
			"Alle 7 Tage ist Vollmond. Ab dem Abend öffnet sich",
			"im Osten des Hofs die Mondhöhle.",
			"Jedes Mal sieht sie anders aus: Räume, Gänge, Gegner.",
			"Vorsicht: Manche Truhen sind Mimics!"]})
		out.append({"t": "Kämpfen", "icon": "", "lines": [
			"E oder Klick schlägt zu. Q und R wechseln die Waffe.",
			"Gegner lassen Münzen, Juwelen und Herzen fallen.",
			"Am Mondportal im Startraum geht es zurück zum Hof."]})
		out.append({"t": "Wildwald", "icon": "", "lines": [
			"Am Westende der Hauptstraße liegt das Waldtor - jederzeit offen.",
			"Lichtungen voller Beeren, Holz und Pilze. Wölfe, Wildschweine",
			"und tief im Wald der Alte Waldbär. Rehe und Hasen sind friedlich."]})
		out.append({"t": "Versunkene Tiefe", "icon": "", "lines": [
			"Nachts beißt beim Angeln manchmal ein leuchtender Zombiefisch.",
			"Er öffnet einen Strudel im Wasser - bis zum nächsten Morgen.",
			"Unten: Fischschwärme, Seeminen, Muscheln mit Perlen, Schätze."]})
		out.append({"t": "Wetter", "icon": "", "lines": [
			"An Regentagen werden alle Felder von selbst gegossen.",
			"Im Frühling fallen Blüten, im Herbst Laub, im Winter Schnee."]})
		out.append({"t": "Tropenfrüchte", "icon": "item:tf_ananas", "lines": [
			"Ananas, Bananen, Kokosnuss, Melone, Erdbeeren, Pfirsich, Avocado und Kiwi.",
			"Wachsen nicht am Hof: Büsche in Wildwald, Seeufer, Wüste und vor allem in der Uralten Gruft abschlagen.",
			"Hüter der Gruft lassen zwei Früchte fallen.",
			"Am Herd: Säfte, Shakes, Bubble-Tea, Guacamole, Hawaii-Pizza und Tropen-Obstteller - mit starken Wirkungen."]})
		out.append({"t": "Erze und Edelsteine", "icon": "", "lines": [
			"Glitzernde Erzadern in Höhlen, Wäldern und der Gruft: mit der Waffe abbauen.",
			"Je tiefer, desto edler: Kupfer und Eisen, Silber und Bernstein, Gold und Amethyst, Mondstein und Drachenglas.",
			"Felsbrocken auf dem Hof geben manchmal Eisen oder Kupfer.",
			"Schmied Bruno braucht Erz für Waffen ab +3 und um Arbeitsgeräte zu verbessern.",
			"Erze werden bei \"Alles verkaufen\" nicht mitverkauft."]})
		out.append({"t": "Fundstellen", "icon": "", "lines": [
			"Glitzernde Hügel im Boden, auf dem Hof und in der Stadt.",
			"Mit der Hacke ausgraben: seltene Samen, Juwelen, Waffen.",
			"Jeden Tag entstehen neue Stellen."]})
		for wid in WEAPON_ORDER:
			var wd: Dictionary = WEAPONS[wid]
			out.append({"t": wd["name"], "icon": "", "lines": [
				"Schaden %d, Reichweite %d." % [int(wd["dmg"]), int(wd["reach"])],
				str(wd["desc"]),
				"Besitz: %s" % ("ja" if _has_weapon(wid) else "noch nicht gefunden")]})
	elif cat == 7:
		out = monster_entries()
	elif cat == 8:
		out = shroom_entries()
	elif cat == 9:
		out = fish_entries()
	else:
		out = [
			{"t": "Gießen", "icon": "", "lines": ["Pflanzen wachsen nur auf gegossenen Feldern.", "Täglich neu gießen!"]},
			{"t": "Aufräumen", "icon": "", "lines": ["Bäume, Büsche und Steine lassen sich entfernen.", "Axt und Spitzhacke liefern Holz und Stein."]},
			{"t": "Jahreszeiten", "icon": "", "lines": ["Jede Jahreszeit dauert %d Tage." % SEASON_DAYS, "Im Winter wächst fast nichts."]},
			{"t": "Essen", "icon": "", "lines": ["Gerichte am Herd kochen.", "F oder Controller B isst: 90 s schneller."]},
			{"t": "Steuerung", "icon": "", "lines": ["WASD/Pfeile laufen, Shift rennt, E/Klick Aktion.", "Controller: Stick, A Aktion, B essen, LB/RB wechseln."]},
			{"t": "Online-Koop", "icon": "", "lines": ["Esc > Online-Koop: Hof öffnen oder einem Hof beitreten (bis zu 4 Spieler).",
				"Im selben WLAN erscheint der Hof von selbst, sonst die Adresse eingeben.",
				"Jeder hat seinen eigenen Hof, sein Geld, Inventar und seine Figur. Gemeinsam sind Wildnis, Höhlen, Sonnental und die Uhrzeit.",
				"In der Wildnis kämpft ihr gegen dieselben Monster. Wer trifft, bekommt die Beute.",
				"In Höhlen landet ihr in derselben Ebene, jeder Sieg gibt allen Beute.",
				"Knopf \"Hin\" auf der Koop-Seite bringt dich direkt zum Mitspieler (nicht auf seinen Hof).",
				"Nur der Gastgeber beendet mit Schlafen den Tag für alle."]},
			{"t": "Aufwerten bis +20", "icon": "", "lines": ["Bei Bruno dem Schmied: Waffen und Rüstung mit Aufwertsteinen verstärken.",
				"+1 bis +7: Aufwertstein, +8 bis +14: Großer Aufwertstein, +15 bis +20: Himmelsstein.",
				"Je höher, desto kleiner die Chance. Ab +5 fällt es bei Fehlschlag eine Stufe zurück - außer mit Schutzrune.",
				"Ab +5 leuchtet die Waffe: blau, ab +10 violett, ab +15 golden, mit +20 in allen Farben."]},
			{"t": "Sockel und Edelsteine", "icon": "", "lines": ["Waffen haben 1-3 Sockel, Rüstung 1-2. Edelsteine bei Bruno einsetzen.",
				"Rubin = Schaden, Topas = Krit, Smaragd = Lebensraub (Waffe). Saphir = Rüstung, Seelenkristall = Energie.",
				"3 gleiche Edelsteine verschmelzen zu einem besseren (I -> II -> III)."]},
			{"t": "Flügel und Beute-Drachen", "icon": "", "lines": ["Inventar -> Kostüm: Flügel anziehen (mehr Tempo) und einen Beute-Drachen mitnehmen.",
				"Beute-Drachen sammeln in Höhlen Beute ein und geben einen Bonus. Sie schlüpfen aus Dracheneiern.",
				"Seltene Flügel bringen Bosse, die Gruft - und die erste Waffe auf +20."]},
			{"t": "Klassen und Fertigkeiten", "icon": "", "lines": ["Ab Heldenstufe 5: Menü -> Klasse. Ritter, Magier, Jäger oder Heiler.",
				"Jede Klasse hat 12 Fertigkeiten (8 aktive, 4 passive), jede bis Stufe 20. Pro Heldenstufe gibt es 1 Fertigkeitspunkt.",
				"Es reicht nie für alles - entscheide dich! Der Vergessenstrank (Klasse-Seite) gibt alle Punkte zurück.",
				"Heiler machen Schaden, heilen aber auch Mitspieler und schützen und segnen die Gruppe."]},
			{"t": "Skillkarten", "icon": "", "lines": ["Monster lassen manchmal Skillkarten fallen (Elite und Bosse öfter).",
				"2 gleiche Karten mit gleichem Plus ergeben eine Karte +1 - bis +10.",
				"Eine eingesetzte Karte verstärkt ihre Fertigkeit: +10 % bei +0 bis +70 % bei +10."]},
			{"t": "Steuerung im Kampf", "icon": "", "lines": ["Tab wechselt zwischen Kampfleiste und Werkzeugleiste (Wildnis und Höhlen: Kampfleiste).",
				"Kampfleiste: 1 Angriff, 2-7 Fertigkeiten, 8 Heiltrank, 9 Manatrank, 0 Heimkehr. Q/R wechselt die Waffe.",
				"Linksklick auf den Boden: hinlaufen. Gedrückt halten: folgt der Maus. Klick auf Gegner: angreifen, auf Baum/Stein: abbauen.",
				"Leertaste: Ausweichrolle (kurz unverwundbar). Rechte Maustaste: Blocken."]},
			{"t": "Monster-Abarten", "icon": "", "lines": ["Jede kämpfende Monsterart hat 9 Abarten: Wild-, Frost-, Glut-, Gift-, Schatten-, Kristall-, Sturm-, Blut- und Ur-.",
				"Je weiter weg vom Tor und je tiefer in Höhlen, desto stärkere Abarten - mit mehr Leben, mehr Schaden und mehr Erfahrung.",
				"Das Monsterbuch zählt jede Abart einzeln (über 400 Einträge)."]},
			{"t": "Stufen bis 200", "icon": "", "lines": ["Der Held steigt bis Stufe 200 - je höher, desto langsamer.",
				"Erfahrung gibt es für Monster, aber auch fürs Ernten, Kochen und Aufträge.",
				"Je weiter weg vom Tor, desto stärker die Monster (Stufe steht über ihnen). Höhlen sind immer stärker als draußen."]},
			{"t": "Heimkehr-Schriftrolle", "icon": "", "lines": ["Taste Z: von überall (Wildnis, Höhle, Gruft) sofort nach Hause auf den Hof.",
				"Gibt es beim Händler in Sonnental für 80 Münzen. Tränke wirken jetzt auch in der Wildnis (H, J, K)."]},
			{"t": "Monsterlager", "icon": "", "lines": ["In der Wildnis lagern Rudel von Monstern - man erkennt sie an der Gruppe.",
				"Dort wartet ein Rudel. Besiegte Monster wachsen nach wenigen Sekunden nach - ideal zum Farmen.",
				"Viele Siege hintereinander ergeben eine Kette: mehr Erfahrung, alle 10 Siege Bonusmünzen.",
				"Das Rudel hilft sich gegenseitig und lässt sich nicht weit vom Lager weglocken."]},
		]
	return out


# ---------------------------------------------------------------- Monsterbuch
## Reihenfolge der gewöhnlichen Gegner im Monsterbuch
const MON_ORDER := ["rat", "bat", "goblin", "goblin2", "kobold", "skeleton", "skbone", "skshield", "skgold", "knight", "ghost", "spider", "wasp", "snake",
		"cactus", "eye", "imp", "spore", "slime", "kslime", "iceblob", "wolf", "boar", "bear", "worm", "mimic", "fish", "dart", "octo", "mine", "toaster", "buddy",
		"alien1", "alien2", "alien3", "alien4", "turret", "turret2", "deer", "bunny", "fox"]
## Hüter und Endbosse: [Schlüssel, Gegnerart, Welt-Boss?, Fundort]
const BOSS_ORDER := [
	["goblin", "goblin", false, "Mondhöhle: Hüter der Ebene"],
	["skeleton", "skeleton", false, "Gruft und Eishöhle: Hüter"],
	["skgold", "skgold", false, "Gruft: seltener Hüter"],
	["slime", "slime", false, "Moosgrotte: Hüter"],
	["worm", "worm", false, "Lavahöhle: Hüter"],
	["demon", "demon", false, "Lavahöhle: seltener Hüter"],
	["frostguard", "frostguard", false, "Eishöhle: Hüter"],
	["wood", "eye", true, "Wildwald: Endboss im 5. Untergebiet"],
	["shore", "maw", true, "Seeufer: Endboss im 5. Untergebiet"],
	["desert", "imp", true, "Wüste: Endboss im 5. Untergebiet"],
	["graveyard", "wizard", true, "Friedhof: Endboss im 5. Untergebiet"],
	["bigfish", "bigfish", true, "Versunkene Tiefe: Endboss"],
	["alienqueen", "alienqueen", true, "Raumstation: Endboss"],

	["gb0", "wizard", false, "Uralte Gruft: Hüter"], ["gb1", "eye", false, "Uralte Gruft: Hüter"], ["gb2", "maw", false, "Uralte Gruft: Hüter"],
	["gb3", "imp", false, "Uralte Gruft: Hüter"], ["gb4", "bear", false, "Uralte Gruft: Hüter"], ["gb5", "bigfish", false, "Uralte Gruft: Hüter"],
	["gb6", "frostguard", false, "Uralte Gruft: Hüter"], ["gb7", "skgold", false, "Uralte Gruft: Hüter"], ["gb8", "slime", false, "Uralte Gruft: Hüter"],
	["gb9", "worm", false, "Uralte Gruft: Hüter"], ["gb10", "knight", false, "Uralte Gruft: Hüter"], ["gb11", "octo", false, "Uralte Gruft: Hüter"],
	["gb12", "goblin", false, "Uralte Gruft: Hüter"], ["gb13", "skeleton", false, "Uralte Gruft: Hüter"], ["gb14", "spider", false, "Uralte Gruft: Hüter"],
	["gb15", "kobold", false, "Uralte Gruft: Hüter"], ["gb16", "skshield", false, "Uralte Gruft: Hüter"], ["gb17", "ghost", false, "Uralte Gruft: Hüter"],
	["gb18", "wasp", false, "Uralte Gruft: Hüter"], ["gb19", "demon", true, "Uralte Gruft: Ur-Dämon in Ebene 100"],
]
const MON_TEXT := {
	"rat": "Flink und frech. Kommt gern im Rudel.",
	"bat": "Flattert unberechenbar um dich herum.",
	"goblin": "Schlägt mit rostigem Dolch zu. Gierig auf Münzen.",
	"kobold": "Wilder Krieger mit Schild. Weicht Schlägen oft aus.",
	"skeleton": "Klappert herbei, sobald du in der Nähe bist.",
	"skbone": "Knochenkrieger mit Schwert. Ausdauernd und zäh.",
	"skgold": "Selten und stark. Sein Gold lockt Sammler.",
	"knight": "Verfluchter Ritter, schwer gepanzert. Hält viel aus.",
	"ghost": "Schwebt durch die Dunkelheit und schleudert Schatten.",
	"spider": "Lauert in Winkeln und springt dich an.",
	"wasp": "Schnell und stechend. Greift aus der Luft an.",
	"snake": "Spuckt Säure aus sicherer Entfernung.",
	"spore": "Wurzelt am Boden und verschießt Sporen.",
	"slime": "Träge, aber hartnäckig. Klebt an allem.",
	"kslime": "Hüpft in Sprüngen auf dich zu.",
	"iceblob": "Eisiger Schleim. Seine Berührung kühlt aus.",
	"wolf": "Schnell im Rudel. Greift an, sobald er dich wittert.",
	"boar": "Stürmt mit gesenktem Kopf los.",
	"worm": "Spuckt Feuerbälle. Halte Abstand.",
	"mimic": "Sieht aus wie eine Truhe. Gut gefüllt, wenn er fällt.",
	"fish": "Beißt zu, sobald du ins Wasser kommst.",
	"dart": "Pfeilschnell. Schießt im Sturzflug heran.",
	"octo": "Greift mit starken Tentakeln aus der Tiefe an.",
	"mine": "Bewegt sich nicht, explodiert aber bei Nähe.",
	"toaster": "Rostiger Wartungsroboter, außer Kontrolle.",
	"buddy": "Alien mit Blaster. Schießt aus der Ferne.",
	"alien1": "Gepanzerter Käfer. Langsam, aber robust.",
	"alien2": "Hornbewehrt und angriffslustig.",
	"alien3": "Ein großes Auge, dazu Laserblitze.",
	"alien4": "Krallen wie Sicheln. Hält viel aus.",
	"turret": "Fest montiert. Schießt, sobald du in Sicht kommst.",
	"turret2": "Schwere Ausführung mit größerer Reichweite.",
	"goblin2": "Flink mit zwei Dolchen. Greift gern von der Seite an.",
	"skshield": "Skelett mit Schild. Zäh, aber langsam.",
	"cactus": "Stachelig und wütend. Taucht in der Wüste auf.",
	"eye": "Ein Astwesen mit starrem Auge. Schwebt auf dich zu.",
	"imp": "Teufelchen, das Feuerbälle spuckt und herumflattert.",
	"bear": "Stark und zäh. Seine Pranken treffen hart.",
	"deer": "Scheu und friedlich. Flieht bei Gefahr.",
	"bunny": "Hoppelt davon, sobald du näher kommst.",
	"fox": "Friedlich, aber schwer zu fangen.",
	"goblin_b": "Ein Häuptling mit Gefolge. Rot vor Wut.",
	"wood": "Ein uraltes Astwesen mit einem einzigen Auge. Er sieht alles im Wald.",
	"shore": "Ein Schlund voller Zähne, der aus dem Schlick auftaucht.",
	"desert": "Ein Teufel aus Sand und Glut. Spuckt Feuer aus der Luft.",
	"graveyard": "Ein Totenbeschwörer. Er weckt Geister und wirft Schatten.",
	"bigfish": "Ein Schlund voller Zähne in der finsteren Tiefe.",
	"alienqueen": "Herrscherin der Station. Schießt Laser aus allen Richtungen.",
	"skeleton_b": "König der Knochen. Seine Krone leuchtet kalt.",
	"skgold_b": "Ein Knochenfürst in Gold. Selten und gefährlich.",
	"slime_b": "Gewaltiger Schleim. Teilt aus und steckt ein.",
	"worm_b": "Glutwurm der Tiefe. Feuer auf Distanz.",
	"demon_b": "Ein Dämon aus der Lava. Verbrennt, was ihm im Weg steht.",
	"frostguard_b": "Eisiger Wächter. Schwere Schläge, aber langsam.",
}


func _hearts_text(d: int) -> String:
	var h := float(d) * 0.5
	if h == 0.5:
		return "1/2 Herz"
	if h == 1.0:
		return "1 Herz"
	if h == int(h):
		return "%d Herzen" % int(h)
	return "%d,5 Herzen" % int(h)


func monster_kills(key: String) -> int:
	return int(stats.get("kill_" + key, 0))


func boss_kills(key: String) -> int:
	return int(stats.get("boss_" + key, 0))


## Zähler fürs Kapitel: [freigeschaltet, gesamt]
## Abarten (Wild-, Frost-, Glut- ... Ur-): je kämpfende Art 9 Stück
func variant_kinds() -> Array:
	var out: Array = []
	for k in MON_ORDER:
		var info: Dictionary = dungeon.KINDS[k]
		if not info.has("peaceful") and not info.has("mine"):
			out.append(k)
	return out


func variants_found(k: String) -> Array:
	var out: Array = []
	for v in range(1, dungeon.VARIANTS.size()):
		if int(stats.get("kv_%s@%d" % [k, v], 0)) > 0:
			out.append(v)
	return out


func monster_progress() -> Array:
	var have := 0
	var tot := 0
	for k in variant_kinds():
		have += variants_found(k).size()
		tot += dungeon.VARIANTS.size() - 1
	for k in MON_ORDER:
		if monster_kills(k) > 0:
			have += 1
	for b in BOSS_ORDER:
		if boss_kills(str(b[0])) > 0:
			have += 1
	return [have, MON_ORDER.size() + BOSS_ORDER.size() + tot]


## Pilz-Sammelalbum: Einträge fürs Buch
func shroom_entries() -> Array:
	var out: Array = []
	var rn := ["häufig", "selten", "sehr selten", "legendär"]
	out.append({"t": "Album: %d von %d" % [shrooms.size(), ItemsScript.SHROOM_ORDER.size()], "icon": "item:pz_steinpilz", "lines": _shroom_album_lines()})
	for sid in ItemsScript.SHROOM_ORDER:
		var sd: Array = ItemsScript.SHROOMS[sid]
		if not shrooms.has(sid):
			out.append({"t": "???  (%s)" % rn[int(sd[1])], "icon": "item:pz_%s_s" % sid, "locked": true, "lines": [
				"Noch nicht gefunden.", "Seltenheit: %s" % rn[int(sd[1])],
				"Pilze stecken in Pilzgruppen in Wäldern, im Wildwald und in der Uralten Gruft." if int(sd[1]) < 2 else
				"Seltene Pilze wachsen eher tief in der Uralten Gruft."]})
			continue
		out.append({"t": str(sd[0]), "icon": "item:pz_" + sid, "lines": [str(sd[2]), "Seltenheit: %s" % rn[int(sd[1])],
				"Gefunden: %d" % int(shrooms[sid])]})
	return out


func _shroom_album_lines() -> Array:
	var lines: Array = ["Sammle alle 30 Pilzarten! Jeder gefundene Pilz zählt auch als Pilz zum Kochen."]
	for rw in ItemsScript.SHROOM_REWARDS:
		lines.append("%d Arten: %s%s" % [int(rw[0]), str(rw[1]), "  (erhalten)" if shrooms.size() >= int(rw[0]) else ""])
	return lines


## Ein Pilz wurde gefunden (Pilzgruppe im Wald/Dungeon, Pilzplatz am Hof)
func find_shroom(lvl: int) -> void:
	var sid := ItemsScript.roll_shroom(lvl)
	var sd: Array = ItemsScript.SHROOMS[sid]
	var first := not shrooms.has(sid)
	shrooms[sid] = int(shrooms.get(sid, 0)) + 1
	forage["pilz"] = int(forage["pilz"]) + 1
	if first:
		_say("Neu im Pilzalbum: %s! (%d von 30)" % [sd[0], shrooms.size()])
		_play("cz_gift_love", -4.0, 1.2)
		_ring(player + Vector2(0.0, -10.0), ItemsScript.RAR_COL[int(sd[1])], 0.8, 3.0, 50.0)
		fxe("album_new", player)
		_shroom_reward(shrooms.size())
		_check_achievements()
	else:
		_say("Pilz gefunden: %s" % sd[0])
		_play("harvest", -8.0, 1.2)


func _shroom_reward(n: int) -> void:
	match n:
		5:
			coins += 200
			_say("Pilzalbum: 5 Arten! +200 Münzen")
		10:
			gadgets["wachstum"] = maxi(gad_lv("wachstum"), 0) + 1
			_say("Pilzalbum: 10 Arten! Belohnung: Wachstumselixier Stufe %d" % gad_lv("wachstum"))
		15:
			forage["juwel"] = int(forage["juwel"]) + 5
			_say("Pilzalbum: 15 Arten! +5 Juwelen")
		20:
			gadgets["sammelsack"] = mini(maxi(gad_lv("sammelsack"), 0) + 1, ItemsScript.GADGET_MAX)
			_say("Pilzalbum: 20 Arten! Belohnung: Sammelsack Stufe %d" % gad_lv("sammelsack"))
		25:
			coins += 1000
			_say("Pilzalbum: 25 Arten! +1000 Münzen")
		30:
			if not _has_weapon("weltenbaum"):
				_award_weapon("weltenbaum")
			_say("Pilzalbum komplett! Die Weltenbaumklinge gehört dir.")
		_:
			return
	play_jingle("victory")
	fxe("album_reward", player)


## Zähm-Zeile fürs Monsterbuch: Fähigkeit und wie viele man hat
func _tame_line(kind: String, boss: bool) -> String:
	if tame.NO_TAME.has(kind) or dungeon.KINDS[kind].has("turret") or dungeon.KINDS[kind].has("peaceful"):
		return "Nicht zähmbar"
	var pk: String = tame.perk_of(kind, boss)
	var n := 0
	var best := -1
	for t in tame.tamed:
		if str(t["k"]) == kind and bool(t["boss"]) == boss:
			n += 1
			best = maxi(best, tame.lv_of(t))
	var s1 := "Zähmbar (%s): %s" % ["0,1 %" if boss else "1 %", tame.PERKS[pk][0]]
	if n > 0:
		s1 += " · gezähmt: %d%s" % [n, (", beste Stufe +%d" % best) if best > 0 else ""]
	return s1


func monster_entries() -> Array:
	var out: Array = []
	var bestlv := 0
	for t in tame.tamed:
		bestlv = maxi(bestlv, tame.lv_of(t))
	out.append({"t": "Monsterhof (%d)" % tame.tamed.size(), "icon": "", "lines": [
		"Besiegte Monster schließen sich ganz selten an: normal 1 %, Elite 0,5 %, Hüter und Bosse 0,1 %.",
		"Sie wohnen im Monsterhof (Steintor auf dem Hof). Eins begleitet dich und hilft mit seiner Fähigkeit.",
		"Altar: Zwei gleiche Monster derselben Stufe verschmelzen zu +1, bis +5. Jede Stufe macht stärker.",
		"Ab +2 und +4 eine neue Fähigkeit, bei +5 eine Meisterfähigkeit.",
		"Höchste Stufe bisher: +%d" % bestlv]})
	for k in MON_ORDER:
		var info: Dictionary = dungeon.KINDS[k]
		var n := monster_kills(k)
		var hab: Array = dungeon.habitats(k)
		var fund := "Fundort: " + (", ".join(hab) if not hab.is_empty() else "unbekannt")
		if n <= 0:
			out.append({"t": "???", "icon": "mon:" + k, "locked": true, "lines": [
				"Noch nicht besiegt.", fund, "Besiege es, um den Eintrag zu füllen."]})
			continue
		var lines: Array = []
		if info.has("peaceful"):
			lines.append("Friedlich. Greift dich nicht an.")
		else:
			lines.append("Leben: %d, Schaden: %s" % [int(info["hp"]), _hearts_text(int(info["dmg"]))])
			var how := "Nahkampf"
			if info.has("mine"):
				how = "Explodiert bei Berührung"
			elif info.has("turret"):
				how = "Fest montiert, schießt Laser"
			elif info.has("ranged"):
				how = "Fernkampf (%s)" % {"acid": "Säure", "dark": "Schatten", "laser": "Laser"}.get(str(info.get("shot", "")), "Feuer")
			lines.append("Angriff: " + how)
		lines.append(fund)
		lines.append(str(MON_TEXT.get(k, "")))
		lines.append("Besiegt: %d" % n)
		if variant_kinds().has(k):
			var vf := variants_found(k)
			var vn: Array = []
			for v in vf:
				vn.append(str(dungeon.VARIANTS[v][1]).trim_suffix("-"))
			lines.append("Abarten %d/%d: %s" % [vf.size(), dungeon.VARIANTS.size() - 1, ", ".join(vn) if not vn.is_empty() else "noch keine - weiter draußen und tiefer in Höhlen"])
		lines.insert(mini(2, lines.size()), _tame_line(k, false))
		out.append({"t": str(info["name"]), "icon": "mon:" + k, "lines": lines, "tamed": tamed_count(k, false), "tameable": _tame_line(k, false) != "Nicht zähmbar"})
	for b in BOSS_ORDER:
		var bk: String = b[0]
		var kind: String = b[1]
		var world: bool = b[2]
		var n2 := boss_kills(bk)
		var kdisp := "Hüter" if not world else "Endboss"
		var bname := "Hüter"
		var gbt := ""
		if bk.begins_with("gb"):
			var gbe: Array = dungeon.GRUFT_BOSSES[int(bk.substr(2))]
			bname = str(gbe[0])
			gbt = str(gbe[1])
		elif dungeon.FOREST_BOSS.has(bk):
			bname = str((dungeon.FOREST_BOSS[bk] as Array)[0])
		else:
			bname = str(dungeon.CAVE_BOSS.get(kind, "Hüter"))
		if n2 <= 0:
			out.append({"t": "??? (%s)" % kdisp, "icon": "mon:" + kind, "locked": true, "boss": true, "lines": [
				"Noch nicht besiegt.", "Fundort: " + str(b[3]), "Besiege ihn, um den Eintrag zu füllen."]})
			continue
		var tx: String = str(MON_TEXT.get(bk if world else bk + "_b", ""))
		var bt := gbt
		if gbt == "" and dungeon.FOREST_BOSS.has(bk):
			bt = str((dungeon.FOREST_BOSS[bk] as Array)[1])
		out.append({"t": bname, "icon": "mon:" + kind, "boss": true, "lines": [
			"%s%s" % [kdisp, (": " + bt) if bt != "" else ""],
			"Leben: %d, Schaden: %s" % [int(dungeon.boss_hp(kind, world)), _hearts_text(int(dungeon.KINDS[kind]["dmg"]))],
			_tame_line(kind, true), "Fundort: " + str(b[3]), tx, "Besiegt: %d" % n2], "tamed": tamed_count(kind, true), "tameable": _tame_line(kind, true) != "Nicht zähmbar"})
	return out


func tamed_count(kind: String, boss: bool) -> int:
	var n := 0
	for t in tame.tamed:
		if str(t["k"]) == kind and bool(t["boss"]) == boss:
			n += 1
	return n


func _tab(dir: int) -> void:
	var i := TABS.find(menu_page)
	if i < 0:
		return
	menu_page = TABS[(i + dir + TABS.size()) % TABS.size()]
	menu_sel = maxi(0, HAIRS.find(hair)) if menu_page == "look" else 0
	_play("select", -6.0)


func _coop_type(ev: InputEventKey) -> void:
	var f: String = hud.coop_edit
	var cur: String = Coop.my_name if f == "name" else hud.coop_ip
	if ev.keycode == KEY_BACKSPACE:
		cur = cur.substr(0, maxi(0, cur.length() - 1))
	elif ev.keycode == KEY_ENTER or ev.keycode == KEY_KP_ENTER or ev.keycode == KEY_ESCAPE or ev.keycode == KEY_TAB:
		hud.coop_edit = ""
		if f == "name":
			_coop_cfg_save()
		elif ev.keycode != KEY_ESCAPE and cur != "":
			Coop.join(cur)
		return
	elif ev.unicode >= 32 and cur.length() < (14 if f == "name" else 40):
		var ch := String.chr(ev.unicode)
		if f == "ip" and not (ch.is_valid_int() or ch == "." or ch == ":" or ch.to_lower() in "abcdefghijklmnopqrstuvwxyz-"):
			return
		cur += ch
	if f == "name":
		Coop.my_name = cur
	else:
		hud.coop_ip = cur
	_play("select", -14.0)


func _coop_cfg_save() -> void:
	var c := ConfigFile.new()
	c.set_value("coop", "name", Coop.my_name)
	c.set_value("coop", "ip", hud.coop_ip)
	c.save("user://coop.cfg")


func _coop_cfg_load() -> void:
	var c := ConfigFile.new()
	if c.load("user://coop.cfg") == OK:
		Coop.my_name = str(c.get_value("coop", "name", Coop.my_name))
		hud.coop_ip = str(c.get_value("coop", "ip", ""))
	elif Coop.my_name == "Spieler":
		var un := OS.get_environment("USERNAME")
		if un == "":
			un = OS.get_environment("USER")
		if un != "":
			Coop.my_name = un.substr(0, 14)


func _menu_key(key: int) -> void:
	if menu_page == "coop":
		if key == KEY_ESCAPE or key == KEY_BACKSPACE:
			Coop.scan(false)
			_coop_cfg_save()
			menu_page = "main"
			menu_sel = 16
			_play("menu", -6.0)
		elif key == KEY_H and not Coop.active():
			Coop.host()
		return
	# Auswahl aus einer anderen Seite darf hier nicht über das Listenende zeigen
	var lim := -1
	match menu_page:
		"travel":
			lim = TRAVEL.size()
		"cooking":
			lim = RECIPES.size()
		"shop":
			lim = _shop_items().size()
	if lim > 0 and (menu_sel < 0 or menu_sel >= lim):
		menu_sel = clampi(menu_sel, 0, lim - 1)
	if menu_page == "vault":
		var vrs: Array = vlt.rows_vault(vlt.tab)
		if key == KEY_ESCAPE or key == KEY_BACKSPACE:
			menu_open = false
			_play("menu", -4.0)
		elif key == KEY_D or key == KEY_RIGHT:
			vlt.tab = (vlt.tab + 1) % 5
			vlt.sel = 0
			_play("select", -6.0)
		elif key == KEY_A or key == KEY_LEFT:
			vlt.tab = (vlt.tab + 4) % 5
			vlt.sel = 0
			_play("select", -6.0)
		elif key == KEY_S or key == KEY_DOWN:
			vlt.sel = mini(vlt.sel + 1, maxi(0, vrs.size() - 1))
		elif key == KEY_W or key == KEY_UP:
			vlt.sel = maxi(0, vlt.sel - 1)
		elif key == KEY_E or key == KEY_ENTER or key == KEY_SPACE:
			if vlt.sel < vrs.size():
				vlt.withdraw(str(vrs[vlt.sel]["k"]), 999999 if Input.is_key_pressed(KEY_SHIFT) else 1)
		elif key == KEY_T:
			var mv2: int = vlt.deposit_all(-1)
			_say("%d Sorten sortiert eingelagert" % mv2 if mv2 > 0 else "Nichts zum Einlagern")
		return
	if menu_page == "map":
		if key == KEY_ESCAPE or key == KEY_M or key == KEY_E:
			menu_open = false
			_play("menu", -6.0)
		elif key == KEY_TAB or key == KEY_Q or key == KEY_R or key == KEY_A or key == KEY_D:
			hud.map_wild = not hud.map_wild
			_play("select", -6.0)
		return
	if menu_page == "petcare":
		if key == KEY_ESCAPE or key == KEY_E or key == KEY_BACKSPACE:
			menu_open = false
			_play("menu", -6.0)
		elif key >= KEY_1 and key <= KEY_4:
			pc.care(key - KEY_1)
		elif key == KEY_F:
			pc.care(0)
		return
	if menu_page == "travel":
		var tn := TRAVEL.size()
		if key == KEY_ESCAPE or key == KEY_BACKSPACE:
			menu_page = "main"
			menu_sel = 13
			_play("menu", -4.0)
		elif key == KEY_W or key == KEY_UP:
			menu_sel = (menu_sel + tn - 1) % tn
			_play("select", -10.0)
		elif key == KEY_S or key == KEY_DOWN:
			menu_sel = (menu_sel + 1) % tn
			_play("select", -10.0)
		elif key == KEY_ENTER or key == KEY_KP_ENTER or key == KEY_E or key == KEY_SPACE:
			_travel_go(menu_sel)
		return
	if menu_page == "cooking" or menu_page == "shop":
		var rn := RECIPES.size()
		if menu_page == "shop":
			rn = _shop_items().size()
		if key == KEY_ESCAPE or key == KEY_BACKSPACE:
			menu_open = false
			_play("menu", -4.0)
		elif menu_page == "cooking" and key in [KEY_W, KEY_UP, KEY_S, KEY_DOWN, KEY_A, KEY_LEFT, KEY_D, KEY_RIGHT]:
			# Raster: A/D eins weiter, W/S eine Reihe
			var cc: int = hud.COOK_COLS
			var dd := {KEY_W: -cc, KEY_UP: -cc, KEY_S: cc, KEY_DOWN: cc, KEY_A: -1, KEY_LEFT: -1, KEY_D: 1, KEY_RIGHT: 1}[key] as int
			menu_sel = clampi(menu_sel + dd, 0, rn - 1)
			_play("select", -12.0)
		elif key == KEY_W or key == KEY_UP:
			menu_sel = (menu_sel + rn - 1) % rn
		elif key == KEY_S or key == KEY_DOWN:
			menu_sel = (menu_sel + 1) % rn
		elif key == KEY_ENTER or key == KEY_KP_ENTER or key == KEY_E or key == KEY_SPACE:
			if menu_page == "shop":
				_shop_buy(menu_sel)
			else:
				_cook(menu_sel)
		return
	if menu_page == "forge":
		var fks: Array = hud.forge_keys()
		if key == KEY_ESCAPE or key == KEY_BACKSPACE:
			if hud.forge_anim < 0.0:
				menu_open = false
				_play("menu", -4.0)
		elif key == KEY_E or key == KEY_ENTER or key == KEY_SPACE:
			if hud.forge_tab == 0:
				hud.forge_start()
		elif key in [KEY_A, KEY_LEFT, KEY_D, KEY_RIGHT, KEY_W, KEY_UP, KEY_S, KEY_DOWN] and hud.forge_anim < 0.0 and not fks.is_empty():
			var dd := {KEY_W: -6, KEY_UP: -6, KEY_S: 6, KEY_DOWN: 6, KEY_A: -1, KEY_LEFT: -1, KEY_D: 1, KEY_RIGHT: 1}[key] as int
			hud.forge_sel = clampi(hud.forge_sel + dd, 0, fks.size() - 1)
			_play("select", -12.0)
		elif key == KEY_Q or key == KEY_R:
			hud.forge_tab = (hud.forge_tab + (3 if key == KEY_Q else 1)) % 3
			_play("select", -8.0)
		return
	if (menu_page == "kostuem" or menu_page == "klasse") and (key == KEY_ESCAPE or key == KEY_BACKSPACE):
		menu_open = false
		_play("menu", -4.0)
		return
	if menu_page == "look" or menu_page == "guide" or menu_page == "inventory" or menu_page == "held" or menu_page == "kostuem" or menu_page == "klasse":
		if key == KEY_Q:
			_tab(-1)
			return
		if key == KEY_R:
			_tab(1)
			return
		if key == KEY_ESCAPE or key == KEY_BACKSPACE or (key == KEY_I and menu_page == "inventory") \
				or (key == KEY_G and menu_page == "guide"):
			menu_open = false
			_play("menu", -4.0)
			return
	if menu_page == "inventory":
		var inv_n: int = hud.inv_view().size()
		var ds := 0
		if key == KEY_A or key == KEY_LEFT:
			ds = -1
		elif key == KEY_D or key == KEY_RIGHT:
			ds = 1
		elif key == KEY_W or key == KEY_UP:
			ds = -hud.INV_COLS
		elif key == KEY_S or key == KEY_DOWN:
			ds = hud.INV_COLS
		if ds != 0 and inv_n > 0:
			menu_sel = clampi(menu_sel + ds, 0, inv_n - 1)
			_play("select", -12.0)
		return
	if menu_page == "look":
		if key == KEY_ENTER or key == KEY_KP_ENTER or key == KEY_E or key == KEY_SPACE:
			menu_open = false
			_play("menu", -4.0)
		elif key == KEY_W or key == KEY_UP:
			look_row = (look_row + LOOK_ROWS - 1) % LOOK_ROWS
			_play("select", -8.0)
		elif key == KEY_S or key == KEY_DOWN:
			look_row = (look_row + 1) % LOOK_ROWS
			_play("select", -8.0)
		elif key == KEY_A or key == KEY_LEFT:
			look_step(look_row, -1)
		elif key == KEY_D or key == KEY_RIGHT:
			look_step(look_row, 1)
		return
	if menu_page == "guide":
		var gl := guide_list(guide_cat)
		if key == KEY_A or key == KEY_LEFT:
			guide_cat = (guide_cat + GUIDE_CATS.size() - 1) % GUIDE_CATS.size()
			menu_sel = 0
			_play("page", -6.0, 0.9)
		elif key == KEY_D or key == KEY_RIGHT:
			guide_cat = (guide_cat + 1) % GUIDE_CATS.size()
			menu_sel = 0
			_play("page", -6.0, 0.9)
		elif key == KEY_W or key == KEY_UP:
			menu_sel = (menu_sel + gl.size() - 1) % gl.size()
			_play("page", -8.0, randf_range(0.95, 1.08))
		elif key == KEY_S or key == KEY_DOWN:
			menu_sel = (menu_sel + 1) % gl.size()
			_play("page", -8.0, randf_range(0.95, 1.08))
		return
	if menu_page == "inventory" or menu_page == "held":
		return
	if menu_page == "achievements":
		if key == KEY_A or key == KEY_LEFT:
			ach_page = maxi(0, ach_page - 1)
			_play("page", -6.0, 0.95)
			return
		if key == KEY_D or key == KEY_RIGHT:
			ach_page += 1
			_play("page", -6.0, 0.95)
			return
	var n := _menu_items().size()
	if key == KEY_ESCAPE:
		if menu_page != "main":
			menu_page = "main"
		else:
			menu_open = false
		_play("menu", -4.0)
	elif key == KEY_W or key == KEY_UP:
		var oi := MENU_ORDER.find(menu_sel) if menu_page == "main" else -1
		menu_sel = MENU_ORDER[(oi + MENU_ORDER.size() - 1) % MENU_ORDER.size()] if oi >= 0 else (menu_sel + n - 1) % n
	elif key == KEY_S or key == KEY_DOWN:
		var oi2 := MENU_ORDER.find(menu_sel) if menu_page == "main" else -1
		menu_sel = MENU_ORDER[(oi2 + 1) % MENU_ORDER.size()] if oi2 >= 0 else (menu_sel + 1) % n
	elif key == KEY_ENTER or key == KEY_KP_ENTER or key == KEY_E or key == KEY_SPACE:
		if menu_page != "main":
			menu_page = "main"
		elif menu_sel == 0:
			menu_open = false
		elif menu_sel == 1:
			menu_page = "inventory"
		elif menu_sel == 2:
			menu_page = "guide"
			menu_sel = 0
		elif menu_sel == 3:
			menu_page = "look"
			menu_sel = maxi(0, HAIRS.find(hair))
		elif menu_sel == 4:
			menu_page = "credits"
		elif menu_sel == 16:
			menu_page = "coop"
			Coop.scan(true)
			_play("page", -6.0)
		elif menu_sel == 5:
			_cycle_music()
		elif menu_sel == 6:
			toggle_fullscreen()
		elif menu_sel == 7:
			blood_on = not blood_on
		elif menu_sel == 8:
			_play("hatch", 0.0)
		elif menu_sel == 10:
			day_len_i = (day_len_i + 1) % DAY_MINUTES.size()
		elif menu_sel == 11:
			menu_page = "achievements"
		elif menu_sel == 13:
			menu_page = "travel"
			menu_sel = 0
		elif menu_sel == 14:
			_admin_unlock()
		elif menu_sel == 15:
			gfx_tilt = not gfx_tilt
			_save_game()
		elif menu_sel == 12:
			_save_game()
			skip_title = false
			get_tree().reload_current_scene()
			return
		else:
			_save_game()
			get_tree().quit()
		if menu_sel != 8:
			_play("menu", -4.0)


# ---------------------------------------------------------------- Stadt: Gespräche, Aufträge, Bauen

# ------------------------------------------------------------------ Freundschaft mit den Bewohnern
## Täglich reden +10, ein Geschenk pro Tag: Lieblingsgeschenk +60, Blumenstrauß +80, sonst +20.
## Herzen 0-10 (100 Punkte je Herz). Belohnungen bei 2, 5 und 8 Herzen.
var friend := {}
var talk_day := {}
var gift_day := {}
const LOVES := {
	"rosa": ["d:strauss", "c:rose", "c:orchidee", "d:erdbeersahne"],
	"bruno": ["f:kaese", "c:weizen", "f:honig", "f:milch"],
	"tom": ["d:kaesebrot", "f:honig", "d:zimtschnecke", "c:kuerbis"],
	"fiona": ["d:barschgrill", "c:tomate", "d:seeramen", "c:hortensie"],
	"pater": ["f:honig", "d:honigmilch", "c:lilie", "d:vanillepudding"],
	"tina": ["f:wolle", "c:karotte", "f:frischei", "c:margerite"],
}
const FRIEND_GIFTS := {2: ["Samenbeutel", "seeds"], 5: ["Familienrezept", "coins"], 8: ["Herzstück", "egg"]}
## Geburtstage der Bewohner: [Jahreszeit, Tag]. Geschenke zählen an dem Tag dreifach.
const BIRTHDAYS := {"rosa": [0, 4], "bruno": [1, 7], "tom": [2, 3], "fiona": [1, 2], "pater": [3, 6], "tina": [0, 8]}


func birthday_today(id: String) -> bool:
	var b: Array = BIRTHDAYS.get(id, [])
	return b.size() == 2 and int(b[0]) == season and int(b[1]) == day_in_season


func _birthday_morning() -> void:
	for id in BIRTHDAYS.keys():
		if birthday_today(str(id)):
			_say("Heute hat %s Geburtstag! Ein Geschenk freut sie und ihn heute dreifach." % town.NPCS[id]["name"])


func hearts(id: String) -> int:
	return mini(10, int(friend.get(id, 0)) / 100)


func _friend_add(id: String, pts: int) -> void:
	var h0 := hearts(id)
	friend[id] = mini(1000, int(friend.get(id, 0)) + pts)
	var h1 := hearts(id)
	if h1 > h0:
		_float_text("%s: %d Herzen" % [town.NPCS[id]["name"], h1])
		for lv in FRIEND_GIFTS.keys():
			if h0 < int(lv) and h1 >= int(lv):
				var g: Array = FRIEND_GIFTS[lv]
				match str(g[1]):
					"seeds":
						for sk in ["rose", "orchidee", "erdbeere"]:
							seeds[sk] = int(seeds.get(sk, 0)) + 3
						_say("%s schenkt dir einen Samenbeutel (Rosen, Orchideen, Erdbeeren)!" % town.NPCS[id]["name"])
					"coins":
						coins += 400
						_say("%s vertraut dir ein Familienrezept an - und 400 Münzen!" % town.NPCS[id]["name"])
					"egg":
						find_fantasy_egg()
						_say("%s schenkt dir ein Herzstück: ein Fantasy-Ei!" % town.NPCS[id]["name"])
				play_jingle("victory")


func _gift_have(k: String) -> bool:
	match k.substr(0, 2):
		"d:":
			return int(dishes.get(k.substr(2), 0)) > 0
		"f:":
			return int(forage.get(k.substr(2), 0)) > 0
		"c:":
			return int(harvest_inv.get(k.substr(2), 0)) > 0
	return false


func _gift_take(k: String) -> String:
	match k.substr(0, 2):
		"d:":
			dishes[k.substr(2)] = int(dishes[k.substr(2)]) - 1
			for r in RECIPES:
				if r["id"] == k.substr(2):
					return str(r["name"])
		"f:":
			forage[k.substr(2)] = int(forage[k.substr(2)]) - 1
			return forage_name(k.substr(2))
		"c:":
			harvest_inv[k.substr(2)] = int(harvest_inv[k.substr(2)]) - 1
			return str(CROPS[k.substr(2)]["name"])
	return ""


## Bestes Geschenk aus dem Vorrat: Strauß, dann Lieblingssachen, dann die häufigste Feldfrucht
func best_gift(id: String) -> Array:
	if _gift_have("d:strauss"):
		return ["d:strauss", 80]
	for k in LOVES.get(id, []):
		if _gift_have(str(k)):
			return [str(k), 60]
	var best := ""
	for key in CROP_KEYS:
		if not is_egg(key) and int(harvest_inv.get(key, 0)) > 0 and (best == "" or int(harvest_inv[key]) > int(harvest_inv[best])):
			best = key
	if best != "":
		return ["c:" + best, 20]
	return []


func give_gift(id: String) -> void:
	var g := best_gift(id)
	var nm: String = town.NPCS[id]["name"]
	if g.is_empty():
		dlg = {"npc": id, "lines": ["Oh, du hast gerade nichts dabei? Macht nichts!"], "i": 0, "t": 0.0, "after": "", "choices": [], "sel": 0}
		return
	gift_day[id] = day
	var item := _gift_take(str(g[0]))
	var bday := birthday_today(id)
	_friend_add(id, int(g[1]) * (3 if bday else 1))
	var line := "Danke für %s!" % item
	if int(g[1]) >= 80:
		line = "Ein Blumenstrauß! Wie wunderschön - danke von Herzen!"
	elif int(g[1]) >= 60:
		line = "%s! Das mag ich am allerliebsten - danke!" % item
	if bday:
		line = "Du hast an meinen Geburtstag gedacht! " + line
		_stat_add("geburtstage", 1)
		for q in 3:
			fxe("gift", player + Vector2(randf_range(-20, 20), -20.0 - q * 6.0), 0.6)
	dlg = {"npc": id, "lines": [line, "%s mag dich: %d von 10 Herzen." % [nm, hearts(id)]], "i": 0, "t": 0.0, "after": "", "choices": [], "sel": 0}
	_play("cz_gift_love", -4.0)
	_stat_add("geschenke", 1)


func talk(id: String) -> void:
	if int(talk_day.get(id, -1)) != day:
		talk_day[id] = day
		_friend_add(id, 10)
	if _story_talk(id):
		return
	var npc: Dictionary = town.NPCS[id]
	var q: Dictionary = town.quest_of(id)
	var lines: Array = []
	var after := ""
	var done_n: int = int(town.npc_q.get(id, 0))
	if q.is_empty() or (story_state(id) == 0 and story_chatter(id) != "" and randf() < 0.6):
		var th: Array = npc["thanks"]
		lines = [th[randi() % th.size()]]
		var ch := story_chatter(id)
		if ch != "":
			lines = [ch]
	else:
		var st: int = town.npc_state(id)
		if st == 1:
			lines = [str(npc["hello"]) if done_n == 0 else "Schön, dass du wieder da bist!", str(q["text"])]
			after = "accept"
		elif st == 2:
			var reward := "Das ist deine Belohnung: %d Münzen" % int(q["coins"])
			if str(q["seed"]) != "":
				reward += " und %d %s-Samen" % [int(q["seed_n"]), CROPS[q["seed"]]["name"]]
			lines = ["Wunderbar, genau das habe ich gebraucht!", reward + "."]
			after = "turnin"
		else:
			lines = ["Du hast schon %d von %d. Ich warte gern." % [town.have_of(q), int(q["n"])], str(q["text"])]
	dlg = {"npc": id, "lines": lines, "i": 0, "t": 0.0, "after": after}
	if after == "" and int(gift_day.get(id, -1)) != day:
		dlg["choices"] = [{"label": "Geschenk geben", "gift": true}, {"label": "Tschüss", "bye": true}]
		dlg["sel"] = 0
	_play("menu", -6.0)


func _dlg_choice_ready() -> bool:
	if dlg.is_empty() or not dlg.has("choices"):
		return false
	var cs: Array = dlg["choices"]
	if cs.is_empty():
		return false
	var lines: Array = dlg["lines"]
	var i: int = int(dlg["i"])
	return i == lines.size() - 1 and int(float(dlg["t"]) * 48.0) >= str(lines[i]).length()


func _dlg_pick(n: int) -> void:
	if dlg.is_empty() or not dlg.has("choices") or n < 0 or n >= (dlg["choices"] as Array).size():
		return
	var cs: Array = dlg["choices"]
	var opt: Dictionary = cs[n]
	if opt.has("wild"):
		wildnis.dlg_action(opt)
		return
	if opt.has("gift"):
		give_gift(str(dlg["npc"]))
		return
	if opt.has("bye"):
		dlg = {}
		return
	_story_set(opt)
	var after: String = dlg["after"]
	var id: String = dlg["npc"]
	var rep_lines: Array = (opt.get("reply", ["..."]) as Array).duplicate()
	if after == "s_turnin":
		_story_turnin(id, opt)
		dlg = {"npc": id, "lines": rep_lines, "i": 0, "t": 0.0, "after": "", "choices": [], "sel": 0}
	else:
		_story_accept(str(dlg["cid"]))
		dlg = {"npc": id, "lines": rep_lines, "i": 0, "t": 0.0, "after": "", "choices": [], "sel": 0}
	_play("confirm", -4.0)


func _dlg_key(key: int) -> void:
	if key == KEY_ESCAPE or key == KEY_BACKSPACE:
		if not _dlg_choice_ready():
			dlg = {}
		return
	if _dlg_choice_ready():
		var cn: int = (dlg["choices"] as Array).size()
		if key == KEY_W or key == KEY_UP:
			dlg["sel"] = (int(dlg["sel"]) + cn - 1) % cn
			_play("select", -10.0)
		elif key == KEY_S or key == KEY_DOWN:
			dlg["sel"] = (int(dlg["sel"]) + 1) % cn
			_play("select", -10.0)
		elif key == KEY_E or key == KEY_SPACE or key == KEY_ENTER or key == KEY_KP_ENTER:
			_dlg_pick(int(dlg["sel"]))
		elif key >= KEY_1 and key <= KEY_3 and key - KEY_1 < cn:
			_dlg_pick(key - KEY_1)
		return
	if key == KEY_E or key == KEY_SPACE or key == KEY_ENTER or key == KEY_KP_ENTER:
		var lines: Array = dlg["lines"]
		var i: int = int(dlg["i"])
		var text: String = lines[i]
		if int(float(dlg["t"]) * 48.0) < text.length():
			dlg["t"] = 99.0
			return
		if i + 1 < lines.size():
			dlg["i"] = i + 1
			dlg["t"] = 0.0
			_play("select", -10.0)
			return
		var id: String = dlg["npc"]
		var after: String = dlg["after"]
		if after == "s_accept" or after == "s_turnin":
			if (dlg["choices"] as Array).is_empty():
				if after == "s_accept":
					_story_accept(str(dlg["cid"]))
				else:
					_story_turnin(id, {})
					_play("quest", -3.0)
			dlg = {}
			return
		dlg = {}
		if after == "accept":
			town.npc_taken[id] = true
			_say("Auftrag angenommen")
			_play("confirm", -4.0)
		elif after == "turnin":
			_turn_in(id)
			_play("quest", -3.0)


func _turn_in(id: String) -> void:
	var q: Dictionary = town.quest_of(id)
	if q.is_empty() or town.have_of(q) < int(q["n"]):
		return
	var n: int = int(q["n"])
	var src: String = q["src"]
	if src == "harvest":
		harvest_inv[q["key"]] = int(harvest_inv[q["key"]]) - n
	elif src == "forage":
		forage[q["key"]] = int(forage[q["key"]]) - n
	elif src == "wood":
		wood -= n
	else:
		stone -= n
	coins += int(q["coins"])
	if str(q["seed"]) != "":
		var sk: String = q["seed"]
		seeds[sk] = int(seeds[sk]) + int(q["seed_n"])
	town.npc_q[id] = int(town.npc_q.get(id, 0)) + 1
	town.npc_taken[id] = false
	_stat_add("auftraege", 1)
	_say("Auftrag erledigt: +%d Münzen" % int(q["coins"]))
	fxe("quest", player)
	_play("buy")


func open_build_menu() -> void:
	shop_mode = "build"
	menu_open = true
	menu_page = "shop"
	menu_sel = 0
	_play("menu", -4.0)


# ---------------------------------------------------------------- Aufträge

func _stat_add(name: String, n: int) -> void:
	stats[name] = int(stats.get(name, 0)) + n
	_check_quest()
	_check_achievements()


func _quest_value() -> int:
	if quest_i >= QUESTS.size():
		return 0
	var q: Dictionary = QUESTS[quest_i]
	if q.has("abs"):
		return pets.size()
	return int(stats.get(q["stat"], 0)) - quest_base


func _check_quest() -> void:
	if quest_i >= QUESTS.size():
		return
	var q: Dictionary = QUESTS[quest_i]
	if _quest_value() < int(q["amount"]):
		return
	coins += int(q["coins"])
	var text := "Auftrag erfüllt! +%d Münzen" % int(q["coins"])
	var sk: String = q["seed"]
	if sk != "":
		seeds[sk] = int(seeds[sk]) + int(q["seed_n"])
		text += " und %d %s-Samen" % [int(q["seed_n"]), CROPS[sk]["name"]]
	_say(text)
	_play("buy")
	play_jingle("complete")
	fxe("quest", player)
	quest_i += 1
	hero.gain_xp(30 + quest_i * 5)
	if quest_i < QUESTS.size():
		var nq: Dictionary = QUESTS[quest_i]
		quest_base = int(stats.get(nq["stat"], 0))
	_save_game()


# ---------------------------------------------------------------- Speichern und Laden

func _decor_blocks(kind: String) -> bool:
	return kind != "bush" and kind != "flower" and kind != "mushroom"


## Wo der Spieler beim Laden steht (in Ställen, Höhlen und der Wildnis: am Eingang auf dem Hof)
func _save_pos() -> Vector2:
	if cave_from_wild or area == "wild":
		return wild_gate_pos() + Vector2(0, -16)
	if indoor or dun:
		return outdoor_pos
	if area == "stall":
		return stall_ret
	return player


func _save_game() -> void:
	if _no_save:
		return
	var data := _save_dict()
	if Coop.is_guest():
		_coop_save_personal(data)
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(data))


func _save_dict() -> Dictionary:
	var dl: Array = []
	for d in decor:
		var k: String = d["k"]
		if k == "box" or k == "stove" or k == "shop":
			continue
		var dp: Vector2 = d["p"]
		dl.append([k, dp.x, dp.y, d["v"], d["hp"], d["ripe"]])
	var wl: Array = []
	for i in worked:
		wl.append([i, tiles[i], crop_type[i], growth[i], watered[i]])
	var pl: Array = []
	for pet in pets:
		var idx := 0
		for n in PET_TYPES.size():
			if PET_TYPES[n]["name"] == pet["name"]:
				idx = n
		var pp: Vector2 = pet["pos"]
		pl.append([idx, pp.x, pp.y, pet["pname"], pet["love"], pet["petted"], pet["fed"]])
	var bps := {}
	for k in town.bpos.keys():
		bps[k] = [(town.bpos[k] as Vector2i).x, (town.bpos[k] as Vector2i).y]
	var ufl: Array = []
	for fp in town.user_fence.keys():
		ufl.append([(fp as Vector2i).x, (fp as Vector2i).y])
	var data := {"v": 2, "w": W, "built": town.built, "bpos": bps, "pending": town.pending.keys(), "ufence": ufl, "upath": user_path.keys(), "friend": friend, "talk_day": talk_day, "gift_day": gift_day, "hives": hives.map(func(h): return [h["t"].x, h["t"].y, h["honey"]]), "sprinklers": sprinklers.map(func(v): return [v.x, v.y]), "giants": giants.map(func(gg): return [gg["t"].x, gg["t"].y, gg["k"], gg["hp"]]), "fest_done": fest_done, "gh_plus": gh_plus, "orchard": orchard.map(func(o): return [o["t"].x, o["t"].y, o["f"], o["age"]]), "scares": scares.map(func(v): return [v.x, v.y]), "orders": orders, "duenger": duenger, "fert": fert.keys(), "gh_tap": gh_tap_day, "pens": town.pens.map(func(pp): return [pp["k"], pp["t"].x, pp["t"].y, pp["fed"]]),
			"fence_kit": town.fence_kit, "werk": werk.save(), "pc": pc.save(), "hero": hero.save(), "gear": gear.save(), "klasse": klassen.save_state(), "npc_q": town.npc_q, "npc_taken": town.npc_taken, "coins": coins, "wood": wood, "stone": stone, "forage": forage, "seeds": seeds,
			"harvest": harvest_inv, "dishes": dishes, "tool_lv": tool_lv, "boots": boots, "day": day,
			"day_time": day_time, "hair": hair, "music": music_on, "music_lv": music_lv, "day_len": day_len_i, "home": interior.home_list, "furn": interior.furn_inv,
			"floor_i": interior.floor_i, "wall_i": interior.wall_i, "door_x": interior.door_x, "win_v2": interior.win_v2,
			"saved_at": int(Time.get_unix_time_from_system()), "slot": cur_slot, "potions": potions, "meteor_seen": meteor_seen, "wlv": wlv, "horse": has_horse, "cnw": chests_no_weapon, "deep_max": deep_max, "deep_cp": deep_cp, "ach": ach_done, "hp_max": hp_max, "admin": admin_on, "gruft_portal": gruft_portal, "gruft_best": gruft_best, "gruft_deep": gruft_deep, "gruft_cp": gruft_cp, "gadgets": gadgets, "shrooms": shrooms, "fish_log": fish_log, "vault": vlt.save(), "gruft_seed": gruft_seed, "gruft_cp_pow": gruft_cp_pow, "gruft_cp_t": gruft_cp_t, "story_i": story_i, "story_taken": story_taken, "story_flags": story_flags, "horse_col": horse_col, "horse_pos": [horse_pos.x, horse_pos.y] if not riding else [player.x, player.y], "blood": blood_on, "tilt": gfx_tilt, "quest_i": quest_i, "quest_base": quest_base, "look": look, "wear": wear,
			"stats": stats, "weapons": weapons, "weapon": weapon, "player": [_save_pos().x, _save_pos().y], "stall": [stall.eggs, stall.milk], "tame": tame.save(), "wild": wildnis.save(), "scrolls": portal_scrolls, "hscrolls": home_scrolls, "wgate": [wgate.x, wgate.y], "wstone": [wstone.x, wstone.y], "rgate": [ranch_gate.x, ranch_gate.y], "pets": pl, "worked": wl, "decor": dl, "regrow": regrow, "fgone": town.flower_gone}
	return data


func _read_save(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	return parsed


func _load_game() -> void:
	var d := _read_save(SAVE_PATH)
	if d.is_empty():
		return
	_load_dict(d)


func _load_dict(d: Dictionary) -> void:
	coins = int(d.get("coins", coins))
	wood = int(d.get("wood", 0))
	stone = int(d.get("stone", 0))
	boots = int(d.get("boots", 0))
	day = int(d.get("day", 1))
	day_time = float(d.get("day_time", 0.0))
	quest_i = int(d.get("quest_i", 0))
	quest_base = int(d.get("quest_base", 0))
	music_on = bool(d.get("music", true))
	music_lv = int(d.get("music_lv", 3 if music_on else 0))
	day_len_i = clampi(int(d.get("day_len", 1)), 0, DAY_MINUTES.size() - 1)
	if d.has("home"):
		var hl: Array = d["home"]
		interior.home_list = []
		for he in hl:
			var hd: Dictionary = he
			interior.home_list.append({"n": str(hd["n"]), "x": float(hd["x"]), "y": float(hd["y"]), "r": int(hd.get("r", 0))})
	var fv: Dictionary = d.get("furn", {})
	interior.furn_inv = {}
	for fk in fv.keys():
		interior.furn_inv[str(fk)] = int(fv[fk])
	interior.floor_i = int(d.get("floor_i", 0)) % interior.FLOORS.size()
	interior.wall_i = int(d.get("wall_i", 0)) % interior.WALLS.size()
	interior.door_x = float(d.get("door_x", 112.0))
	interior.win_v2 = bool(d.get("win_v2", false))
	interior.rebuild_home()
	has_horse = bool(d.get("horse", false))
	chests_no_weapon = int(d.get("cnw", 0))
	meteor_seen = bool(d.get("meteor_seen", false))
	var wlvd: Dictionary = d.get("wlv", {})
	wlv = {}
	for wk in wlvd.keys():
		wlv[str(wk)] = clampi(int(wlvd[wk]), 0, 20)
	var pv: Dictionary = d.get("potions", {})
	for pk2 in POTION_ORDER:
		potions[pk2] = int(pv.get(pk2, 0))
	deep_max = int(d.get("deep_max", 1))
	admin_on = bool(d.get("admin", false))
	gruft_portal = bool(d.get("gruft_portal", false))
	gruft_deep = int(d.get("gruft_deep", 0))
	gruft_seed = int(d.get("gruft_seed", 0))
	gruft_cp_pow = int(d.get("gruft_cp_pow", 0))
	gruft_pow = gruft_cp_pow
	gruft_cp = int(d.get("gruft_cp", 0))
	gruft_cp_t = float(d.get("gruft_cp_t", 0.0))
	gruft_best = []
	for bv in d.get("gruft_best", []):
		gruft_best.append(float(bv))
	story_i = (d.get("story_i", {}) as Dictionary).duplicate()
	story_taken = (d.get("story_taken", {}) as Dictionary).duplicate()
	story_flags = (d.get("story_flags", {}) as Dictionary).duplicate()
	for sk in story_i.keys():
		story_i[sk] = int(story_i[sk])
	deep_cp = int(d.get("deep_cp", 1))
	hp_max = int(d.get("hp_max", hp_max))
	ach_done = []
	for ad in d.get("ach", []):
		ach_done.append(str(ad))
	horse_col = str(d.get("horse_col", "brown"))
	if not HORSE_COLS.has(horse_col):
		horse_col = "brown"
	var hpa: Array = d.get("horse_pos", [])
	if hpa.size() == 2:
		horse_pos = Vector2(float(hpa[0]), float(hpa[1]))
	music_on = music_lv > 0
	blood_on = bool(d.get("blood", true))
	gfx_tilt = false
	var fd: Dictionary = d.get("forage", {})
	for k in fd.keys():
		forage[k] = int(fd[k])
	var sd: Dictionary = d.get("seeds", {})
	for k in sd.keys():
		seeds[k] = int(sd[k])
	var hd: Dictionary = d.get("harvest", {})
	for k in hd.keys():
		harvest_inv[k] = int(hd[k])
	var dd: Dictionary = d.get("dishes", {})
	for k in dd.keys():
		dishes[k] = int(dd[k])
	var td: Dictionary = d.get("tool_lv", {})
	for k in td.keys():
		tool_lv[k] = int(td[k])
	gadgets = {}
	var gdd: Dictionary = d.get("gadgets", {})
	for k in gdd.keys():
		if ItemsScript.GADGETS.has(str(k)):
			gadgets[str(k)] = clampi(int(gdd[k]), 1, ItemsScript.GADGET_MAX)
	vlt.load_state(d.get("vault", {}))
	fish_log = {}
	var fld: Dictionary = d.get("fish_log", {})
	for k in fld.keys():
		if ItemsScript.FISH.has(str(k)):
			fish_log[str(k)] = {"n": int(fld[k].get("n", 0)), "max": int(fld[k].get("max", 0))}
	shrooms = {}
	var shd: Dictionary = d.get("shrooms", {})
	for k in shd.keys():
		if ItemsScript.SHROOMS.has(str(k)):
			shrooms[str(k)] = int(shd[k])
	var st: Dictionary = d.get("stats", {})
	for k in st.keys():
		stats[k] = int(st[k])
	var lk: Array = d.get("look", [0, 0, 0, 0])
	if lk.size() == 4:
		look = [clampi(int(lk[0]), 0, Looks.SKIN_MID.size() - 1), clampi(int(lk[1]), 0, Looks.HAIR_MID.size() - 1),
				clampi(int(lk[2]), 0, Looks.CLOTH_MID.size() - 1), clampi(int(lk[3]), 0, Looks.ACC_MID.size() - 1)]
	var wr: Array = d.get("wear", [-1, -1])
	if wr.size() == 2:
		wear = [clampi(int(wr[0]), -1, HatData.HATS.size() - 1), clampi(int(wr[1]), -1, HatData.FACES.size() - 1)]
	var h: String = str(d.get("hair", hair))
	if HAIRS.has(h):
		_set_hair(h)
	else:
		_apply_look(true)
	var old_w: int = int(d.get("w", 96))
	werk.load_state(d.get("werk", {}))
	pc.load_state(d.get("pc", {}))
	hero.load_state(d.get("hero", {}))
	gear.load_state(d.get("gear", {}))
	klassen.load_state(d.get("klasse", {}))
	_apply_look(true)
	var bd: Dictionary = d.get("built", {})
	for k in bd.keys():
		town.built[k] = bool(bd[k])
	var bp: Dictionary = d.get("bpos", {})
	for k in bp.keys():
		town.bpos[str(k)] = Vector2i(int(bp[k][0]), int(bp[k][1]))
	town.pending = {}
	for k in d.get("pending", []):
		town.pending[str(k)] = true
	town.fence_kit = int(d.get("fence_kit", 0))
	town.user_fence = {}
	for fp in d.get("ufence", []):
		town.user_fence[Vector2i(int(fp[0]), int(fp[1]))] = true
		town.fence[Vector2i(int(fp[0]), int(fp[1]))] = true
	gh_tap_day = int(d.get("gh_tap", -1))
	friend = (d.get("friend", {}) as Dictionary).duplicate()
	talk_day = (d.get("talk_day", {}) as Dictionary).duplicate()
	gift_day = (d.get("gift_day", {}) as Dictionary).duplicate()
	fest_done = int(d.get("fest_done", -1))
	hives = []
	for ha in d.get("hives", []):
		var ht := Vector2i(int(ha[0]), int(ha[1]))
		hives.append({"t": ht, "honey": int(ha[2])})
		solid[ht.y * W + ht.x] = true
	sprinklers = []
	for sa in d.get("sprinklers", []):
		var st3 := Vector2i(int(sa[0]), int(sa[1]))
		sprinklers.append(st3)
		solid[st3.y * W + st3.x] = true
	if bool(d.get("gh_plus", false)):
		gh_upgrade()
	orchard = []
	for oa in d.get("orchard", []):
		if FRUITS.has(str(oa[2])):
			orchard.append({"t": Vector2i(int(oa[0]), int(oa[1])), "f": str(oa[2]), "age": int(oa[3])})
	_orch_restore()
	giants = []
	for ga in d.get("giants", []):
		if GIANT_FILES.has(str(ga[2])):
			giants.append({"t": Vector2i(int(ga[0]), int(ga[1])), "k": str(ga[2]), "hp": int(ga[3]), "hit": 0.0})
	_giant_index()
	scares = []
	for sv in d.get("scares", []):
		var st2 := Vector2i(int(sv[0]), int(sv[1]))
		scares.append(st2)
		solid[st2.y * W + st2.x] = true
	orders = []
	for od in d.get("orders", []):
		if od is Dictionary and od.has("k"):
			orders.append({"k": str(od["k"]), "n": int(od["n"]), "pay": int(od["pay"]), "done": bool(od.get("done", false)), "who": str(od.get("who", "Rosa"))})
	duenger = int(d.get("duenger", 0))
	fert = {}
	for fi in d.get("fert", []):
		fert[int(fi)] = true
	town.pens = []
	for pa2 in d.get("pens", []):
		if town.PEN_INFO.has(str(pa2[0])):
			town.pens.append({"k": str(pa2[0]), "t": Vector2i(int(pa2[1]), int(pa2[2])), "fed": bool(pa2[3])})
	for upi in d.get("upath", []):
		var upt := Vector2i(int(upi) % W, int(upi) / W)
		if upt.y < FH and ground[int(upi)] == G_GRASS:
			_set_user_path(upt, true)
	town.rebuild_dynamic()
	var nq: Dictionary = d.get("npc_q", {})
	for k in nq.keys():
		town.npc_q[k] = int(nq[k])
	var nt: Dictionary = d.get("npc_taken", {})
	for k in nt.keys():
		town.npc_taken[k] = bool(nt[k])
	var wl2: Array = d.get("weapons", ["rost"])
	weapons.clear()
	for wv in wl2:
		if WEAPONS.has(str(wv)):
			weapons.append(str(wv))
	if weapons.is_empty():
		weapons.append("rost")
	weapon = str(d.get("weapon", "rost"))
	if not weapons.has(weapon):
		weapon = str(weapons[0])
	tame.load_from(d.get("tame", {}))
	wildnis.load_from(d.get("wild", {}))
	portal_scrolls = int(d.get("scrolls", 0))
	home_scrolls = int(d.get("hscrolls", 3))
	var wga: Array = d.get("wgate", [-1, -1])
	wgate = Vector2i(int(wga[0]), int(wga[1]))
	var wsa: Array = d.get("wstone", [-1, -1])
	wstone = Vector2i(int(wsa[0]), int(wsa[1]))
	_wild_spots_tried = false
	var rga: Array = d.get("rgate", [-1, -1])
	ranch_gate = Vector2i(int(rga[0]), int(rga[1]))
	if ranch_gate.x < 0 and not tame.tamed.is_empty():
		ensure_ranch_gate()
	var sta: Array = d.get("stall", [])
	if sta.size() == 2:
		stall.eggs = int(sta[0])
		stall.milk = int(sta[1])
	var pa: Array = d.get("player", [])
	if pa.size() == 2:
		player = Vector2(float(pa[0]), float(pa[1]))
		area = "town" if player.x >= 96.0 * T else "farm"
		if in_gh(floori(player.x / T), floori(player.y / T)):
			area = "glass"
		_apply_cam_limits_to(cam)
	# Gelände: alles Streugut ersetzen
	if d.has("decor"):
		var n := decor.size() - 1
		while n >= 0:
			var k: String = decor[n]["k"]
			if k != "box" and k != "stove" and k != "shop":
				_remove_decor(n)
			n -= 1
		var dl: Array = d["decor"]
		for e in dl:
			var ea: Array = e
			var kind: String = ea[0]
			if not DECOR_HP.has(kind):
				continue
			var etp := Vector2i(floori(float(ea[1]) / 16.0), floori(float(ea[2]) / 16.0))
			if town.WERK_RES.has_point(etp) or town.GRUFT_RES.has_point(etp) or town.in_feature_area(etp):
				continue
			_add_decor(kind, Vector2(float(ea[1]), float(ea[2])), int(ea[3]), _decor_blocks(kind))
			decor[decor.size() - 1]["hp"] = int(ea[4])
			decor[decor.size() - 1]["ripe"] = bool(ea[5])
	regrow = []
	for re in d.get("regrow", []):
		var rea: Array = re
		if rea.size() == 5 and REGROW_DAYS.has(str(rea[0])):
			regrow.append([str(rea[0]), float(rea[1]), float(rea[2]), int(rea[3]), int(rea[4])])
	town.flower_gone = {}
	var fgd: Dictionary = d.get("fgone", {})
	for fk in fgd.keys():
		town.flower_gone[int(fk)] = int(fgd[fk])
	if not d.has("w"):
		var erng := RandomNumberGenerator.new()
		erng.seed = 4242
		_east_forest(erng)
		town.clean_after_load()
	town.apply_solid()
	var wl: Array = d.get("worked", [])
	for e in wl:
		var ea: Array = e
		var i := int(ea[0])
		if old_w != W:
			i = (i % old_w) + int(i / old_w) * W
		_mark_worked(i)
		tiles[i] = int(ea[1])
		crop_type[i] = str(ea[2])
		growth[i] = float(ea[3])
		watered[i] = bool(ea[4])
	var pl: Array = d.get("pets", [])
	for e in pl:
		var ea: Array = e
		_add_pet(PET_TYPES[clampi(int(ea[0]), 0, PET_TYPES.size() - 1)], Vector2(float(ea[1]), float(ea[2])), ea.slice(3))
	_calendar()


const LOOK_ROWS := 7


func wear_tex(kind: String, idx: int) -> Texture2D:
	var key := "%s_%d" % [kind, idx]
	if not _wear_tex.has(key):
		var ids: Array = HatData.HATS if kind == "hat" else HatData.FACES
		_wear_tex[key] = load("res://assets/hats/%s_%s.png" % [kind, ids[idx]])
	return _wear_tex[key]


## Vorschau im Menü: gleiche Lage wie im Spiel, nur vergrößert (cv = HUD-Zeichenfläche).
func draw_wear_hud(cv: CanvasItem, origin: Vector2, sc: float, frame: int) -> void:
	if int(wear[0]) < 0 and int(wear[1]) < 0:
		return
	var heads: Array = HatData.HEAD["idle"]
	var hd: Array = heads[mini(frame, heads.size() - 1)]
	var cx: float = float(hd[0])
	var top: float = float(hd[1])
	if int(wear[1]) >= 0:
		var ft: Texture2D = wear_tex("face", int(wear[1]))
		cv.draw_texture_rect(ft, Rect2(origin + Vector2(roundf(cx - ft.get_width() * 0.5), top) * sc, ft.get_size() * sc), false)
	if int(wear[0]) >= 0:
		var ht: Texture2D = wear_tex("hat", int(wear[0]))
		cv.draw_texture_rect(ht, Rect2(origin + Vector2(roundf(cx - ht.get_width() * 0.5), top - ht.get_height()) * sc, ht.get_size() * sc), false)


## Hut und Brille an die Kopfposition des aktuellen Animationsbilds zeichnen (im Bildraster 96x64, origin = linke obere Ecke).
func draw_wear(w: Array, anim: String, frame: int, origin: Vector2) -> void:
	if int(w[0]) < 0 and int(w[1]) < 0:
		return
	var heads: Array = HatData.HEAD.get(anim, HatData.HEAD["idle"])
	var hd: Array = heads[mini(frame, heads.size() - 1)]
	var cx: float = float(hd[0])
	var top: float = float(hd[1])
	if int(w[1]) >= 0:
		var ft: Texture2D = wear_tex("face", int(w[1]))
		draw_texture(ft, origin + Vector2(roundf(cx - ft.get_width() * 0.5), top))
	if int(w[0]) >= 0:
		var ht: Texture2D = wear_tex("hat", int(w[0]))
		draw_texture(ht, origin + Vector2(roundf(cx - ht.get_width() * 0.5), top - ht.get_height()))


func look_count(row: int) -> int:
	match row:
		0:
			return HAIRS.size()
		1:
			return Looks.HAIR_MID.size()
		2:
			return Looks.SKIN_MID.size()
		3:
			return Looks.CLOTH_MID.size()
		5:
			return HatData.HATS.size() + 1
		6:
			return HatData.FACES.size() + 1
	return Looks.ACC_MID.size()


func look_name(row: int) -> String:
	match row:
		0:
			return HAIR_NAMES[HAIRS.find(hair)]
		1:
			return Looks.HAIR_NAMES[int(look[1])]
		2:
			return Looks.SKIN_NAMES[int(look[0])]
		3:
			return Looks.CLOTH_NAMES[int(look[2])]
		5:
			return "Keiner" if int(wear[0]) < 0 else str(HatData.NAMES_HAT[int(wear[0])])
		6:
			return "Keine" if int(wear[1]) < 0 else str(HatData.NAMES_FACE[int(wear[1])])
	return Looks.ACC_NAMES[int(look[3])]


## Eine Zeile im Aussehen-Editor um d weiterschalten.
func look_step(row: int, d: int) -> void:
	look_row = row
	var n := look_count(row)
	if row == 0:
		var hi := (maxi(0, HAIRS.find(hair)) + d + n) % n
		menu_sel = hi
		_set_hair(HAIRS[hi])
	elif row >= 5:
		var wi: int = row - 5
		var cur: int = int(wear[wi]) + 1
		wear[wi] = ((cur + d + n) % n) - 1
	else:
		var idx: int = [0, 1, 0, 2, 3][row]
		look[idx] = (int(look[idx]) + d + n) % n
		_apply_look(false)
	_play("select", -6.0)


func _set_hair(h: String) -> void:
	hair = h
	for anim in ANIM_FRAMES.keys():
		player_base[anim] = load("res://assets/sunnyside/hd/player_%s_%s.png" % [hair, "attackbody" if anim == "attack" else anim])
	_apply_look(not menu_open)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_save_game()


# ---------------------------------------------------------------- Händler

func _shop_items() -> Array:
	if shop_mode == "build":
		var bl: Array = town.build_items()
		bl.append_array(werk.build_items())
		return bl
	if shop_mode == "smith":
		var sl: Array = []
		sl.append({"kind": "forge", "key": "", "icon": "gear:st2", "coins": 0, "wood": 0, "stone": 0,
				"label": "Aufwerten, Sockel und Edelsteine", "desc": "Waffen und Rüstung mit Aufwertsteinen bis +20 verstärken, Edelsteine einsetzen."})
		for gid in [["st1", 60, 0], ["st2", 450, 2], ["glueck", 350, 1], ["schutz", 1200, 5], ["ei", 2500, 10]]:
			sl.append({"kind": "gbuy", "key": gid[0], "icon": "gear:" + str(gid[0]), "coins": int(gid[1]), "wood": 0, "stone": 0, "gems": int(gid[2]),
					"label": "%s  (hast %d)" % [gear.name_of(gid[0]), gear.have(gid[0])], "desc": str(gear.ITEMS[gid[0]][1])})
		for wg in [["feder", 1500, 15], ["fee", 1200, 12], ["fledermaus", 1000, 10], ["kristall", 4000, 40], ["phoenix", 8000, 60]]:
			var own: bool = gear.wings_owned.has(wg[0])
			sl.append({"kind": "wbuy", "key": wg[0], "icon": "ui3:rpg_feather", "coins": 0 if own else int(wg[1]), "wood": 0, "stone": 0,
					"gems": 0 if own else int(wg[2]), "maxed": own,
					"label": "%s%s" % [gear.WINGS[wg[0]][0], "  - hast du" if own else ""], "desc": "Flügel zum Anziehen (Inventar -> Kostüm): sieht toll aus und +%d %% Tempo." % int(gear.WINGS[wg[0]][5])})
		# Arbeitsgeräte mit Erz verbessern
		for gid in ItemsScript.GADGET_ORDER:
			var glv := gad_lv(gid)
			if glv <= 0:
				continue
			var gd: Dictionary = ItemsScript.GADGETS[gid]
			var gmax := glv >= ItemsScript.GADGET_MAX
			sl.append({"kind": "gup", "key": gid, "icon": "item:gad_" + gid, "coins": 0 if gmax else 250 * glv, "wood": 0, "stone": 0, "gems": 0,
					"maxed": gmax, "ore": {} if gmax else {ItemsScript.ore_of_tier(clampi(glv, 1, 4), gid.hash()): 3},
					"label": "%s  Stufe %d%s" % [gd["name"], glv, "  (max)" if gmax else "  →  %d" % (glv + 1)],
					"desc": str(gd["desc"]) + " Bruno verbessert Geräte mit Erz aus Höhle und Gruft."})
		for aid in hero.ARMOR_ORDER:
			var ad: Array = hero.ARMOR[aid]
			if int(ad[3]) < 0:
				continue   # Fundstücke gibt es nicht beim Schmied
			var have: bool = hero.owned.has(aid)
			var slot: String = ad[0]
			var dsc := ("Blockt %d %% Schaden (rechte Maustaste halten)" % int(ad[2])) if slot == "schild" else ("Rüstung +%d" % int(ad[2]))
			sl.append({"kind": "armor", "key": aid, "icon": "item:" + aid, "coins": 0 if have else int(ad[3]), "wood": 0, "stone": 0,
					"gems": 0 if have else int(ad[4]), "maxed": have,
					"label": "%s (%s)%s" % [ad[1], hero.SLOT_NAMES[slot], "  - hast du" if have else ""], "desc": dsc})
		return sl
	var items: Array = []
	items.append({"kind": "sell", "label": "Alles verkaufen", "icon": "basket", "coins": 0, "wood": 0, "stone": 0,
			"desc": "Verkauft Ernte, Gerichte, Holz, Stein und Sammelgut (%d Münzen)" % _sell_value()})
	for tdef in TOOLS:
		var id: String = tdef["id"]
		var lv: int = tool_lv[id]
		var it := {"kind": "tool", "key": id, "icon": tdef["icon"], "coins": 0, "wood": 0, "stone": 0,
				"maxed": lv >= 3}
		if lv >= 3:
			it["label"] = "%s (Stufe 3, max)" % tdef["name"]
			it["desc"] = str(TOOL_DESC[id]) % 3
		else:
			var cost: Dictionary = UPGRADE_COST[lv - 1]
			it["label"] = "%s auf Stufe %d" % [tdef["name"], lv + 1]
			it["desc"] = "Dann: " + str(TOOL_DESC[id]) % (lv + 1)
			it["coins"] = cost["coins"]
			it["wood"] = cost["wood"]
			it["stone"] = cost["stone"]
		items.append(it)
	var bt := {"kind": "boots", "key": "boots", "icon": "arrow_up", "coins": 0, "wood": 0, "stone": 0, "maxed": boots >= 2}
	if boots >= 2:
		bt["label"] = "Wanderstiefel (max)"
		bt["desc"] = "Du läufst 24%% schneller"
	else:
		var bc: Dictionary = BOOT_COST[boots]
		bt["label"] = "Wanderstiefel Stufe %d" % (boots + 1)
		bt["desc"] = "Du läufst %d%% schneller" % (12 * (boots + 1))
		bt["coins"] = bc["coins"]
	items.append(bt)
	items.append({"kind": "scroll", "key": "scroll", "icon": "item:portalrolle", "coins": 250, "wood": 0, "stone": 0,
			"label": "Portal-Schriftrolle  (hast %d)" % portal_scrolls,
			"desc": "Verbindet einen Lagerplatz in der Wildnis mit dem Portalstein an deinem Haus - hin und zurück teleportieren"})
	items.append({"kind": "hscroll", "key": "hscroll", "icon": "item:portalrolle", "coins": 80, "wood": 0, "stone": 0,
			"label": "Heimkehr-Schriftrolle  (hast %d)" % home_scrolls,
			"desc": "Telepathie: Taste Z bringt dich von überall (Wildnis, Höhle, Gruft) sofort nach Hause auf deinen Hof"})
	items.append({"kind": "petfood", "key": "food", "icon": "item:fisch", "coins": pc.FOOD_PRICE, "wood": 0, "stone": 0,
			"label": "Tierfutter x%d  (hast %d)" % [pc.FOOD_PACK, pc.food],
			"desc": "Zum Zähmen von Streunern auf dem Hof und zum Füttern deiner Haustiere"})
	for pk in POTION_ORDER:
		var pd: Dictionary = POTIONS[pk]
		items.append({"kind": "potion", "key": pk, "icon": "ui3:" + str(pd["icon"]), "coins": int(pd["price"]), "wood": 0, "stone": 0,
				"label": "%s  (hast %d)" % [pd["name"], int(potions[pk])], "desc": "%s. In der Höhle mit Taste %s oder Klick trinken." % [pd["desc"], pd["key"]]})
	for hc in HORSE_COLS.keys():
		if has_horse and hc == horse_col:
			continue
		var hi := {"kind": "horse", "key": hc, "icon": "horse:" + hc, "wood": 0, "stone": 0}
		if has_horse:
			hi["label"] = "Neues Fell: %s" % HORSE_COLS[hc]
			hi["coins"] = HORSE_SWAP
			hi["desc"] = "Dein Pferd bekommt ein neues Fell (%s)" % HORSE_DESC[hc]
		else:
			hi["label"] = "Reitpferd: %s" % HORSE_COLS[hc]
			hi["coins"] = HORSE_PRICE
			hi["desc"] = "Ein %s mit Sattel (%s). Reite fast doppelt so schnell über Hof und Stadt. E: auf-/absteigen, Shift: Galopp" % [HORSE_COLS[hc], HORSE_DESC[hc]]
		items.append(hi)
	for key in CROP_KEYS:
		var info: Dictionary = CROPS[key]
		if bool(info.get("rare", false)):
			continue
		items.append({"kind": "seed", "key": key, "icon": "seed:" + key, "coins": info["price"], "wood": 0, "stone": 0,
				"label": "%s-Samen" % info["name"], "desc": "wächst im: %s" % season_text(key)})
	return items


func _shop_buy(idx: int) -> void:
	var items := _shop_items()
	var it: Dictionary = items[idx]
	var kind: String = it["kind"]
	if kind == "sell":
		_sell_all()
		return
	if it.has("maxed") and it["maxed"]:
		_say("Schon auf der höchsten Stufe")
		_play("nope", -6.0)
		return
	var c: int = it["coins"]
	var w: int = it["wood"]
	var s: int = it["stone"]
	var gm: int = int(it.get("gems", 0))
	if not shop_affordable(it):
		var od0: Dictionary = it.get("ore", {})
		_say("Dafür fehlt dir noch etwas" + ((" (Erz: %s)" % ore_text(od0)) if not od0.is_empty() else ""))
		_play("nope", -6.0)
		return
	if kind == "forge":
		menu_page = "forge"
		menu_sel = 0
		_play("stone", -6.0, 1.3)
		return
	coins -= c
	wood -= w
	stone -= s
	forage["juwel"] = int(forage["juwel"]) - gm
	var od: Dictionary = it.get("ore", {})
	for oid in od.keys():
		forage[oid] = int(forage[oid]) - int(od[oid])
	var key: String = it["key"] if it.has("key") else ""
	if kind == "tool" or kind == "boots":
		_stat_add("upgrades", 1)
	if kind == "tool":
		tool_lv[key] = int(tool_lv[key]) + 1
		_say("%s verbessert!" % it["label"])
		fxe("upgrade", player)
	elif kind == "boots":
		boots += 1
		_say("Wanderstiefel gekauft!")
		fxe("boots", player)
	elif kind == "gbuy":
		gear.add(key, 1)
		_say("%s gekauft (jetzt %d)" % [gear.name_of(key), gear.have(key)])
		_play("stone", -4.0, 1.5)
	elif kind == "wbuy":
		gear.wings_owned.append(key)
		gear.wing = key
		_say("%s angelegt! (Inventar -> Kostüm)" % gear.WINGS[key][0])
		fxe("wings", player)
		play_jingle("victory")
	elif kind == "wup":
		wlv[key] = int(wlv.get(key, 0)) + 1
		_say("%s ist jetzt +%d!" % [WEAPONS[key]["name"], int(wlv[key])])
		fxe("upgrade", player)
		_play("stone", -2.0, 1.2)
		_stat_add("schmied", 1)
	elif kind == "gup":
		var gl2 := gad_lv(key)
		if int(vlt.items.get("g:" + key, 0)) > 0:
			vlt.items["g:" + key] = gl2 + 1
		else:
			gadgets[key] = gl2 + 1
		_say("%s ist jetzt Stufe %d!" % [ItemsScript.GADGETS[key]["name"], gl2 + 1])
		fxe("upgrade", player)
		_play("stone", -2.0, 1.2)
		_stat_add("schmied", 1)
		_check_achievements()
	elif kind == "armor":
		hero.buy(key)
		fxe("armor", player)
	elif kind == "scroll":
		portal_scrolls += 1
		_say("Portal-Schriftrolle gekauft (%d)" % portal_scrolls)
	elif kind == "hscroll":
		home_scrolls += 1
		_say("Heimkehr-Schriftrolle gekauft (%d) - Taste Z liest sie" % home_scrolls)
	elif kind == "petfood":
		pc.food += pc.FOOD_PACK
		_say("%d Portionen Tierfutter gekauft" % pc.FOOD_PACK)
	elif kind == "potion":
		potions[key] = int(potions[key]) + 1
		_say("%s gekauft" % POTIONS[key]["name"])
	elif kind == "horse":
		horse_col = key
		if not has_horse:
			has_horse = true
			horse_pos = player + Vector2(30.0, 8.0)
			if _blocked(horse_pos):
				horse_pos = player + Vector2(-30.0, 8.0)
			horse_left = true
			horse_rear = 0.8
			_say("Dein neues Pferd steht neben dir - E zum Aufsteigen!")
		else:
			_say("Dein Pferd hat jetzt das Fell: %s" % HORSE_COLS[key])
		fxe("horse", horse_pos)
		play_jingle("complete")
	elif kind == "machine":
		werk.build(key)
		_stat_add("maschinen", 1)
		_say("%s steht jetzt im Werkhof rechts neben dem Händler!" % werk.MACHINES[key]["name"])
		fxe("machine", werk.MACHINES[key]["pos"])
	elif kind == "build":
		town.pending[key] = true
		_say("%s bezahlt! Auf deinem Hof mit Taste P einen freien Platz wählen." % town.BUILD_INFO[key]["name"])
		fxe("buy", player)
	elif kind == "fencekit":
		town.fence_kit += 10
		_say("10 Zäune gekauft - auf dem Hof mit Taste P setzen")
	else:
		seeds[key] = int(seeds[key]) + 1
		_say("%s gekauft (-%d)" % [it["label"], c])
	_play("buy")


func _sell_value() -> int:
	var total := 0
	for key in CROP_KEYS:
		if is_egg(key):
			continue
		total += int(harvest_inv[key]) * int(CROPS[key]["sell"])
	for r in RECIPES:
		total += int(dishes[r["id"]]) * int(r["sell"])
	total += wood * WOOD_PRICE + stone * STONE_PRICE
	for fk in forage.keys():
		if FORAGE_PRICE.has(fk):
			total += int(forage[fk]) * int(FORAGE_PRICE[fk])
	return total


# ---------------------------------------------------------------- Musik und Licht

const MUSIC_LIST := ["day_0", "day_1", "day_2", "day_3", "day_4", "day_5", "day_6", "day_7",
		"night_0", "night_1", "night_2", "night_3", "night_4", "town_0", "town_1", "town_2", "town_3", "town_4",
		"cave", "cave_1", "cave_2", "boss", "boss_1", "boss_2", "forest", "forest_1", "boss_forest", "sea"]


func _setup_music() -> void:
	_music = AudioStreamPlayer.new()
	_music.volume_db = -80.0
	add_child(_music)
	for n in ["day", "night"]:
		var st: AudioStreamWAV = load("res://assets/music/%s.wav" % n)
		st.loop_mode = AudioStreamWAV.LOOP_FORWARD
		st.loop_begin = 0
		st.loop_end = floori(st.data.size() / 2.0)
		music_streams[n] = st
	# Echte Musik (Ambient-/Action-Pack): mehrere Stücke je Stimmung, wechseln täglich
	for n in MUSIC_LIST:
		var path := "res://assets/music/%s.ogg" % n
		if ResourceLoader.exists(path):
			var os: AudioStreamOggVorbis = load(path)
			if os != null:
				# Boss-Musik läuft in Schleife, alles andere spielt durch und wechselt dann zum nächsten Stück
				os.loop = n.begins_with("boss")
				music_streams[n] = os
	_rain_player = AudioStreamPlayer.new()
	_rain_player.volume_db = -80.0
	if ResourceLoader.exists("res://assets/music/rain.ogg"):
		var rs: AudioStreamOggVorbis = load("res://assets/music/rain.ogg")
		rs.loop = true
		_rain_player.stream = rs
	add_child(_rain_player)
	_jingle = AudioStreamPlayer.new()
	_jingle.volume_db = -10.0
	add_child(_jingle)
	for n in ["victory", "complete", "death", "strange"]:
		var jp := "res://assets/music/j_%s.ogg" % n
		if ResourceLoader.exists(jp):
			jingles[n] = load(jp)


## Kurze Musik-Fanfare; die Hintergrundmusik wird solange leiser.
func play_jingle(n: String) -> void:
	if not jingles.has(n) or not music_on:
		return
	_jingle.stream = jingles[n]
	_jingle.play()
	_duck_t = 4.0 if n == "victory" else 3.0


# Stücke einer Stimmung (Kategorie) - es wird reihum gewechselt
func _music_pool(cat: String) -> Array:
	var out: Array = []
	for n in MUSIC_LIST:
		var base: String = n
		if n.contains("_") and n.get_slice("_", 1).is_valid_int():
			base = n.get_slice("_", 0)
		if base == cat and music_streams.has(n):
			out.append(n)
	return out


func _music_cat() -> String:
	if gruft != null:
		var gb: Dictionary = gruft.boss
		return "boss" if not gb.is_empty() and str(gb["st"]) != "sleep" else "cave"
	if dun:
		var b: Dictionary = dungeon.boss_alive()
		if not b.is_empty() and (b["p"] as Vector2).distance_to(player) < 200.0:
			return "boss_forest" if dungeon.mode == "forest" and music_streams.has("boss_forest") else "boss"
		if dungeon.mode == "sea":
			return "sea"
		if dungeon.mode == "forest":
			return "night" if day_time / DAY_LENGTH > 0.72 else "forest"
		return "cave"
	if day_time / DAY_LENGTH > 0.72:
		return "night"
	if area == "town":
		return "town"
	return "day"


func _music_want() -> String:
	var cat := _music_cat()
	if cat == "boss_forest" or cat == "sea":
		return cat if music_streams.has(cat) else "night"
	var pool := _music_pool(cat)
	if pool.is_empty():
		return "night" if cat == "night" else "day"
	if not _mvar.has(cat):
		_mvar[cat] = (day + season * 3) % pool.size()
	return pool[int(_mvar[cat]) % pool.size()]


func _update_music(delta: float) -> void:
	var raining := is_rainy() and not dun and _rain_player.stream != null
	if _lightning_t > 0.0:
		_lightning_t -= delta
	elif raining and not indoor and randf() < delta * 0.03:
		_lightning_t = 0.22
		shake_t = maxf(shake_t, 0.12)
	var rv := (-26.0 if indoor else -16.0) if raining and music_on else -80.0
	_rain_player.volume_db = move_toward(_rain_player.volume_db, rv, delta * 20.0)
	if raining and not _rain_player.playing:
		_rain_player.play()
	elif not raining and _rain_player.playing and _rain_player.volume_db <= -79.0:
		_rain_player.stop()
	var want := _music_want()
	_audio_chk -= delta
	if _audio_chk <= 0.0:
		_audio_chk = 3.0
		_fix_audio()
	var vol: float = MUSIC_LV_DB[music_lv] if music_on else -80.0
	if menu_open:
		vol -= 5.0
	if _duck_t > 0.0:
		_duck_t -= delta
		vol -= 14.0
	if _music_track != want:
		var fade := 80.0 if want.begins_with("boss") or _music_track.begins_with("boss") else 40.0
		_music.volume_db = move_toward(_music.volume_db, -70.0, delta * fade)
		if _music.volume_db <= -60.0:
			_music_track = want
			_music.stream = music_streams[want]
			_music.play()
	else:
		_music.volume_db = move_toward(_music.volume_db, vol, delta * 14.0)
		if not _music.playing:
			# Stück zu Ende: nächstes aus derselben Stimmung
			var cat := _music_cat()
			var pool := _music_pool(cat)
			if pool.size() > 1:
				_mvar[cat] = int(_mvar.get(cat, 0)) + 1
				_music_track = _music_want()
				_music.stream = music_streams[_music_track]
			_music.play()


func _lp(key: String, value) -> void:
	light_mat.set_shader_parameter(key, value)
	glow_mat.set_shader_parameter(key, value)


func _push_lights(src: Array, ctr: Vector2, scale: float = 1.0) -> void:
	var half := Vector2(VW, VH) * 0.5
	var ls := PackedVector4Array()
	var lc := PackedVector4Array()
	var now := Time.get_ticks_msec() / 1000.0
	for fi in range(flashes.size() - 1, -1, -1):
		var fl: Array = flashes[fi]
		var age: float = now - float(fl[1])
		if age > 1.2:
			flashes.remove_at(fi)
			continue
		var k := 1.0 - age / 1.2
		ls.append(Vector4((fl[0] as Vector2).x - ctr.x + half.x, (fl[0] as Vector2).y - ctr.y + half.y, 90.0 * (0.6 + 0.4 * k), 1.4 * k * float(fl[2])))
		lc.append(Vector4(1.0, 0.92, 0.65, 1.0))
	for lv in src:
		if ls.size() >= MAX_LIGHTS:
			break
		var wp: Vector2 = lv[0]
		var sp: Vector2 = wp - ctr + half
		var lcol: Color = lv[3]
		ls.append(Vector4(sp.x, sp.y, float(lv[1]), float(lv[2]) * scale))
		lc.append(Vector4(lcol.r, lcol.g, lcol.b, 1.0))
	var count := ls.size()
	while ls.size() < MAX_LIGHTS:
		ls.append(Vector4(0, 0, 1, 0))
		lc.append(Vector4(0, 0, 0, 1))
	_lp("time_s", anim_t)
	_lp("cam_x", ctr.x)
	_lp("light_count", count)
	_lp("lights", ls)
	_lp("light_cols", lc)


func _post(bl: float, th: float, sa: float, co: float, gr: Color, st: Color, tl: float = 0.0, wm: Color = Color(1, 1, 1)) -> void:
	post_mat.set_shader_parameter("tilt", 0.0)
	post_mat.set_shader_parameter("warm", Vector3(wm.r, wm.g, wm.b))
	post_mat.set_shader_parameter("time_p", fmod(anim_t, 100.0))
	post_mat.set_shader_parameter("bloom", bl)
	post_mat.set_shader_parameter("threshold", th)
	post_mat.set_shader_parameter("sat", sa)
	post_mat.set_shader_parameter("contrast", co)
	post_mat.set_shader_parameter("grade", Vector3(gr.r, gr.g, gr.b))
	post_mat.set_shader_parameter("shadow_tint", Vector3(st.r, st.g, st.b))


func _update_lighting() -> void:
	var ctr := cam.get_screen_center_position()
	var outdoors: bool = not indoor and not dun and area != "glass" and area != "stall"
	if rain_rect != null:
		rain_rect.visible = outdoors and is_rainy() and season != 3
		snow_rect.visible = outdoors and season == 3 and (is_rainy() or wild.gust > 0.3)
	if dun and dungeon.mode == "sea":
		_post(0.6, 0.62, 1.08, 1.03, Color(0.92, 1.02, 1.08), Color(0.0, 0.03, 0.06), 0.5, Color(0.98, 1.02, 1.05))
	elif dun and dungeon.mode == "forest":
		_post(0.35, 0.72, 0.98, 1.06, Color(0.98, 1.0, 0.95), Color(0.0, 0.025, 0.04), 0.7, Color(1.06, 1.02, 0.92))
	elif dun:
		_post(0.8, 0.5, 1.06, 1.06, Color(1.03, 0.99, 0.95), Color(0.02, 0.0, 0.04), 0.5, Color(1.06, 1.0, 0.92))
	elif indoor or area == "stall":
		_post(0.25, 0.8, 1.04, 1.03, Color(1.04, 1.0, 0.94), Color(0.02, 0.01, 0.0), 0.35, Color(1.05, 1.0, 0.93))
	else:
		var dk := day_time / DAY_LENGTH
		var nightp := smoothstep(0.62, 0.9, dk)
		# goldene Stunde morgens und abends
		var golden := maxf(1.0 - absf(dk - 0.58) / 0.08, 0.0) + maxf(1.0 - absf(dk - 0.05) / 0.06, 0.0)
		var wm := Color(1.03, 1.0, 0.96).lerp(Color(1.1, 0.98, 0.84), clampf(golden, 0.0, 1.0)).lerp(Color(0.92, 0.97, 1.08), nightp)
		_post(0.14 + nightp * 0.35 + golden * 0.1, 0.84 - nightp * 0.16, 1.0 - nightp * 0.1, 1.05, Color(1.02, 1.0, 0.97).lerp(Color(0.95, 0.98, 1.06), nightp),
				Color(0.0, 0.012, 0.035), 1.0, wm)
	_lp("cloud_amount", 0.0)
	if dun and dungeon.mode == "sea":
		_lp("tint", Vector4(0.45, 0.85, 1.0, 0.3))
		_lp("night_amount", 0.55)
		_lp("night_col", Vector3(0.12, 0.32, 0.5))
		_lp("ray_amount", 0.9)
		_lp("fog_amount", 0.9)
		_lp("fog_col", Vector3(0.4, 0.85, 1.0))
		_lp("cam_pos", ctr)
		_lp("cloud_amount", 0.9)
		_push_lights(dungeon.lights(ctr), ctr, 0.8)
		sun_sk = 0.0
		shadow_a = 0.0
		return
	if dun and dungeon.mode == "forest":
		var fd := day_time / DAY_LENGTH
		var fnight := smoothstep(0.6, 0.88, fd) * 0.94
		fnight = maxf(fnight, 0.22)
		_lp("tint", Vector4(0.75, 1.0, 0.7, 0.12))
		_lp("night_amount", fnight)
		_lp("night_col", Vector3(0.1, 0.16, 0.32))
		_lp("ray_amount", clampf(1.0 - fnight * 1.6, 0.0, 1.0) * 0.9)
		_lp("fog_amount", 0.45)
		_lp("fog_col", Vector3(0.7, 0.9, 0.55))
		_lp("cam_pos", ctr)
		_lp("cloud_amount", 0.6 * (1.0 - fnight))
		_push_lights(dungeon.lights(ctr), ctr, clampf((fnight - 0.1) * 2.0, 0.25, 1.0))
		sun_sk = 0.3
		shadow_a = 0.0
		return
	if dun:
		var gl: Color = dungeon.THEMES[dungeon.theme]["gl"]
		_lp("tint", Vector4(1.0, 1.0, 1.0, 0.0))
		_lp("night_amount", 0.93)
		_lp("night_col", Vector3(0.1 + gl.r * 0.06, 0.1 + gl.g * 0.06, 0.18 + gl.b * 0.08))
		_lp("ray_amount", 0.0)
		_lp("fog_amount", 1.0)
		_lp("fog_col", Vector3(gl.r * 0.8, gl.g * 0.8, gl.b * 0.8))
		_push_lights(dungeon.lights(ctr), ctr)
		sun_sk = 0.0
		shadow_a = 0.0
		return
	_lp("fog_amount", 0.0)
	_lp("night_col", Vector3(0.11, 0.15, 0.36))
	if indoor or area == "stall":
		var idk := day_time / DAY_LENGTH
		var inight := smoothstep(0.58, 0.85, idk) * 0.72 + (1.0 - clampf(idk / 0.08, 0.0, 1.0)) * 0.3
		_lp("tint", Vector4(1.0, 0.92, 0.75, 0.06))
		_lp("night_amount", inight)
		_lp("night_col", Vector3(0.2, 0.17, 0.3))
		_lp("ray_amount", 0.0)
		var ils: Array = stall.lights() if area == "stall" else interior.lights()
		ils.append([player + Vector2(0, -10), 40.0, 0.5, Color(1.0, 0.8, 0.55)])
		_push_lights(ils, ctr, clampf(inight * 1.6 + 0.25, 0.0, 1.0))
		sun_sk = 0.0
		shadow_a = 0.0
		return
	var dusk := day_time / DAY_LENGTH
	var night := smoothstep(0.6, 0.88, dusk) * 0.94
	var tints := [Color(1.0, 1.0, 1.0, 0.0), Color(1.0, 0.9, 0.5, 0.05), Color(0.95, 0.5, 0.1, 0.09), Color(0.7, 0.8, 1.0, 0.13)]
	var tc: Color = tints[season]
	var warm := smoothstep(0.5, 0.68, dusk) * (1.0 - smoothstep(0.72, 0.92, dusk))
	tc = tc.lerp(Color(1.0, 0.55, 0.25, 0.16), warm)
	var morn := 1.0 - clampf(dusk / 0.1, 0.0, 1.0)
	tc = tc.lerp(Color(0.8, 0.86, 1.0, 0.12), morn)
	var ray := maxf(1.0 - absf(dusk - 0.2) / 0.16, 1.0 - absf(dusk - 0.55) / 0.12)
	ray = clampf(ray, 0.0, 1.0) * (0.6 if season == 3 else 1.0)
	var hw := float(TEX_HOUSE.get_width())
	var hh := float(TEX_HOUSE.get_height())
	var src: Array = [
		[player + Vector2(0, -10), 52.0, 0.8, Color(1.0, 0.68, 0.35)],
		[HOUSE_POS + Vector2(hw * 0.5, hh - 12.0), 60.0, 1.0, Color(1.0, 0.6, 0.25)],
		[HOUSE_POS + Vector2(hw * 0.22, hh * 0.8), 34.0, 0.9, Color(1.0, 0.65, 0.3)],
		[HOUSE_POS + Vector2(hw * 0.78, hh * 0.8), 34.0, 0.9, Color(1.0, 0.65, 0.3)],
		[HOUSE_POS + Vector2(hw * 0.5, hh * 0.5), 28.0, 0.8, Color(1.0, 0.7, 0.35)],
		[stove_pos + Vector2(0, -14), 72.0, 1.0, Color(1.0, 0.45, 0.15)],
		[Vector2((SHOP_TILE.x + 1) * T, SHOP_TILE.y * T - 8.0), 60.0, 0.9, Color(1.0, 0.6, 0.3)],
	]
	if night > 0.05:
		src.append_array(town.light_sources(ctr))
		src.append_array(seasonal.lights(ctr))
		if area == "farm":
			src.append_array(werk.lights())
		if area == "wild":
			src.append_array(wildnis.lights())
	if moon_open() and area == "farm":
		src.append([town.CAVE_POS + Vector2(0.0, -14.0), 100.0, 1.1, Color(0.55, 0.65, 1.0)])
	if area == "farm" and not indoor:
		src.append([GRUFT_POS + Vector2(0.0, -10.0), 70.0 if (gruft_portal or admin_on) else 36.0, 1.0,
				Color(0.35, 0.95, 1.0) if (gruft_portal or admin_on) else Color(0.6, 0.5, 0.9)])
	if whirl_open():
		src.append([whirl_pos, 90.0, 1.1, Color(0.4, 1.0, 0.85)])
	if meteor_day == day and area == "farm":
		src.append([meteor_pos, 100.0, 1.2, Color(0.4, 1.0, 0.6)])
	var cloud := 0.0 if season == 3 else 0.7
	if is_rainy():
		tc = tc.lerp(Color(0.62, 0.7, 0.85, 0.2), 0.85)
		ray *= 0.1
		night = maxf(night, 0.2)
		cloud = 1.0
		if _lightning_t > 0.0:
			night = maxf(0.0, night - _lightning_t * 1.5)
	_lp("cam_pos", ctr)
	_lp("cloud_amount", cloud * (1.0 - night))
	_lp("tint", Vector4(tc.r, tc.g, tc.b, tc.a))
	_lp("night_amount", night)
	_lp("ray_amount", ray)
	_push_lights(src, ctr, clampf((night - 0.05) * 2.2, 0.0, 1.0))
	# Sonnenstand für Schatten
	var sp2 := clampf(dusk / 0.72, 0.0, 1.0)
	sun_sk = lerpf(0.9, -0.9, sp2)
	sun_len = 0.22 + absf(sp2 - 0.5) * 0.9
	shadow_a = 0.32 * (1.0 - smoothstep(0.6, 0.85, dusk)) * (0.6 if season == 3 else 1.0) * (0.35 if is_rainy() else 1.0)


## Geworfener Schatten: Sprite gespiegelt, geneigt und abgedunkelt.
func _cast_shadow(tex: Texture2D, src: Rect2, base: Vector2, w: float, h: float) -> void:
	if shadow_a < 0.02:
		return
	draw_set_transform_matrix(Transform2D(Vector2(1, 0), Vector2(sun_sk, -sun_len), base.round()))
	draw_texture_rect_region(tex, Rect2(-w * 0.5, -h, w, h), src, Color(0.05, 0.08, 0.2, shadow_a))
	draw_set_transform_matrix(Transform2D.IDENTITY)


func _can_cook(r: Dictionary) -> bool:
	var need: Dictionary = r["need"]
	for k in need.keys():
		if int(_have(k)) < int(need[k]):
			return false
	return true


## Zutatenbestand: "f:name" = Sammelware (forage), sonst Feldfrucht
func _have(k: String) -> int:
	if k.begins_with("f:"):
		return int(forage[k.substr(2)])
	return int(harvest_inv[k])


func _take(k: String, n: int) -> void:
	if k.begins_with("f:"):
		forage[k.substr(2)] = int(forage[k.substr(2)]) - n
	else:
		harvest_inv[k] = int(harvest_inv[k]) - n


func _cook(idx: int) -> void:
	var r: Dictionary = RECIPES[idx]
	if not _can_cook(r):
		cook_msg = "Dir fehlen Zutaten"
		_play("nope", -6.0)
		return
	var need: Dictionary = r["need"]
	for k in need.keys():
		_take(k, int(need[k]))
	var id: String = r["id"]
	dishes[id] = int(dishes[id]) + 1
	cook_msg = "%s gekocht!" % r["name"]
	_play("hatch", -4.0)
	_stat_add("gekocht", 1)
	# Farmen bringt den Helden weiter: Kochen gibt Erfahrung
	hero.gain_xp(6 + int(r["sell"]) / 8)


## Essens-Effekte: Rezept-ID -> [Art, Sekunden]
const BUFF_NAMES := {"speed": "Tempo +30%", "regen": "Regeneration", "power": "Stärke +25%", "guard": "Schutz -30% Schaden", "lucky": "Glück +25% Verkauf", "xp": "Erfahrung +50%"}
var BUFF_OF := {
	"kaesekuchen": ["xp", 240], "kaesebrot": ["guard", 240], "karamelltorte": ["lucky", 180], "zitronentorte": ["speed", 180],
	"regenbogentorte": ["lucky", 360], "karottentorte": ["xp", 160], "erdbeersahne": ["regen", 180], "zimtschnecke": ["power", 180],
	"vanillepudding": ["regen", 150], "schokoerdbeeren": ["speed", 150], "butterkekse": ["xp", 120],
	"wildsteak": ["power", 240], "speck": ["regen", 120], "fleischbaellchen": ["guard", 200], "wildbraten": ["power", 360],
	"chips": ["speed", 60], "pommes": ["speed", 120], "dumplings": ["guard", 120], "sandwich": ["power", 120],
	"burrito": ["power", 150], "pizza": ["guard", 180], "suppe": ["regen", 120], "brot": ["guard", 150],
	"curry": ["power", 200], "kuchen": ["xp", 150], "donut": ["speed", 90], "kekse": ["xp", 90],
	"pudding": ["regen", 120], "brownie": ["lucky", 120], "karottenkuchen": ["xp", 180], "tiramisu": ["lucky", 200],
	"rotersaft": ["regen", 120], "gruenwasser": ["speed", 150], "tee": ["regen", 150], "kakao": ["speed", 180],
	"obstkuchen": ["xp", 200], "apfelsaft": ["regen", 90], "smoothie": ["speed", 200], "milchglas": ["guard", 120],
	"pilzsuppe": ["regen", 200], "lachs": ["power", 220], "sushi": ["lucky", 220], "trueffelpasta": ["lucky", 300],
	"steinpilzpfanne": ["guard", 240], "frischkaese": ["guard", 120], "bergkaese": ["power", 200],
	"raeucherkaese": ["xp", 220], "kaeseplatte": ["xp", 300], "latte": ["speed", 240],
	"tomatensuppe": ["regen", 160], "spaghetti": ["power", 260], "popcorn": ["speed", 120], "nachos": ["power", 200], "taco": ["guard", 200],
	"omelett": ["guard", 150], "erdbeerkuchen": ["lucky", 260], "ratatouille": ["regen", 240], "brokkoliauflauf": ["guard", 220],
}
var buffs := {}   # Art -> Restzeit (speed liegt in eat_buff)
var _regen_t := 0.0


func buff_of(rid: String) -> Array:
	return BUFF_OF.get(rid, ["speed", 90])


func buff_left(kind: String) -> float:
	if kind == "speed":
		return eat_buff
	return float(buffs.get(kind, 0.0))


func _apply_buff(kind: String, dur: float) -> void:
	var bfx: String = {"power": "gp_power", "guard": "gp_guard", "speed": "gp_haste", "regen": "gp_heal", "lucky": "gp_sparkle", "xp": "gp_sparkle"}.get(kind, "")
	if bfx != "" and vfx != null:
		vfx.add(bfx, player + Vector2(0.0, -14.0), Color(1, 1, 1, 1), 0.6)
	if kind == "speed":
		eat_buff = maxf(eat_buff, dur)
	else:
		buffs[kind] = maxf(float(buffs.get(kind, 0.0)), dur)


func _buff_tick(delta: float) -> void:
	for k in buffs.keys():
		buffs[k] = maxf(0.0, float(buffs[k]) - delta)
	if float(buffs.get("regen", 0.0)) > 0.0 and hp > 0 and hp < hp_max:
		_regen_t += delta
		if _regen_t >= 5.0:
			_regen_t = 0.0
			hp = mini(hp_max, hp + 1)


func _eat() -> void:
	var best := -1
	var best_v := -1
	# bevorzugt ein Gericht, dessen Effekt gerade nicht aktiv ist
	for pass_i in 2:
		for n in RECIPES.size():
			var id: String = RECIPES[n]["id"]
			var v: int = RECIPES[n]["sell"]
			if pass_i == 0 and buff_left(str(buff_of(id)[0])) > 0.0:
				continue
			if int(dishes[id]) > 0 and v > best_v:
				best_v = v
				best = n
		if best >= 0:
			break
	if best < 0:
		_say("Nichts zu essen - koche am Lagerfeuer (E davor)")
		_play("nope", -6.0)
		return
	var bid: String = RECIPES[best]["id"]
	dishes[bid] = int(dishes[bid]) - 1
	var bf: Array = buff_of(bid)
	_apply_buff(str(bf[0]), float(bf[1]))
	if str(bf[0]) == "regen":
		heal(2)
	_say("%s gegessen: %s, %d s" % [RECIPES[best]["name"], BUFF_NAMES[bf[0]], int(bf[1])])
	_play("harvest", -6.0)


func _update_audio(delta: float) -> void:
	if moving:
		_step_t -= delta
		if _step_t <= 0.0:
			_step_n += 1
			_play("fs_%s_%d" % [_surface(), 1 + _step_n % 2], -9.0, randf_range(0.92, 1.08))
			_burst(player, "step" if running else "walk")
			_step_t = 0.22 if running else 0.32
	else:
		_step_t = 0.0
	_bird_t -= delta
	if _bird_t <= 0.0:
		_play("bird", -14.0, randf_range(0.9, 1.15))
		_bird_t = randf_range(12.0, 30.0)


# ---------------------------------------------------------------- Spieler

## Regentage: Frühling/Herbst jeder 5., Sommer jeder 7. Tag; im Winter schneit es nur leicht.
func meteor_open() -> bool:
	return meteor_day == day and meteor_t > 1.6 and not indoor and not dun and area == "farm"


func meteor_near() -> bool:
	return meteor_open() and player.distance_to(meteor_pos) < 34.0


func _meteor_update(delta: float) -> void:
	meteor_t += delta
	if dun or indoor or area != "farm":
		return
	var dk := day_time / DAY_LENGTH
	if dk > 0.74 and meteor_roll != day:
		meteor_roll = day
		var chance := 0.3
		if not meteor_seen and day >= 3:
			chance = 1.0
		if randf() < chance:
			for tries in 40:
				var tx := randi_range(20, 88)
				var ty := randi_range(22, 56)
				var i := ty * W + tx
				var p := Vector2(tx * T + 8, ty * T + 8)
				if ground[i] == G_GRASS and not solid[i] and tiles[i] == S_GRASS and p.distance_to(player) < 260.0 and p.distance_to(player) > 60.0:
					meteor_pos = p
					meteor_day = day
					meteor_t = 0.0
					meteor_seen = true
					_play("hatch", -6.0, 0.5)
					_say("Ein Meteorit stürzt vom Himmel!")
					break
	if meteor_day == day and meteor_t - delta < 1.6 and meteor_t >= 1.6:
		shake_t = 0.6
		_play("stone", 0.0, 0.5)
		fxe("meteor", meteor_pos)
		flash_light(meteor_pos, 1.5)
		for k in 30:
			_puff(meteor_pos, Color(0.6, 0.5, 0.45, 0.9), Vector2.from_angle(randf() * TAU) * randf_range(30, 110), 0.9, 2.5, 1.0)
		_say("Im Krater leuchtet ein Alien-Portal - E zum Betreten")


func _draw_meteor() -> void:
	if meteor_day != day or dun or indoor or area != "farm":
		return
	if meteor_t < 1.6:
		var k := meteor_t / 1.6
		var start := meteor_pos + Vector2(-260, -320)
		var hp := start.lerp(meteor_pos, k * k)
		for i in 14:
			var tp := start.lerp(meteor_pos, maxf(0.0, k * k - float(i) * 0.012))
			draw_circle(tp, 5.0 - i * 0.3, Color(1.0, 0.6 + i * 0.02, 0.3, 0.6 - i * 0.04))
		draw_circle(hp, 6.0, Color(1.0, 0.95, 0.8))
		return
	# Krater mit glühenden Brocken
	draw_set_transform(meteor_pos, 0.0, Vector2(1.0, 0.5))
	draw_circle(Vector2.ZERO, 22.0, Color(0.18, 0.13, 0.1, 0.95))
	draw_circle(Vector2.ZERO, 17.0, Color(0.08, 0.06, 0.05, 1.0))
	draw_arc(Vector2.ZERO, 22.0, 0.0, TAU, 32, Color(0.45, 0.35, 0.28), 2.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for k in 6:
		var a := float(k) * 1.05 + 0.3
		var rp := meteor_pos + Vector2(cos(a) * 22.0, sin(a) * 11.0)
		var gl := 0.5 + 0.5 * sin(anim_t * 3.0 + k)
		draw_rect(Rect2(rp - Vector2(2, 2), Vector2(4, 3)), Color(0.3, 0.25, 0.22))
		draw_rect(Rect2(rp - Vector2(1, 1), Vector2(2, 1)), Color(0.4, 1.0, 0.6, 0.5 + 0.5 * gl))


func whirl_open() -> bool:
	return whirl_day == day and not indoor and not dun and area == whirl_area


func whirl_near() -> bool:
	return whirl_open() and player.distance_to(whirl_pos) < 44.0


## Gewitter: Regentage im Sommer sind Gewittertage
func is_stormy() -> bool:
	return is_rainy() and season == 1 and not force_rain or OS.get_environment("DEMO_STORM") != ""


var flash := 0.0
var bolt_wait := 4.0
var bolt_pts := PackedVector2Array()


func _update_storm(delta: float) -> void:
	flash = maxf(0.0, flash - delta * 3.5)
	if dun or indoor or area == "stall" or area == "glass" or not is_stormy():
		return
	bolt_wait -= delta
	if bolt_wait <= 0.0:
		bolt_wait = randf_range(7.0, 16.0)
		flash = 1.0
		# Blitz: gezackte Linie vom oberen Bildrand zu einem Punkt am Boden
		var c := cam.get_screen_center_position()
		var tgt := c + Vector2(randf_range(-260, 260), randf_range(-60, 140))
		var top := Vector2(tgt.x + randf_range(-60, 60), c.y - 200.0)
		bolt_pts = PackedVector2Array([top])
		var segs := 9
		for k in range(1, segs + 1):
			var q := float(k) / float(segs)
			bolt_pts.append(top.lerp(tgt, q) + (Vector2(randf_range(-12, 12), 0) if k < segs else Vector2.ZERO))
		get_tree().create_timer(randf_range(0.4, 1.4)).timeout.connect(func() -> void: _play("thunder", -4.0, randf_range(0.85, 1.1)))
		get_tree().create_timer(0.12).timeout.connect(func() -> void: flash = maxf(flash, 0.7))
		_burst(tgt, "dust")
		_ring(tgt, Color(0.85, 0.9, 1.0), 0.4, 3.0, 26.0)


func is_rainy() -> bool:
	if force_rain:
		return true
	if no_rain or season == 3 or is_full_moon():
		return false
	if season == 1:
		return day % 7 == 4
	return day % 5 == 3


func is_full_moon() -> bool:
	return day % 7 == 0


func moon_open() -> bool:
	return is_full_moon() and day_time / DAY_LENGTH > 0.58


func moon_phase() -> int:
	return (day - 1) % 7


func weapon_glow_color() -> Color:
	var w: Dictionary = WEAPONS[weapon]
	if float(w["glow"]) <= 0.0:
		return Color(1.0, 0.85, 0.6)
	return w["col"]


func tool_glow(id: String) -> Color:
	if not tool_lv.has(id):
		return Color(0, 0, 0, 0)
	return TOOL_GLOW[clampi(int(tool_lv[id]) - 1, 0, 2)]


func swing_tip() -> Vector2:
	var w: Dictionary = WEAPONS[weapon]
	var prog := clampf(act_t / 0.45, 0.0, 1.0)
	var u := clampf((prog - 0.2) / 0.6, 0.0, 1.0)
	var base := atan2(face.y, face.x)
	var a1 := base - 1.3 + 2.6 * u
	return player + Vector2(0.0, -10.0) + Vector2.from_angle(a1) * (float(w["reach"]) * 0.75)


func heal(n: int) -> void:
	hp = mini(hp_max, hp + n)
	vfx.add("gp_heal", player + Vector2(0.0, -12.0), Color(1, 1, 1, 1), 0.55)
	_ring(player + Vector2(0.0, -8.0), Color(1.0, 0.5, 0.55, 0.8), 0.5, 3.0, 36.0)


func hurt_player(dmg: int, from: Vector2) -> void:
	if inv_t > 0.0 or hp <= 0:
		return
	if shield_t > 0.0:
		dmg = maxi(1, dmg / 2)
	dmg = hero.reduce(dmg, from)
	if gruft2d and dmg > 1:
		dmg = maxi(1, dmg - gruft_pow / 4)
	if dmg > 0 and float(buffs.get("guard", 0.0)) > 0.0:
		dmg = maxi(1, int(roundf(float(dmg) * 0.7)))
	if dmg <= 0:
		inv_t = 0.35
		fxe("hurt_cold", player)
		return
	hp -= dmg
	hitstop = 0.08
	fxe("hurt", player)
	inv_t = 0.9
	shake_t = 0.3
	_play("nope", -2.0, 0.8)
	var dir := (player - from).normalized()
	for k in 7:
		_puff(player + Vector2(0.0, -10.0), Color(1.0, 0.3, 0.3),
				dir * randf_range(20.0, 60.0) + Vector2(randf_range(-20.0, 20.0), randf_range(-30.0, 0.0)), 0.4, 1.6, -2.0)
	var np := player + dir * 8.0
	if not _blocked(np):
		player = np
	if hp <= 0 and tame.ult("heiler") and tame.phoenix_day != day:
		tame.phoenix_day = day
		hp = hp_max
		_say("Phönix! %s rettet dich vor der Ohnmacht" % tame.label(tame.tamed[tame.active]))
		fxe("phoenix", player)
		_ring(player + Vector2(0, -8), Color(1.0, 0.6, 0.3), 0.8, 4.0, 60.0)
		inv_t = 2.0
		return
	if hp <= 0:
		_faint()


func _faint() -> void:
	if area == "wild":
		var lost2 := mini(coins, maxi(5, coins / 10))
		coins -= lost2
		hp = hp_max
		play_jingle("death")
		wildnis.mobs.clear()
		if wstone.x >= 0:
			teleport_home()
		else:
			area = "farm"
			player = wild_gate_pos() + Vector2(0, -16)
			_apply_cam_limits_to(cam)
		_say("Ohnmächtig! Du erwachst zu Hause (-%d Münzen)" % lost2)
		return
	var lost := mini(coins, maxi(5, coins / 8))
	coins -= lost
	play_jingle("death")
	_say("Ohnmächtig! Du erwachst am %s (-%d Münzen)" % [{"forest": "Waldrand", "sea": "Ufer"}.get(dungeon.mode, "Höhleneingang"), lost])
	hp = hp_max
	_start_trans("cave_out")


func _cycle_weapon(dir: int) -> void:
	if weapons.size() < 2:
		return
	var i := maxi(0, weapons.find(weapon))
	weapon = str(weapons[(i + dir + weapons.size()) % weapons.size()])
	_play("select", -4.0)
	_say(str(WEAPONS[weapon]["name"]))


## Spezialzauber der Waffe (Rechtsklick / F / Controller Y in der Höhle)
func weapon_dmg(wid: String) -> float:
	var m: float = hero.dmg_mult() if hero != null else 1.0
	var gp := 1.0 + 0.1 * float(gruft_pow) if gruft2d else 1.0
	return float(WEAPONS[wid]["dmg"]) * GearScript.plus_mult(int(wlv.get(wid, 0))) * (1.0 + gear.dmg_bonus(wid)) * m * gp


func upgrade_cost(wid: String) -> Dictionary:
	var l: int = int(wlv.get(wid, 0))
	var tier: int = int(WEAPONS[wid].get("tier", 1))
	var out := {"coins": int(40.0 * pow(float(l + 1), 1.55) * (1.0 + 0.25 * float(tier))), "gems": l / 2 + (1 if l >= 5 else 0), "ore": {}}
	if l >= 3:
		var otr := clampi(1 + (l - 3) / 3, 1, 4)
		out["ore"] = {ItemsScript.ore_of_tier(otr, wid.hash()): 1 + l % 3}
	return out


## Kann man sich das Angebot leisten? (Münzen, Holz, Stein, Juwelen, Erze)
func shop_affordable(it: Dictionary) -> bool:
	if coins < int(it["coins"]) or wood < int(it["wood"]) or stone < int(it["stone"]) or int(forage["juwel"]) < int(it.get("gems", 0)):
		return false
	var od: Dictionary = it.get("ore", {})
	for oid in od.keys():
		if int(forage.get(oid, 0)) < int(od[oid]):
			return false
	return true


func ore_text(od: Dictionary) -> String:
	var parts: Array = []
	for oid in od.keys():
		parts.append("%d %s" % [int(od[oid]), ItemsScript.ORES[oid][0]])
	return ", ".join(parts)


## Anzeigename eines Sammelguts (auch Erze und Tropenfrüchte)
func forage_name(id: String) -> String:
	if ItemsScript.ORES.has(id):
		return str(ItemsScript.ORES[id][0])
	if ItemsScript.TROPICS.has(id):
		return str(ItemsScript.TROPICS[id][0])
	if ItemsScript.FISH.has(id):
		return str(ItemsScript.FISH[id][0])
	return str(hud.FORAGE_NAMES.get(id, id.capitalize()))


## Erz finden (Dungeon, Felsbrocken): kommt ins Sammelgut
func add_ore(oid: String, n: int = 1) -> void:
	forage[oid] = int(forage.get(oid, 0)) + n


func drink(k: String) -> void:
	if not dun:
		return
	if int(potions.get(k, 0)) <= 0:
		_say("Kein %s mehr - beim Händler kaufen" % POTIONS[k]["name"])
		_play("nope", -8.0)
		return
	if k == "heil" and hp >= hp_max:
		_say("Du bist schon voll gesund")
		return
	potions[k] = int(potions[k]) - 1
	var col := Color(1.0, 0.35, 0.4)
	match k:
		"heil":
			heal(6)
		"energie":
			mana = hero.mana_max()
			col = Color(0.4, 0.6, 1.0)
		"schutz":
			shield_t = 10.0
			col = Color(0.5, 1.0, 0.45)
	_play("water", -2.0, 1.5)
	_play("powerup", -16.0)
	for n in 14:
		_puff(player + Vector2(randf_range(-6, 6), -4), col, Vector2(randf_range(-10, 10), randf_range(-50, -20)), 0.8, 1.6, -1.5)
	vfx.add("bubbles", player + Vector2(0, -10), col, 0.8)
	_stat_add("traenke", 1)


func cast_special() -> void:
	if not dun:
		return
	if mana < SPELL_COST:
		_say("Zu wenig Energie")
		_play("nope", -10.0)
		return
	mana -= SPELL_COST
	_aim_attack()
	var kind: String = WEAPON_SPELL.get(weapon, "wind")
	var dmg: float = weapon_dmg(weapon) * 1.6 * (1.0 + 0.06 * float(int(hero.stats["mag"])))
	dungeon.cast(kind, player + Vector2(0, -8) + face * 6.0, face, dmg)
	act_anim = "casting"
	act_t = 0.0
	dungeon.hit_done = true
	_play("hatch", -6.0, 1.4)
	_stat_add("zauber", 1)


func _equip_weapon(i: int) -> void:
	if i < 0 or i >= weapons.size():
		return
	if weapon != str(weapons[i]):
		weapon = str(weapons[i])
		_play("select", -4.0)
		var wc: Color = WEAPONS[weapon]["col"]
		for k in 8:
			_puff(player + Vector2(0, -10), wc, Vector2.from_angle(randf() * TAU) * 30.0, 0.4, 1.4, -1.5)


## Zufällige Waffe aus der Liste: seltene fallen seltener
func _pick_weighted(list: Array) -> String:
	var tot := 0.0
	var ws: Array = []
	for w in list:
		var r: int = int(WEAPONS[w].get("rar", int(WEAPONS[w].get("tier", 1))))
		var wt: float = [10.0, 5.0, 2.0, 1.0][clampi(r, 0, 3)]
		ws.append(wt)
		tot += wt
	var x := randf() * tot
	for i in list.size():
		x -= float(ws[i])
		if x < 0.0:
			return str(list[i])
	return str(list[0])


func owned_weapon_count() -> int:
	var n := 0
	for wid in WEAPON_ORDER:
		if _has_weapon(wid):
			n += 1
	return n


func _has_weapon(id: String) -> bool:
	return weapons.has(id) or hero.stored.has(id) or int(vlt.items.get("w:" + id, 0)) > 0


## Beute eines Hüters oder Elite-Gegners der Gruft: Waffe, Rüstung, Gerät oder Schatz
func gruft_loot(fl: int, at: Vector2 = Vector2.ZERO) -> void:
	var rar := ItemsScript.roll_rarity(fl)
	var c := randf()
	if c < 0.38:
		_loot_weapon(rar, fl)
	elif c < 0.68:
		_loot_armor(rar, fl)
	elif c < 0.9:
		_loot_gadget(rar)
	else:
		var gm := 1 + rar
		forage["juwel"] = int(forage["juwel"]) + gm
		coins += 40 * (rar + 1) * maxi(1, fl / 5)
		_say("Schatz gefunden: +%d Juwelen, +%d Münzen" % [gm, 40 * (rar + 1) * maxi(1, fl / 5)])
		_play("buy")


func _loot_weapon(rar: int, fl: int) -> void:
	for r in range(rar, -1, -1):
		var cand: Array = []
		for id in ItemsScript.weapon_ids():
			if int(WEAPONS[id]["rar"]) == r and not _has_weapon(id):
				cand.append(id)
		if not cand.is_empty():
			_award_weapon(str(cand[randi() % cand.size()]))
			return
	# alles da: eine Waffe aufwerten
	var own: Array = []
	for id in ItemsScript.weapon_ids():
		if _has_weapon(id) and int(wlv.get(id, 0)) < WLV_MAX:
			own.append(id)
	if not own.is_empty():
		var wid: String = str(own[randi() % own.size()])
		wlv[wid] = int(wlv.get(wid, 0)) + 1
		_say("%s wurde aufgewertet: +%d!" % [WEAPONS[wid]["name"], int(wlv[wid])])
		fxe("loot_weapon", player)
	else:
		coins += 100 * maxi(1, fl / 5)
		_say("Beute: %d Münzen" % (100 * maxi(1, fl / 5)))


func _loot_armor(rar: int, fl: int) -> void:
	for r in range(rar, -1, -1):
		var cand: Array = []
		for aid in ItemsScript.ARMOR_NEW_ORDER:
			if int(ItemsScript.ARMOR_RAR.get(aid, 0)) == r and not hero.owned.has(aid) and int(vlt.items.get("a:" + aid, 0)) <= 0:
				cand.append(aid)
		if not cand.is_empty():
			var got: String = str(cand[randi() % cand.size()])
			hero.owned.append(got)
			var rc: Color = ItemsScript.RAR_COL[r]
			_say("%s: %s gefunden! (Inventar -> Held)" % [ItemsScript.RAR_NAMES[r], hero.ARMOR[got][1]])
			play_jingle("victory")
			_ring(player + Vector2(0.0, -10.0), rc, 1.0, 4.0, 70.0)
			fxe("armor", player)
			return
	coins += 80 * maxi(1, fl / 5)
	_say("Beute: %d Münzen" % (80 * maxi(1, fl / 5)))


func _loot_gadget(rar: int) -> void:
	var cand: Array = []
	for id in ItemsScript.GADGET_ORDER:
		if int(ItemsScript.GADGETS[id]["rar"]) <= rar:
			cand.append(id)
	if cand.is_empty():
		cand = ItemsScript.GADGET_ORDER
	var id: String = str(cand[randi() % cand.size()])
	var gd: Dictionary = ItemsScript.GADGETS[id]
	var stored_lv: int = int(vlt.items.get("g:" + id, 0))
	var lv: int = gad_lv(id) if gad_lv(id) > 0 else stored_lv
	if lv >= ItemsScript.GADGET_MAX:
		coins += 150
		_say("%s ist schon auf Stufe %d - dafür 150 Münzen" % [gd["name"], lv])
		return
	if stored_lv > 0:
		vlt.items["g:" + id] = stored_lv + 1
	else:
		gadgets[id] = lv + 1
	var rc: Color = ItemsScript.RAR_COL[int(gd["rar"])]
	_say("Arbeitsgerät: %s%s! %s" % [gd["name"], (" Stufe %d" % (lv + 1)) if lv > 0 else " gefunden", gd["desc"]])
	play_jingle("victory")
	_ring(player + Vector2(0.0, -10.0), rc, 1.0, 4.0, 70.0)
	fxe("loot_gadget", player)


func _award_weapon(wid: String) -> void:
	play_jingle("victory")
	if weapons.size() >= hero.MAX_ACTIVE:
		hero.stored.append(wid)
	else:
		weapons.append(wid)
		weapon = wid
	var w: Dictionary = WEAPONS[wid]
	var col: Color = w["col"]
	var rr: int = int(w.get("rar", int(w.get("tier", 1))))
	banner = {"text": "%s: neue Waffe!" % str(ItemsScript.RAR_NAMES[clampi(rr, 0, 3)]), "name": str(w["name"]), "desc": str(w["desc"]), "icon": int(w["icon"]),
			"t": 0.0, "col": col}
	_play("hatch", -2.0)
	_play("buy")
	shake_t = 0.3
	for k in 26:
		_puff(player + Vector2(0.0, -14.0), col, Vector2.from_angle(randf() * TAU) * randf_range(30.0, 90.0), 0.9, 2.0, -2.0)
	_ring(player + Vector2(0.0, -10.0), col, 1.0, 4.0, 80.0)
	fxe("loot_weapon", player)


func flash_light(p: Vector2, strength: float = 1.0) -> void:
	flashes.append([p, Time.get_ticks_msec() / 1000.0, strength])


# Lichtsäule von oben (Holy VFX) plus kurzer Lichtblitz
func _holy(p: Vector2) -> void:
	flash_light(p + Vector2(0, -14), 1.0)


## Effekt-Tabelle: jede Aktion hat genau EINEN eigenen Effekt (kein Effekt doppelt).
## Ereignis -> [Effekt, Größe in Pixeln, Höhe über dem Punkt, Licht-Blitz]
const FX_EV := {
	# Hof
	"hoe": ["fx_till", 22, -2, false], "plant": ["fx_sprout", 22, -6, false], "water": ["fx_water", 26, -4, false],
	"fertilize": ["gp_bubbles", 26, -8, false], "harvest": ["gp_sparkle", 26, -8, false], "harvest_silver": ["ring", 26, -8, false],
	"harvest_gold": ["gp_crown", 22, -16, true], "giant_hit": ["fx_toon", 30, -18, false], "giant": ["fx_giant", 64, -24, true],
	"chop": ["hit", 22, -10, false], "stone_hit": ["fx_imp3", 24, -8, false], "tree_fall": ["fx_dust", 52, -12, false],
	"stone_break": ["fx_rocks", 36, -4, false], "place": ["gp_smoke", 26, -6, false], "build_done": ["fx_charge", 56, -20, true],
	"fruit": ["fx_juice", 20, -6, false], "bee_sting": ["fx_spoison", 26, -14, false], "honey": ["fx_honey", 26, -10, false],
	"greenhouse": ["fx_bulb", 34, -30, true], "machine": ["fx_machine", 40, -16, true], "machine_use": ["fx_boom1", 28, -14, false],
	# Tiere
	"pet_love": ["gp_heart", 34, -14, false], "pet_care": ["fx_music2", 26, -14, false], "pet_animal": ["fx_music", 26, -14, false],
	"tame_pet": ["fx_confuse", 24, -14, false], "adopt": ["constellation", 48, -14, true], "eggs": ["fx_simp6", 20, -4, false],
	"milk": ["fx_milk", 22, -10, false], "feed": ["fx_imp2", 30, -6, false], "companion": ["snow", 40, -14, false],
	"tamed": ["fx_absorb", 40, -16, true], "fusion": ["fx_sboom3", 48, -18, true], "hatch": ["fx_fw2", 40, -14, true],
	# Belohnungen und Einkauf
	"quest": ["fx_check", 28, -30, true], "story": ["anima", 40, -18, true], "board": ["fx_thumbs", 30, -22, false],
	"sell": ["gp_coins", 34, -16, false], "fest": ["gp_firework", 52, -30, true], "achievement": ["fx_medal", 30, -34, true],
	"album_new": ["fx_alert", 22, -34, false], "album_reward": ["fx_rankS", 28, -34, true], "gift": ["fx_fw6", 26, -18, false],
	"upgrade": ["fx_magicup", 30, -30, true], "boots": ["fx_fw7", 34, -6, false], "buy": ["spark", 26, -14, false],
	"armor": ["fx_defup", 30, -30, true], "loot_weapon": ["fx_attackup", 32, -30, true], "loot_gadget": ["fx_zap1", 40, -14, true],
	"chest": ["fx_simp4", 40, -12, true], "guard_loot": ["fx_simp1", 44, -14, true], "wings": ["fx_wind", 40, -16, true],
	"horse": ["fx_fw5", 40, -10, false], "level_up": ["gp_levelup", 0, -34, true], "class_pick": ["fx_tornado", 60, -16, true], "skill_up": ["fx_buffup", 40, -18, true], "card": ["fx_mcircle", 40, -6, true], "card_up": ["fx_gemup", 34, -18, true], "dodge": ["fx_blink", 40, -8, false], "daily": ["burst", 40, -24, true],
	# Reisen und Orte
	"enter_cave": ["fx_warp", 44, -12, true], "lift": ["fx_warp2", 44, -12, true], "coop_jump": ["fx_warp3", 44, -12, true],
	"teleport": ["fx_fportal", 44, -12, true], "portal_make": ["portal", 56, -14, true], "portal_open": ["vortex", 64, -14, true],
	"floor_clear": ["fx_zap3", 48, -14, true], "gruft_done": ["nebula", 64, -20, true], "fish_cast": ["fx_splash", 22, -4, false],
	"fish_bite": ["fx_wave", 28, -4, false], "fish_catch": ["fx_geyser", 40, -14, false], "ice_crystal": ["fx_fw1", 26, -8, false],
	"campfire": ["fx_flame", 26, -10, false], "meteor": ["fx_fboom", 64, -10, true],
	# Kampf
	"hit_crit": ["gp_crit", 0, 0, false], "kill": ["fx_sboom1", 34, -12, false], "boss_kill": ["fx_epic2", 96, -18, true],
	"boss_intro": ["fx_skull", 48, -24, false], "prop_break": ["gp_kill", 30, -6, false], "hurt": ["fx_imp1", 26, -10, false],
	"hurt_cold": ["gp_frostaura", 30, -12, false], "phoenix": ["fx_flame2", 0, 0, true], "hit_phys": ["gp_phys", 0, -10, false],
}


## Effekt zu einer Aktion abspielen (Größe aus der Tabelle, sc vergrößert/verkleinert)
func fxe(ev: String, p: Vector2, sc: float = 1.0, col: Color = Color(1, 1, 1, 1)) -> void:
	if vfx == null or not FX_EV.has(ev):
		return
	var d: Array = FX_EV[ev]
	var kind: String = d[0]
	var vd: Dictionary = vfx.DEFS[kind]
	var cs: float = float(vd.get("cs", 100))
	var size: float = float(d[1])
	var k := sc if size <= 0.0 else size / cs * sc
	if size <= 0.0:
		k = sc * (0.6 if cs >= 100 else 1.0)
	vfx.add(kind, p + Vector2(0.0, float(d[2]) * sc), col, k)
	if bool(d[3]):
		flash_light(p + Vector2(0, -14), 0.8)


## Belohnung aus Truhen und Fundstellen (tier 0 = Boden, 1 = Truhe, 2 = Mondtruhe).
func roll_treasure(tier: int, pos: Vector2, deep: bool) -> void:
	var unowned: Array = []
	var max_tier := tier + (1 if deep else 0)
	for w in WEAPON_ORDER:
		var wt: int = int(WEAPONS[w].get("tier", 1))
		if not _has_weapon(w) and wt <= max_tier:
			unowned.append(w)
	_ring(pos + Vector2(0.0, -6.0), Color(1.0, 0.9, 0.5, 0.9), 0.7, 3.0, 50.0)
	fxe("chest", pos)
	for k in 10:
		_puff(pos + Vector2(0.0, -6.0), Color(1.0, 0.9, 0.5), Vector2.from_angle(randf() * TAU) * randf_range(20.0, 60.0), 0.7, 1.6, -2.0)
	# Waffen sind selten: kleine Grundchance, die mit jeder leeren Truhe etwas steigt,
	# und höchstens eine neue Waffe pro Höhlenbesuch
	var wchance := 0.0   # Waffen fallen nur aus der Truhe eines Endbosses (20 %)
	if dun and tier >= 2 and randf() < 0.15:
		find_fantasy_egg()
	if dun and randf() < 0.08 + 0.03 * float(tier):
		_loot_gadget(ItemsScript.roll_rarity(tier * 25))
		return
	if dun and dungeon.weapon_found:
		wchance = 0.0
	if tier >= 3:
		# Schatz der Ebene 10, 20, ...: sicher eine neue Waffe (auch seltene), sonst viel Gold
		unowned.clear()
		for w2 in WEAPON_ORDER:
			if not _has_weapon(w2):
				unowned.append(w2)
		wchance = 0.2
		coins += 50 * dungeon.depth
		_say("Schatz der Tiefe: +%d Münzen" % (50 * dungeon.depth))
	if not unowned.is_empty() and randf() < wchance:
		chests_no_weapon = 0
		if dun:
			dungeon.weapon_found = true
		_award_weapon(_pick_weighted(unowned))
		return
	chests_no_weapon += 1
	if dun and randf() < 0.12 + 0.04 * tier:
		var ac: Array = []
		var lim := 4 + tier * 4 + (4 if deep else 0)
		for ai in mini(lim, hero.ARMOR_ORDER.size()):
			var aid: String = hero.ARMOR_ORDER[ai]
			if not hero.owned.has(aid):
				ac.append(aid)
		if not ac.is_empty():
			var got: String = ac[randi() % ac.size()]
			hero.owned.append(got)
			_say("Rüstung gefunden: %s! (Inventar -> Held)" % hero.ARMOR[got][1])
			play_jingle("victory")
			return
	if dun and randf() < 0.3:
		var pk3: String = POTION_ORDER[randi() % 3]
		potions[pk3] = int(potions[pk3]) + 1
		_say("%s gefunden!" % POTIONS[pk3]["name"])
		_play("buy")
		return
	var r := randf()
	if r < 0.4:
		var rk: Array = ["blumenkohl", "gruenkohl", "pastinake", "weizen"]
		var key: String = rk[randi() % rk.size()]
		var n := randi_range(2, 4) + tier
		seeds[key] = int(seeds[key]) + n
		_say("Seltene Samen: %d x %s!" % [n, CROPS[key]["name"]])
		_play("harvest")
	elif r < 0.72:
		var gn := randi_range(1, 2 + tier)
		forage["juwel"] = int(forage["juwel"]) + gn
		_say("%d Juwel%s gefunden!" % [gn, "en" if gn > 1 else ""])
		_play("buy")
	else:
		var c := randi_range(25, 70) * (1 + tier)
		coins += c
		_say("%d Münzen gefunden!" % c)
		_play("buy")


func _gen_dig_spots() -> void:
	dig_spots.clear()
	var tries := 0
	while dig_spots.size() < 6 and tries < 600:
		tries += 1
		var tx := randi_range(2, 94) if dig_spots.size() < 4 else randi_range(100, 146)
		var ty := randi_range(2, FH - 3 if tx < 96 else H - 8)
		var i := ty * W + tx
		if ground[i] == G_GRASS and not solid[i] and tiles[i] == S_GRASS and _decor_at(tx, ty) < 0 \
				and not town.fence.has(Vector2i(tx, ty)) and not town.reserved(tx, ty):
			dig_spots[i] = true


func _enter_dungeon(sd: int = 0, forest: bool = false, sea: bool = false, space: bool = false, biome: String = "wood") -> void:
	if riding:
		_dismount()
	outdoor_pos = player
	ret_dun_sub = 1
	if forest and biome == "wood" and not gruft2d:
		_stat_add("besuch_forest", 1)
	var sd2: int = sd if sd != 0 else randi()
	dungeon.root_seed = sd2
	dungeon.wild_lvl = 0
	if sd == 0 and coop_dun_tag == "":
		coop_dun_tag = "x"
	dungeon.gen(sd2, forest, sea, 1, space, biome)
	area = "dungeon"
	dun = true
	if not forest:
		play_jingle("strange")
	hp = hp_max
	inv_t = 0.0
	act_anim = ""
	if not weapons.has(weapon):
		weapon = "rost"
	player = dungeon.spawn + Vector2(0.0, 22.0)
	fxe("enter_cave", player)
	face = Vector2(0.0, -1.0)
	parts.clear()
	# Kamera bleibt über der Karte (kein schwarzer Rand jenseits des Gebiets)
	cam.limit_left = int(dungeon.ORIGIN.x)
	cam.limit_top = int(dungeon.ORIGIN.y)
	cam.limit_right = int(dungeon.ORIGIN.x) + dungeon.DW * dungeon.T
	cam.limit_bottom = int(dungeon.ORIGIN.y) + dungeon.DH * dungeon.T
	cam.position = player
	cam.reset_smoothing()
	if space:
		_say("Alien-Raumstation - Vorsicht vor Laserschüssen!")
		_stat_add("weltraum", 1)
	elif sea:
		_say("Versunkene Tiefe - Perlen in Muscheln, Schätze in Truhen. Vorsicht vor Minen!")
	elif forest and biome == "shore":
		_say("Seeufer - Sand, Teiche und Schilf. Sammle Beeren, aber Vorsicht vor Schleimen!")
	elif forest and biome == "graveyard":
		_say("Friedhof - Nebel, Grabsteine und unruhige Seelen. Sei auf der Hut!")
	elif forest and biome == "desert":
		_say("Wüste - glühender Sand, Kakteen und Schlangen. Bleib in Bewegung!")
	elif forest:
		_say("Wildwald - sammle Holz, Beeren und Pilze, aber Vorsicht vor Wölfen!")
	else:
		_say("Mondhöhle: %s" % dungeon.theme_name())
	if dungeon.mode != "cave":
		_area_banner()


## Nächste Ebene der Tiefen-Höhle
func _area_banner() -> void:
	banner = {"text": ("Ebene %d von %d" if gruft2d else "Untergebiet %d von %d") % [dungeon.sub, dungeon.last_sub()], "name": dungeon.area_name(),
			"desc": ("Hüter wartet!" if gruft2d else "Endboss wartet!") if dungeon.is_final() else "Finde die Treppe", "icon": int(WEAPONS[weapon]["icon"]),
			"t": 0.0, "col": Color(0.8, 0.55, 1.0), "depth": dungeon.sub}


## Genug Gegner besiegt: Kamera fährt zum Portal, das sich öffnet
func portal_reveal(pos: Vector2) -> void:
	_stat_add("portale", 1)
	banner = {}
	pcam = {"t": 0.0, "from": player, "to": pos, "burst": false}
	cam.position_smoothing_enabled = false
	hitstop = 0.0
	_play("powerup", -4.0, 0.8)


func _pcam_update(delta: float) -> void:
	pcam["t"] = float(pcam["t"]) + delta
	anim_t += delta
	var pt: float = pcam["t"]
	var a: Vector2 = pcam["from"]
	var b: Vector2 = pcam["to"]
	var cp := b
	if pt < 1.4:
		cp = a.lerp(b, smoothstep(0.0, 1.0, pt / 1.4))
	elif pt > 3.3:
		cp = b.lerp(player, smoothstep(0.0, 1.0, (pt - 3.3) / 1.3))
	if pt >= 1.4 and not bool(pcam["burst"]):
		pcam["burst"] = true
		fxe("portal_open", b)
		_ring(b, Color(0.8, 0.5, 1.0, 0.9), 0.8, 4.0, 80.0)
		_play("hatch", -2.0, 0.8)
		shake_t = 0.4
	cam.position = cp.round()
	_update_fx(delta)
	shake_t = maxf(0.0, shake_t - delta)
	cam.offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)).round() * (shake_t * 6.0) if shake_t > 0.0 else Vector2.ZERO
	if pt >= 4.6:
		_pcam_end()
	queue_redraw()
	hud.queue_redraw()


func _pcam_end() -> void:
	pcam = {}
	cam.position = player
	cam.position_smoothing_enabled = true
	cam.reset_smoothing()
	cam.offset = Vector2.ZERO
	_say("Das Portal ist geöffnet!")


## Auftritt eines Endbosses: Name und Titel groß einblenden
func _boss_banner(bname: String, title: String) -> void:
	banner = {"text": title, "name": bname, "desc": ("Endboss der Gruft" if dungeon.sub >= 100 else "Hüter %d von 19" % (dungeon.sub / 5)) if gruft2d else "Endboss", "icon": int(WEAPONS[weapon]["icon"]),
			"t": 0.0, "col": Color(1.0, 0.36, 0.3), "boss": true}
	_play("boom", -12.0, 0.7)
	if dun:
		fxe("boss_intro", player)


## Nächstes Untergebiet einer Welt (Wald, Seeufer, Wüste, Friedhof, Tiefe, Raumstation)
func _next_sub() -> void:
	var m: String = dungeon.mode
	var nb: String = dungeon.gruft_biome(dungeon.sub + 1) if gruft2d else dungeon.biome
	dungeon.gen(dungeon.level_seed(dungeon.sub + 1), m == "forest", m == "sea", 1, m == "space", nb, dungeon.sub + 1)
	hp = mini(hp_max, hp + 4)
	inv_t = 0.0
	act_anim = ""
	player = dungeon.spawn + Vector2(0.0, 22.0)
	face = Vector2(0.0, -1.0)
	parts.clear()
	cam.position = player
	cam.reset_smoothing()
	play_jingle("strange")
	_area_banner()
	_save_game()


func _go_floor(d: int) -> void:
	d = clampi(d, 1, dungeon.MAX_DEPTH)
	dungeon.gen(dungeon.level_seed(d), false, false, d)
	hp = mini(hp_max, hp + 4)
	inv_t = 0.0
	act_anim = ""
	player = dungeon.spawn + Vector2(0.0, 22.0)
	face = Vector2(0.0, -1.0)
	parts.clear()
	cam.position = player
	cam.reset_smoothing()
	play_jingle("strange")
	var first := d > deep_max and not cave_from_wild
	if first:
		deep_max = d
	var sub := "Gegner werden stärker"
	if d % 10 == 0:
		sub = "Großer Hüter: Herz und Schatz!"
	elif d % 5 == 0:
		sub = "Kontrollpunkt erreicht" if d > deep_cp else "Kontrollpunkt"
	banner = {"text": "Ebene %d von %d" % [d, dungeon.MAX_DEPTH], "name": dungeon.area_name(), "desc": sub, "icon": int(WEAPONS[weapon]["icon"]),
			"t": 0.0, "col": Color(0.8, 0.55, 1.0), "depth": d}
	if d % 5 == 0 and d > deep_cp and not cave_from_wild:
		deep_cp = d
		coins += d * 10
		_say("Kontrollpunkt Ebene %d! +%d Münzen - ab jetzt startest du hier per Goldportal" % [d, d * 10])
		fxe("lift", player)
	_check_achievements()
	_save_game()


## Jeder Hüter der Gruft lässt eine Trophäe fallen: mehr Schaden, ab und zu weniger erlittener Schaden
func gruft_boss_drop(bname: String) -> void:
	gruft_pow += 1
	potions["heil"] = mini(int(potions["heil"]) + 1, 9)
	hp = mini(hp_max, hp + 6)
	_float_text("Trophäe: Kraft +10 %")
	_say("%s lässt eine Trophäe fallen! Kraft %d: +%d %% Schaden%s" % [bname, gruft_pow, gruft_pow * 10, ", weniger erlittener Schaden" if gruft_pow % 4 == 0 else ""])
	fxe("guard_loot", player)
	gruft_loot(dungeon.sub)
	if randf() < 0.25:
		find_fantasy_egg()


## Wird aufgerufen, wenn der Hüter einer Ebene fällt
func floor_cleared(d: int) -> void:
	coins += 15 * d
	_float_text("+%d Münzen" % (15 * d))
	if d % 10 == 0:
		if hp_max < 30:
			hp_max += 2
			hp = hp_max
			_say("Herzcontainer! Du hast jetzt %d Herzen" % (hp_max / 2))
		fxe("floor_clear", player)
	_check_achievements()


func _float_text(t: String) -> void:
	if hud.has_method("floater"):
		hud.floater(player + Vector2(0, -18), t, Color(1.0, 0.9, 0.4))


# ---------------------------------------------------------------- Erfolge
## [id, Name, Beschreibung, Statistik, Ziel, Belohnung]
const ACHIEVEMENTS := [
	["saat1", "Grüner Daumen", "Säe 25 Samen", "gesaet", 25, 30],
	["ernte1", "Erste Ernte", "Ernte 10 Feldfrüchte", "ernte", 10, 25],
	["ernte2", "Fleißiger Bauer", "Ernte 100 Feldfrüchte", "ernte", 100, 100],
	["ernte3", "Ernte-Meister", "Ernte 500 Feldfrüchte", "ernte", 500, 300],
	["riesen1", "Riesenernte", "Lass ein Riesengemüse wachsen", "riesen", 1, 150],
	["holz", "Holzfäller", "Fälle 25 Bäume", "baeume", 25, 60],
	["stein", "Steinbrecher", "Zerschlage 25 Steine", "steine", 25, 60],
	["angel1", "Petri Heil", "Fange deinen ersten Fisch", "gefangen", 1, 20],
	["angel2", "Anglerkönig", "Fange 25 Fische", "gefangen", 25, 120],
	["koch", "Sternekoch", "Koche 10 Gerichte", "gekocht", 10, 80],
	["auftrag1", "Hilfsbereit", "Erfülle 5 Aufträge in der Stadt", "auftraege", 5, 80],
	["auftrag2", "Held von Sonnental", "Erfülle 15 Aufträge", "auftraege", 15, 250],
	["bau1", "Baumeister", "Baue dein erstes Gebäude", "gebaut", 1, 50],
	["bau2", "Gutsherr", "Baue alle 4 Gebäude", "gebaut", 4, 300],
	["gruft1", "Gruftbezwinger", "Bezwinge die Uralte Gruft", "gruft", 1, 300],
	["gruft5", "Gruftjäger", "Bezwinge die Uralte Gruft 5 Mal", "gruft", 5, 1000],
	["tier1", "Tierfreund", "Zähme deinen ersten Streuner", "gezaehmt", 1, 100],
	["tier4", "Rudelführer", "Zähme 4 Streuner", "gezaehmt", 4, 500],
	["werk1", "Industrie", "Baue eine Maschine im Werkhof", "maschinen", 1, 80],
	["werk3", "Fabrikchef", "Baue alle 3 Maschinen im Werkhof", "maschinen", 3, 400],
	["veredler", "Veredler", "Verarbeite 40 Waren im Werkhof", "verarbeitet", 40, 500],
	["werkzeug", "Gut gerüstet", "Verbessere 3 Werkzeuge", "upgrades", 3, 80],
	["moebel", "Gemütlich", "Kaufe 5 Möbel bei Tom", "furniture", 5, 60],
	["freund", "Bester Freund", "Bringe ein Haustier auf 5 Herzen", "bestfriend", 1, 200],
	["schmied", "Meisterschmied", "Werte Waffen 10 Mal beim Schmied auf", "schmied", 10, 150],
	["weltraum", "Raumfahrer", "Betritt die Alien-Raumstation", "weltraum", 1, 100],
	["tiere", "Tierfreund", "Habe 8 Haustiere", "@pets", 8, 120],
	["pferd", "Hoch zu Ross", "Kaufe ein Reitpferd", "@horse", 1, 50],
	["zauber", "Zauberlehrer", "Wirke 50 Spezialzauber", "zauber", 50, 100],
	["kills1", "Monsterjäger", "Besiege 50 Gegner", "kills", 50, 80],
	["kills2", "Legende der Höhle", "Besiege 500 Gegner", "kills", 500, 400],
	["boss1", "Hüterbezwinger", "Besiege deinen ersten Hüter", "bosse", 1, 60],
	["boss2", "Hüterjäger", "Besiege 10 Hüter", "bosse", 10, 250],
	["elite", "Goldene Gefahr", "Besiege 10 Elite-Gegner", "elite", 10, 150],
	["mimic", "Nicht reingefallen", "Besiege einen Mimic", "mimics", 1, 60],
	["tief5", "Abstieg", "Erreiche Ebene 5", "@depth", 5, 100],
	["tief10", "Tiefgang", "Erreiche Ebene 10", "@depth", 10, 200],
	["tief25", "Höhlenläufer", "Erreiche Ebene 25", "@depth", 25, 500],
	["tief50", "Herz des Berges", "Erreiche Ebene 50", "@depth", 50, 1000],
	["tief100", "Bis auf den Grund", "Erreiche Ebene 100", "@depth", 100, 5000],
	["waffen1", "Sammler", "Besitze 5 Waffen", "@weapons", 5, 100],
	["waffen2", "Waffenkammer", "Besitze 20 Waffen", "@weapons", 20, 800],
	["waffen3", "Waffenmeister", "Besitze alle 46 Waffen", "@weapons", 46, 3000],
	["legende", "Legendär", "Finde eine legendäre Waffe", "@legend", 1, 800],
	["fische5", "Fischkundig", "Fange 5 verschiedene Fischarten", "@fish", 5, 200],
	["fische10", "Meisterangler", "Vervollständige das Fisch-Album (10 Arten)", "@fish", 10, 1000],
	["pilze10", "Pilzkenner", "Finde 10 Pilzarten fürs Album", "@shrooms", 10, 200],
	["pilze30", "Pilzkönig", "Vervollständige das Pilzalbum (30 Arten)", "@shrooms", 30, 2000],
	["geraet1", "Tüftler", "Finde 3 verschiedene Arbeitsgeräte", "@gadgets", 3, 300],
	["geraet2", "Vollautomatik", "Bringe ein Arbeitsgerät auf Stufe 5", "@gadmax", 5, 1000],
	["reich", "Reich!", "Besitze 2000 Münzen auf einmal", "@coins", 2000, 0],
	["mon10", "Monsterforscher", "Trage 10 Monster ins Monsterbuch ein", "@bestiary", 10, 100],
	["mon25", "Monster-Experte", "Trage 25 Monster ins Monsterbuch ein", "@bestiary", 25, 300],
	["monall", "Bestiarium komplett", "Fülle das ganze Monsterbuch", "@bestiaryall", 1, 2000],
	["bw1", "Wurzelblick gefällt", "Besiege Grimmast im Wildwald", "boss_wood", 1, 200],
	["bw2", "Schlund bezwungen", "Besiege Gezeitenschlund Gorgul am Seeufer", "boss_shore", 1, 200],
	["bw3", "Teufel der Wüste", "Besiege Sandteufel Azkar in der Wüste", "boss_desert", 1, 250],
	["bw4", "Nekromant gebannt", "Besiege Nekromant Morvain auf dem Friedhof", "boss_graveyard", 1, 300],
	["welt4", "Herr der Welten", "Besiege alle 4 Endbosse der Gebiete", "@weltbosse", 4, 1000],
	["portal10", "Torwächter", "Öffne 10 Portale durch Sieg über Gegner", "portale", 10, 150],
	["wild1", "Ins Unbekannte", "Wandere 50 Felder weit in die Wildnis", "@wildfar", 50, 60],
	["wild2", "Fernwanderer", "Wandere 150 Felder weit in die Wildnis", "@wildfar", 150, 250],
	["wildbio", "Gebietsforscher", "Entdecke alle 3 seltenen Gebiete (Schnee, Herbst, Pilzwald)", "@wildbio", 3, 400],
	["feuer3", "Lagerfeuer-Romantik", "Entzünde 3 Lagerfeuer in der Wildnis", "lagerfeuer", 3, 80],
	["jagd10", "Jäger und Sammler", "Erlege 10 Wildtiere", "jagd", 10, 60],
	["nest3", "Nestbrecher", "Besiege 3 Bosse in ihren Nestern", "wildbosse", 3, 300],
	["plus10", "Leuchtende Klinge", "Werte etwas auf +10 auf", "@plus", 10, 400],
	["plus15", "Meisterschmied", "Werte etwas auf +15 auf", "@plus", 15, 1500],
	["plus20", "Legende der Schmiede", "Werte etwas auf +20 auf", "@plus", 20, 5000],
	["fluegel", "Abgehoben", "Besitze 3 Paar Flügel", "@wings", 3, 300],
	["drachen", "Drachenhüter", "Besitze 4 Beute-Drachen", "@dragons", 4, 600],
	["block50", "Wildnis-Baumeister", "Setze 50 Bausteine in der Wildnis", "bloecke", 50, 150],
	["laub10", "Laubwühler", "Durchwühle 10 Laubhaufen im Herbstwald", "laub", 10, 80],
]


func ach_value(stat: String) -> int:
	match stat:
		"@quest":
			return quest_i
		"@plus":
			var bp: int = gear.best_plus
			for wk in wlv.keys():
				bp = maxi(bp, int(wlv[wk]))
			return bp
		"@wings":
			return gear.wings_owned.size()
		"@dragons":
			return gear.pets_owned.size()
		"@pets":
			return pets.size()
		"@horse":
			return 1 if has_horse else 0
		"@depth":
			return deep_max
		"@weapons":
			return owned_weapon_count()
		"@shrooms":
			return shrooms.size()
		"@fish":
			return fish_log.size()
		"@legend":
			var nl := 0
			for wid in ItemsScript.weapon_ids():
				if int(WEAPONS[wid]["rar"]) == 3 and _has_weapon(wid):
					nl += 1
			return nl
		"@gadgets":
			var ng := 0
			for gid in ItemsScript.GADGET_ORDER:
				if gad_lv(gid) > 0:
					ng += 1
			return ng
		"@gadmax":
			var mx := 0
			for gid in ItemsScript.GADGET_ORDER:
				mx = maxi(mx, gad_lv(gid))
			return mx
		"@coins":
			return coins
		"@wildfar":
			return wildnis.far_tiles
		"@wildbio":
			return wildnis.found_bio.size()
		"@bestiary":
			return int(monster_progress()[0])
		"@bestiaryall":
			var mpg: Array = monster_progress()
			return 1 if int(mpg[0]) >= int(mpg[1]) else 0
		"@weltbosse":
			var wb := 0
			for wk in ["wood", "shore", "desert", "graveyard"]:
				if boss_kills(wk) > 0:
					wb += 1
			return wb
	return int(stats.get(stat, 0))


func _check_achievements() -> void:
	for a in ACHIEVEMENTS:
		var id: String = a[0]
		if ach_done.has(id):
			continue
		if ach_value(str(a[3])) >= int(a[4]):
			ach_done.append(id)
			coins += int(a[5])
			ach_pop.append({"id": id, "name": a[1], "desc": a[2], "reward": int(a[5]), "t": 0.0})
			fxe("achievement", player)
			play_jingle("complete")


func _leave_dungeon() -> void:
	coop_dun_tag = ""
	var gold: int = dungeon.run_coins
	var gems: int = dungeon.run_gems
	banner = {}
	dun = false
	area = "farm"
	player = town.CAVE_POS + Vector2(0.0, 20.0)
	if dungeon.mode == "forest" and (dungeon.biome != "wood" or gruft2d) and ret_area != "":
		area = ret_area
		player = ret_pos
		ret_area = ""
	elif dungeon.mode == "forest":
		player = town.FOREST_POS + Vector2(26.0, 14.0)
	elif dungeon.mode == "sea":
		player = outdoor_pos
		area = whirl_area
		whirl_day = -1
	elif dungeon.mode == "space":
		player = outdoor_pos + Vector2(0, 24)
		meteor_day = -1
	if cave_from_wild:
		cave_from_wild = false
		dungeon.force_foes = []
		dungeon.force_theme = -1
		dungeon.loot_mult = 1.0
		area = "wild"
		player = cave_ret
	var gruft_won := false
	if gruft2d:
		gruft2d = false
		gruft_won = dungeon.sub >= dungeon.last_sub() and dungeon.descend_end
		gruft_deep = maxi(gruft_deep, dungeon.sub)
		if not gruft_won:
			_say("Gruft verlassen auf Ebene %d (Rekord: Ebene %d)" % [dungeon.sub, gruft_deep])
		ret_area = ""
		if gruft_from_town:
			area = "town"
			player = town.CELLAR_POS + Vector2(0, 26)
		else:
			area = "farm"
			player = GRUFT_POS + Vector2(0, 22)
	call_deferred("_unstick")
	face = Vector2(0.0, 1.0)
	act_anim = ""
	parts.clear()
	_apply_cam_limits_to(cam)
	cam.position = player
	cam.reset_smoothing()
	var txt := "Zurück in Sonnental" if area == "town" else ("Zurück in der Wildnis" if area == "wild" else "Zurück am Hof")
	if gold > 0 or gems > 0:
		txt += " - Beute: %d Münzen, %d Juwelen" % [gold, gems]
	_say(txt)
	if gruft_won:
		_gruft_win_rewards()
	_save_game()


func _update_dungeon(delta: float) -> void:
	_hold_attack()
	mana = minf(hero.mana_max(), mana + delta * (0.0 if hero.blocking else 9.0))
	shield_t = maxf(0.0, shield_t - delta)
	dungeon.update(delta)
	_update_fx(delta)
	inv_t = maxf(0.0, inv_t - delta)
	eat_buff = maxf(0.0, eat_buff - delta)
	_buff_tick(delta)
	if moving:
		_step_t -= delta
		if _step_t <= 0.0:
			_step_n += 1
			_play("fs_%s_%d" % [_surface(), 1 + _step_n % 2], -9.0, randf_range(0.92, 1.08))
			_step_t = 0.22 if running else 0.32
	else:
		_step_t = 0.0
	# Leuchten der Waffe: Funken an der Klinge
	var wd: Dictionary = WEAPONS[weapon]
	var gl: float = wd["glow"]
	if gl > 0.0:
		_aura_t -= delta
		if _aura_t <= 0.0:
			_aura_t = 0.16 / gl
			var wc: Color = wd["col"]
			_puff(player + Vector2((-9.0 if face_left else 9.0) + randf_range(-4.0, 4.0), -14.0 + randf_range(-6.0, 6.0)), wc,
					Vector2(randf_range(-8.0, 8.0), randf_range(-20.0, -8.0)), 0.7, 1.4, -1.5)
		if act_anim == "attack" and act_t > 0.1 and act_t < 0.36:
			var tip := swing_tip()
			var wc2: Color = wd["col"]
			for k in 2:
				_puff(tip + Vector2(randf_range(-3.0, 3.0), randf_range(-3.0, 3.0)), wc2,
						Vector2(randf_range(-20.0, 20.0), randf_range(-20.0, 20.0)), 0.45, 1.8, -2.5)
	if message_time > 0.0:
		message_time -= delta
		if message_time <= 0.0:
			message = ""
	cam.position = player
	shake_t = maxf(0.0, shake_t - delta)
	cam.offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)).round() * (shake_t * 6.0) if shake_t > 0.0 else Vector2.ZERO
	queue_redraw()
	hud.queue_redraw()


func _update_player(delta: float) -> void:
	player_anim_t += delta
	dodge_cd = maxf(0.0, dodge_cd - delta)
	_auto_bar()
	_jump_update(delta)
	idle_t = 0.0 if (moving or act_anim != "" or jump_t > 0.0) else idle_t + delta
	if not dun and not indoor and selected < TOOLS.size():
		var tgc: Color = tool_glow(str(TOOLS[selected]["id"]))
		if tgc.a > 0.0 and (act_anim != "" or int(tool_lv[TOOLS[selected]["id"]]) >= 3):
			_aura_t -= delta
			if _aura_t <= 0.0:
				_aura_t = 0.05 if act_anim != "" else 0.3
				_puff(player + face * 11.0 + Vector2(randf_range(-6.0, 6.0), -10.0 + randf_range(-8.0, 4.0)), tgc,
						Vector2(randf_range(-10.0, 10.0), randf_range(-24.0, -8.0)), 0.55, 1.5, -1.5)
				if randf() < 0.3:
					_puff(player + face * 11.0 + Vector2(randf_range(-6.0, 6.0), -12.0 + randf_range(-6.0, 2.0)), tgc, Vector2(randf_range(-6, 6), -14), 0.5, 1.2, -1.0)
	if act_anim != "":
		act_t += delta
		var dur: float = float(ANIM_FRAMES[act_anim]) / float(ANIM_FPS[act_anim])
		if act_t >= dur:
			act_anim = ""
			act_t = 0.0
			player_anim_t = 0.0
		moving = false
		return

	var dir := Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		dir.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		dir.x += 1.0
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		dir.y -= 1.0
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
		dir.y += 1.0
	var jx := Input.get_joy_axis(0, JOY_AXIS_LEFT_X)
	var jy := Input.get_joy_axis(0, JOY_AXIS_LEFT_Y)
	if Vector2(jx, jy).length() > 0.3:
		dir += Vector2(jx, jy)
	if Input.is_joy_button_pressed(0, JOY_BUTTON_DPAD_LEFT):
		dir.x -= 1.0
	if Input.is_joy_button_pressed(0, JOY_BUTTON_DPAD_RIGHT):
		dir.x += 1.0
	if Input.is_joy_button_pressed(0, JOY_BUTTON_DPAD_UP):
		dir.y -= 1.0
	if Input.is_joy_button_pressed(0, JOY_BUTTON_DPAD_DOWN):
		dir.y += 1.0
	if absf(dir.x) > 0.3 or absf(dir.y) > 0.3:
		if dir.x < -0.3 or dir.x > 0.3 or dir.y < -0.3 or dir.y > 0.3:
			pass
	else:
		dir = Vector2.ZERO
	# Ausweichrolle
	if dodge_t > 0.0:
		dodge_t -= delta
		for k in 3:
			var dp := player + dodge_dir * 330.0 * delta / 3.0
			if not _pblocked(dp):
				player = dp
		moving = true
		running = true
		if randf() < 0.6:
			_puff(player + Vector2(randf_range(-4, 4), 0), Color(0.85, 0.8, 0.7, 0.5), -dodge_dir * 20.0, 0.35, 1.4, -0.8)
		return
	# Maus-Laufen (Kampfleiste): Klick = hinlaufen, gedrückt halten = folgt dem Mauszeiger
	var key_dir := dir != Vector2.ZERO
	if key_dir:
		move_to = Vector2.INF
		click_tgt = {}
	elif combat_bar:
		dir = _mouse_move_dir(delta)
	moving = dir != Vector2.ZERO
	running = moving and (not key_dir or Input.is_physical_key_pressed(KEY_SHIFT) or Input.is_joy_button_pressed(0, JOY_BUTTON_X))
	if not moving:
		return
	if absf(dir.x) >= absf(dir.y) and dir.x != 0.0:
		face = Vector2(signf(dir.x), 0.0)
		face_left = dir.x < 0.0
	elif dir.y != 0.0:
		face = Vector2(0.0, signf(dir.y))
	var speed: float = (RUN_SPEED if running else WALK_SPEED) * (1.0 + 0.12 * float(boots)) * gear.speed_mult() * ((1.3 if tame.ult("tempo") else 1.0 + 0.1 * tame.pw()) if tame.has("tempo") else 1.0)
	speed *= klassen.speed_mult()
	if hero.blocking:
		speed *= 0.5
	if eat_buff > 0.0:
		speed *= 1.3
	if riding:
		speed = 175.0 if running else 135.0
		horse_pos = player
		horse_left = face_left
		_hoof_t -= delta
		if _hoof_t <= 0.0:
			_hoof_t = 0.16 if running else 0.21
			_play("step1" if randf() < 0.5 else "step2", -6.0, randf_range(0.55, 0.7))
			_puff(player + Vector2(-8.0 if not face_left else 8.0, -1.0), Color(0.75, 0.62, 0.45, 0.6),
					Vector2(randf_range(-8, 8), -6), 0.5, 2.2, -1.0)
	var step := dir.normalized() * speed * delta
	var nx := Vector2(player.x + step.x, player.y)
	if not _pblocked(nx):
		player = nx
	var ny := Vector2(player.x, player.y + step.y)
	if not _pblocked(ny):
		player = ny
	# Schritt-Staub beim Rennen
	if not dun and not indoor and not riding and jump_t <= 0.0:
		_dust_t -= delta
		if _dust_t <= 0.0:
			_dust_t = 0.16 if running else 0.32
			if running or randf() < 0.5:
				_puff(player + Vector2(-4.0 if not face_left else 4.0, 0.0), Color(0.82, 0.76, 0.62, 0.45 if running else 0.3),
						Vector2(-dir.normalized().x * 10.0, -4.0), 0.4, 1.4 if running else 1.0, -0.8)


## Kollision für den Spieler: im Sprung geht es über Zäune
func _pblocked(p: Vector2) -> bool:
	if jump_t <= 0.0 or dun or indoor:
		return _blocked(p)
	if area == "farm" and p.x > 95.5 * T:
		return true
	if area == "farm" and p.y > (FH - 0.6) * T:
		return true
	if area == "town" and (p.x < 97.0 * T or p.y < 7.0 * T or p.y > float(H - 6) * T):
		return true
	var x0 := floori((p.x - 4.0) / T)
	var x1 := floori((p.x + 3.99) / T)
	var y0 := floori((p.y - 3.0) / T)
	var y1 := floori((p.y + 0.99) / T)
	for ty in range(y0, y1 + 1):
		for tx in range(x0, x1 + 1):
			if tx < 0 or ty < 0 or tx >= W or ty >= H:
				return true
			if solid[ty * W + tx] and not town.fence.has(Vector2i(tx, ty)) and ground[ty * W + tx] != G_WATER:
				return true
	return false


func _jump_update(delta: float) -> void:
	land_t = maxf(land_t - delta, 0.0)
	if jump_t <= 0.0:
		return
	jump_t -= delta
	if jump_t <= 0.0:
		# Landen geht nur auf freiem Boden - sonst noch ein Stück weitergleiten
		if not dun and not indoor and _blocked(player):
			jump_t = 0.04
			var np := player + jump_dir * 70.0 * delta
			if not _pblocked(np):
				player = np
			else:
				jump_t = 0.0
				_unstick()
			return
		jump_t = 0.0
		land_t = 0.18
		_play("step1", -6.0, 0.8)
		for k in 8:
			_puff(player + Vector2(randf_range(-6, 6), 0), Color(0.85, 0.8, 0.65, 0.55), Vector2(randf_range(-26, 26), randf_range(-10, -2)), 0.45, 1.8, -1.0)



func _blocked(p: Vector2) -> bool:
	if dun:
		return dungeon.blocked(p)
	if indoor:
		return interior.blocked(p)
	if area == "stall":
		return stall.blocked(p)
	if area == "wild":
		return wildnis.blocked(p)
	if area == "glass" and not Rect2(GH.position.x * T, GH.position.y * T, GH.size.x * T, GH.size.y * T - 2).has_point(p):
		return true
	if area == "farm" and p.x > 95.5 * T:
		return true
	if area == "farm" and p.y > (FH - 0.6) * T:
		return true
	if area == "town" and (p.x < 97.0 * T or p.y < 7.0 * T or p.y > float(H - 6) * T):
		return true
	var x0 := floori((p.x - 4.0) / T)
	var x1 := floori((p.x + 3.99) / T)
	var y0 := floori((p.y - 3.0) / T)
	var y1 := floori((p.y + 0.99) / T)
	for ty in range(y0, y1 + 1):
		for tx in range(x0, x1 + 1):
			if tx < 0 or ty < 0 or tx >= W or ty >= H:
				return true
			if solid[ty * W + tx]:
				return true
	return false


func _target_tile() -> Vector2i:
	if aim_mouse and not pad_mode:
		return _mouse_tile()
	var p := player + Vector2(0.0, -4.0) + face * 10.0
	return Vector2i(floori(p.x / T), floori(p.y / T))


## Kachel unter dem Mauszeiger, auf Reichweite um den Spieler begrenzt
func _mouse_tile() -> Vector2i:
	var c := player + Vector2(0.0, -4.0)
	var off := get_global_mouse_position() - c
	if off.length() > 30.0:
		off = off.normalized() * 30.0
	var p := c + off
	return Vector2i(floori(p.x / T), floori(p.y / T))


## Spieler schaut zur Maus (beim Arbeiten mit der Maus)
func _face_mouse() -> void:
	var d := get_global_mouse_position() - (player + Vector2(0.0, -6.0))
	if d.length() < 2.0:
		return
	if absf(d.x) >= absf(d.y):
		face = Vector2(signf(d.x), 0.0)
	else:
		face = Vector2(0.0, signf(d.y))
	if absf(d.x) > 1.0:
		face_left = d.x < 0.0


## Gesten (V): der Held spielt der Reihe nach kleine Animationen ab
const GESTURES := ["hammer", "reel", "roll", "caught"]
var gesture_i := 0


func gesture() -> void:
	if act_anim != "" or jump_t > 0.0 or riding or menu_open or not dlg.is_empty() or not cine.is_empty() or title_open or dun:
		return
	act_anim = GESTURES[gesture_i % GESTURES.size()]
	gesture_i += 1
	act_t = 0.0
	moving = false
	_play("select", -8.0, 1.3)


## Sprung: über Zäune hüpfen, Gegnern ausweichen
func jump() -> void:
	if jump_t > 0.0 or act_anim != "" or riding or indoor or menu_open or not dlg.is_empty() or not cine.is_empty() or title_open:
		return
	jump_t = JUMP_TIME
	jump_dir = face
	_play("step2", -4.0, 1.5)
	_play("select", -14.0, 0.6)
	for k in 6:
		_puff(player + Vector2(randf_range(-5, 5), 0), Color(0.85, 0.8, 0.65, 0.6), Vector2(randf_range(-20, 20), randf_range(-12, -4)), 0.45, 1.6, -1.0)
	if dun:
		inv_t = maxf(inv_t, 0.35)


func jump_z() -> float:
	if jump_t <= 0.0:
		return 0.0
	var k := 1.0 - jump_t / JUMP_TIME
	return sin(k * PI) * JUMP_H


# ---------------------------------------------------------------- Logik

func _tile_center(i: int) -> Vector2:
	var col := i % W
	var row := floori(float(i) / W)
	return Vector2(col * T + T * 0.5, row * T + T * 0.5)


func _say(text: String) -> void:
	message = text
	message_time = 2.5


func _calendar() -> void:
	season = ((day - 1) / SEASON_DAYS) % 4
	day_in_season = (day - 1) % SEASON_DAYS + 1
	year = (day - 1) / (SEASON_DAYS * 4) + 1


func _crop_in_season(key: String) -> bool:
	var list: Array = CROPS[key]["seasons"]
	return list.has(season)


func season_text(key: String) -> String:
	var names := PackedStringArray()
	for s in CROPS[key]["seasons"]:
		names.append(SEASONS[s])
	return ", ".join(names)


func _wither_out_of_season() -> int:
	var lost := 0
	for i in worked:
		var st: int = tiles[i]
		if st == S_PLANTED or st == S_GROWN:
			var key: String = crop_type[i]
			if not _crop_in_season(key) and not town.in_glass(i % W, int(i / W)) and not in_gh(i % W, int(i / W)):
				tiles[i] = S_TILLED
				crop_type[i] = ""
				growth[i] = 0.0
				watered[i] = false
				lost += 1
	return lost


func _new_day() -> void:
	pc.new_day()
	gen_orders()
	_orch_daily()
	_bees_daily()
	_sprink_daily()
	_giant_daily()
	if fest_today():
		_say("Heute ist Erntefest in Sonnental! Am Bestellbrett deine beste Ernte zeigen (E).")
	var old := season
	day += 1
	_pet_gifts()
	watered.fill(false)
	if tame.has("gaertner"):
		var gw := 0
		var gmax: int = 9999 if tame.ult("gaertner") else int(round(6.0 * tame.pw()))
		for wi in worked:
			if gw < gmax and tiles[wi] == S_PLANTED:
				watered[wi] = true
				gw += 1
		if gw > 0:
			_say("%s hat heute früh %d Felder gegossen" % [tame.label(tame.tamed[tame.active]), gw])
	town.daily()
	_calendar()
	_birthday_morning()
	_daily_world()
	_save_game()
	if season != old:
		var text := "%s beginnt!" % SEASONS[season]
		var lost := _wither_out_of_season()
		if lost > 0:
			text += " %d Pflanzen sind eingegangen" % lost
		_say(text)
	else:
		_say("Neuer Tag: %s %d" % [SEASONS[season], day_in_season])
		if not dun:
			_play("cz_morning_jingle", -6.0)
	_gen_dig_spots()
	if is_rainy():
		for wi in tiles.size():
			if tiles[wi] != S_GRASS and not in_gh(wi % W, int(wi / W)):
				watered[wi] = true
		_say("Regentag: Deine Felder werden heute vom Himmel gegossen")
	if is_full_moon():
		_say("Vollmond heute Nacht: Im Osten öffnet sich die Mondhöhle")


func _daily_world() -> void:
	_regrow_tick()
	for dd in decor:
		dd.erase("snow")
		dd.erase("cd")
	if season == 3:
		return
	for d in decor:
		var k: String = d["k"]
		if (k == "berry_r" or k == "berry_o" or k == "apple") and not d["ripe"] and randf() < 0.4:
			d["ripe"] = true
	var groves: Array = []
	for z in ZONES:
		if z["n"] == "grove":
			groves.append(z)
	var count := 0
	for d in decor:
		if d["k"] == "mushroom":
			count += 1
	if count < 40:
		for k in 6:
			var z: Dictionary = groves[randi() % groves.size()]
			var zc: Vector2 = z["c"]
			var zr: float = z["r"]
			var tx := roundi(zc.x + randf_range(-zr, zr))
			var ty := roundi(zc.y + randf_range(-zr, zr))
			if _zone(tx, ty) == "grove" and _decor_ok(tx, ty, true):
				_add_decor("mushroom", Vector2(tx * T + 8, (ty + 1) * T), randi() % 4, false)


## Geräte wirken auch, wenn sie in der Lagertruhe liegen
func gad_lv(id: String) -> int:
	return maxi(int(gadgets.get(id, 0)), int(vlt.items.get("g:" + id, 0)) if vlt != null else 0)


## Arbeitsgeräte: erledigen Hofarbeit von selbst
func _gadget_tick(delta: float) -> void:
	if gadgets.is_empty() or dun or indoor or area != "farm":
		return
	for id in ["sprinkler", "saeer", "ernter"]:
		var lv := gad_lv(id)
		if lv <= 0:
			continue
		gad_t[id] = float(gad_t.get(id, 0.0)) + delta
		var every := 9.0 - 1.5 * float(lv)
		if float(gad_t[id]) < every:
			continue
		gad_t[id] = 0.0
		var role := {"sprinkler": "giessen", "saeer": "saeen", "ernter": "ernten"}[id] as String
		for i in worked:
			if _pet_can_use(role, i):
				if role == "giessen":
					watered[i] = true
					_burst(_tile_center(i), "water")
					fxe("water", _tile_center(i), 0.6)
				elif role == "ernten":
					_harvest(i, 1)
				else:
					_plant(i, _pick_seed())
					_burst(_tile_center(i) + Vector2(0, 4), "dust")
					fxe("plant", _tile_center(i), 0.6)
				break


func _grow_tick(delta: float) -> void:
	delta *= 1.0 + 0.25 * float(gad_lv("wachstum"))
	for pt0 in pets:
		if str(pt0.get("fantasy", "")) == "feuerdrache":
			delta *= 1.15
			break
	for i in worked:
		if tiles[i] == S_PLANTED and watered[i]:
			growth[i] += delta * ((1.5 if tame.ult("wachstum") else 1.0 + 0.15 * tame.pw()) if tame.has("wachstum") else 1.0) * (1.25 if int(i / W) >= GH.position.y and in_gh(i % W, int(i / W)) else 1.0) * (1.5 if fert.has(i) else 1.0) * (scare_bonus(i) if not scares.is_empty() else 1.0)
			var need: float = CROPS[crop_type[i]]["grow"]
			if growth[i] >= need:
				tiles[i] = S_GROWN


func _plant(i: int, key: String) -> void:
	_stat_add("gesaet", 1)
	seeds[key] -= 1
	tiles[i] = S_PLANTED
	crop_type[i] = key
	growth[i] = 0.0
	watered[i] = false
	_burst(_tile_center(i) + Vector2(0, 4), "dust")
	fxe("plant", _tile_center(i))


func _harvest(i: int, mult: int = 1) -> void:
	var key: String = crop_type[i]
	var c := _tile_center(i)
	if key == "fei":
		_spawn_fantasy_pet(c, int(growth_var(i)))
		_check_quest()
	elif key == "ei":
		_spawn_pet(c)
		_check_quest()
	else:
		if randf() < 0.12 * float(gad_lv("sammelsack")):
			mult += 1
		if tame.ult("wachstum") and randf() < 0.25 and not no_quality:
			mult *= 2
		# Qualität: Silber +1, Gold +2 (Dünger erhöht die Chance)
		var qr := randf() if not no_quality else 1.0
		var gold_c := 0.12 if fert.has(i) else 0.04
		var silver_c := 0.35 if fert.has(i) else 0.15
		var qual := ""
		if qr < gold_c:
			qual = "Gold"
			mult += 2
			fxe("harvest_gold", c)
			_play("hatch", -6.0, 1.2)
			_stat_add("gold_ernte", 1)
		elif qr < gold_c + silver_c:
			qual = "Silber"
			mult += 1
			fxe("harvest_silver", c)
		if fert.has(i):
			mult += 1
			fert.erase(i)
		harvest_inv[key] += mult
		if qual != "":
			_say("%s in %s-Qualität geerntet (+%d)" % [CROPS[key]["name"], qual, mult])
		else:
			_say("%s geerntet (+%d)" % [CROPS[key]["name"], mult])
		_play("cz_harvest_pluck_01", -3.0, randf_range(0.95, 1.1))
		_stat_add("ernte", mult)
		# Ernten gibt Helden-Erfahrung (wertvolle Früchte mehr)
		hero.gain_xp(maxi(1, (2 + int(CROPS[key]["sell"]) / 6) * mult))
	fxe("harvest", c)
	_burst(c + Vector2(0, 2), "clod")
	if parts.size() < 330:
		for q in 5:
			parts.append({"p": c + Vector2(randf_range(-3, 3), -4), "v": Vector2(randf_range(-30, 30), -randf_range(30, 60)), "t": 0.0, "life": 0.9,
					"col": Color(0.42, 0.78, 0.3) if q % 2 == 0 else Color(0.3, 0.62, 0.24), "g": 90.0, "s": 2.0, "shape": 0, "grow": 0.0})
	tiles[i] = S_TILLED
	crop_type[i] = ""
	growth[i] = 0.0
	watered[i] = false


func _fx(_pos: Vector2) -> void:
	pass   # alte Glitzer-Kreuze entfernt: Effekte laufen über fxe()


func _puff(pos: Vector2, col: Color, vel: Vector2, life: float, r0: float, grow: float) -> void:
	parts.append({"p": pos, "v": vel, "t": 0.0, "life": life, "col": col, "g": -4.0, "s": r0, "shape": 1, "grow": grow})


func _ring(pos: Vector2, col: Color, life: float, r0: float, grow: float) -> void:
	parts.append({"p": pos, "v": Vector2.ZERO, "t": 0.0, "life": life, "col": col, "g": 0.0, "s": r0, "shape": 2, "grow": grow})


func _burst_later(pos: Vector2, kind: String, d: float) -> void:
	get_tree().create_timer(d).timeout.connect(func() -> void: _burst(pos, kind))


func _burst(pos: Vector2, kind: String) -> void:
	# nur Partikel - Sprite-Effekte laufen über fxe(), damit keiner doppelt vorkommt
	if parts.size() > 320:
		return
	var n := 8
	var col := Color(0.55, 0.4, 0.25)
	var g := 60.0
	var life := 0.5
	var spread := 26.0
	var up := 30.0
	var size := 2.0
	if kind == "water":
		var wtx := int(floor(pos.x / T))
		var wty := int(floor(pos.y / T))
		if wtx >= 0 and wty >= 0 and wtx < W and wty < H:
			soak_t[wty * W + wtx] = 0.0
			crop_bounce[wty * W + wtx] = 0.0
		n = 14
		col = Color(0.5, 0.8, 1.0)
		g = 150.0
		up = 60.0
		_ring(pos + Vector2(0, 3), Color(0.8, 0.93, 1.0), 0.5, 2.0, 14.0)
		_ring(pos + Vector2(0, 3), Color(0.8, 0.93, 1.0), 0.65, 1.0, 9.0)
	elif kind == "clod":
		# Erdklumpen fliegen beim Umgraben
		n = 9
		col = Color(0.62, 0.4, 0.27)
		g = 220.0
		life = 0.45
		up = 70.0
		spread = 30.0
		size = 2.0
		_puff(pos, Color(0.72, 0.55, 0.4), Vector2(randf_range(-6, 6), -10), 0.45, 2.0, 9.0)
	elif kind == "seed":
		n = 6
		col = Color(0.95, 0.85, 0.5)
		g = 200.0
		life = 0.35
		up = 25.0
		spread = 12.0
		size = 1.0
	elif kind == "chip":
		col = Color(0.62, 0.42, 0.22)
		g = 170.0
		life = 0.6
		up = 55.0
		n = 10
	elif kind == "stone":
		col = Color(0.72, 0.74, 0.8)
		g = 170.0
		life = 0.55
		up = 60.0
		n = 10
		_puff(pos, Color(0.8, 0.8, 0.82), Vector2(0, -6), 0.4, 2.0, 8.0)
	elif kind == "leaf":
		n = 10
		col = Color(0.4, 0.75, 0.3) if season != 2 else Color(0.95, 0.55, 0.2)
		g = 25.0
		life = 1.4
		spread = 22.0
		up = 6.0
	elif kind == "dust":
		n = 6
		size = 3.0
		g = 120.0
		up = 45.0
		_puff(pos, Color(0.78, 0.66, 0.5), Vector2(randf_range(-8, 8), -8), 0.5, 2.0, 10.0)
		_puff(pos + Vector2(3, 1), Color(0.78, 0.66, 0.5), Vector2(randf_range(-8, 8), -6), 0.45, 1.5, 8.0)
	elif kind == "step":
		n = 0
		_puff(pos + Vector2(-face.x * 4.0, 0), Color(0.86, 0.78, 0.64), Vector2(-face.x * 10.0, -9), 0.5, 1.5, 9.0)
		_puff(pos + Vector2(-face.x * 7.0, -1), Color(0.86, 0.78, 0.64), Vector2(-face.x * 14.0, -6), 0.4, 1.0, 7.0)
	elif kind == "walk":
		n = 0
		_puff(pos + Vector2(-face.x * 3.0, 0), Color(0.86, 0.8, 0.68), Vector2(-face.x * 4.0, -5), 0.35, 1.0, 5.0)
	elif kind == "sparkle":
		n = 12
		col = Color(1.0, 0.95, 0.55)
		g = -20.0
		life = 0.8
		spread = 36.0
		up = 24.0
	elif kind == "fall":
		n = 16
		col = Color(0.35, 0.7, 0.28) if season != 2 else Color(0.95, 0.5, 0.15)
		g = 40.0
		life = 1.5
		spread = 34.0
		up = 14.0
		_puff(pos + Vector2(0, 6), Color(0.78, 0.7, 0.55), Vector2(0, -6), 0.6, 3.0, 12.0)
	for k in n:
		parts.append({
			"p": pos + Vector2(randf_range(-4.0, 4.0), randf_range(-2.0, 2.0)),
			"v": Vector2(randf_range(-spread, spread), -randf_range(up * 0.3, up)),
			"t": 0.0, "life": life * randf_range(0.7, 1.2), "col": col, "g": g, "s": size, "shape": 0, "grow": 0.0,
		})


## Riesengemüse: 3x3 reife Kürbisse/Kohl/Blumenkohl können über Nacht zu einer Riesenfrucht verschmelzen.
const GIANT_FILES := {"kuerbis": "pumpkin", "kohl": "cabbage", "blumenkohl": "cauliflower"}
var giants: Array = []      # {"t": Vector2i (oben links), "k": Sorte, "hp": Schläge übrig, "hit": Wackelzeit}
var giant_cells := {}       # Kachel -> Index in giants
var giant_tex := {}


func _giant_index() -> void:
	giant_cells.clear()
	for n in range(giants.size() - 1, -1, -1):
		var gt: Vector2i = giants[n]["t"]
		var ok := true
		for dy in 3:
			for dx in 3:
				var ii := (gt.y + dy) * W + gt.x + dx
				if tiles[ii] != S_GROWN or crop_type[ii] != str(giants[n]["k"]):
					ok = false
		if not ok:
			giants.remove_at(n)
	for n in giants.size():
		var gt: Vector2i = giants[n]["t"]
		for dy in 3:
			for dx in 3:
				giant_cells[(gt.y + dy) * W + gt.x + dx] = n


func _giant_daily(chance: float = 0.3) -> void:
	_giant_index()
	if not tame.has("riesen") and chance < 1.0:
		return
	if chance < 1.0:
		chance = 1.0 if tame.ult("riesen") else minf(1.0, chance * tame.pw())
	var made := ""
	for ty in range(1, FH - 3):
		for tx in range(1, W - 3):
			var k0: String = crop_type[ty * W + tx]
			if not GIANT_FILES.has(k0) or tiles[ty * W + tx] != S_GROWN:
				continue
			var ok := true
			for dy in 3:
				for dx in 3:
					var ii := (ty + dy) * W + tx + dx
					if tiles[ii] != S_GROWN or crop_type[ii] != k0 or giant_cells.has(ii):
						ok = false
			if ok and randf() < chance:
				giants.append({"t": Vector2i(tx, ty), "k": k0, "hp": 4, "hit": 0.0})
				_giant_index()
				made = k0
	if made != "":
		_say("Über Nacht ist ein Riesen-%s gewachsen! Mit der Axt ernten." % CROPS[made]["name"])
		_stat_add("riesen", 1)


func giant_pos(n: int) -> Vector2:
	var gt: Vector2i = giants[n]["t"]
	return Vector2((gt.x + 1.5) * T, (gt.y + 3) * T - 1.0)


func _draw_giant(n: int) -> void:
	var gd: Dictionary = giants[n]
	var key: String = gd["k"]
	if not giant_tex.has(key):
		giant_tex[key] = load("res://assets/farm/giant_%s.png" % GIANT_FILES[key])
	var tx: Texture2D = giant_tex[key]
	var p := giant_pos(n)
	var ht: float = gd.get("hit", 0.0)
	var shake := sin(ht * 60.0) * 2.0 * ht / 0.3 if ht > 0.0 else 0.0
	var br := 1.0 + 0.015 * sin(anim_t * 1.6 + float(n))
	draw_set_transform(p + Vector2(shake, 0), 0.0, Vector2(2.0 - br, br))
	draw_texture(tx, Vector2(-tx.get_width() * 0.5, -tx.get_height() + 2.0))
	draw_set_transform(Vector2.ZERO)
	# Glanz wandert über die Frucht
	var ph := fmod(anim_t * 0.4 + float(n), 3.0)
	if ph < 0.6:
		var a := sin(ph / 0.6 * PI)
		var sp := p + Vector2(-10.0 + ph * 30.0, -tx.get_height() * 0.6)
		draw_rect(Rect2(sp.x - 3, sp.y, 7, 1), Color(1, 1, 0.85, 0.8 * a))
		draw_rect(Rect2(sp.x, sp.y - 3, 1, 7), Color(1, 1, 0.85, 0.8 * a))


## Axthieb auf eine Riesenfrucht. Gibt die Animation zurück.
func _hit_giant(i: int, tid: String) -> String:
	var n: int = giant_cells[i]
	var gd: Dictionary = giants[n]
	var key: String = gd["k"]
	if tid != "axe":
		_say("Ein Riesen-%s! Den erntest du mit der Axt (3)." % CROPS[key]["name"])
		return ""
	gd["hp"] = int(gd["hp"]) - 1
	gd["hit"] = 0.3
	var p := giant_pos(n)
	_play("chop", -6.0, 0.8)
	_burst(p + Vector2(0, -16), "chip")
	fxe("giant_hit", p)
	_burst(p + Vector2(0, -4), "clod")
	shake_t = maxf(shake_t, 0.15)
	if int(gd["hp"]) > 0:
		return "axe"
	var amount: int = (15 + randi() % 6) * (2 if tame.ult("riesen") else 1)
	harvest_inv[key] = int(harvest_inv.get(key, 0)) + amount
	_stat_add("ernte", amount)
	var gt: Vector2i = gd["t"]
	for dy in 3:
		for dx in 3:
			var ii := (gt.y + dy) * W + gt.x + dx
			tiles[ii] = S_TILLED
			crop_type[ii] = ""
			growth[ii] = 0.0
			watered[ii] = false
	giants.remove_at(n)
	_giant_index()
	_say("Riesen-%s geerntet: +%d %s!" % [CROPS[key]["name"], amount, CROPS[key]["name"]])
	_play("cz_harvest_pluck_01", -1.0, 0.8)
	fxe("giant", p)
	_burst(p + Vector2(0, -10), "fall")
	_ring(p + Vector2(0, -2), Color(1.0, 0.9, 0.5), 0.6, 4.0, 30.0)
	return "axe"


var soak_t := {}            # Kachel -> Sekunden seit dem Gießen (Feuchte zieht ein)
var crop_bounce := {}       # Kachel -> Sekunden: Pflanze federt (gegossen, durchgelaufen)
var last_ptile := -1
var rain_acc := 0.0
var water_aim := Vector2.ZERO
var water_left := 0.0


func _update_parts(delta: float) -> void:
	for k in soak_t.keys():
		soak_t[k] = float(soak_t[k]) + delta
		if float(soak_t[k]) > 0.7:
			soak_t.erase(k)
	for gg in giants:
		if float(gg.get("hit", 0.0)) > 0.0:
			gg["hit"] = maxf(0.0, float(gg["hit"]) - delta)
	for k in crop_bounce.keys():
		crop_bounce[k] = float(crop_bounce[k]) + delta
		if float(crop_bounce[k]) > 0.8:
			crop_bounce.erase(k)
	if not dun and not indoor:
		var ptx := int(player.x / T)
		var pty := int((player.y - 2.0) / T)
		if ptx >= 0 and pty >= 0 and ptx < W and pty < H:
			var pti := pty * W + ptx
			if pti != last_ptile:
				last_ptile = pti
				if tiles[pti] == S_PLANTED or tiles[pti] == S_GROWN:
					crop_bounce[pti] = 0.0
					if tiles[pti] == S_GROWN and parts.size() < 330:
						parts.append({"p": player + Vector2(randf_range(-4, 4), -6), "v": Vector2(randf_range(-20, 20), -25), "t": 0.0, "life": 0.6,
								"col": Color(0.45, 0.78, 0.32), "g": 70.0, "s": 1.0, "shape": 0, "grow": 0.0})
		# Regentropfen platschen auf den Boden
		if is_rainy() and season != 3 and parts.size() < 340:
			rain_acc += delta * 36.0
			while rain_acc >= 1.0:
				rain_acc -= 1.0
				var rp := cam.get_screen_center_position() + Vector2(randf_range(-330, 330), randf_range(-190, 190))
				var rtx := int(rp.x / T)
				var rty := int(rp.y / T)
				if rtx < 0 or rty < 0 or rtx >= W or rty >= H or ground[rty * W + rtx] == G_WATER:
					continue
				parts.append({"p": rp, "v": Vector2.ZERO, "t": 0.0, "life": 0.35, "col": Color(0.85, 0.93, 1.0, 1.0), "g": 0.0, "s": 1.0, "shape": 2, "grow": 13.0, "flat": true})
				if randf() < 0.4:
					parts.append({"p": rp, "v": Vector2(randf_range(-18, 18), -randf_range(20, 35)), "t": 0.0, "life": 0.25, "col": Color(0.8, 0.9, 1.0), "g": 240.0, "s": 1.0, "shape": 0, "grow": 0.0})
	# Wasserstrahl aus der Gießkanne
	if water_left > 0.0:
		water_left -= delta
		if water_left < 0.45 and parts.size() < 360:
			var spout := player + Vector2(-11.0 if face_left else 11.0, -9.0)
			for q in 3:
				var tgt := water_aim + Vector2(randf_range(-5, 5), randf_range(-3, 3))
				var tt := randf_range(0.22, 0.3)
				var gv := 260.0
				var vel := Vector2((tgt.x - spout.x) / tt, (tgt.y - spout.y) / tt - 0.5 * gv * tt)
				parts.append({"p": spout + Vector2(randf_range(-1, 1), 0), "v": vel, "t": 0.0, "life": tt, "col": Color(0.62, 0.85, 1.0, 0.9),
						"g": gv, "s": 1.0, "shape": 3, "grow": 0.0, "floor": tgt.y})
	for n in range(parts.size() - 1, -1, -1):
		var pt: Dictionary = parts[n]
		pt["t"] += delta
		if float(pt["t"]) >= float(pt["life"]):
			if pt.has("floor") and parts.size() < 380 and randf() < 0.35:
				var fp: Vector2 = pt["p"]
				parts.append({"p": fp, "v": Vector2.ZERO, "t": 0.0, "life": 0.3, "col": Color(0.8, 0.93, 1.0, 0.8), "g": 0.0, "s": 1.0, "shape": 2, "grow": 9.0, "flat": true})
				parts.append({"p": fp, "v": Vector2(randf_range(-25, 25), -randf_range(20, 45)), "t": 0.0, "life": 0.3, "col": Color(0.7, 0.9, 1.0), "g": 220.0, "s": 1.0, "shape": 0, "grow": 0.0})
			parts.remove_at(n)
			continue
		var v: Vector2 = pt["v"]
		v.y += float(pt["g"]) * delta
		pt["v"] = v
		var pp: Vector2 = pt["p"]
		pt["p"] = pp + v * delta
	for n in range(shaking.size() - 1, -1, -1):
		shaking[n]["shake"] -= delta
		if float(shaking[n]["shake"]) <= 0.0:
			shaking.remove_at(n)


func _update_fx(delta: float) -> void:
	_update_parts(delta)
	for n in range(fx.size() - 1, -1, -1):
		fx[n]["t"] += delta
		if fx[n]["t"] > 0.6:
			fx.remove_at(n)


func _sell_all() -> void:
	var total := 0
	var lucky := float(buffs.get("lucky", 0.0)) > 0.0
	for key in CROP_KEYS:
		if is_egg(key):
			continue
		var cnt: int = harvest_inv[key]
		if cnt > 0:
			total += cnt * int(CROPS[key]["sell"])
			harvest_inv[key] = 0
	for r in RECIPES:
		var rid: String = r["id"]
		var dc: int = dishes[rid]
		if dc > 0:
			total += dc * int(r["sell"])
			dishes[rid] = 0
	total += wood * WOOD_PRICE + stone * STONE_PRICE
	for fk in forage.keys():
		if not FORAGE_PRICE.has(fk):
			continue   # Erze bleiben: Material für den Schmied
		total += int(forage[fk]) * int(FORAGE_PRICE[fk])
		forage[fk] = 0
	wood = 0
	stone = 0
	if total > 0:
		if lucky:
			total = int(roundf(float(total) * 1.25))
		total = int(roundf(float(total) * (1.0 + 0.08 * float(gad_lv("gluecksmuenze")))))
		coins += total
		_say("Alles verkauft: +%d Münzen%s" % [total, " (Glück!)" if lucky else ""])
		fxe("sell", player)
		_play("buy")
		_stat_add("verkauft", total)
	else:
		_say("Du hast nichts zu verkaufen")
		_play("nope", -6.0)


func _decor_tiles_of(kind: String, p: Vector2) -> Array:
	var ty := floori((p.y - 1.0) / T)
	if kind == "boulder" or kind == "shop":
		var tx0 := floori((p.x - 16.0) / T)
		return [ty * W + tx0, ty * W + tx0 + 1]
	return [ty * W + floori(p.x / T)]


func _decor_at(tx: int, ty: int) -> int:
	for n in decor.size():
		var k: String = decor[n]["k"]
		if k == "bush" or k == "flower":
			continue
		var p: Vector2 = decor[n]["p"]
		if absf(p.x - (tx * T + 8)) > 17.0 or absf((p.y - 1.0) - (ty * T + 8)) > 17.0:
			continue
		var idxs: Array = _decor_tiles_of(k, p)
		if idxs.has(ty * W + tx):
			return n
	return -1


func _weed_at(tx: int, ty: int) -> int:
	for n in decor.size():
		var k: String = decor[n]["k"]
		if k != "bush" and k != "flower":
			continue
		var p: Vector2 = decor[n]["p"]
		if floori(p.x / T) == tx and floori((p.y - 1.0) / T) == ty:
			return n
	return -1


const SHAKE_TREES := ["ftree", "tree1", "tree2", "pine", "apple"]
const SHAKE_BUSH := ["bush2", "berry_r", "berry_o", "bush"]


## Läuft der Spieler durch Bäume und Büsche, wackeln sie und es fällt etwas herunter
func _brush_update() -> void:
	if not moving or indoor or dun or jump_t > 0.0:
		return
	var tx := floori(player.x / T)
	var ty := floori((player.y - 2.0) / T)
	for off in [Vector2i(0, 0), Vector2i(0, -1), Vector2i(face.x, face.y)]:
		var o: Vector2i = off
		var di := _decor_at(tx + o.x, ty + o.y)
		if di < 0:
			di = _weed_at(tx + o.x, ty + o.y)
		if di < 0:
			continue
		var d: Dictionary = decor[di]
		var k: String = d["k"]
		if not SHAKE_TREES.has(k) and not SHAKE_BUSH.has(k):
			continue
		if float(d.get("cd", 0.0)) > anim_t:
			continue
		var dp: Vector2 = d["p"]
		if absf(dp.x - player.x) > 13.0 or absf(dp.y - player.y) > 11.0:
			continue
		d["cd"] = anim_t + 2.2
		_shake_decor(d)


func _crown_of(d: Dictionary) -> Array:
	## [Höhe der Krone über dem Fuß, halbe Breite, Nadelbaum?]
	var k: String = d["k"]
	var v: int = d["v"]
	if k == "ftree":
		if TEX_FTREE.is_empty():
			for fi in 4:
				TEX_FTREE.append(load("res://assets/town/ft%d.png" % fi))
			for pi2 in 8:
				TEX_FTREE.append(load("res://assets/town/pn%d.png" % pi2))
		var sz: Vector2 = (TEX_FTREE[v % 12] as Texture2D).get_size()
		return [sz.y * 0.7, sz.x * 0.35, v % 12 >= 4]
	if k == "tree1" or k == "apple":
		return [24.0, 11.0, false]
	if k == "tree2":
		return [30.0, 11.0, false]
	if k == "pine":
		return [24.0, 6.0, true]
	return [8.0, 6.0, false]


func _shake_decor(d: Dictionary) -> void:
	var k: String = d["k"]
	var p: Vector2 = d["p"]
	d["shake"] = 0.5
	if not shaking.has(d):
		shaking.append(d)
	var is_tree := SHAKE_TREES.has(k)
	var cr: Array = _crown_of(d)
	var ch: float = cr[0]
	var cw: float = cr[1]
	var conifer: bool = cr[2]
	var gy := p.y + 3.0
	_play("dig", -20.0, 2.2)
	if season == 3 and bool(d.get("snow", true)) and not (k == "bush" or k == "berry_r" or k == "berry_o" and false):
		d["snow"] = false
		for q in (9 if is_tree else 4):
			amb.drop("snow", p + Vector2(randf_range(-cw, cw), -ch * randf_range(0.5, 1.0)), gy, randf_range(-14.0, 14.0))
		for q in 7:
			_puff(p + Vector2(randf_range(-cw, cw), -ch * randf_range(0.3, 1.0)), Color(1, 1, 1, 0.85), Vector2(randf_range(-16, 16), randf_range(-8, 14)), 0.9, 2.2, -1.2)
	elif season == 2:
		var lc: Array = [Color(0.95, 0.55, 0.15), Color(0.82, 0.28, 0.12), Color(0.95, 0.78, 0.25), Color(0.6, 0.35, 0.14)]
		for q in (12 if is_tree else 5):
			_puff(p + Vector2(randf_range(-cw, cw), -ch * randf_range(0.4, 1.0)), lc[randi() % 4], Vector2(randf_range(-14, 14), randf_range(10, 26)), 1.5, 1.2, -0.3)
	elif season == 0:
		for q in (8 if is_tree else 3):
			_puff(p + Vector2(randf_range(-cw, cw), -ch * randf_range(0.4, 1.0)), Color(1.0, 0.82, 0.9), Vector2(randf_range(-12, 12), randf_range(8, 22)), 1.4, 1.1, -0.3)
	else:
		for q in (7 if is_tree else 3):
			_puff(p + Vector2(randf_range(-cw, cw), -ch * randf_range(0.4, 1.0)), Color(0.4, 0.72, 0.28), Vector2(randf_range(-12, 12), randf_range(8, 22)), 1.3, 1.1, -0.3)
	# Tannenzapfen
	if conifer and randf() < 0.75:
		for q in randi_range(1, 3):
			amb.drop("cone", p + Vector2(randf_range(-cw, cw), -ch * randf_range(0.3, 0.8)), gy, randf_range(-10.0, 10.0))
	# Obst
	if k == "apple" and bool(d["ripe"]) and season != 3 and randf() < 0.8:
		d["ripe"] = false
		amb.drop("apple", p + Vector2(randf_range(-cw * 0.7, cw * 0.7), -ch * randf_range(0.5, 0.9)), gy, randf_range(-8.0, 8.0), Color(0.92, 0.16, 0.14))
	elif (k == "berry_r" or k == "berry_o") and bool(d["ripe"]) and randf() < 0.6:
		amb.drop("berry", p + Vector2(randf_range(-6, 6), -10.0), gy, randf_range(-8.0, 8.0), Color(0.85, 0.12, 0.25) if k == "berry_r" else Color(0.95, 0.5, 0.1))


const SPR_W := [38, 51, 48, 64, 45, 51]
const SPR_SCALE := [0.9, 0.85, 0.85, 0.7, 0.9, 0.85]
var _spr_tex: Dictionary = {}


## Winter: verschneite, animierte Fichten (Pixel Art Spruce Tree Pack - Snow Edition)
func _draw_spruce(d: Dictionary, p: Vector2) -> void:
	var v: int = d["v"]
	var ty: int = posmod(v * 5 + int(p.x / 16.0) * 3, 6)
	var cl: int = posmod(v + int(p.y / 16.0), 2)
	var heavy: int = 0 if bool(d.get("snow", true)) else 1
	var key := ty * 4 + cl * 2 + heavy
	if not _spr_tex.has(key):
		_spr_tex[key] = load("res://assets/town/sp_%d_%d_%d.png" % [ty, cl, heavy])
	var tex: Texture2D = _spr_tex[key]
	var fw: int = SPR_W[ty]
	var nfr: int = int(tex.get_width() / fw)
	var fr := (int(anim_t * (7.0 + wild.gust * 6.0)) + v * 5) % nfr
	var sc: float = SPR_SCALE[ty]
	var h := float(tex.get_height())
	_cast_shadow(tex, Rect2(fr * fw, 0, fw, h), Vector2(p.x, p.y), float(fw) * sc * 0.8, h * sc * 0.8)
	draw_texture_rect_region(tex, Rect2(p.x - float(fw) * sc * 0.5, p.y + 3.0 - h * sc, float(fw) * sc, h * sc), Rect2(fr * fw, 0, fw, h))


var _snow_cache: Dictionary = {}


## Schneeauflage passend zur Form des Sprites: oberste Kante jedes Astes bzw. jeder Krone wird weiß
func _snow_overlay(tex: Texture2D, src: Rect2i) -> Texture2D:
	var key := "%d_%d_%d_%d_%d" % [tex.get_rid().get_id(), src.position.x, src.position.y, src.size.x, src.size.y]
	if _snow_cache.has(key):
		return _snow_cache[key]
	var img: Image = tex.get_image()
	img.convert(Image.FORMAT_RGBA8)
	var out := Image.create(src.size.x, src.size.y, false, Image.FORMAT_RGBA8)
	var skip_from := int(float(src.size.y) * 0.84)
	for x in src.size.x:
		var run := 99
		for y in src.size.y:
			var c: Color = img.get_pixel(src.position.x + x, src.position.y + y)
			if c.a < 0.6:
				run = 0
				continue
			run += 1
			if y >= skip_from:
				continue
			var depth: int = 3 + (1 if (x * 7 + y * 3) % 3 == 0 else 0) + (1 if (x % 5 == 0) else 0)
			if run <= depth and run < 90:
				# braune Stämme und dunkle Schatten nicht überziehen
				if c.r > c.g * 1.15 and c.r > c.b * 1.4 and c.g < 0.5:
					continue
				var last := run == depth
				out.set_pixel(x, y, Color(0.8, 0.88, 0.98, 1.0) if last else Color(0.98, 0.99, 1.0, 1.0))
	var t := ImageTexture.create_from_image(out)
	_snow_cache[key] = t
	return t


func _snow_draw(tex: Texture2D, src: Rect2i, dest: Rect2) -> void:
	draw_texture_rect_region(_snow_overlay(tex, src), dest, Rect2(0, 0, src.size.x, src.size.y))


## Wind: Bäume und Büsche stehen bei Windstille ruhig (kein Flackern durch Pixel-Rundung),
## erst bei Böen wiegen sie sich.
## Stabile Reihenfolge beim Zeichnen: bei gleicher Höhe entscheidet Art und Nummer,
## sonst vertauscht der instabile Sortieralgorithmus Bäume von Bild zu Bild (Durchblinken).
func _ent_less(a: Array, b: Array) -> bool:
	if a[0] != b[0]:
		return a[0] < b[0]
	if a[1] != b[1]:
		return a[1] < b[1]
	return a.size() > 2 and b.size() > 2 and a[2] < b[2]


func _wind_px(ph: float, k: float) -> float:
	var a: float = maxf(0.0, float(wild.gust) - 0.35) * 2.4 * k
	if a < 0.5:
		return 0.0
	return roundf(sin(anim_t * (1.5 + float(wild.gust) * 2.0) + ph) * a)


func _wind_tilt(px: float, k: float) -> float:
	# Rotation ließ die Pixel-Bäume flimmern: Bäume stehen jetzt still
	return 0.0


func _tree_frame(v: int) -> int:
	return v % 4


func _draw_decor_snow(d: Dictionary, p: Vector2) -> void:
	var k: String = d["k"]
	var v: int = d["v"]
	if k == "ftree":
		var ft: Texture2D = TEX_FTREE[v % 12]
		var fsz: Vector2 = ft.get_size()
		var fsw: float = _wind_tilt(p.x, 1.0)
		draw_set_transform(Vector2(p.x, p.y + 3), fsw, Vector2.ONE)
		_snow_draw(ft, Rect2i(0, 0, int(fsz.x), int(fsz.y)), Rect2(-fsz.x * 0.5, -fsz.y, fsz.x, fsz.y))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	elif k == "tree1" and v % 4 == 3:
		var bt: Texture2D = TEX_BIRCH[int(p.x / 16.0) % 2]
		var bsw: float = _wind_tilt(p.x, 1.6)
		draw_set_transform(Vector2(p.x, p.y + 1), bsw, Vector2.ONE)
		_snow_draw(bt, Rect2i(0, 0, 35, 60), Rect2(-14.5, -50, 29, 50))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	elif k == "tree1" or k == "apple":
		var f := _tree_frame(v)
		_snow_draw(TEX_TREE1, Rect2i(f * 32, 0, 32, 34), Rect2(p.x - 16, p.y - 32, 32, 34))
	elif k == "tree2":
		var f2 := _tree_frame(v)
		_snow_draw(TEX_TREE2, Rect2i(f2 * 28, 0, 28, 43), Rect2(p.x - 14, p.y - 41, 28, 43))
	elif k == "pine":
		var sway := _wind_px(float(v), 1.0)
		_snow_draw(TEX_TILESET, Rect2i(int(PINE_RECT.position.x), int(PINE_RECT.position.y), int(PINE_RECT.size.x), int(PINE_RECT.size.y)),
				Rect2(p.x - 7 + sway, p.y - 33, 14, 35))
	elif k == "bush2":
		var br: Rect2 = BUSH2_RECTS[v % 2]
		_snow_draw(TEX_TILESET, Rect2i(int(br.position.x), int(br.position.y), int(br.size.x), int(br.size.y)),
				Rect2(p.x - br.size.x * 0.5, p.y - br.size.y + 2, br.size.x, br.size.y))
	elif k == "berry_r" or k == "berry_o":
		var rr: Rect2 = BERRY_RECTS[k] if d["ripe"] else BUSH2_RECTS[0]
		_snow_draw(TEX_TILESET, Rect2i(int(rr.position.x), int(rr.position.y), int(rr.size.x), int(rr.size.y)), Rect2(p.x - 12, p.y - 19, 24, 21))
	elif k == "bush":
		var cc: Rect2 = _cell(BUSH_CELLS[v])
		_snow_draw(TEX_TILESET, Rect2i(int(cc.position.x), int(cc.position.y), 16, 16), Rect2(p.x - 8, p.y - 16, 16, 16))


## Nachwachsen: abgebautes Streugut kommt nach einigen Tagen wieder (Bäume, Büsche, Beeren, Steine, Unkraut).
const REGROW_DAYS := {"ftree": 6, "tree1": 6, "tree2": 6, "pine": 6, "apple": 6, "bush2": 3, "berry_r": 3, "berry_o": 3,
	"bush": 2, "flower": 2, "rock": 5, "boulder": 9}
var regrow: Array = []


func _queue_regrow(kind: String, p: Vector2, v: int) -> void:
	if REGROW_DAYS.has(kind):
		regrow.append([kind, p.x, p.y, v, int(REGROW_DAYS[kind]) + randi() % 3])


func _regrow_tick() -> void:
	var n := regrow.size() - 1
	while n >= 0:
		var e: Array = regrow[n]
		e[4] = int(e[4]) - 1
		if int(e[4]) <= 0:
			var kind: String = e[0]
			var p := Vector2(float(e[1]), float(e[2]))
			var tx := floori(p.x / T)
			var ty := floori((p.y - 1.0) / T)
			var okk := tx >= 1 and ty >= 1 and tx < W - 1 and ty < H - 1 and _decor_ok(tx, ty, true) and _decor_at(tx, ty) < 0
			if okk and kind == "boulder":
				okk = _decor_ok(tx + 1, ty, true)
			if okk and (player.distance_to(p) < 28.0 or not _decor_ok_tile_state(tx, ty)):
				okk = false
			if okk:
				_add_decor(kind, p, int(e[3]), _decor_blocks(kind))
				if kind != "bush" and kind != "flower":
					_burst(p + Vector2(0, -8), "leaf")
				regrow.remove_at(n)
			elif int(e[4]) < -6:
				regrow.remove_at(n)
		n -= 1


func _decor_ok_tile_state(tx: int, ty: int) -> bool:
	return tiles[ty * W + tx] == S_GRASS


func _remove_decor(n: int) -> void:
	var d: Dictionary = decor[n]
	var kind: String = d["k"]
	var p: Vector2 = d["p"]
	if kind == "tree1" or kind == "tree2" or kind == "apple" or kind == "pine" or kind == "ftree":
		shake_t = 0.3
		_burst(p + Vector2(0, -18), "fall")
		fxe("tree_fall", p)
		_burst(p + Vector2(0, -8), "chip")
	elif kind == "boulder":
		shake_t = 0.2
		_burst(p + Vector2(0, -12), "stone")
		fxe("stone_break", p)
	for idx in _decor_tiles_of(kind, p):
		var ii: int = idx
		occ.erase(ii)
		if ii >= 0 and ii < solid.size():
			solid[ii] = false
	decor.remove_at(n)


func _clear_area(r: Rect2i) -> void:
	var n := decor.size() - 1
	while n >= 0:
		var k: String = decor[n]["k"]
		if k != "box" and k != "stove" and k != "shop" and k != "shopx":
			var p: Vector2 = decor[n]["p"]
			if r.has_point(Vector2i(floori(p.x / T), floori((p.y - 1.0) / T))):
				_remove_decor(n)
		n -= 1


func _mark_worked(i: int) -> void:
	if not worked.has(i):
		worked.append(i)


## Schlägt auf Baum/Stein/Kiste ein. Gibt die Animation zurück ("" = nichts passiert).
func _hit_decor(n: int, tool_id: String) -> String:
	var d: Dictionary = decor[n]
	var kind: String = d["k"]
	var hp0: Vector2 = d["p"]
	if kind == "box":
		_sell_all()
		return ""
	if kind == "stove":
		menu_open = true
		menu_page = "cooking"
		menu_sel = 0
		cook_msg = ""
		_play("menu", -4.0)
		return ""
	if kind == "shop" or kind == "shopx":
		shop_mode = "shop"
		_open_menu("shop")
		return ""
	if kind == "mushroom":
		var mk := "pilz"
		var mn := "Champignon"
		var mv: int = int(d["v"])
		if mv == 1:
			mk = "pfifferling"
			mn = "Pfifferling"
		elif mv == 2:
			mk = "steinpilz"
			mn = "Steinpilz"
		elif mv == 3 and randf() < 0.3:
			mk = "trueffel"
			mn = "Trüffel"
		forage[mk] = int(forage[mk]) + 1
		_say("%s gefunden (+1)" % mn)
		if randf() < 0.3:
			find_shroom(5)
		_play("harvest", -6.0)
		_burst(hp0 + Vector2(0, -4), "leaf")
		_remove_decor(n)
		_stat_add("gesammelt", 1)
		return "doing"
	if (kind == "berry_r" or kind == "berry_o" or kind == "apple") and tool_id != "axe":
		if d["ripe"]:
			d["ripe"] = false
			var got := 3 if kind == "apple" else 2
			if d.has("fruit"):
				got = 4
			forage["obst"] = int(forage["obst"]) + got
			var plural := {"apfel": "Äpfel", "kirsche": "Kirschen", "birne": "Birnen", "pflaume": "Pflaumen", "orange": "Orangen"}
			_say("%s gepflückt (+%d Obst)" % [str(plural.get(str(d.get("fruit", "")), "Früchte")), got])
			_play("harvest", -6.0)
			_stat_add("gesammelt", 1)
			return "doing"
		_say("Noch nicht reif - morgen wieder schauen (mit der Axt fällen)")
		_play("nope", -6.0)
		return ""
	var need := ""
	if AXE_KINDS.has(kind):
		need = "axe"
	elif kind == "rock" or kind == "boulder":
		need = "pick"
	if need == "":
		return ""
	if tool_id != need:
		_say("Dafür brauchst du die %s" % ("Axt (3)" if need == "axe" else "Spitzhacke (4)"))
		_play("nope", -6.0)
		return ""
	if bool(d.get("orch", false)):
		_say("Das ist dein Obstbaum - entfernen geht im Baumodus (P, Abreißen)")
		_play("nope", -8.0)
		return "doing"
	var dmg: int = tool_lv[need]
	d["hp"] = int(d["hp"]) - dmg
	if need == "axe":
		_burst(hp0 + Vector2(0, -8), "chip")
		fxe("chop", hp0)
		if kind == "tree1" or kind == "tree2" or kind == "pine" or kind == "apple" or kind == "ftree":
			_burst(hp0 + Vector2(0, -26), "leaf")
	else:
		_burst(hp0 + Vector2(0, -6), "stone")
		fxe("stone_hit", hp0)
	d["shake"] = 0.35
	shaking.append(d)
	_play("chop" if need == "axe" else "stone", -2.0, randf_range(0.9, 1.1))
	if int(d["hp"]) <= 0:
		if STONE_DROP.has(kind):
			var s: int = STONE_DROP[kind]
			stone += s
			var ore_ch := (0.25 if kind == "boulder" else 0.08) + 0.04 * float(tool_lv["pick"])
			if randf() < ore_ch:
				var foid := "erz_eisen" if randf() < 0.55 else "erz_kupfer"
				add_ore(foid, 1)
				_say("+%d Stein und 1 %s!" % [s, ItemsScript.ORES[foid][0]])
			else:
				_say("+%d Stein" % s)
		else:
			var w: int = WOOD_DROP[kind]
			wood += w
			_say("+%d Holz" % w)
		_queue_regrow(kind, hp0, int(d["v"]))
		_remove_decor(n)
		if kind == "tree1" or kind == "tree2" or kind == "pine" or kind == "apple" or kind == "ftree":
			_stat_add("baeume", 1)
		elif kind == "rock" or kind == "boulder":
			_stat_add("steine", 1)
	return "axe" if need == "axe" else "mining"


## Wendet das gewählte Werkzeug/Saatgut auf eine Kachel an. Gibt die Animation zurück ("" = nichts passiert).
func _act_on(tx: int, ty: int) -> String:
	if tx < 0 or ty < 0 or tx >= W or ty >= H:
		return ""
	var tid := _tool_id(selected)
	var di := _decor_at(tx, ty)
	if di >= 0:
		return _hit_decor(di, tid)
	var i := ty * W + tx
	if town.pluck_flower(tx, ty):
		coins += 2
		_say("Blume gepflückt (+2 Münzen) - wächst in ein paar Tagen nach")
		_play("harvest", -8.0, 1.5)
		_burst(_tile_center(i) + Vector2(0, -4), "leaf")
		return "doing"
	if ground[i] != G_GRASS or solid[i]:
		return ""
	var st: int = tiles[i]
	if giant_cells.has(i):
		return _hit_giant(i, tid)
	if st == S_GROWN:
		_harvest(i)
		return "doing"
	if st == S_GRASS:
		var wi := _weed_at(tx, ty)
		if tid == "hoe" or (tid == "axe" and wi >= 0):
			if wi >= 0:
				var wp: Vector2 = decor[wi]["p"]
				_burst(wp + Vector2(0, -4), "leaf")
				_queue_regrow(str(decor[wi]["k"]), wp, int(decor[wi]["v"]))
				_remove_decor(wi)
				if randf() < 0.12:
					seeds["karotte"] = int(seeds["karotte"]) + 1
					_say("Beim Jäten Samen gefunden (+1 Karotte)")
			if tid == "axe":
				_play("chop", -8.0, 1.4)
				return "axe"
			tiles[i] = S_TILLED
			_mark_worked(i)
			_play("cz_hoe_till_01", -2.0, randf_range(0.92, 1.08))
			_burst(_tile_center(i) + Vector2(0, 4), "dust")
			fxe("hoe", _tile_center(i))
			_burst(_tile_center(i) + Vector2(0, 2), "clod")
			return "dig"
		_say("Zum Pflügen brauchst du die Hacke (1)")
		_play("nope", -6.0)
		return ""
	if st == S_TILLED:
		var key := _slot_seed_key(selected)
		if key == "":
			_say("Wähle ein Saatgut (Tasten 5 bis 0), um zu säen")
			_play("nope", -6.0)
			return ""
		if not _crop_in_season(key) and not town.in_glass(tx, ty) and not in_gh(tx, ty):
			_say("%s wächst nur im: %s" % [CROPS[key]["name"], season_text(key)])
			_play("nope", -6.0)
			return ""
		if seeds[key] > 0:
			_plant(i, key)
			_play("cz_seed_plant_01", -2.0, randf_range(0.95, 1.08))
			_burst(_tile_center(i) + Vector2(0, -4), "seed")
			return "doing"
		_say("Keine %s-Samen! Beim Händler kaufen." % CROPS[key]["name"])
		_play("nope", -6.0)
		return ""
	if st == S_PLANTED:
		if tid != "can":
			_say("Zum Gießen brauchst du die Gießkanne (2)")
			_play("nope", -6.0)
			return ""
		if watered[i]:
			_say("Schon gegossen")
			return ""
		watered[i] = true
		_play("cz_water_crops_01", -3.0, randf_range(0.95, 1.05))
		water_aim = _tile_center(i) + Vector2(0, 2)
		water_left = 0.5
		soak_t[i] = 0.0
		_burst_later(_tile_center(i), "water", 0.25)
		fxe("water", _tile_center(i))
		return "water"
	return ""


## Schlagrichtung: zur Maus (oder zum linken Stick), in alle Richtungen.
## ---------------------------------------------------------------- Kampfleiste und Maus-Steuerung
func toggle_bar() -> void:
	combat_bar = not combat_bar
	move_to = Vector2.INF
	click_tgt = {}
	_play("select", -6.0, 1.3 if combat_bar else 0.9)
	_say("Kampfleiste: 1 Angriff, 2-7 Fertigkeiten, 8/9 Tränke, 0 Heimkehr" if combat_bar else "Werkzeugleiste")


## Beim Gebietswechsel passende Leiste: draußen in Wildnis/Höhle die Kampfleiste, sonst Werkzeuge
func _auto_bar() -> void:
	var ca: bool = dun or area == "wild"
	if ca != _combat_area:
		_combat_area = ca
		combat_bar = ca
		move_to = Vector2.INF
		click_tgt = {}


func _hostile_near(p: Vector2, rad: float) -> Dictionary:
	var best: Dictionary = {}
	var bd := rad
	if dun:
		for e in dungeon.enemies:
			if e["st"] == "dead" or dungeon.KINDS[e["kind"]].has("peaceful"):
				continue
			var d := ((e["p"] as Vector2) + Vector2(0, -6)).distance_to(p)
			if d < bd:
				bd = d
				best = e
	elif area == "wild":
		for m in wildnis.mobs:
			if m["st"] == "dead":
				continue
			var d2 := ((m["p"] as Vector2) + Vector2(0, -6)).distance_to(p)
			if d2 < bd:
				bd = d2
				best = m
		for rl in wildnis.rmobs.values():
			for rm in rl:
				if rm["st"] == "dead":
					continue
				var d3 := ((rm["p"] as Vector2) + Vector2(0, -6)).distance_to(p)
				if d3 < bd:
					bd = d3
					best = rm
	return best


## Taste 1: nächsten Gegner angreifen (läuft hin und schlägt, bis er fällt), sonst Schlag nach vorne
func basic_attack() -> void:
	var m := _hostile_near(player + Vector2(0, -6), 110.0)
	if not m.is_empty():
		click_tgt = {"k": "mob", "o": m, "hits": 0}
		move_to = Vector2.INF
		return
	aim_mouse = false
	_interact()


## Linksklick mit Kampfleiste: Gegner -> angreifen, Baum/Stein/Kiste -> hingehen und abbauen, Boden -> hinlaufen
func _bar_click(m: Vector2) -> bool:
	if not hud.hit_at(m).is_empty():
		return false
	if not dlg.is_empty() or not cine.is_empty() or trans_t >= 0.0:
		return false
	var wp := get_global_mouse_position()
	var mob := _hostile_near(wp, 16.0)
	if not mob.is_empty():
		click_tgt = {"k": "mob", "o": mob, "hits": 0}
		move_to = Vector2.INF
		_mm_hold = false
		return true
	if area == "wild" and not dun:
		var ob: Dictionary = wildnis.obj_at(wp, 12.0)
		if not ob.is_empty():
			click_tgt = {"k": "obj", "o": ob, "hits": 0, "kk": str(ob["k"])}
			move_to = Vector2.INF
			_mm_hold = false
			return true
	click_tgt = {}
	move_to = wp
	_mm_hold = true
	_mm_stuck = 0.0
	click_mark = [wp, 0.0]
	return true


## Richtung fürs Maus-Laufen und Verfolgen von angeklickten Zielen
func _mouse_move_dir(delta: float) -> Vector2:
	aim_override = Vector2.INF
	if menu_open or not dlg.is_empty():
		return Vector2.ZERO
	if _mm_hold and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and not pad_mode:
		move_to = get_global_mouse_position()
	else:
		_mm_hold = false
	if not click_tgt.is_empty():
		var o: Dictionary = click_tgt["o"]
		var kind: String = click_tgt["k"]
		if kind == "mob" and o["st"] == "dead":
			click_tgt = {}
			return Vector2.ZERO
		if kind == "obj" and (str(o["k"]) != str(click_tgt["kk"]) or int(click_tgt["hits"]) > 14):
			click_tgt = {}
			return Vector2.ZERO
		var tp: Vector2 = o["p"]
		var reach := 15.0
		if kind == "mob":
			reach = 18.0 + (float(WEAPONS[weapon].get("reach", 22.0)) - 22.0 if dun else 0.0)
		var d := tp - player
		if d.length() > reach:
			return d.normalized()
		aim_override = tp + Vector2(0, -4)
		face = d.normalized() if d.length() > 1.0 else face
		face_left = d.x < 0.0 if absf(d.x) > 1.0 else face_left
		if act_anim == "":
			click_tgt["hits"] = int(click_tgt["hits"]) + 1
			aim_mouse = false
			if kind == "mob" and area == "wild" and not dun:
				wildnis.attack(o)
			elif kind == "mob":
				_interact()
			else:
				wildnis.interact(false)
		return Vector2.ZERO
	if move_to == Vector2.INF:
		return Vector2.ZERO
	var dv := move_to - player
	if dv.length() < 3.0:
		move_to = Vector2.INF
		return Vector2.ZERO
	# festgefahren? (Wand) -> anhalten
	var before := player
	_mm_stuck = _mm_stuck + delta if before.distance_to(_mm_last) < 0.2 else 0.0
	_mm_last = before
	if _mm_stuck > 0.35 and not _mm_hold:
		move_to = Vector2.INF
		return Vector2.ZERO
	return dv.normalized()


var _mm_last := Vector2.ZERO
var click_mark: Array = []      # [Position, Zeit] kleiner Ring, wo man hingeklickt hat


## Ausweichrolle (Leertaste in Wildnis und Höhle): schneller Satz, kurz unverwundbar
func dodge() -> void:
	if dodge_cd > 0.0 or act_anim != "" or riding or menu_open or title_open or dodge_t > 0.0:
		return
	var dir := Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_A):
		dir.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D):
		dir.x += 1.0
	if Input.is_physical_key_pressed(KEY_W):
		dir.y -= 1.0
	if Input.is_physical_key_pressed(KEY_S):
		dir.y += 1.0
	if dir == Vector2.ZERO and move_to != Vector2.INF:
		dir = move_to - player
	if dir == Vector2.ZERO:
		dir = (get_global_mouse_position() - player) if not pad_mode else face
	if dir.length() < 0.5:
		dir = face
	dodge_dir = dir.normalized()
	dodge_t = 0.2
	dodge_cd = 0.9
	inv_t = maxf(inv_t, 0.35)
	move_to = Vector2.INF
	click_tgt = {}
	if absf(dodge_dir.x) > 0.2:
		face_left = dodge_dir.x < 0.0
	fxe("dodge", player)
	_play("step2", -4.0, 1.7)


func _aim_attack() -> void:
	var d := Vector2.ZERO
	if pad_mode:
		d = Vector2(Input.get_joy_axis(0, JOY_AXIS_LEFT_X), Input.get_joy_axis(0, JOY_AXIS_LEFT_Y))
		if d.length() < 0.3:
			return
	else:
		d = get_global_mouse_position() - (player + Vector2(0.0, -8.0))
	if aim_override != Vector2.INF:
		d = aim_override - (player + Vector2(0.0, -8.0))
	if d.length() < 2.0:
		return
	face = d.normalized()
	if absf(face.x) > 0.15:
		face_left = face.x < 0.0


## Auch auf dem Hof: Maustaste gedrückt halten = mit Axt, Spitzhacke, Hacke oder Gießkanne weiterarbeiten
var lmb_t := 0.0
var demo_block := Vector2.ZERO


func _hold_farm(delta: float) -> void:
	var mpos := get_viewport().get_mouse_position()
	var pressed := Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and not pad_mode
	if not pressed:
		lmb_t = 0.0
		return
	lmb_t += delta
	if lmb_t < 0.3 or act_anim != "" or menu_open or not dlg.is_empty() or not cine.is_empty() or trans_t >= 0.0:
		return
	if place_mode != "" or decor_edit or fish_state > 0 or title_open or riding:
		return
	if _slot_at(mpos) >= 0 or not hud.hit_at(mpos).is_empty():
		return
	if selected >= TOOLS.size():
		return
	var tid := _tool_id(selected)
	if not ["axe", "pick", "hoe", "can"].has(tid):
		return
	aim_mouse = true
	var t := _target_tile()
	if t.x < 0 or t.y < 0 or t.x >= W or t.y >= H:
		return
	var di := _decor_at(t.x, t.y)
	if di >= 0:
		var dk: String = decor[di]["k"]
		if (tid == "axe" and AXE_KINDS.has(dk)) or (tid == "pick" and STONE_DROP.has(dk)):
			_interact()
		return
	# Hacke und Gießkanne: über die Felder ziehen
	var i := t.y * W + t.x
	if ground[i] != G_GRASS or solid[i]:
		return
	if (tid == "hoe" and tiles[i] == S_GRASS) or (tid == "can" and tiles[i] == S_PLANTED and not watered[i]):
		_interact()


## Gedrückt halten = weiter schlagen.
func _hold_attack() -> void:
	if act_anim != "" or menu_open or not dlg.is_empty() or not cine.is_empty() or trans_t >= 0.0 or hero.blocking:
		return
	var held := Input.is_physical_key_pressed(KEY_E) or Input.is_joy_button_pressed(0, JOY_BUTTON_A)
	if held:
		aim_mouse = false
	var mpos := get_viewport().get_mouse_position()
	if not combat_bar and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and (dun or _slot_at(mpos) < 0) and not ["wslot", "potion", "skill", "qtoggle"].has(hud.hit_at(mpos).get("t", "")):
		held = true
		aim_mouse = true
	if held:
		_interact()


func _interact() -> void:
	if act_anim != "":
		return
	if dun:
		if dungeon.try_interact():
			return
		_aim_attack()
		act_anim = "attack"
		act_t = 0.0
		dungeon.hit_done = false
		_play("chop", -4.0, 1.5)
		return
	if riding:
		_dismount()
		return
	if area == "stall":
		stall.interact()
		return
	if area == "wild":
		wildnis.interact()
		return
	if wild_gate_near():
		_place_wild_spots()
		wildnis.enter()
		_say("Die Wildnis: unendlich weit. Lagerplätze verbinden dich mit zu Hause.")
		_play("cz_shop_door_bell", -10.0, 1.1)
		return
	if waystone_near():
		_waystone_menu()
		return
	if ranch_gate_near():
		enter_stall("ranch")
		return
	if has_horse and not indoor and horse_near():
		_mount()
		return
	var np: Dictionary = pet_near()
	if not np.is_empty():
		_pet_interact(np)
		return
	var sty: Dictionary = pc.stray_near(player)
	if not sty.is_empty() and (not aim_mouse or get_global_mouse_position().distance_to(sty["e"]["p"] as Vector2) < 22.0):
		pc.tame(sty)
		return
	if indoor and interior.mode == "home" and not decor_edit:
		var hpi: int = pc.near(get_global_mouse_position() if aim_mouse else player)
		if hpi < 0 and aim_mouse:
			hpi = pc.near(player)
		if hpi >= 0:
			pc.open(hpi)
			return
	if not indoor and area == "town":
		var tf: Dictionary = folk.near(player)
		if not tf.is_empty():
			if bool(tf["npc"]):
				talk(str(tf["id"]))
			else:
				var ln: Array = tf["lines"]
				_say("%s: %s" % [tf["name"], ln[randi() % ln.size()]])
				tf["emote"] = "smile"
				tf["emote_t"] = 2.0
				_play("select", -6.0, 1.3)
			return
	if not indoor and area == "farm" and moon_open() and town.cave_near(player):
		_start_trans("dungeon")
		return
	if not indoor and area == "farm" and town.forest_near(player):
		_start_trans("forest")
		return
	if not indoor and area == "town" and town.cellar_near(player):
		if story_done("gruft") or admin_on:
			_say("Die Kellertreppe führt hinab in die Uralte Gruft ...")
			ret_area = ""
			start_gruft()
		else:
			_say("Die Kellertür ist versiegelt. Pater Anselm weiß mehr darüber.")
			_play("nope", -6.0)
		return
	if not indoor and area == "town" and town.grave_near(player):
		_exit_try("graveyard", player + Vector2(0, 40))
		return
	if whirl_near():
		_start_trans("sea")
		return
	if meteor_near():
		_start_trans("space")
		return
	if gruft_near():
		if gruft_portal or admin_on:
			start_gruft()
		else:
			_say("Ein versiegeltes Portal. Ein Siegelstein aus der Gruft könnte es öffnen.")
			_play("nope", -6.0)
		return
	var wm: String = werk.near(player)
	if wm != "":
		werk.interact(wm)
		return
	if not indoor and area == "town" and town.market_near(player):
		shop_mode = "shop"
		_open_menu("shop")
		_play("select", -6.0, 1.2)
		return
	if not indoor and area == "town" and town.smith_near(player):
		shop_mode = "smith"
		menu_open = true
		menu_page = "forge"
		menu_sel = 0
		_say("Schmied: Klonk! Zeig mal, was ich verstärken soll.")
		_play("stone", -6.0, 1.4)
		return
	if indoor:
		interior.interact()
		return
	if area == "glass" and player.distance_to(Vector2((GH_DOOR.x + 1) * T, GH_DOOR.y * T)) < 22.0:
		leave_gh()
		return
	if gh_tap_near():
		gh_tap()
		return
	if gh_door_near():
		enter_gh()
		return
	if stall_door_near() != "":
		enter_stall(stall_door_near())
		return
	if board_near():
		if fest_today() and fest_done != day:
			fest_show()
		else:
			board_deliver()
		return
	var hvn := hive_near()
	if hvn >= 0:
		hive_take(hvn)
		return
	if not indoor and area == "farm" and not dun:
		var pnk: int = town.pen_near(player)
		if pnk >= 0:
			feed_pen(pnk)
			return
	if fish_state > 0:
		_fish_reel()
		return
	if near_door():
		enter_house("home")
		return
	var hi: int = town.house_near(player)
	if hi >= 0:
		enter_house(str(town.HOUSES[hi]["id"]))
		return
	if aim_mouse and not pad_mode:
		_face_mouse()
	var t := _target_tile()
	if t.x < 0 or t.y < 0 or t.x >= W or t.y >= H:
		return
	var dti := t.y * W + t.x
	if dig_spots.has(dti):
		if _tool_id(selected) == "hoe":
			dig_spots.erase(dti)
			act_anim = "dig"
			act_t = 0.0
			_play("dig")
			roll_treasure(0, _tile_center(dti) + Vector2(0.0, 4.0), false)
		else:
			_say("Hier glitzert etwas im Boden - mit der Hacke ausgraben")
			_play("nope", -6.0)
		return
	if ground[t.y * W + t.x] == G_WATER and _decor_at(t.x, t.y) < 0:
		fish_state = 1
		fish_t = randf_range(1.8, 4.5)
		var ft := t
		var fd := Vector2i(signi(roundi(face.x)), signi(roundi(face.y)))
		for k in 3:
			var nt := ft + fd
			if nt.x >= 0 and nt.y >= 0 and nt.x < W and nt.y < H and ground[nt.y * W + nt.x] == G_WATER:
				ft = nt
		fish_tile = ft
		fish_anchor = player
		_say("Angel ausgeworfen - warte auf einen Biss")
		_play("step1", -6.0, 0.7)
		return
	if _decor_at(t.x, t.y) < 0 and ground[t.y * W + t.x] != G_GRASS:
		_say("Hier kann man nichts anbauen")
		_play("nope", -6.0)
		return
	var anim := _act_on(t.x, t.y)
	if anim != "":
		act_anim = anim
		act_t = 0.0
		var tid := _tool_id(selected)
		if (tid == "hoe" or tid == "can") and int(tool_lv[tid]) > 1:
			var dv := Vector2i(signi(roundi(face.x)), signi(roundi(face.y)))
			for k in range(1, int(tool_lv[tid])):
				var ex := t.x + dv.x * k
				var ey := t.y + dv.y * k
				if ex >= 0 and ey >= 0 and ex < W and ey < H and _decor_at(ex, ey) < 0:
					_act_on(ex, ey)


func _fish_update(delta: float) -> void:
	if fish_state == 0:
		return
	if indoor or player.distance_to(fish_anchor) > 6.0:
		fish_state = 0
		_say("Angeln abgebrochen")
		return
	fish_t -= delta
	if fish_state == 2:
		var rr := fish_rar()
		fish_ph += delta * float(ItemsScript.FISH_SPEED[rr])
	if fish_state == 1 and fish_t <= 0.0:
		fish_state = 2
		var night := day_time / DAY_LENGTH > 0.72 or day_time / DAY_LENGTH < 0.08
		fish_pick = ItemsScript.roll_fish("salt" if on_dock_now() else "fresh", night)
		fish_t = 4.0
		fish_ph = randf() * TAU
		fish_zone = randf_range(0.25, 0.75)
		fish_tries = 2
		_say("Ein Fisch beißt! E drücken, wenn der Zeiger im grünen Bereich ist!")
		_play("harvest", -4.0, 1.4)
		_burst(Vector2(fish_tile.x * T + 8.0, fish_tile.y * T + 8.0), "water")
		fxe("fish_cast", Vector2(fish_tile.x * T + 8.0, fish_tile.y * T + 8.0))
	elif fish_state == 2 and fish_t <= 0.0:
		fish_state = 0
		_say("Der Fisch ist entwischt...")
		_play("nope", -8.0)


func fish_count() -> int:
	var n := 0
	for fid in ItemsScript.FISH_ORDER:
		n += int(forage.get(fid, 0))
	return n


func fish_rar() -> int:
	if ItemsScript.FISH.has(fish_pick):
		return int(ItemsScript.FISH[fish_pick][1])
	return 0


## Minispiel: Zeigerstellung 0-1
func fish_cursor() -> float:
	return 0.5 + 0.5 * sin(fish_ph)


func fish_in_zone() -> bool:
	return absf(fish_cursor() - fish_zone) <= float(ItemsScript.FISH_ZONE[fish_rar()]) * 0.5


func _fish_reel() -> void:
	if fish_state == 2 and not force_zombie and not fish_test_skip and not fish_in_zone():
		fish_tries -= 1
		if fish_tries > 0:
			_say("Daneben! Noch ein Versuch ...")
			_play("nope", -10.0, 1.3)
			return
		fish_state = 0
		_say("Daneben - der Fisch ist entwischt.")
		_play("nope", -8.0)
		return
	if fish_state == 1:
		fish_state = 0
		_say("Zu früh gezogen - nichts gebissen")
		_play("nope", -8.0)
		return
	fish_state = 0
	var dusk0 := day_time / DAY_LENGTH
	if (dusk0 > 0.62 or force_zombie) and (randf() < 0.08 or force_zombie):
		force_zombie = false
		whirl_pos = Vector2(fish_tile.x * T + 8.0, fish_tile.y * T + 8.0)
		whirl_area = area
		whirl_day = day
		play_jingle("strange")
		_say("Ein leuchtender Zombiefisch! Er reißt einen Strudel ins Wasser - tauch hinein!")
		fxe("fish_bite", whirl_pos)
		shake_t = 0.4
		_stat_add("gefangen", 1)
		return
	var key := fish_pick if ItemsScript.FISH.has(fish_pick) else ItemsScript.roll_fish("salt" if on_dock_now() else "fresh", false)
	if randf() < 0.06:
		key = "stiefel"
	forage[key] = int(forage[key]) + 1
	if key == "stiefel":
		_say("Nur ein alter Stiefel...")
		_play("nope", -6.0)
	else:
		var fd: Array = ItemsScript.FISH[key]
		var cm := int(roundf(lerpf(float(fd[4]), float(fd[5]), pow(randf(), 1.6))))
		var first := not fish_log.has(key)
		var rec: Dictionary = fish_log.get(key, {"n": 0, "max": 0})
		var record := cm > int(rec["max"]) and not first
		rec["n"] = int(rec["n"]) + 1
		rec["max"] = maxi(int(rec["max"]), cm)
		fish_log[key] = rec
		var extra := "  Neu im Fisch-Album! (%d von 10)" % fish_log.size() if first else ("  Neuer Rekord!" if record else "")
		_say("%s gefangen! %d cm%s" % [fd[0], cm, extra])
		_float_text("%s  %d cm" % [fd[0], cm])
		_play("hatch", -4.0)
		if first or record:
			_play("cz_gift_love", -6.0, 1.1)
			_ring(player + Vector2(0.0, -10.0), ItemsScript.RAR_COL[int(fd[1])], 0.8, 3.0, 50.0)
		if first:
			_fish_album_reward(fish_log.size())
		fxe("fish_catch", Vector2(fish_tile.x * T + 8.0, fish_tile.y * T + 8.0))
		_stat_add("gefangen", 1)
		if key == "goldfisch":
			_stat_add("gold", 1)
		_check_achievements()
	_burst(Vector2(fish_tile.x * T + 8.0, fish_tile.y * T + 8.0), "water")


var fish_test_skip := false   # Selbsttest: Minispiel überspringen


func _fish_album_reward(n: int) -> void:
	match n:
		3:
			coins += 150
			_say("Fisch-Album: 3 Arten! +150 Münzen")
		6:
			forage["juwel"] = int(forage["juwel"]) + 3
			_say("Fisch-Album: 6 Arten! +3 Juwelen")
		10:
			coins += 1500
			_say("Fisch-Album komplett! +1500 Münzen - du bist Meisterangler!")
		_:
			return
	play_jingle("victory")
	fxe("album_reward", player)


## Fisch-Album: Einträge fürs Buch
func fish_entries() -> Array:
	var out: Array = []
	var rn := ["häufig", "selten", "sehr selten", "legendär"]
	out.append({"t": "Album: %d von 10" % fish_log.size(), "icon": "item:fi_forelle", "lines": [
		"Am Teich beißen Süßwasserfische, vom Steg aus Meeresfische aus dem tiefen Wasser.",
		"Beim Biss: E drücken, wenn der Zeiger im grünen Bereich ist (2 Versuche).",
		"Seltene Fische haben einen schmalen Bereich und einen schnellen Zeiger. Manche beißen nur nachts.",
		"Belohnungen: 3 Arten 150 Münzen, 6 Arten 3 Juwelen, alle 10: 1500 Münzen."]})
	for fid in ItemsScript.FISH_ORDER:
		var fd: Array = ItemsScript.FISH[fid]
		var wt := "Teich" if str(fd[3]) == "fresh" else "vom Steg (Tiefwasser)"
		if not fish_log.has(fid):
			out.append({"t": "???  (%s)" % rn[int(fd[1])], "icon": "item:fi_%s_s" % fid, "locked": true, "lines": [
				"Noch nicht gefangen.", "Seltenheit: %s" % rn[int(fd[1])], "Wo: %s%s" % [wt, ", nachts" if bool(fd[7]) else ""]]})
			continue
		var rec: Dictionary = fish_log[fid]
		out.append({"t": str(fd[0]), "icon": "item:fi_" + fid, "lines": [str(fd[6]), "Seltenheit: %s · Wo: %s" % [rn[int(fd[1])], wt],
				"Gefangen: %d · Rekord: %d cm (bis %d cm)" % [int(rec["n"]), int(rec["max"]), int(fd[5])]]})
	return out


func house_door() -> Vector2:
	return Vector2(HOUSE_POS.x + float(TEX_HOUSE.get_width()) * 0.5, HOUSE_POS.y + float(TEX_HOUSE.get_height()) + 4.0)


func near_door() -> bool:
	return not indoor and player.distance_to(house_door()) < 30.0


func horse_near() -> bool:
	return has_horse and not riding and not dun and player.distance_to(horse_pos) < 26.0


func horse_hint() -> String:
	if riding:
		return "E - Absteigen"
	if horse_near() and not indoor:
		return "E - Aufsteigen"
	return ""


func _mount() -> void:
	riding = true
	player = horse_pos
	horse_rear = 0.8
	face_left = horse_left
	_play("hatch", -6.0, 0.6)
	_say("Hüa! Mit Shift galoppierst du")


func _dismount() -> void:
	if not riding:
		return
	riding = false
	horse_pos = player
	var side := Vector2(16.0 if horse_left else -16.0, 4.0)
	for off in [side, -side, Vector2(0, 14), Vector2(0, -12)]:
		if not _blocked(player + off):
			player += off
			break
	_play("step1", -4.0, 0.6)


## Pferd zeichnen (Spieler sitzt im Sattel, wenn geritten wird)
func _draw_horse(pos: Vector2, rider: bool) -> void:
	var an := "idle"
	var fps := 5.0
	var n := 5
	if horse_rear > 0.0:
		an = "raise"
		n = 10
	elif rider and moving:
		an = "run"
		n = 6
		fps = 13.0 if running else 10.0
	var tx: Texture2D = horse_tex["%s_%s" % [horse_col, an]]
	var f := int(horse_t * fps) % n
	if an == "raise":
		f = mini(int((0.8 - horse_rear) / 0.8 * 10.0), 9)
	draw_set_transform(pos, 0.0, Vector2(1.0, 0.4))
	draw_circle(Vector2.ZERO, 14.0, Color(0, 0, 0, 0.22))
	draw_set_transform(pos.round(), 0.0, Vector2(-1.0 if horse_left else 1.0, 1.0))
	draw_texture_rect_region(tx, Rect2(-32, -62, 64, 64), Rect2(f * 64, 0, 64, 64))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func near_any_door() -> bool:
	return near_door() or (not indoor and town.house_near(player) >= 0)


func enter_house(mode: String = "home") -> void:
	if riding:
		_dismount()
	outdoor_pos = player
	interior.set_mode(mode)
	if mode != "home":
		_play("cz_shop_door_bell", -6.0)
	if mode != "home" and folk.is_out(mode):
		_say("%s ist gerade draußen unterwegs" % str(town.NPCS[mode]["name"]))
	indoor = true
	sleep_t = 0.5
	player = interior.spawn()
	face = Vector2(0.0, -1.0)
	cam.limit_left = -100000
	cam.limit_top = -100000
	cam.limit_right = 100000
	cam.limit_bottom = 100000
	cam.position = interior.center()
	cam.reset_smoothing()
	_play("menu", -4.0)


# ------------------------------------------------------------------ Begehbares Gewächshaus
## Innenraum liegt in der ungenutzten Kartenecke unter dem Hof: echte Kacheln, also funktioniert
## Hacken, Säen, Gießen, Ernten wie draußen - nur ohne Jahreszeiten und etwas schneller.
const GH := Rect2i(6, 72, 22, 14)          # mit Wänden
const GH_BEDS_BASE := [Rect2i(8, 75, 8, 2), Rect2i(18, 75, 8, 2), Rect2i(8, 79, 8, 2), Rect2i(18, 79, 8, 2)]
const GH_BEDS_PLUS := [Rect2i(8, 82, 7, 2), Rect2i(19, 82, 7, 2)]
var gh_plus := false        # Gewächshaus-Ausbau: 2 Beete mehr
var GH_BEDS: Array = GH_BEDS_BASE.duplicate()


func buy_ghplus() -> void:
	if gh_plus:
		_say("Das Gewächshaus ist schon ausgebaut")
		return
	if not bool(town.built["glass"]):
		_say("Erst ein Gewächshaus bauen")
		_play("nope", -8.0)
		return
	if coins < 600 or wood < 30 or stone < 30:
		_say("Gewächshaus-Ausbau: 600 Münzen, 30 Holz, 30 Stein")
		_play("nope", -8.0)
		return
	coins -= 600
	wood -= 30
	stone -= 30
	gh_upgrade()
	fxe("greenhouse", town.foot("glass"))
	_say("Gewächshaus ausgebaut: jetzt 6 Beete!")


func gh_upgrade() -> void:
	gh_plus = true
	GH_BEDS = GH_BEDS_BASE + GH_BEDS_PLUS
	_gh_setup()
const GH_DOOR := Vector2i(16, 85)          # 2 Kacheln breit
var gh_ret := Vector2.ZERO
const GH_TAP := Vector2(17 * 16, 74 * 16 + 8)   # Gießanlage an der Rückwand
var gh_tap_day := -1


func gh_tap_near() -> bool:
	return area == "glass" and player.distance_to(GH_TAP) < 26.0


## Gießanlage: einmal am Tag alle Beete im Gewächshaus gießen
func gh_tap() -> void:
	if gh_tap_day == day:
		_say("Die Gießanlage hat heute schon alles bewässert")
		return
	var n := 0
	for b in GH_BEDS:
		var br: Rect2i = b
		for ty in range(br.position.y, br.end.y):
			for tx in range(br.position.x, br.end.x):
				var i := ty * W + tx
				if tiles[i] == S_PLANTED and not watered[i]:
					watered[i] = true
					n += 1
					_burst(_tile_center(i), "water")
					fxe("water", _tile_center(i), 0.6)
	gh_tap_day = day
	_play("water", -4.0)
	_say("Gießanlage an: %d Beete bewässert" % n if n > 0 else "Gießanlage an - aber nichts zu gießen")


func _is_night() -> bool:
	var dn := day_time / DAY_LENGTH
	return dn > 0.72 or dn < 0.08


func in_gh(tx: int, ty: int) -> bool:
	return GH.has_point(Vector2i(tx, ty))


func gh_floor(tx: int, ty: int) -> bool:
	return in_gh(tx, ty) and ground[ty * W + tx] == G_PATH


func _gh_bed(tx: int, ty: int) -> bool:
	for b in GH_BEDS:
		if (b as Rect2i).has_point(Vector2i(tx, ty)):
			return true
	return false


## Raum einrichten (bei jedem Start): Wände fest, Boden gepflastert, Beete gepflügt
func _gh_setup() -> void:
	for ty in range(GH.position.y, GH.end.y):
		for tx in range(GH.position.x, GH.end.x):
			var i := ty * W + tx
			var wall: bool = tx == GH.position.x or tx == GH.end.x - 1 or ty <= GH.position.y + 1 or ty == GH.end.y - 1
			if ty == GH.end.y - 1 and (tx == GH_DOOR.x or tx == GH_DOOR.x + 1):
				wall = false
			solid[i] = wall
			if _gh_bed(tx, ty):
				ground[i] = G_GRASS
				if tiles[i] == S_GRASS:
					tiles[i] = S_TILLED
				_mark_worked(i)
			else:
				ground[i] = G_PATH
	# Pflanztöpfe an der Rückwand sind fest
	for tx in [8, 10, 16, 17, 23, 25]:
		solid[74 * W + tx] = true


func gh_door_near() -> bool:
	if indoor or dun or area != "farm" or not bool(town.built["glass"]):
		return false
	return player.distance_to(town.foot("glass") + Vector2(0, 6)) < 20.0


func enter_gh() -> void:
	if riding:
		_dismount()
	gh_ret = town.foot("glass") + Vector2(0, 14)
	area = "glass"
	player = Vector2((GH_DOOR.x + 1) * T, (GH_DOOR.y - 1) * T + 8)
	face = Vector2(0, -1)
	_apply_cam_limits_to(cam)
	cam.position = player
	cam.reset_smoothing()
	_play("cz_shop_door_bell", -8.0, 1.2)
	_say("Im Gewächshaus: hier wächst alles zu jeder Jahreszeit - und ein Viertel schneller")


## Hühnerstall / Scheune: an der Tür (Fußpunkt des Gebäudes) mit E betreten
func stall_door_near() -> String:
	if indoor or dun or area != "farm":
		return ""
	for k in ["coop", "barn"]:
		if bool(town.built[k]) and player.distance_to(town.foot(k) + Vector2(0, 8)) < 18.0:
			return k
	return ""


## Tor zum Monsterhof: entsteht beim ersten gezähmten Monster in der Nähe des Hauses
func ensure_ranch_gate() -> void:
	if ranch_gate.x >= 0:
		return
	var base := Vector2i(47, 22)
	for r in range(0, 24):
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				if maxi(absi(dx), absi(dy)) != r:
					continue
				var t := base + Vector2i(dx, dy)
				var ok := true
				for yy in range(t.y - 2, t.y + 3):
					for xx in range(t.x - 2, t.x + 3):
						if xx < 2 or yy < 2 or xx >= 94 or yy >= FH - 2:
							ok = false
						else:
							var why := _tile_free(Vector2i(xx, yy))
							if why != "" or ground[yy * W + xx] != G_GRASS or tiles[yy * W + xx] != S_GRASS:
								ok = false
				# keine Baumkronen in der Nähe
				if ok:
					for dd in decor:
						var dpp: Vector2 = dd["p"]
						if AXE_KINDS.has(str(dd["k"])) and absf(dpp.x - (t.x * T + 8)) < 40.0 and dpp.y > t.y * T - 8 and dpp.y < t.y * T + 70:
							ok = false
							break
				if ok:
					ranch_gate = t
					_clear_area(Rect2i(t.x - 1, t.y - 2, 3, 4))
					return


func ranch_gate_pos() -> Vector2:
	return Vector2(ranch_gate.x * T + 8, ranch_gate.y * T + 12)


func ranch_gate_near() -> bool:
	return ranch_gate.x >= 0 and area == "farm" and not indoor and not dun and player.distance_to(ranch_gate_pos() + Vector2(0, 4)) < 20.0


## Steinbogen mit leuchtendem Durchgang und Pfoten-Schild
func _draw_ranch_gate() -> void:
	var p := ranch_gate_pos()
	var stone := Color(0.62, 0.6, 0.66)
	var dark := Color(0.32, 0.3, 0.38)
	for sx in [-18.0, 12.0]:
		draw_rect(Rect2(p.x + sx - 1, p.y - 34, 8, 35), Color(0.12, 0.1, 0.14))
		draw_rect(Rect2(p.x + sx, p.y - 33, 6, 33), stone)
		draw_rect(Rect2(p.x + sx, p.y - 33, 2, 33), stone.lightened(0.18))
		draw_rect(Rect2(p.x + sx + 4, p.y - 33, 2, 33), dark)
		for k in 3:
			draw_rect(Rect2(p.x + sx, p.y - 26 + k * 9, 6, 1), dark)
	# Bogen
	draw_rect(Rect2(p.x - 21, p.y - 40, 42, 8), Color(0.12, 0.1, 0.14))
	draw_rect(Rect2(p.x - 20, p.y - 39, 40, 6), Color(0.55, 0.36, 0.2))
	draw_rect(Rect2(p.x - 20, p.y - 39, 40, 2), Color(0.72, 0.5, 0.3))
	# Leuchtender Durchgang
	var pul := 0.6 + 0.4 * sin(anim_t * 2.5)
	for k in 6:
		var a := (0.08 + 0.05 * float(k)) * pul
		draw_rect(Rect2(p.x - 12 + k, p.y - 32 + k, 24 - k * 2, 32 - k), Color(0.95, 0.55, 0.9, a))
	for k in 5:
		var ph := fmod(anim_t * 0.6 + float(k) * 0.21, 1.0)
		draw_rect(Rect2(p.x - 8 + float((k * 7) % 16), p.y - ph * 30.0, 1, 1), Color(1, 0.9, 1, 1.0 - ph))
	# Pfote auf dem Bogen
	var pc := Color(1.0, 0.85, 0.45)
	draw_rect(Rect2(p.x - 2, p.y - 37, 4, 3), pc)
	for q in [-4.0, -1.0, 2.0]:
		draw_rect(Rect2(p.x + q, p.y - 40, 2, 2), pc)
	if ranch_gate_near():
		draw_rect(Rect2(p.x - 22, p.y - 42, 44, 44), Color(1.0, 0.9, 0.4, 0.6), false, 1.0)


## ---------------------------------------------------------------- Wildnis: Waldtor und Portalstein auf dem Hof
func _free_spot(base: Vector2i, w: int, h: int, max_r: int, avoid: Vector2i = Vector2i(-99, -99)) -> Vector2i:
	for r in range(0, max_r):
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				if maxi(absi(dx), absi(dy)) != r:
					continue
				var t := base + Vector2i(dx, dy)
				if avoid.x > -90 and absi(t.x - avoid.x) < 4 and absi(t.y - avoid.y) < 4:
					continue
				var ok := true
				for yy in range(t.y - h + 1, t.y + 1):
					for xx in range(t.x - w / 2, t.x + w / 2 + 1):
						if xx < 2 or yy < 2 or xx >= 94 or yy >= FH - 1:
							ok = false
						elif _tile_free(Vector2i(xx, yy)) != "" or ground[yy * W + xx] == G_WATER or tiles[yy * W + xx] != S_GRASS:
							ok = false
				if ok:
					return t
	return Vector2i(-1, -1)


func _place_wild_spots() -> void:
	if wgate.x < 0:
		wgate = _free_spot(Vector2i(36, FH - 3), 3, 3, 30, ranch_gate)
	if wstone.x < 0:
		var ht := Vector2i(int(HOUSE_POS.x / T) + 4, int(HOUSE_POS.y / T) + 5)
		wstone = _free_spot(ht, 1, 2, 16, ranch_gate)


func wild_gate_pos() -> Vector2:
	return Vector2(wgate.x * T + 8, wgate.y * T + 12)


func waystone_pos() -> Vector2:
	return Vector2(wstone.x * T + 8, wstone.y * T + 12)


func wild_gate_near() -> bool:
	return wgate.x >= 0 and area == "farm" and not indoor and not dun and player.distance_to(wild_gate_pos() + Vector2(0, 4)) < 22.0


func waystone_near() -> bool:
	return wstone.x >= 0 and area == "farm" and not indoor and not dun and player.distance_to(waystone_pos()) < 20.0


func _waystone_menu() -> void:
	var keys: Array = wildnis.portal_list()
	if keys.is_empty():
		dlg = {"npc": "wild", "title": "Portalstein", "lines": ["Noch kein Lagerplatz verbunden. Entzünde in der Wildnis (Waldtor im Süden) ein Lagerfeuer und benutze dort eine Portal-Schriftrolle."],
				"i": 0, "t": 99.0, "after": "", "choices": [], "sel": 0}
		return
	var ch: Array = []
	for k in keys.slice(maxi(0, keys.size() - 6)):
		ch.append({"label": "Zum %s" % str(wildnis.fires[k]["name"]), "wild": "goto", "key": k})
	ch.append({"label": "Abbrechen", "bye": true})
	dlg = {"npc": "wild", "title": "Portalstein", "lines": ["Wohin soll das Portal dich bringen?"], "i": 0, "t": 99.0, "after": "", "choices": ch, "sel": 0}


## Höhle aus der Wildnis betreten (normal, Goblin, Spinnen, legendär)
var _demo_bio: Array = []
var cave_from_wild := false
var cave_ret := Vector2.ZERO
func enter_wild_cave(kind: String, sd: int, dist: int, ret: Vector2) -> void:
	var cd: Array = wildnis.CAVES[kind]
	cave_from_wild = true
	cave_ret = ret
	coop_dun_tag = "wcave:%s" % kind
	dungeon.force_theme = int(cd[1])
	dungeon.force_foes = (cd[2] as Array).duplicate()
	dungeon.loot_mult = 3.0 if kind == "legend" else (1.5 if kind != "normal" else 1.0)
	wildnis.mobs.clear()
	_enter_dungeon(sd)
	var lvl := 1 + dist / 40 + (10 if kind == "legend" else 0)
	dungeon.wild_lvl = wildnis.zone_level(wildnis.tile_of(ret)) + (10 if kind == "legend" else 0)
	dungeon.gen(sd, false, false, lvl)
	player = dungeon.spawn + Vector2(0.0, 22.0)
	cam.position = player
	cam.reset_smoothing()
	_say("%s - Ebene %d%s" % [cd[0], lvl, ". Extra-Beute!" if kind == "legend" else ""])


## Heimkehr-Schriftrolle (Telepathie): von überall direkt auf den eigenen Hof
var home_scrolls := 0


func use_home_scroll() -> void:
	if area == "farm" and not dun and not indoor:
		_say("Du bist schon auf deinem Hof")
		return
	if home_scrolls <= 0:
		_say("Keine Heimkehr-Schriftrolle - gibt es beim Händler in Sonnental")
		_play("nope", -6.0)
		return
	if menu_open or trans_t > 0.0:
		return
	home_scrolls -= 1
	if riding:
		_dismount()
	if dun:
		_leave_dungeon()
	elif area == "wild":
		wildnis.leave()
	elif indoor:
		leave_house()
	elif area == "stall":
		leave_stall()
	elif area == "glass":
		leave_gh()
	if area != "farm":
		_set_area("farm")
	teleport_home()
	_say("Heimkehr-Schriftrolle gelesen - zu Hause! (noch %d)" % home_scrolls)
	_save_game()


func teleport_home() -> void:
	area = "farm"
	player = waystone_pos() + Vector2(0, 16)
	face = Vector2.DOWN
	_apply_cam_limits_to(cam)
	cam.position = player
	cam.reset_smoothing()
	_play("powerup", -4.0, 1.4)
	fxe("teleport", player)
	_say("Zu Hause am Portalstein")


func _draw_wild_gate() -> void:
	var p := wild_gate_pos()
	for sx in [-22.0, 18.0]:
		_cast_shadow(TEX_TILESET, PINE_RECT, Vector2(p.x + sx + 2, p.y), 6.0, 34.0)
		draw_rect(Rect2(p.x + sx, p.y - 32, 5, 34), Color(0.3, 0.18, 0.1))
		draw_rect(Rect2(p.x + sx + 1, p.y - 32, 2, 34), Color(0.52, 0.33, 0.18))
	draw_rect(Rect2(p.x - 25, p.y - 36, 51, 6), Color(0.3, 0.18, 0.1))
	draw_rect(Rect2(p.x - 24, p.y - 35, 49, 2), Color(0.6, 0.4, 0.22))
	# Ranken
	for q in 6:
		draw_circle(Vector2(p.x - 22 + q * 9, p.y - 33 + (q % 2) * 2), 3.0, Color(0.25, 0.5, 0.25))
	draw_rect(Rect2(p.x - 20, p.y - 49, 41, 11), Color(0.6, 0.4, 0.22))
	draw_rect(Rect2(p.x - 20, p.y - 49, 41, 1), Color(0.78, 0.56, 0.32))
	draw_string(hud.world_font(), Vector2(p.x - 20, p.y - 40.5), "Wildnis", HORIZONTAL_ALIGNMENT_CENTER, 41, 7, Color(0.25, 0.14, 0.08))
	# geheimnisvoller Nebel im Durchgang
	for q in 4:
		var ph := fmod(anim_t * 0.3 + float(q) * 0.25, 1.0)
		draw_circle(Vector2(p.x - 8 + q * 5, p.y - 6 - ph * 18.0), 4.0, Color(0.85, 0.95, 0.85, 0.12 * (1.0 - ph)))
	if wild_gate_near():
		draw_rect(Rect2(p.x - 26, p.y - 50, 53, 52), Color(1.0, 0.9, 0.4, 0.5), false, 1.0)


func _draw_waystone() -> void:
	var p := waystone_pos()
	_cast_shadow(TEX_TILESET, PINE_RECT, p, 8.0, 26.0)
	draw_set_transform(p, 0.0, Vector2(1.0, 0.4))
	draw_circle(Vector2.ZERO, 9.0, Color(0, 0, 0, 0.3))
	draw_set_transform(Vector2.ZERO)
	var pts := PackedVector2Array([p + Vector2(-7, 0), p + Vector2(-6, -18), p + Vector2(-2, -24), p + Vector2(3, -23), p + Vector2(6, -16), p + Vector2(7, 0)])
	draw_colored_polygon(pts, Color(0.42, 0.42, 0.5))
	draw_colored_polygon(PackedVector2Array([p + Vector2(-6, -18), p + Vector2(-2, -24), p + Vector2(-1, -12), p + Vector2(-6, -3)]), Color(0.58, 0.58, 0.66))
	var n: int = wildnis.portal_list().size()
	var pul := 0.6 + 0.4 * sin(anim_t * 2.4)
	var rc := Color(0.55, 0.8, 1.0) if n > 0 else Color(0.5, 0.5, 0.6)
	# leuchtende Rune
	draw_line(p + Vector2(0, -18), p + Vector2(0, -7), Color(rc.r, rc.g, rc.b, pul), 1.0)
	draw_line(p + Vector2(-3, -14), p + Vector2(3, -10), Color(rc.r, rc.g, rc.b, pul), 1.0)
	draw_line(p + Vector2(3, -14), p + Vector2(-3, -10), Color(rc.r, rc.g, rc.b, pul), 1.0)
	if n > 0:
		draw_circle(p + Vector2(0, -12), 10.0 + pul * 2.0, Color(0.55, 0.8, 1.0, 0.1))
		if randf() < 0.05:
			_puff(p + Vector2(randf_range(-5, 5), -20), Color(0.6, 0.85, 1.0), Vector2(0, -14), 1.0, 1.0, 0.0)
	if waystone_near():
		draw_rect(Rect2(p.x - 10, p.y - 27, 20, 29), Color(1.0, 0.9, 0.4, 0.5), false, 1.0)


func enter_stall(k: String) -> void:
	if riding:
		_dismount()
	stall_ret = (ranch_gate_pos() + Vector2(0, 14)) if k == "ranch" else town.foot(k) + Vector2(0, 16)
	stall.enter(k)
	area = "stall"
	player = stall.spawn()
	tame.cp = player + Vector2(-16, 6)
	face = Vector2(0, -1)
	_apply_cam_limits_to(cam)
	cam.position = stall.center()
	cam.reset_smoothing()
	_play("cz_shop_door_bell", -8.0, 1.1)


func leave_stall() -> void:
	area = "farm"
	player = stall_ret
	face = Vector2(0, 1)
	_unstick()
	_apply_cam_limits_to(cam)
	cam.position = player
	cam.reset_smoothing()
	_play("cz_shop_door_bell", -8.0, 0.9)


func leave_gh() -> void:
	area = "farm"
	player = gh_ret if gh_ret != Vector2.ZERO else town.foot("glass") + Vector2(0, 14)
	face = Vector2(0, 1)
	_unstick()
	_apply_cam_limits_to(cam)
	cam.position = player
	cam.reset_smoothing()
	_play("cz_shop_door_bell", -8.0, 0.9)


## Glaswände, Rahmen, Sonnenlicht und Einrichtung
func _draw_gh_back(view: Rect2) -> void:
	var r := Rect2(GH.position.x * T, GH.position.y * T, GH.size.x * T, GH.size.y * T)
	# Außenwelt: Garten im Unschärfe-Grün
	draw_rect(view.grow(40.0), Color(0.24, 0.42, 0.26))
	for k in 30:
		var bx := r.position.x - 200.0 + float((k * 97) % 760)
		var by := r.position.y - 120.0 + float((k * 53) % 460)
		draw_circle(Vector2(bx, by), 18.0 + float(k % 4) * 6.0, Color(0.2, 0.36 + float(k % 3) * 0.04, 0.2, 0.7))
	# Schatten des Hauses auf dem Rasen
	draw_rect(Rect2(r.position + Vector2(6, 8), r.size), Color(0, 0, 0, 0.25))


func _draw_gh_wall() -> void:
	var r := Rect2(GH.position.x * T, GH.position.y * T, GH.size.x * T, GH.size.y * T)
	var glass := Color(0.72, 0.9, 0.95, 0.55)
	var frame := Color(0.93, 0.97, 0.95)
	var dark := Color(0.27, 0.36, 0.38)
	# Rückwand (2 Kacheln hoch): Glasscheiben mit Himmel dahinter
	var back := Rect2(r.position, Vector2(r.size.x, 2 * T))
	var sky := Color(0.62, 0.84, 0.96) if not _is_night() else Color(0.12, 0.16, 0.3)
	draw_rect(back, sky)
	draw_rect(Rect2(back.position + Vector2(0, 18), Vector2(back.size.x, 14)), Color(0.36, 0.6, 0.36, 0.9))
	draw_rect(back, Color(glass.r, glass.g, glass.b, 0.35))
	for k in range(0, int(back.size.x), 24):
		draw_rect(Rect2(back.position.x + k, back.position.y, 2, back.size.y), frame)
		draw_line(back.position + Vector2(k + 6, 3), back.position + Vector2(k + 14, 12), Color(1, 1, 1, 0.5), 1.0)
	draw_rect(Rect2(back.position.x, back.position.y, back.size.x, 2), frame)
	draw_rect(Rect2(back.position.x, back.end.y - 3, back.size.x, 3), frame)
	draw_rect(Rect2(back.position.x, back.end.y, back.size.x, 1), dark)
	# Beete: lockere dunkle Erde (gegossen dunkler), statt Gras
	for b0 in GH_BEDS:
		var bb: Rect2i = b0
		for ty in range(bb.position.y, bb.end.y):
			for tx in range(bb.position.x, bb.end.x):
				var ii := ty * W + tx
				var wet: bool = watered[ii]
				var pp := Vector2(tx * T, ty * T)
				if field_tex.is_empty():
					for n in 4:
						field_tex.append([load("res://assets/farm/field_dry_%d.png" % n), load("res://assets/farm/field_wet_%d.png" % n)])
				var fp: Array = field_tex[(tx * 7 + ty * 3) % 4]
				draw_texture(fp[1] if wet else fp[0], pp)
	# Holzrahmen um die Beete
	for b in GH_BEDS:
		var br := Rect2((b as Rect2i).position.x * T, (b as Rect2i).position.y * T, (b as Rect2i).size.x * T, (b as Rect2i).size.y * T).grow(2.0)
		draw_rect(br, Color(0.42, 0.27, 0.16), false, 3.0)
		draw_rect(Rect2(br.position.x, br.end.y - 2, br.size.x, 2), Color(0.3, 0.18, 0.1))
	# Gießanlage: Wassertank mit Rohr an der Rückwand
	var tp0 := GH_TAP + Vector2(-10, -22)
	draw_rect(Rect2(tp0, Vector2(20, 20)), Color(0.27, 0.36, 0.38))
	draw_rect(Rect2(tp0 + Vector2(1, 1), Vector2(18, 18)), Color(0.42, 0.62, 0.72))
	draw_rect(Rect2(tp0 + Vector2(1, 1), Vector2(18, 4)), Color(0.62, 0.82, 0.9))
	draw_rect(Rect2(tp0 + Vector2(4, 9), Vector2(12, 7)), Color(0.25, 0.55, 0.85, 0.9) if gh_tap_day != day else Color(0.4, 0.5, 0.55))
	draw_rect(Rect2(tp0.x - 40, tp0.y + 4, 100, 2), Color(0.75, 0.78, 0.8))
	if gh_tap_near():
		draw_rect(Rect2(tp0 - Vector2(2, 2), Vector2(24, 24)), Color(1.0, 0.9, 0.4, 0.8), false, 1.0)
	# Pflanzen in Töpfen an der Rückwand
	for tx in [8, 10, 23, 25]:
		var pp := Vector2(tx * T + 8, 74 * T + 15)
		var pt: Texture2D = interior.tex.get("plant_big" if tx % 2 == 0 else "palm")
		if pt != null:
			ol_tex(pt, pp - Vector2(pt.get_width() * 0.5, pt.get_height()))
			draw_texture(pt, pp - Vector2(pt.get_width() * 0.5, pt.get_height()))


func _draw_gh_front(view: Rect2) -> void:
	var r := Rect2(GH.position.x * T, GH.position.y * T, GH.size.x * T, GH.size.y * T)
	var glass := Color(0.72, 0.9, 0.95, 0.55)
	var frame := Color(0.93, 0.97, 0.95)
	var dark := Color(0.27, 0.36, 0.38)
	# Seitenwände und Vorderwand: Glas mit Rahmen
	for side in [Rect2(r.position.x, r.position.y + 2 * T, T, r.size.y - 2 * T), Rect2(r.end.x - T, r.position.y + 2 * T, T, r.size.y - 2 * T)]:
		draw_rect(side, glass)
		draw_rect(Rect2(side.position.x + 7, side.position.y, 2, side.size.y), frame)
		for k in range(0, int(side.size.y), 32):
			draw_rect(Rect2(side.position.x, side.position.y + k, T, 2), frame)
	var fy := r.end.y - T
	for tx in range(GH.position.x, GH.end.x):
		if tx == GH_DOOR.x or tx == GH_DOOR.x + 1:
			continue
		var pr := Rect2(tx * T, fy, T, T)
		draw_rect(pr, glass)
		draw_rect(Rect2(pr.position.x, pr.position.y, 2, T), frame)
		draw_rect(Rect2(pr.position.x, pr.position.y, T, 2), frame)
		draw_line(pr.position + Vector2(4, 4), pr.position + Vector2(10, 10), Color(1, 1, 1, 0.45), 1.0)
	# Türrahmen
	draw_rect(Rect2(GH_DOOR.x * T - 2, fy - 4, 2 * T + 4, 4), frame)
	draw_rect(Rect2(GH_DOOR.x * T - 2, fy - 4, 2, T + 4), frame)
	draw_rect(Rect2((GH_DOOR.x + 2) * T, fy - 4, 2, T + 4), frame)
	draw_rect(r, dark, false, 2.0)
	# Sonnenstrahlen am Tag
	if not _is_night():
		for k in 5:
			var x0 := r.position.x + 30.0 + k * 70.0 + sin(anim_t * 0.3 + k) * 4.0
			var pts := PackedVector2Array([Vector2(x0, r.position.y + 30), Vector2(x0 + 24, r.position.y + 30),
					Vector2(x0 + 90, r.end.y - 20), Vector2(x0 + 50, r.end.y - 20)])
			draw_colored_polygon(pts, Color(1.0, 0.97, 0.8, 0.06))
	# Hinweis an der Tür
	if player.distance_to(Vector2((GH_DOOR.x + 1) * T, GH_DOOR.y * T)) < 22.0:
		draw_string(hud._get_font(), Vector2((GH_DOOR.x + 1) * T - 40, fy - 8), "E - Hinausgehen", HORIZONTAL_ALIGNMENT_CENTER, 80, 8, Color(1, 1, 1, 0.95))


func _apply_cam_limits_to(c: Camera2D) -> void:
	if area == "wild":
		c.limit_left = -10000000
		c.limit_right = 10000000
		c.limit_top = -10000000
		c.limit_bottom = 10000000
		return
	if area == "stall":
		var sc: Vector2 = stall.center()
		c.limit_left = int(sc.x - 320)
		c.limit_right = int(sc.x + 320)
		c.limit_top = int(sc.y - 180)
		c.limit_bottom = int(sc.y + 180)
		return
	if area == "glass":
		var ctr := Vector2((GH.position.x + GH.size.x * 0.5) * T, (GH.position.y + GH.size.y * 0.5) * T)
		c.limit_left = int(ctr.x - 340)
		c.limit_right = int(ctr.x + 340)
		c.limit_top = int(ctr.y - 200)
		c.limit_bottom = int(ctr.y + 200)
		return
	if dun and dungeon != null:
		c.limit_left = int(dungeon.ORIGIN.x)
		c.limit_top = int(dungeon.ORIGIN.y)
		c.limit_right = int(dungeon.ORIGIN.x) + dungeon.DW * dungeon.T
		c.limit_bottom = int(dungeon.ORIGIN.y) + dungeon.DH * dungeon.T
		return
	if area == "town":
		c.limit_left = 96 * T
		c.limit_top = 6 * T
		c.limit_right = W * T
		c.limit_bottom = (H - 5) * T
	else:
		c.limit_left = 0
		c.limit_top = 0
		c.limit_right = 96 * T
		c.limit_bottom = FH * T


func cine_start(kind: String, lines: Array) -> void:
	cine = {"kind": kind, "lines": lines, "t": 0.0}


func _start_trans(to: String) -> void:
	trans_t = 0.0
	trans_to = to
	trans_kind = to
	trans_len = 3.2 if to in ["forest", "shore", "desert", "graveyard", "sea", "space", "gruft", "dungeon"] else 2.0
	_play("menu", -6.0)


## Koop: Art des Gebiets (gleiche Art + gleicher Startwert = gemeinsame Höhle)
var coop_dun_tag := ""


## Betritt ein Mitspieler gerade dasselbe Gebiet, nehmen wir seinen Startwert
var coop_force_seed := 0


func _coop_seed(tag: String) -> int:
	coop_dun_tag = tag
	var sd: int = Coop.dun_seed_of(tag)
	if coop_force_seed != 0:
		sd = coop_force_seed
		coop_force_seed = 0
	return sd if sd != 0 else randi()


func _set_area(a: String) -> void:
	if a == "dungeon":
		_enter_dungeon(_coop_seed("dungeon"))
		return
	if a == "forest":
		_enter_dungeon(_coop_seed("forest"), true)
		return
	if a == "sea":
		_enter_dungeon(_coop_seed("sea"), false, true)
		return
	if a == "shore" or a == "desert" or a == "graveyard":
		_enter_dungeon(_coop_seed(a), true, false, false, a)
		return
	if a == "space":
		_enter_dungeon(_coop_seed("space"), false, false, true)
		return
	if a == "descend":
		if dungeon.mode != "cave":
			_next_sub()
		else:
			_go_floor(dungeon.depth + 1)
		return
	if a == "lift":
		_go_floor(deep_cp)
		return
	if a == "cave_out":
		_leave_dungeon()
		return
	area = a
	if a == "town":
		player = Vector2(99.5 * T, 30.0 * T)
		face = Vector2(1, 0)
		face_left = false
		_say("Willkommen in Sonnental")
	else:
		player = Vector2(91.5 * T, 30.0 * T)
		face = Vector2(-1, 0)
		face_left = true
		_say("Zurück auf dem Hof")
	_unstick()
	_apply_cam_limits_to(cam)
	cam.position = player
	cam.reset_smoothing()
	_save_game()


## Steht die Figur nach einem Kartenwechsel in etwas Festem, auf das nächste freie Feld setzen.
func _unstick() -> void:
	act_anim = ""
	moving = false
	if not _blocked(player):
		return
	for rad in range(1, 12):
		for k in 16:
			var c := player + Vector2.from_angle(float(k) / 16.0 * TAU) * float(rad) * 8.0
			if not _blocked(c):
				player = c
				return


func leave_house() -> void:
	indoor = false
	sleep_t = 0.5
	player = outdoor_pos
	_unstick()
	_apply_cam_limits_to(cam)
	cam.position = player
	_play("menu", -4.0)


func sleep_in_bed() -> void:
	if Coop.is_guest():
		_say("Im Koop beendet der Gastgeber den Tag - wenn er schläft, schlaft ihr alle")
		_play("nope", -6.0)
		return
	if day_time / DAY_LENGTH < 0.5:
		_say("Noch nicht müde - erst am Abend schlafen")
		_play("nope", -6.0)
		return
	sleep_t = 1.4
	day_time = 0.0
	_new_day()
	_say("Gut geschlafen! " + message)


func _buy_seed() -> void:
	var key := _slot_seed_key(selected)
	if key == "":
		_say("Wähle ein Saatgut (Tasten 5 bis 0), um es zu kaufen")
		_play("nope", -6.0)
		return
	var price: int = CROPS[key]["price"]
	if bool(CROPS[key].get("rare", false)):
		_say("Diese Samen gibt es nur in der Mondhöhle und im Boden")
		_play("nope", -6.0)
		return
	if coins >= price:
		coins -= price
		seeds[key] += 1
		_say("%s gekauft (-%d)" % [CROPS[key]["name"], price])
		_play("buy")
	else:
		_say("Zu wenig Münzen (%d nötig)" % price)
		_play("nope", -6.0)


# ---------------------------------------------------------------- Pets

const PET_NAMES := {
	"Wasserelementar": ["Plätscher", "Tropf", "Welle"], "Eisdrache": ["Frosti", "Glitzer", "Eiszapf"],
	"Blattdrache": ["Moosi", "Ranke", "Zweig"], "Fee": ["Funkel", "Lilli", "Schimmer"], "Einhorn": ["Sternchen", "Perle", "Regenbogen"],
	"Pegasus": ["Wolke", "Wind", "Flügelchen"], "Feuerdrache": ["Glut", "Funke", "Kohle"], "Goldgreif": ["Taler", "Goldi", "Krallix"],
	"Ente": ["Quaki", "Watschel", "Pfütze", "Nugget", "Bubbles"],
	"Huhn": ["Gackerlinde", "Körnchen", "Henni", "Flocke", "Paprika"],
	"Schwein": ["Rosi", "Trüffel", "Schnüffel", "Speckchen", "Matsch"],
	"Schaf": ["Wolke", "Wolli", "Lämmi", "Schneeball", "Krause"],
	"Kuh": ["Berta", "Milka", "Muhriel", "Fleckchen", "Klara"],
}


func _add_pet(type: Dictionary, pos: Vector2, extra: Array = []) -> void:
	pet_counter += 1
	var nl: Array = PET_NAMES.get(type["name"], ["Pet"])
	var pname: String = str(extra[0]) if extra.size() > 0 else str(nl[randi() % nl.size()])
	pets.append({
		"pname": pname,
		"love": float(extra[1]) if extra.size() > 1 else 0.0,
		"petted": int(extra[2]) if extra.size() > 2 else -1,
		"fed": int(extra[3]) if extra.size() > 3 else -1,
		"joy": 0.0,
		"emote": "",
		"id": pet_counter,
		"name": type["name"],
		"role": type["role"],
		"label": type["label"],
		"tex": type["tex"],
		"frame": type["frame"],
		"anchor": type["anchor"],
		"speed": type["speed"],
		"mult": type["mult"],
		"pos": pos,
		"fantasy": str(type.get("fantasy", "")),
		"flip": false,
		"moving": false,
		"anim": 0.0,
		"target": -1,
		"wander": Vector2.ZERO,
		"cooldown": 0.0,
	})


## Herzen 0-5 aus der Zuneigung (0-100)
func pet_hearts(pet: Dictionary) -> int:
	return clampi(int(float(pet["love"]) / 20.0), 0, 5)


func pet_near() -> Dictionary:
	if indoor or dun or area != "farm":
		return {}
	var best := {}
	var bd := 20.0
	for pet in pets:
		var d: float = (pet["pos"] as Vector2).distance_to(player)
		if d < bd:
			bd = d
			best = pet
	return best


func pet_hint() -> String:
	var pet := pet_near()
	if pet.is_empty():
		return ""
	if int(pet["petted"]) != day:
		return "%s streicheln" % pet["pname"]
	if int(pet["fed"]) != day and _feed_item() != "":
		return "%s füttern (%s)" % [pet["pname"], CROPS[_feed_item()]["name"]]
	return ""


func _feed_item() -> String:
	for key in CROP_KEYS:
		if not is_egg(key) and int(harvest_inv.get(key, 0)) > 0:
			return key
	return ""


func _pet_interact(pet: Dictionary) -> void:
	var before := pet_hearts(pet)
	if int(pet["petted"]) != day:
		pet["petted"] = day
		pet["love"] = minf(100.0, float(pet["love"]) + 8.0)
		pet["emote"] = "heart"
		_say("%s freut sich riesig!" % pet["pname"])
		_play("hatch", -8.0, 1.6)
	elif int(pet["fed"]) != day and _feed_item() != "":
		var fk := _feed_item()
		harvest_inv[fk] = int(harvest_inv[fk]) - 1
		pet["fed"] = day
		pet["love"] = minf(100.0, float(pet["love"]) + 12.0)
		pet["emote"] = "food"
		_say("%s mampft eine %s. Lecker!" % [pet["pname"], CROPS[fk]["name"]])
		_play("harvest", -4.0, 1.3)
	else:
		pet["emote"] = "smile"
		_say("%s ist heute rundum glücklich" % pet["pname"])
	pet["joy"] = 1.2
	pet["flip"] = player.x > (pet["pos"] as Vector2).x
	for k in 6:
		_puff((pet["pos"] as Vector2) + Vector2(0, -14), Color(1.0, 0.45, 0.6, 0.9), Vector2(randf_range(-25, 25), randf_range(-40, -15)), 0.7, 1.6, -1.5)
	var after := pet_hearts(pet)
	if after > before:
		_say("%s hat jetzt %d Herzen! Arbeitet schneller" % [pet["pname"], after])
		play_jingle("complete")
		fxe("pet_love", pet["pos"])
		if after >= 5:
			_stat_add("bestfriend", 1)


## Pets mit vielen Herzen bringen morgens Geschenke
func _pet_gifts() -> void:
	for pet in pets:
		if int(pet["petted"]) < day - 2:
			pet["love"] = maxf(0.0, float(pet["love"]) - 3.0)
		var h := pet_hearts(pet)
		if h >= 3 and randf() < 0.15 * float(h - 2):
			var gifts := ["coins", "juwel", "beere", "seed"]
			var gk: String = gifts[randi() % gifts.size()]
			match gk:
				"coins":
					coins += 10 * h
				"juwel":
					forage["juwel"] = int(forage["juwel"]) + 1
				"beere":
					forage["apfel"] = int(forage.get("apfel", 0)) + 2
				_:
					var rk: Array = ["blumenkohl", "gruenkohl", "pastinake", "weizen"]
					var key: String = rk[randi() % rk.size()]
					seeds[key] = int(seeds[key]) + 1
			pet["emote"] = "gift"
			pet["joy"] = 3.0
			_say("%s hat dir ein Geschenk mitgebracht!" % pet["pname"])


func is_egg(key: String) -> bool:
	return key == "ei" or key == "fei"


## Variante eines Fantasy-Eis auf einem Feld (aus der Kachel, damit sie beim Laden gleich bleibt)
func growth_var(i: int) -> int:
	return (i * 7 + int(i / W) * 3) % FANTASY_PETS.size()


var _egg_tex := {}


func egg_tex(key: String, v: int = 0) -> Texture2D:
	if key != "fei":
		return TEX_EGG
	var pid: String = str(FANTASY_PETS[v % FANTASY_PETS.size()][0])
	if not _egg_tex.has(pid):
		_egg_tex[pid] = load("res://assets/pets/fe_%s.png" % pid)
	return _egg_tex[pid]


func _spawn_fantasy_pet(pos: Vector2, v: int) -> void:
	var fp: Array = FANTASY_PETS[v % FANTASY_PETS.size()]
	var type: Dictionary = {}
	for pt in PET_TYPES:
		if str(pt.get("fantasy", "")) == str(fp[0]):
			type = pt
	_add_pet(type, pos)
	_say("Ein %s ist geschlüpft! (%s) - ein seltenes Fantasy-Pet!" % [fp[1], fp[3]])
	play_jingle("victory")
	fxe("hatch", pos)
	_play("hatch")
	_stat_add("fantasy", 1)


## Fantasy-Ei finden (Hüter, Truhen, Elite-Gegner)
func find_fantasy_egg() -> void:
	seeds["fei"] = int(seeds.get("fei", 0)) + 1
	_say("Ein Fantasy-Ei! Auf dem Hof in gepflügte Erde legen - daraus schlüpft ein seltenes Pet.")
	play_jingle("victory")
	_ring(player + Vector2(0.0, -10.0), Color(1.0, 0.85, 0.4), 1.0, 4.0, 60.0)


func _spawn_pet(pos: Vector2) -> void:
	var type: Dictionary = PET_TYPES[PET_POOL[randi() % PET_POOL.size()]]
	_add_pet(type, pos)
	_say("Neues Haustier: %s der/die %s (%s)! Mit E streicheln" % [pets[pets.size() - 1]["pname"], type["name"], type["label"]])
	_play("hatch")


func _pick_seed() -> String:
	for key in CROP_KEYS:
		if not is_egg(key) and not bool(CROPS[key].get("rare", false)) and seeds[key] > 0 and _crop_in_season(key):
			return key
	return ""


func _pet_can_use(role: String, i: int) -> bool:
	if int(i / W) >= FH:
		return false
	if role == "giessen":
		return tiles[i] == S_PLANTED and not watered[i]
	if role == "ernten":
		return tiles[i] == S_GROWN and not is_egg(crop_type[i]) and not giant_cells.has(i)
	if role == "saeen":
		return tiles[i] == S_TILLED and _pick_seed() != ""
	return false


func _is_claimed(i: int, me: Dictionary) -> bool:
	for other in pets:
		if other["id"] != me["id"] and other["target"] == i:
			return true
	return false


func _find_target(pet: Dictionary) -> int:
	var role: String = pet["role"]
	var ppos: Vector2 = pet["pos"]
	var best := -1
	var best_d := INF
	for i in worked:
		if not _pet_can_use(role, i):
			continue
		if _is_claimed(i, pet):
			continue
		var d := ppos.distance_to(_tile_center(i))
		if d < best_d:
			best_d = d
			best = i
	return best


func _pet_act(pet: Dictionary) -> void:
	var i: int = pet["target"]
	var role: String = pet["role"]
	if not _pet_can_use(role, i):
		return
	if role == "giessen":
		watered[i] = true
		_burst(_tile_center(i), "water")
		fxe("water", _tile_center(i), 0.6)
		if str(pet.get("fantasy", "")) != "":
			# Fantasy-Gießer: gießt auch Nachbarfelder (mult = Anzahl Felder)
			var left := int(pet["mult"]) - 1
			for nb in _neigh_tiles(i):
				if left > 0 and _pet_can_use("giessen", nb):
					watered[nb] = true
					_burst(_tile_center(nb), "water")
					fxe("water", _tile_center(nb), 0.6)
					left -= 1
	elif role == "ernten":
		_harvest(i, pet["mult"])
		if str(pet.get("fantasy", "")) == "goldgreif" and randf() < 0.3:
			var gc := randi_range(3, 12)
			coins += gc
			_float_text("+%d Münzen" % gc)
	elif role == "saeen":
		_plant(i, _pick_seed())
		_burst(_tile_center(i) + Vector2(0, 4), "dust")
		fxe("hoe", _tile_center(i), 0.6)
		if str(pet.get("fantasy", "")) != "":
			var left2 := int(pet["mult"]) - 1
			for nb2 in _neigh_tiles(i):
				if left2 > 0 and _pet_can_use("saeen", nb2):
					_plant(nb2, _pick_seed())
					left2 -= 1


func _neigh_tiles(i: int) -> Array:
	var out: Array = []
	for d in [1, -1, W, -W, W + 1, W - 1, -W + 1, -W - 1]:
		var n: int = i + int(d)
		if n >= 0 and n < tiles.size():
			out.append(n)
	return out


func _move_pet(pet: Dictionary, to: Vector2, speed: float, delta: float) -> bool:
	var pos: Vector2 = pet["pos"]
	var d := to - pos
	if d.length() <= maxf(2.0, speed * delta):
		pet["pos"] = to
		return true
	pet["moving"] = true
	if absf(d.x) > 1.0:
		pet["flip"] = d.x > 0.0  # Sprites schauen nach links
	pet["pos"] = pos + d.normalized() * speed * delta
	return false


var _animal_snd_t := 6.0


func _update_pets(delta: float) -> void:
	var night := day_time / DAY_LENGTH > 0.78
	_animal_snd_t -= delta
	if _animal_snd_t <= 0.0:
		_animal_snd_t = randf_range(7.0, 16.0)
		if not night and not dun and not indoor and area == "farm":
			for pet in pets:
				var pn: String = str(pet["name"])
				if (pn == "Kuh" or pn == "Huhn") and (pet["pos"] as Vector2).distance_to(player) < 110.0 and randf() < 0.6:
					_play("cz_cow_moo" if pn == "Kuh" else "cz_chicken_cluck", -12.0, randf_range(0.92, 1.08))
					break
	for pet in pets:
		pet["anim"] += delta
		pet["joy"] = maxf(0.0, float(pet["joy"]) - delta)
		var speed: float = float(pet["speed"]) * (1.0 + 0.1 * float(pet_hearts(pet)))
		pet["moving"] = false
		if float(pet["joy"]) > 0.0:
			continue
		if night and pet["target"] < 0:
			# nachts schlafen die Pets in der Nähe des Hauses
			var home := HOUSE_POS + Vector2(float(TEX_HOUSE.get_width()) * 0.5 + float(int(pet["id"]) % 5 - 2) * 18.0, float(TEX_HOUSE.get_height()) + 30.0 + float(int(pet["id"]) % 2) * 10.0)
			_move_pet(pet, home, speed * 0.6, delta)
			continue
		if pet["target"] >= 0:
			var arrived := _move_pet(pet, _tile_center(pet["target"]), speed, delta)
			if arrived:
				_pet_act(pet)
				pet["target"] = -1
				pet["cooldown"] = maxf(0.25, 1.0 - 0.15 * float(pet_hearts(pet)))
			continue
		pet["cooldown"] -= delta
		if pet["cooldown"] <= 0.0:
			pet["target"] = _find_target(pet)
			pet["cooldown"] = 0.8
			if pet["target"] < 0 and randf() < 0.35:
				pet["wander"] = player + Vector2(randf_range(-90.0, 90.0), randf_range(-60.0, 60.0))
		var wander: Vector2 = pet["wander"]
		if wander != Vector2.ZERO:
			if _move_pet(pet, wander, speed * 0.5, delta):
				pet["wander"] = Vector2.ZERO


# ---------------------------------------------------------------- Weltgenerierung

func _zone(tx: int, ty: int) -> String:
	for z in ZONES:
		var c: Vector2 = z["c"]
		var r: float = z["r"]
		if Vector2(tx, ty).distance_to(c) <= r:
			return z["n"]
	return "field"


func _decor_ok(tx: int, ty: int, allow_clear: bool) -> bool:
	if tx < 1 or ty < 1 or tx >= W - 1 or ty >= H - 1:
		return false
	var i := ty * W + tx
	if ground[i] != G_GRASS or solid[i] or occ.has(i):
		return false
	if START_PATCH.has_point(Vector2i(tx, ty)) or SHOP_AREA.has_point(Vector2i(tx, ty)):
		return false
	if town != null and town.reserved(tx, ty):
		return false
	if HOUSE_TILES.grow(2).has_point(Vector2i(tx, ty)):
		return false
	if not allow_clear and CLEAR.has_point(Vector2i(tx, ty)):
		return false
	return true


func _add_decor(kind: String, p: Vector2, v: int, block: bool) -> void:
	var hp: int = DECOR_HP[kind]
	decor.append({"k": kind, "p": p, "v": v, "hp": hp, "shake": 0.0, "ripe": true})
	for oi in _decor_tiles_of(kind, p):
		occ[oi] = true
	if block and not PASSABLE_DECOR.has(kind):
		for idx in _decor_tiles_of(kind, p):
			var ii: int = idx
			if ii >= 0 and ii < solid.size():
				solid[ii] = true


func _add_tree(tx: int, ty: int, rng: RandomNumberGenerator) -> void:
	var r := rng.randf()
	var kind := "tree1"
	if r < 0.5 and not dun:
		var p0 := Vector2(tx * T + 8 + rng.randi_range(-2, 2), (ty + 1) * T)
		var fpick: Array = [0, 0, 0, 1, 2, 3, 3, 4, 5, 6, 7, 8, 9, 10, 11, 8, 9, 10, 11]
		_add_decor("ftree", p0, int(fpick[rng.randi() % fpick.size()]), true)
		return
	if r < 0.5:
		r = rng.randf() * 0.5 + 0.5
	if r < 0.28:
		kind = "tree1"
	elif r < 0.56:
		kind = "tree2"
	elif r < 0.86:
		kind = "pine"
	else:
		kind = "apple"
	var p := Vector2(tx * T + 8 + rng.randi_range(-2, 2), (ty + 1) * T)
	_add_decor(kind, p, rng.randi() % 4, true)


func _gen_world() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261128
	var n := W * H
	ground.resize(n)
	ground.fill(G_GRASS)
	gvar.resize(n)
	solid.resize(n)
	solid.fill(false)
	for i in W * FH:
		gvar[i] = rng.randi() % 100
	var rng_s := RandomNumberGenerator.new()
	rng_s.seed = 4711
	for i in range(W * FH, n):
		gvar[i] = rng_s.randi() % 100

	# Teiche
	for pond in PONDS:
		for ty in H:
			for tx in W:
				var dx: float = (tx - float(pond[0])) / float(pond[2])
				var dy: float = (ty - float(pond[1])) / float(pond[3])
				if dx * dx + dy * dy <= 1.0:
					ground[ty * W + tx] = G_WATER
					solid[ty * W + tx] = true
	# Angelsteg: begehbar über dem Wasser
	for ty in range(DOCK_RECT.position.y, DOCK_RECT.end.y):
		for tx in range(DOCK_RECT.position.x, DOCK_RECT.end.x):
			solid[ty * W + tx] = false
	_gen_pond_life()

	# Wege: vom Haus nach unten, Hauptstraße quer durch die Karte
	for ty in range(23, 31):
		for tx in range(42, 44):
			ground[ty * W + tx] = G_PATH
	for ty in range(29, 31):
		for tx in range(1, W - 5):
			if ground[ty * W + tx] == G_GRASS:
				ground[ty * W + tx] = G_PATH

	# Verkaufskiste neben dem Haus
	_add_decor("box", Vector2(BOX_TILE.x * T + 8, (BOX_TILE.y + 1) * T), 0, true)

	# Lagerfeuer zum Kochen
	stove_pos = Vector2(STOVE_TILE.x * T + 8, (STOVE_TILE.y + 1) * T)
	_add_decor("stove", stove_pos, 0, true)

	# Der Händler steht jetzt auf dem Marktplatz in Sonnental (town.gd)

	# Haus
	for ty in range(HOUSE_TILES.position.y, HOUSE_TILES.end.y):
		for tx in range(HOUSE_TILES.position.x, HOUSE_TILES.end.x):
			solid[ty * W + tx] = true

	town.gen(0)

	# Waldrand
	for ty in range(0, FH, 2):
		for tx in range(0, W, 2):
			if tx < 6 or tx >= W - 6 or ty < 6 or ty >= FH - 5:
				var ttx := tx + rng.randi_range(0, 1)
				var tty := ty + rng.randi_range(0, 1)
				if _decor_ok(ttx, tty, true):
					_add_tree(ttx, tty, rng)

	_east_forest(rng)

	# Baumgruppen
	for g in 18:
		var cx := rng.randi_range(8, W - 9)
		var cy := rng.randi_range(8, FH - 8)
		if CLEAR.grow(3).has_point(Vector2i(cx, cy)):
			continue
		for k in rng.randi_range(5, 12):
			var gtx := cx + rng.randi_range(-4, 4)
			var gty := cy + rng.randi_range(-3, 3)
			if _decor_ok(gtx, gty, false):
				_add_tree(gtx, gty, rng)

	# Gelände: Unkraut, Steine, Büsche, Stämme, Bäume, Pilze - alles muss zum Anbauen erst freigeräumt werden
	for ty in range(3, FH - 3):
		for tx in range(3, W - 3):
			if not _decor_ok(tx, ty, true):
				continue
			var zone := _zone(tx, ty)
			var in_clear := CLEAR.has_point(Vector2i(tx, ty))
			var dens := 0.30
			if in_clear:
				dens = 0.22
			if zone == "quarry":
				dens = 0.38
			elif zone == "meadow":
				dens = 0.5
			elif zone == "grove":
				dens = 0.4
			elif zone == "berry":
				dens = 0.24
			if rng.randf() > dens:
				continue
			_place_scatter(zone, tx, ty, rng, in_clear)


func _east_forest(rng: RandomNumberGenerator) -> void:
	# Waldstreifen zwischen Hof und Stadt (die Straße bleibt frei) und rund um die Stadt
	for ty in range(0, FH, 2):
		for tx in range(88, W, 2):
			if tx < 98 or tx >= 142 or ty < 12 or ty >= 50:
				var ttx := tx + rng.randi_range(0, 1)
				var tty := ty + rng.randi_range(0, 1)
				if _decor_ok(ttx, tty, true):
					_add_tree(ttx, tty, rng)


func _pick_kind(table: Array, rng: RandomNumberGenerator) -> String:
	var total := 0.0
	for e in table:
		total += float(e[1])
	var r := rng.randf() * total
	for e in table:
		r -= float(e[1])
		if r <= 0.0:
			return e[0]
	return "bush"


func _place_scatter(zone: String, tx: int, ty: int, rng: RandomNumberGenerator, in_clear: bool) -> void:
	var table: Array
	if zone == "quarry":
		table = [["rock", 40], ["boulder", 22], ["bush", 12], ["stump", 4], ["flower", 6], ["pine", 6]]
	elif zone == "meadow":
		table = [["flower", 70], ["bush", 18], ["bush2", 4], ["berry_r", 3], ["berry_o", 3], ["tree1", 2]]
	elif zone == "grove":
		table = [["tree", 40], ["mushroom", 28], ["log", 8], ["stump", 8], ["bush", 10], ["bush2", 6]]
	elif zone == "berry":
		table = [["berry_r", 22], ["berry_o", 22], ["bush2", 14], ["flower", 22], ["tree", 10], ["bush", 10]]
	elif in_clear:
		table = [["bush", 36], ["flower", 6], ["rock", 14], ["boulder", 4], ["stump", 7], ["log", 5],
				["bush2", 6], ["tree", 11], ["berry_r", 2], ["mushroom", 1]]
	else:
		table = [["bush", 20], ["flower", 6], ["rock", 9], ["boulder", 3], ["stump", 5], ["log", 4],
				["bush2", 7], ["tree", 42], ["berry_r", 2], ["berry_o", 2]]
	var kind := _pick_kind(table, rng)
	var base := Vector2(tx * T + 8, (ty + 1) * T)
	if kind == "tree":
		_add_tree(tx, ty, rng)
	elif kind == "boulder":
		if _decor_ok(tx + 1, ty, true):
			_add_decor("boulder", Vector2((tx + 1) * T, (ty + 1) * T), rng.randi() % 6, true)
		else:
			_add_decor("rock", base, rng.randi() % 6, true)
	elif kind == "rock":
		_add_decor("rock", base, rng.randi() % 6, true)
	elif kind == "bush":
		_add_decor("bush", base, rng.randi() % BUSH_CELLS.size(), false)
	elif kind == "flower":
		_add_decor("flower", base, rng.randi() % FLOWER_CELLS.size(), false)
	elif kind == "mushroom":
		_add_decor("mushroom", base, rng.randi() % 4, false)
	elif kind == "stump":
		_add_decor("stump", base, rng.randi() % STUMP_CELLS.size(), true)
	elif kind == "tree1" or kind == "pine":
		_add_decor(kind, base, rng.randi() % 4, true)
	else:
		_add_decor(kind, base, rng.randi() % 4, true)


# ---------------------------------------------------------------- Demo-Lauf (CI: Screenshots und Ton)

const DEMO_SOUNDS := ["dig", "water", "plant", "harvest", "buy", "step1", "step2", "bird", "hatch",
		"select", "nope", "chop", "stone", "menu"]


func _demo_warp(w: Vector2) -> void:
	var vs := get_viewport().get_visible_rect().size
	get_viewport().warp_mouse((w - cam.get_screen_center_position()) + vs * 0.5)


func _demo_key(k: int, down: bool) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = k
	ev.keycode = k
	ev.pressed = down
	Input.parse_input_event(ev)


# Stadtleben testen (DEMO_TOWN=1)
func _demo_town(f: int) -> void:
	if f == 2:
		player = Vector2(126 * T, 50 * T)
		area = "town"
		_apply_cam_limits_to(cam)
		day_time = DAY_LENGTH * 0.05
		season = 2
	elif f == 10:
		day_time = DAY_LENGTH * 0.3
	elif f == 300:
		_demo_shot("t1_town")
		wild.gust = 1.0
		player = Vector2(110 * T, 31 * T)
	elif f == 420:
		_demo_shot("t2_town_later")
		var ff: Dictionary = folk.folk[0]
		player = (ff["p"] as Vector2) + Vector2(14, 4)
	elif f == 450:
		_demo_shot("t3_talk")
		get_tree().quit()


# Tiefen-Höhle testen (DEMO_DEPTH=1)
func _demo_depth(f: int) -> void:
	if f == 2:
		weapons = ["rost", "rubin", "mond", "smaragd", "hammer"]
		weapon = "mond"
		_enter_dungeon(4242)
	elif f == 20:
		for en in dungeon.enemies:
			if en["boss"]:
				player = (en["p"] as Vector2) + Vector2(-20, 0)
				dungeon._damage_enemy(en, 9999.0, Vector2.RIGHT)
		cam.position = player
		cam.reset_smoothing()
	elif f == 90:
		_demo_shot("d1_boss_down")
		player = dungeon.descend_pos + Vector2(0, 10)
	elif f == 100:
		_demo_shot("d2_portal")
		_interact()
	elif f == 150:
		_demo_shot("d3_floor2")
	elif f == 170:
		_go_floor(10)
	elif f == 200:
		_demo_shot("d4_floor10")
		for en in dungeon.enemies:
			if en.get("elite", false) or en["boss"]:
				player = (en["p"] as Vector2) + Vector2(-40, 0)
				cam.position = player
				cam.reset_smoothing()
				break
	elif f == 215:
		_demo_shot("d5_elite")
		stats["kills"] = 60
		_check_achievements()
	elif f == 225:
		_demo_shot("d6_toast")
		var vs := get_viewport().get_visible_rect().size
		var n := weapons.size()
		var w := n * 22.0 + 8.0
		get_viewport().warp_mouse(Vector2((vs.x - w) * 0.5 + 5.0 + 4 * 22.0 + 9.0, vs.y - 30.0 + 13.0))
	elif f == 235:
		_demo_shot("d7_wtip")
		menu_open = true
		menu_page = "achievements"
	elif f == 250:
		_demo_shot("d8_achievements")
		get_tree().quit()


# Waffen-Optik testen (DEMO_WEAPON=1)
func _demo_weapon(f: int) -> void:
	var ws := ["rost", "flamme", "frost", "hammer", "sternen", "schatten"]
	if f == 2:
		weapons = ws.duplicate()
		_enter_dungeon(4242)
		for en in dungeon.enemies:
			en["p"] = Vector2(-99999, -99999)
	var k := (f - 20) / 16
	if f < 20 or k >= ws.size() + 1:
		if k >= ws.size() + 1:
			get_tree().quit()
		return
	var ph := (f - 20) % 16
	if k == ws.size():
		if ph == 1:
			weapon = "flamme"
			act_anim = ""
		elif ph == 8:
			_demo_shot("w_idle")
		return
	if ph == 0:
		weapon = ws[k]
		face = Vector2(1, 0)
		face_left = false
		act_anim = "attack"
		act_t = 0.0
	if ph == 7:
		_demo_shot("w_%s" % ws[k])


# Kurzer Test für das Pferd (DEMO_HORSE=1)
func _demo_horse(f: int) -> void:
	if f == 2:
		coins = 900
		player = Vector2(43 * T + 8, 28 * T)
		day_time = DAY_LENGTH * 0.35
		shop_mode = "shop"
		var its := _shop_items()
		for k in its.size():
			if its[k]["kind"] == "horse" and its[k]["key"] == "brown":
				_shop_buy(k)
				break
	elif f == 30:
		_demo_shot("h1_bought")
		player = horse_pos + Vector2(-10, 0)
		_interact()
	elif f == 40:
		_demo_shot("h2_mount")
		_demo_key(KEY_A, true)
	elif f == 60:
		_demo_shot("h3_ride")
		_demo_key(KEY_SHIFT, true)
	elif f == 75:
		_demo_shot("h4_gallop")
		_demo_key(KEY_SHIFT, false)
		_demo_key(KEY_A, false)
	elif f == 80:
		_interact()
	elif f == 90:
		_demo_shot("h5_parked")
		menu_open = true
		menu_page = "shop"
		shop_mode = "shop"
		menu_sel = 6
	elif f == 100:
		_demo_shot("h6_shop")
		get_tree().quit()


# Kurzer Test für das Einrichten (DEMO_EDIT=1)
func _demo_edit(f: int) -> void:
	var io: Vector2 = interior.ORIGIN
	var sofa_w: Vector2 = io + Vector2(180, 112)
	if f == 2:
		coins = 900
		wood = 80
		enter_house()
		day_time = DAY_LENGTH * 0.3
	elif f == 30:
		start_edit()
		_demo_warp((sofa_w))
	elif f == 40:
		_demo_shot("e1_hover")
		interior.edit_click(sofa_w)
		_demo_warp((interior.ORIGIN + Vector2(90, 180)))
	elif f == 50:
		_demo_shot("e2_held")
		interior.edit_click(interior.ORIGIN + Vector2(90, 180))
		edit_tab = 1
		_demo_warp((interior.ORIGIN + Vector2(220, 200)))
	elif f == 60:
		_edit_ui({"t": "eslot", "i": 19})
		_edit_ui({"t": "eslot", "i": 36})
		edit_tab = 0
	elif f == 70:
		_demo_shot("e3_shop")
		interior.take_from_store("pl_sofa_red")
		_demo_warp((interior.ORIGIN + Vector2(200, 40)))
	elif f == 80:
		_demo_shot("e4_bad_spot")
		interior.edit_click(interior.ORIGIN + Vector2(220, 150))
		interior.take_from_store("pl_rug_carpet")
		interior.edit_click(interior.ORIGIN + Vector2(100, 200))
		edit_tab = 2
		interior.floor_i = 2
		interior.wall_i = 1
	elif f == 92:
		_demo_shot("e5_styles")
		end_edit()
	elif f == 110:
		_demo_shot("e6_done")
		get_tree().quit()


# Kurzer Test nur für die Jahreszeiten-Deko (DEMO_SEASON=1)
func _demo_season(f: int) -> void:
	var steps := [[2, Vector2(43 * T + 8, 27 * T), 0.35, "s1_autumn_farm"], [2, Vector2(43 * T + 8, 27 * T), 0.9, "s2_autumn_night"],
		[3, Vector2(43 * T + 8, 27 * T), 0.35, "s3_winter_farm"], [3, Vector2(43 * T + 8, 27 * T), 0.9, "s4_winter_night"],
		[2, Vector2(126 * T, 50 * T), 0.85, "s5_autumn_town"], [3, Vector2(126 * T, 50 * T), 0.85, "s6_winter_town"]]
	var k := f / 30
	if k >= steps.size():
		get_tree().quit()
		return
	var st: Array = steps[k]
	if f % 30 == 1:
		season = int(st[0])
		player = st[1]
		day_time = DAY_LENGTH * float(st[2])
		if player.x > 96 * T:
			area = "town"
		else:
			area = "farm"
		_apply_cam_limits_to(cam)
		cam.position = player
		cam.reset_smoothing()
	elif f % 30 == 25:
		_demo_shot(str(st[3]))


func _demo_shot(shot_name: String) -> void:
	var dir := OS.get_environment("SHOT_DIR")
	if dir == "":
		dir = "/tmp"
	var img := get_viewport().get_texture().get_image()
	img.save_png("%s/%s.png" % [dir, shot_name])
	print("DEMO shot %s" % shot_name)


func _demo_nearest_tree() -> int:
	var best := -1
	var best_d := INF
	for n in decor.size():
		var k: String = decor[n]["k"]
		if k != "tree1" and k != "tree2":
			continue
		var p: Vector2 = decor[n]["p"]
		var d := p.distance_to(player)
		if d < best_d:
			best_d = d
			best = n
	return best


## Zufallstest: drückt wild Tasten, klickt Menüs, wechselt Orte. Findet Abstürze und Skriptfehler.
var _fz_keys := [KEY_E, KEY_E, KEY_F, KEY_SPACE, KEY_Q, KEY_R, KEY_I, KEY_M, KEY_G, KEY_B, KEY_C, KEY_H, KEY_J, KEY_K, KEY_N,
		KEY_P, KEY_V, KEY_X, KEY_T, KEY_TAB, KEY_ESCAPE, KEY_ENTER, KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_9, KEY_0, KEY_W, KEY_A, KEY_S, KEY_D,
		KEY_U, KEY_L, KEY_O, KEY_Y, KEY_Z, KEY_BACKSPACE, KEY_MINUS, KEY_EQUAL]
var _fz_move := KEY_NONE
var _fz_scene := -1


func _demo_fuzz(f: int) -> void:
	var total := int(OS.get_environment("FUZZ_FRAMES")) if OS.get_environment("FUZZ_FRAMES") != "" else 6000
	if f == 0:
		seed(int(OS.get_environment("DEMO_FUZZ")))
		admin_on = true
		coins = 99999
	if f >= total:
		print("FUZZ ENDE frame=%d area=%s dun=%s indoor=%s" % [f, area, str(dun), str(indoor)])
		get_tree().quit()
		return
	if f % 400 == 200:
		print("FUZZ hits=%d menu=%s page=%s" % [hud.hits.size(), str(menu_open), menu_page])
	var sc := f / 400
	if sc != _fz_scene:
		_fz_scene = sc
		menu_open = false
		dlg = {}
		cine = {}
		if dun:
			gruft2d = false
			_leave_dungeon()
		if indoor:
			leave_house()
		var pick := sc % 12
		print("FUZZ szene %d -> %d" % [sc, pick])
		match pick:
			0:
				pass
			1:
				enter_house()
			2:
				_set_area("town")
			3:
				_enter_dungeon(randi(), true, false, false, "wood")
			4:
				_enter_dungeon(randi())
			5:
				_enter_dungeon(randi(), false, true)
			6:
				_enter_dungeon(randi(), false, false, true)
			7:
				_start_gruft_2d()
			8:
				_set_area("shore")
			9:
				_set_area("desert")
			10:
				_set_area("graveyard")
			11:
				enter_house()
				menu_open = true
				menu_page = "vault"
	if f % 7 == 0:
		if _fz_move != KEY_NONE:
			var up := InputEventKey.new()
			up.physical_keycode = _fz_move
			up.keycode = _fz_move
			up.pressed = false
			Input.parse_input_event(up)
		_fz_move = [KEY_W, KEY_A, KEY_S, KEY_D, KEY_NONE][randi() % 5]
		if _fz_move != KEY_NONE:
			var dn := InputEventKey.new()
			dn.physical_keycode = _fz_move
			dn.keycode = _fz_move
			dn.pressed = true
			Input.parse_input_event(dn)
	if menu_open and menu_page == "main" and (menu_sel == 9 or menu_sel == 12 or menu_sel == 6):
		menu_sel = 0
	if f % 3 == 0:
		var k: int = _fz_keys[randi() % _fz_keys.size()]
		if not (k == KEY_ESCAPE and not menu_open and randf() < 0.8):
			_on_key(k)
	if menu_open and f % 5 == 0 and not hud.hits.is_empty() and randf() < 0.6:
		var hh: Dictionary = hud.hits[randi() % hud.hits.size()]
		var bad: bool = menu_page == "main" and (str(hh["t"]) == "menu" or str(hh["t"]) == "row") and int(hh["i"]) in [6, 9, 12]
		if not bad and (str(hh.get("t", "")) != "close" or randf() < 0.3):
			ui_click(hh)
			if menu_open and menu_page == "main" and (menu_sel == 9 or menu_sel == 12 or menu_sel == 6):
				menu_sel = 0
	if f % 11 == 0 and not menu_open:
		var mb := InputEventMouseButton.new()
		mb.button_index = MOUSE_BUTTON_LEFT if randf() < 0.7 else MOUSE_BUTTON_RIGHT
		mb.pressed = true
		mb.position = Vector2(randf() * 640.0, randf() * 360.0)
		_unhandled_input(mb)
	if hp < 4 and randf() < 0.98:
		hp = hp_max


func _demo_step() -> void:
	var f := _demo_frame
	_demo_frame += 1
	if OS.get_environment("DEMO_COOPHOST") != "":
		var ct := Vector2i(int(player.x / 16.0) + 2, int(player.y / 16.0) + 2)
		var ci := ct.y * W + ct.x
		if f == 5:
			Coop.my_name = "Papa"
			Coop.host()
		elif f == 300:
			tiles[ci] = S_PLANTED
			crop_type[ci] = "karotte"
			growth[ci] = 5.0
			watered[ci] = true
			if not worked.has(ci):
				_mark_worked(ci)
			print("HOST planted ", ci)
		elif f == 320:
			for n in decor.size():
				if str(decor[n]["k"]) == "boulder" or str(decor[n]["k"]) == "rock":
					print("HOST removes ", decor[n]["k"], " ", decor[n]["p"])
					_remove_decor(n)
					break
		elif f == 380 and OS.get_environment("COOP_WILD") != "":
			_place_wild_spots()
			wildnis.enter()
			player = wildnis.ORIGIN + Vector2(5 * 16, 12 * 16)
			wildnis.mobs.clear()
			wildnis._add_mob("wolf", player + Vector2(60, 0), false)
			wildnis._add_mob("deer", player + Vector2(-60, 20), false)
			hp_max = 200
			hp = 200
			print("HOST in wild, mobs ", wildnis.mobs.size())
		elif f == 380 and OS.get_environment("COOP_DUN") != "":
			_set_area("dungeon")
			_go_floor(2)
			hp_max = 400
			hp = 400
			print("HOST dun ", dungeon.inst_key(), " enemies ", dungeon.enemies.size())
		elif f > 380 and f < 780 and f % 40 == 0 and OS.get_environment("COOP_DUN") != "":
			hp = hp_max
			var al := 0
			for e in dungeon.enemies:
				if e["st"] != "dead":
					al += 1
			print("HOST f%d master %s party %d alive %d kills %d coins %d" % [f, dungeon._master, dungeon._party.size(), al, dungeon.kills, coins])
			if f == 600:
				_demo_shot("co_hdun")
		elif f == 760 and OS.get_environment("COOP_WILD") != "":
			var hp0 := []
			for mm in wildnis.mobs:
				hp0.append([mm["kind"], snappedf(float(mm["hp"]), 0.1), mm["st"]])
			print("HOST wild mobs after guest hits ", hp0, " my hp ", hp)
			_demo_shot("co_hwild")
		elif f == 520:
			print("HOST players ", Coop.players.size(), " ", Coop.roster(), " tile5145 ", tiles[5145], " ", crop_type[5145])
			_demo_shot("co_host")
		elif f == 560 and OS.get_environment("COOP_WILD") == "" and OS.get_environment("COOP_DUN") == "":
			menu_open = true
			menu_page = "coop"
		elif f == 575 and OS.get_environment("COOP_WILD") == "" and OS.get_environment("COOP_DUN") == "":
			_demo_shot("co_menu")
			get_tree().quit()
		elif f == 800:
			get_tree().quit()
		return
	if OS.get_environment("DEMO_COOPGUEST") != "":
		if not Coop.is_guest():
			if Coop.status == "Koop beendet":
				if f == 30:
					print("GUEST left ok, area ", area, " slot ", cur_slot)
					get_tree().quit()
				return
			if f == 60:
				Coop.my_name = "Sohn"
				Coop.join("127.0.0.1")
			elif f == 900:
				print("GUEST never joined: ", Coop.status)
				get_tree().quit()
			return
		if f == 5:
			print("GUEST joined, day ", day, " decor ", decor.size(), " area ", area)
			player += Vector2(36, 6)
		elif f == 360:
			var ok := 0
			for wi in worked:
				if tiles[wi] == S_PLANTED and crop_type[wi] == "karotte":
					ok += 1
			print("GUEST sees planted karotte: ", ok, " decor ", decor.size(), " players ", Coop.players.size(), " tile5145 ", tiles[5145], " ", crop_type[5145])
			_demo_shot("co_guest")
		elif f == 420 and OS.get_environment("COOP_WILD") != "":
			_place_wild_spots()
			wildnis.enter()
			player = wildnis.ORIGIN + Vector2(5 * 16 + 30, 12 * 16)
			hp_max = 200
			hp = 200
		elif f > 470 and f < 640 and f % 15 == 0 and OS.get_environment("COOP_WILD") != "":
			var rc := 0
			for rl in wildnis.rmobs.values():
				rc += (rl as Array).size()
			var tg: Dictionary = {}
			for rl in wildnis.rmobs.values():
				for rm in rl:
					if str(rm["kind"]) == "wolf" and rm["st"] != "dead":
						tg = rm
			if not tg.is_empty():
				Coop.hit_remote(int(tg["owner"]), str(tg["id"]), 3.0, player)
			if f == 480 or f == 630:
				print("GUEST remote mobs ", rc, " wolf hp ", tg.get("hp", -1), " meat ", forage.get("fleisch", 0), " coins ", coins)
		elif f == 440 and OS.get_environment("COOP_DUN") != "":
			coop_goto(1)
			hp_max = 400
			hp = 400
			print("GUEST dun ", dungeon.inst_key(), " enemies ", dungeon.enemies.size(), " dist to host ", player.distance_to(Vector2(float(Coop.players[1]["st"][0]), float(Coop.players[1]["st"][1]))))
		elif f > 460 and f < 740 and OS.get_environment("COOP_DUN") != "":
			hp = hp_max
			if f % 6 == 0:
				var best: Dictionary = {}
				for e in dungeon.enemies:
					if e["st"] != "dead" and not dungeon.KINDS[e["kind"]].has("peaceful") and not e["boss"]:
						if best.is_empty() or (e["p"] as Vector2).distance_to(player) < (best["p"] as Vector2).distance_to(player):
							best = e
				if not best.is_empty():
					player = (best["p"] as Vector2) + Vector2(-10, 0)
					face = Vector2(1, 0)
					dungeon._player_hit()
			if f % 40 == 0:
				var al2 := 0
				for e in dungeon.enemies:
					if e["st"] != "dead":
						al2 += 1
				print("GUEST f%d master %s party %d alive %d kills %d coins %d" % [f, dungeon._master, dungeon._party.size(), al2, dungeon.kills, coins])
			if f == 560:
				_demo_shot("co_gdun")
		elif f == 740 and OS.get_environment("COOP_DUN") != "":
			Coop.leave()
		elif f == 650 and OS.get_environment("COOP_WILD") != "":
			_demo_shot("co_gwild")
		elif f == 700 and OS.get_environment("COOP_WILD") != "":
			Coop.leave()
		elif f == 600 and OS.get_environment("COOP_WILD") == "" and OS.get_environment("COOP_DUN") == "":
			Coop.leave()
		return
	if OS.get_environment("DEMO_FUZZ") != "":
		_demo_fuzz(f)
		return
	if OS.get_environment("DEMO_SEASON") != "":
		_demo_season(f)
		return
	if OS.get_environment("DEMO_TOWNMAP") != "":
		# Übersicht der ganzen Stadt: Kacheln abfotografieren (tools/stitch)
		if f == 2:
			outline_on = OS.get_environment("DEMO_NOOUTLINE") == ""
			area = "town"
			_apply_cam_limits_to(cam)
			day_time = DAY_LENGTH * 0.3
			season = int(OS.get_environment("DEMO_SEASON")) if OS.get_environment("DEMO_SEASON") != "" else 0
			hud.visible = false
			for hc in hud.get_parent().get_children():
				hc.visible = false
		elif f >= 20 and (f - 20) % 12 == 0:
			var k: int = (f - 20) / 12
			if k >= 17:
				get_tree().quit()
				return
			if k > 0:
				var kp: int = k - 1
				_demo_shot("tm_%d_%d" % [kp % 2, kp / 2])
			if k < 16:
				player = Vector2(96 * 16 + 320 + (k % 2) * 224, 6 * 16 + 180 + (k / 2) * 360)
				cam.position = player
				cam.reset_smoothing()
		return
	if OS.get_environment("DEMO_TOWN") != "":
		_demo_town(f)
		return
	if OS.get_environment("DEMO_WEAPON") != "":
		_demo_weapon(f)
		return
	if OS.get_environment("DEMO_JUMP") != "":
		if f == 2:
			var best := Vector2i(-1, -1)
			for fp in town.fence.keys():
				var fv: Vector2i = fp
				if fv.x > 30 and fv.x < 70 and fv.y > 20 and fv.y < 40 and not solid[(fv.y + 1) * W + fv.x] and not solid[(fv.y - 1) * W + fv.x] and not town.fence.has(fv + Vector2i(0, 1)) and not town.fence.has(fv + Vector2i(0, -1)):
					best = fv
					break
			print("JUMP fence ", best)
			player = Vector2(best.x * T + 8, (best.y + 1) * T + 12)
			face = Vector2(0, -1)
			cam.position = player
			cam.reset_smoothing()
		elif f == 20:
			_demo_shot("j0_before")
			jump()
		elif f > 20 and f < 60:
			var np := player + Vector2(0, -1.6)
			if not _pblocked(np):
				player = np
			moving = jump_t > 0.0
			if f == 27:
				_demo_shot("j1_air")
		elif f == 62:
			moving = false
			print("JUMP after y=", player.y / T, " blocked=", _blocked(player))
			_demo_shot("j2_landed")
			# Baum: blockiert nicht mehr
			var nb := 0
			var nt := 0
			for d in decor:
				if PASSABLE_DECOR.has(str(d["k"])):
					var tp: Vector2 = d["p"]
					nt += 1
					if _blocked(tp + Vector2(0, -6)):
						nb += 1
						if nb < 4:
							var ti := floori((tp.y - 6.0) / T) * W + floori(tp.x / T)
							print("JUMP blocked ", d["k"], " ", tp / T, " fence=", town.fence.has(Vector2i(floori(tp.x / T), floori((tp.y - 6.0) / T))), " water=", ground[ti] == G_WATER)
			print("JUMP decor blocked ", nb, "/", nt)
			idle_t = 7.0
		elif f == 75:
			_demo_shot("j3_waiting")
			selected = 0
		elif f == 85:
			_demo_shot("j4_hoe")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_GRUFT") != "":
		if f == 2:
			deep_max = 5
			player = GRUFT_POS + Vector2(0, 24)
			cam.position = player
			cam.reset_smoothing()
			day_time = DAY_LENGTH * 0.8
		elif f == 30:
			_demo_shot("g1_gate")
		elif f == 32:
			start_gruft()
		elif f == 90:
			_demo_shot("g2_start")
		elif f == 92:
			print("GRUFT2D ", gruft2d, " gruft3d ", gruft != null)
		elif f == 130:
			_demo_shot("g3_2d")
		elif f == 135:
			get_tree().quit()
		return
	if OS.get_environment("DEMO_WERK") != "":
		if f == 2:
			for wid in werk.ORDER:
				werk.build(wid)
			harvest_inv["weizen"] = 3
			harvest_inv["kartoffel"] = 6
			forage["pilz"] = 3
			forage["pfifferling"] = 2
			forage["steinpilz"] = 1
			forage["trueffel"] = 1
			forage["juwel"] = 2
			forage["forelle"] = 3
			forage["milch"] = 2
			forage["goldfisch"] = 1
			forage["wolle"] = 3
			forage["milch"] = 4
			harvest_inv["karotte"] = 8
			werk.interact("ofen")
			werk.interact("konserve")
			werk.interact("webstuhl")
			werk.interact("kompost")
			werk.state["kaese"]["ready"] = true
			werk.state["labor"]["ready"] = true
			player = Vector2(1080, 29 * T + 4)
			cam.position = player
			cam.reset_smoothing()
			day_time = DAY_LENGTH * 0.35
		elif f == 40:
			_demo_shot("w1_day")
		elif f == 45:
			player = Vector2(1118, 28 * T + 2)
		elif f == 60:
			_demo_shot("w2_hint")
		elif f == 62:
			day_time = DAY_LENGTH * 0.88
		elif f == 80:
			_demo_shot("w3_night")
		elif f == 82:
			open_build_menu()
		elif f == 95:
			menu_sel = 5
		elif f == 100:
			_demo_shot("w4_menu")
		elif f == 102:
			menu_open = false
			menu_page = "achievements"
			menu_open = true
		elif f == 115:
			_demo_shot("w5_ach")
		elif f == 120:
			get_tree().quit()
		return
	if OS.get_environment("DEMO_SPACE") != "":
		if f == 2:
			player = Vector2(43 * T + 8, 30 * T)
			day_time = DAY_LENGTH * 0.75
			meteor_roll = -1
			meteor_seen = false
			day = 5
			_calendar()
		elif f == 25:
			_demo_shot("m1_fall")
		elif f == 90:
			player = meteor_pos + Vector2(0, 26)
			cam.position = player
			cam.reset_smoothing()
		elif f == 100:
			_demo_shot("m2_crater")
			_enter_dungeon(4242, false, false, true)
		elif f == 130:
			_demo_shot("m3_station")
			if not dungeon.holos.is_empty():
				dungeon.enemies.append({})
				dungeon.enemies.pop_back()
				dungeon._spawn_enemy("turret", (dungeon.holos[0]["p"] as Vector2) + Vector2(40, 10), false)
			for en in dungeon.enemies:
				if en["kind"] == "turret":
					player = (en["p"] as Vector2) + Vector2(-70, 20)
					en["st"] = "chase"
					cam.position = player
					cam.reset_smoothing()
					break
		elif f == 160:
			_demo_shot("m4_fight")
			for en2 in dungeon.enemies:
				if en2["boss"]:
					player = (en2["p"] as Vector2) + Vector2(-70, 0)
					en2["st"] = "chase"
					cam.position = player
					cam.reset_smoothing()
		elif f == 200:
			_demo_shot("m5_boss")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_PETS") != "":
		if f == 2:
			day_time = DAY_LENGTH * 0.35
			for k in 4:
				_spawn_pet(Vector2(43 * T + 8, 33 * T) + Vector2(k * 22 - 30, 20))
			pets[0]["love"] = 100.0
			pets[1]["love"] = 45.0
			player = (pets[1]["pos"] as Vector2) + Vector2(-12, 0)
			harvest_inv["karotte"] = 3
		elif f == 20:
			for pt in pets:
				pt["target"] = -1
				pt["cooldown"] = 99.0
			_interact()
		elif f == 32:
			_demo_shot("p1_pet")
			menu_open = true
			menu_page = "inventory"
		elif f == 50:
			_demo_shot("p2_inv")
			menu_open = false
			day_time = DAY_LENGTH * 0.85
		elif f == 120:
			_demo_shot("p3_night")
			potions = {"heil": 2, "energie": 1, "schutz": 0}
			weapons = ["rost", "flamme", "frost"]
			weapon = "flamme"
			_enter_dungeon(4242)
			mana = 20.0
			get_viewport().warp_mouse(get_viewport().get_visible_rect().size * 0.5 + Vector2(190, 330))
		elif f == 150:
			_demo_shot("p4_bar")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_TITLE") != "":
		if f == 60:
			_demo_shot("ti_1")
		elif f == 120:
			_demo_shot("ti_2")
			title_sel = 0
			_title_key(KEY_E)
		elif f == 170:
			_demo_shot("ti_3")
			title_sel = 1
		elif f == 200:
			_demo_shot("ti_4")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_SPELL") != "":
		var ks := ["rubin", "frost", "smaragd", "mond", "schatten", "rost"]
		if f == 2:
			weapons = ks.duplicate()
			_enter_dungeon(4242)
			var r0: Rect2i = dungeon.rooms[dungeon.boss_room]
			player = dungeon._wpos(r0.position.x + 1, r0.position.y + r0.size.y / 2)
			cam.position = player
			cam.reset_smoothing()
		var k := (f - 10) / 30
		if f < 10:
			return
		if k >= ks.size():
			get_tree().quit()
			return
		var ph := (f - 10) % 30
		if ph == 0:
			weapon = ks[k]
			mana = hero.mana_max()
			get_viewport().warp_mouse(get_viewport().get_visible_rect().size * 0.5 + Vector2(160, 0))
			cast_special()
		elif ph == (14 if ks[k] != "schatten" else 20):
			_demo_shot("sp_%s" % ks[k])
		return
	if OS.get_environment("DEMO_SUB") != "":
		if f == 2:
			admin_on = true
			_enter_dungeon(555, true, false, false, "shore")
		elif f == 14:
			_demo_shot("sb1_banner")
			player = dungeon.portal_pos() + Vector2(0, 30)
			cam.position = player
			cam.reset_smoothing()
		elif f == 30:
			_demo_shot("sb2_stairs")
			_next_sub()
		elif f == 50:
			_demo_shot("sb3_sub2")
			dungeon.gen(556, true, false, 1, false, "shore", 5)
			_area_banner()
			player = dungeon.spawn + Vector2(0, 22)
			cam.position = player
			cam.reset_smoothing()
		elif f == 64:
			_demo_shot("sb4_final")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_WORLD") != "":
		if f == 2:
			admin_on = true
			quest_i = 20
			_set_area("town")
			player = Vector2(135.0 * 16.0, 32.0 * 16.0)
			cam.position = player
			cam.reset_smoothing()
		elif f == 14:
			_demo_shot("w1_church")
			player = Vector2(135.0 * 16.0, 19.0 * 16.0)
			cam.position = player
			cam.reset_smoothing()
		elif f == 26:
			_demo_shot("w2_graveback")
			player = Vector2(122.0 * 16.0, 156.0 * 16.0)
			cam.position = player
			cam.reset_smoothing()
		elif f == 38:
			_demo_shot("w3_south")
			player = Vector2(145.0 * 16.0, 18.0 * 16.0)
			cam.position = player
			cam.reset_smoothing()
		elif f == 50:
			_demo_shot("w4_east")
			player = Vector2(120.0 * 16.0, 161.0 * 16.0)
			_exit_try("shore", player + Vector2(0, -56))
		elif f == 120:
			_demo_shot("w5_shore_via_exit")
			_enter_dungeon(777, true, false, false, "graveyard")
		elif f == 170:
			_demo_shot("w6_graveyard")
			_enter_dungeon(778, true, false, false, "desert")
		elif f == 230:
			_demo_shot("w7_desert")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_PROBE") != "":
		if f == 3:
			for ty in [14, 11, 8, 6, 5, 20, 21, 23, 160, 162, 164, 166]:
				var row := ""
				for tx in range(90, 150):
					var i2: int = ty * W + tx
					row += "#" if solid[i2] else ("o" if occ.has(i2) else ".")
				print("PROBE ", ty, " ", row)
			get_tree().quit()
		return
	if OS.get_environment("DEMO_STORY") != "":
		if f == 2:
			quest_i = 20
			stats["gebaut"] = 5
			area = "town"
			_story_talk("fiona")
			dlg["i"] = (dlg["lines"] as Array).size() - 1
			dlg["t"] = 99.0
		elif f == 14:
			_demo_shot("s1_choice")
			_dlg_pick(0)
		elif f == 40:
			_demo_shot("s2_cine")
		elif f == 75:
			cine = {}
			_demo_shot("s3_after")
			cine_start("desert", ["Hinter den Dünen flimmert die Hitze.", "Kakteen werfen lange Schatten.", "Die Wüste steht dir offen."])
		elif f == 100:
			_demo_shot("s4_desert_cine")
			cine = {}
			admin_on = true
			menu_open = true
			menu_page = "travel"
			menu_sel = 3
		elif f == 115:
			_demo_shot("s5_travel")
			menu_open = false
			_start_trans("shore")
		elif f == 135:
			_demo_shot("s6_loading")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_BIOME") != "":
		if f == 2:
			_admin_unlock()
			menu_open = true
			menu_page = "travel"
			menu_sel = 3
		elif f == 12:
			_demo_shot("b1_travel")
			menu_page = "main"
			menu_sel = 13
		elif f == 22:
			_demo_shot("b2_menu")
			menu_open = false
			_enter_dungeon(4242, true, false, false, "shore")
		elif f == 60:
			_demo_shot("b3_shore")
		elif f == 62:
			_enter_dungeon(4243, true, false, false, "desert")
		elif f == 100:
			_demo_shot("b4_desert")
		elif f == 140:
			get_tree().quit()
		return
	if OS.get_environment("DEMO_BSKILL") != "":
		var bl := ["graveyard", "wood", "shore", "desert", "lava", "ice"]
		var bi := (f - 2) / 40
		if bi >= bl.size():
			get_tree().quit()
			return
		var bf := (f - 2) % 40
		hp = hp_max
		inv_t = 2.0
		if bf == 0:
			gruft2d = false
			if not dun:
				_enter_dungeon(5, true, false, false, str(bl[bi]))
			dungeon.gen(800 + bi, true, false, 1, false, str(bl[bi]), 5)
			for en in dungeon.enemies:
				if en["boss"]:
					player = (en["p"] as Vector2) + Vector2(-90, 20)
					en["sk_t"] = 0.0
					en["st"] = "chase"
					en["hp"] = float(en["max"]) * 0.4
				else:
					en["p"] = en["p"] + Vector2(6000, 0)
			cam.position = player
			cam.reset_smoothing()
		elif bf == 20:
			_demo_shot("bs%d_%s_warn" % [bi, str(bl[bi])])
		elif bf == 34:
			_demo_shot("bs%d_%s_hit" % [bi, str(bl[bi])])
		return
	if OS.get_environment("DEMO_BUILD") != "":
		if f == 2:
			wood = 50
			stone = 50
			coins = 2000
			player = Vector2(40 * T, 40 * T)
			cam.position = player
			cam.reset_smoothing()
			start_place()
		elif f >= 10 and f < 40:
			var k := f - 10
			var ev := InputEventMouseButton.new()
			ev.pressed = true
			ev.button_index = MOUSE_BUTTON_LEFT
			if k < 12:
				build_pick(0)
				_demo_ptile = Vector2i(36 + k, 44) if k < 8 else Vector2i(36, 44 - (k - 7))
			elif k < 24:
				build_pick(1)
				_demo_ptile = Vector2i(37 + (k - 12) % 6, 41 + (k - 12) / 6)
			else:
				build_pick(0)
				_demo_ptile = Vector2i(-1, -1)
				continue_build()
			if _demo_ptile.x >= 0:
				_place_mouse(ev)
		elif f == 45:
			forage["stoff"] = 2
			build_pick(3)
			_demo_ptile = Vector2i(-1, -1)
			for sty in range(36, 46):
				for stx in range(30, 46):
					if _demo_ptile.x < 0 and _tile_free(Vector2i(stx, sty)) == "":
						_demo_ptile = Vector2i(stx, sty)
			var evs := InputEventMouseButton.new()
			evs.pressed = true
			evs.button_index = MOUSE_BUTTON_LEFT
			_place_mouse(evs)
			_demo_ptile = Vector2i(-1, -1)
			print("BUILD scares=", scares.size())
		elif f == 55:
			_demo_shot("b1_build")
			print("BUILD fences=", town.user_fence.size(), " paths=", user_path.size(), " wood=", wood, " stone=", stone)
			get_tree().quit()
		return
	if OS.get_environment("DEMO_FXEV") != "":
		# alle Aktions-Effekte in Gruppen zu 20 (4 x 5 Raster), je zwei Aufnahmen
		var evs: Array = FX_EV.keys()
		if f == 2:
			player = Vector2(43 * T + 8, 33 * T)
			day_time = DAY_LENGTH * 0.35
			cam.position = player
			cam.reset_smoothing()
			print("FXEV events ", evs.size())
		elif f >= 10 and (f - 10) % 30 == 0:
			var b: int = (f - 10) / 30
			if b * 20 >= evs.size():
				get_tree().quit()
				return
			for k in 20:
				var ei := b * 20 + k
				if ei >= evs.size():
					break
				fxe(str(evs[ei]), player + Vector2(-240.0 + float(k % 5) * 120.0, -80.0 + float(k / 5) * 60.0))
			print("FXEV batch %d: %s" % [b, str(evs.slice(b * 20, mini(evs.size(), b * 20 + 20)))])
		elif f >= 10 and (f - 10) % 30 == 7:
			_demo_shot("fxev_%d_a" % ((f - 10) / 30))
		elif f >= 10 and (f - 10) % 30 == 15:
			_demo_shot("fxev_%d_b" % ((f - 10) / 30))
		return
	if OS.get_environment("DEMO_FORGE") != "":
		if f > 176 and f < 285:
			face = Vector2(1, 0)
			face_left = false
		if f == 2:
			coins = 90000
			forage["juwel"] = 200
			for it in ["st1", "st2", "st3"]:
				gear.items[it] = 30
			gear.items["schutz"] = 3
			gear.items["glueck"] = 3
			gear.items["ei"] = 2
			for gt in gear.GEM_ORDER:
				gear.gems[gt + ":1"] = 5
				gear.gems[gt + ":2"] = 2
			if not weapons.has("flamme"):
				weapons.append("flamme")
			weapon = "flamme"
			wlv["flamme"] = 6
			for aid in ["helm_eisen", "brust_eisen", "stiefel_eisen", "schild_eisen"]:
				hero.buy(aid)
			gear.alv["brust_eisen"] = 12
			shop_mode = "smith"
			menu_open = true
			menu_page = "forge"
			hud.forge_sel = maxi(0, hud.forge_keys().find("w:flamme"))
		elif f == 20:
			_demo_shot("fo1_forge")
			hud.forge_schutz = true
			hud.forge_start()
		elif f == 42:
			_demo_shot("fo2_charge")
		elif f == 75:
			_demo_shot("fo3_result")
			print("FORGE result ", hud.forge_res, " flamme +", wlv["flamme"])
		elif f == 140:
			for k in 25:
				var rs: Dictionary = gear.enhance("w:flamme", false, false)
				if int(wlv["flamme"]) >= 20:
					break
			print("FORGE after tries +", wlv["flamme"], " st1 ", gear.have("st1"), " st2 ", gear.have("st2"), " st3 ", gear.have("st3"))
			hud.forge_tab = 1
			gear.insert_gem("w:flamme", "rubin:2")
			gear.insert_gem("w:flamme", "topas:1")
		elif f == 160:
			_demo_shot("fo4_sock")
			hud.forge_tab = 2
		elif f == 175:
			_demo_shot("fo5_gems")
			gear.hatch()
			gear.hatch()
			menu_open = false
			_set_area("dungeon")
			hp_max = 200
			hp = 200
			wlv["flamme"] = 5

		elif f == 200:
			_demo_shot("fo6_p5")
			wlv["flamme"] = 10
		elif f == 225:
			_demo_shot("fo7_p10")
			wlv["flamme"] = 15
		elif f == 250:
			_demo_shot("fo8_p15")
			wlv["flamme"] = 20
		elif f == 275:
			_demo_shot("fo9_p20")
			act_anim = "attack"
			act_t = 0.0
		elif f == 285:
			_demo_shot("fo10_p20atk")
			for wg in gear.WING_ORDER:
				if not gear.wings_owned.has(wg):
					gear.wings_owned.append(wg)
			gear.wing = "himmel"
			if not gear.pets_owned.has("altweiss"):
				gear.pets_owned.append("altweiss")
			gear.pet = "altweiss"
			for k in 8:
				dungeon.loot.append({"p": player + Vector2(randf_range(-80, 80), randf_range(-60, 60)), "kind": "gear", "gid": "st1", "v": 1, "t": 0.0, "vel": Vector2.ZERO, "idx": 0})
		elif f == 300:
			_demo_shot("fo11_wings")
		elif f == 340:
			print("FORGE loot left ", dungeon.loot.size(), " st1 ", gear.have("st1"))
			_demo_shot("fo12_pet")
			menu_open = true
			menu_page = "kostuem"
		elif f == 360:
			_demo_shot("fo13_kostuem")
			menu_open = false
			_leave_dungeon()
			gear.wing = "phoenix"
			player = Vector2(43 * T + 8, 33 * T)
			day_time = DAY_LENGTH * 0.4
			cam.position = player
			cam.reset_smoothing()
		elif f == 400:
			_demo_shot("fo14_phoenix")
			gear.wing = "drache"
		elif f == 410:
			_demo_shot("fo15_drache")
			gear.wing = "fee"
		elif f == 420:
			_demo_shot("fo16_fee")
			gear.wing = "kristall"
		elif f == 430:
			_demo_shot("fo17_kristall")
			gear.wing = "schatten"
		elif f == 440:
			_demo_shot("fo18_schatten")
			gear.wing = "fledermaus"
		elif f == 450:
			_demo_shot("fo19_fleder")
			gear.wing = "feder"
		elif f == 460:
			_demo_shot("fo20_feder")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_ARMOR") != "":
		var sets := [["", "", ""], ["helm_leder", "brust_leder", "stiefel_leder"], ["helm_eisen", "brust_eisen", "stiefel_eisen"],
				["helm_gold", "brust_gold", "stiefel_gold"], ["helm_glutstahl", "brust_glutstahl", ""], ["helm_mondsilber", "brust_mondsilber", "stiefel_mondsilber"]]
		if f == 2:
			player = Vector2(43 * T + 8, 33 * T)
			cam.position = player
			cam.reset_smoothing()
			day_time = DAY_LENGTH * 0.3
		elif f >= 10 and (f - 10) % 8 == 0:
			var k: int = (f - 10) / 8
			if k > 0:
				_demo_shot("arm_%d_%s" % [k - 1, hair])
			if k >= sets.size() * 2:
				get_tree().quit()
				return
			if k == sets.size():
				_set_hair("longhair")
			var st: Array = sets[k % sets.size()]
			hero.equip["helm"] = st[0]
			hero.equip["brust"] = st[1]
			hero.equip["stiefel"] = st[2]
			_apply_look(true)
		return
	if OS.get_environment("DEMO_PEN") != "":
		if f == 2:
			wood = 80
			coins = 3000
			for key in ["karotte", "kohl", "kartoffel"]:
				harvest_inv[key] = 5
			player = Vector2(30 * T, 40 * T)
			cam.position = player
			cam.reset_smoothing()
			start_place()
		elif f == 6 or f == 8 or f == 10:
			var kinds := ["pen:duck", "pen:pig", "pen:cow"]
			var kk: int = (f - 6) / 2
			build_pick(BUILD_PAL.find(kinds[kk]))
			var done := false
			for ty in range(32, 52):
				for tx in range(14, 50):
					if not done and pen_ok(Vector2i(tx, ty)) and town.pen_at(Vector2i(tx, ty)) < 0 and absi(tx - 30) + absi(ty - 38) < 30:
						var ok2 := true
						for pn in town.pens:
							if pen_rect_hit(pn["t"], Vector2i(tx, ty)):
								ok2 = false
						if ok2:
							_demo_ptile = Vector2i(tx, ty)
							var ev := InputEventMouseButton.new()
							ev.pressed = true
							ev.button_index = MOUSE_BUTTON_LEFT
							_place_mouse(ev)
							done = true
			_demo_ptile = Vector2i(-1, -1)
		elif f == 14:
			_end_build()
			var t0: Vector2i = town.pens[0]["t"]
			player = Vector2((t0.x + 3.5) * T, (t0.y + 5.6) * T)
			cam.position = player + Vector2(60, -20)
			cam.reset_smoothing()
			_interact()
		elif f == 40:
			_demo_shot("pen1")
			print("PEN pens=", town.pens.size(), " fed=", town.pens[0]["fed"])
			_new_day()
			print("PEN wolle=", forage["wolle"])
		elif f == 50:
			_demo_shot("pen2")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_BEES") != "":
		if f == 2:
			day_time = DAY_LENGTH * 0.12
			season = 1
			player = Vector2(30 * T, 50 * T)
			cam.position = player
			cam.reset_smoothing()
			_clear_area(Rect2i(24, 45, 12, 8))
			hives = [{"t": Vector2i(27, 47), "honey": 3}, {"t": Vector2i(31, 47), "honey": 1}]
			sprinklers = [Vector2i(33, 50)]
			for h in hives:
				solid[(h["t"] as Vector2i).y * W + (h["t"] as Vector2i).x] = true
			for dy in range(-1, 2):
				for dx in range(-1, 2):
					var i := (50 + dy) * W + 33 + dx
					if dx != 0 or dy != 0:
						tiles[i] = S_PLANTED
						crop_type[i] = "sonnenblume"
						growth[i] = 20.0
						_mark_worked(i)
			hero.owned.append("helm_imker")
			hero.owned.append("brust_imker")
			hero.equip["helm"] = "helm_imker"
			hero.equip["brust"] = "brust_imker"
			_apply_look(true)
			player = _hive_pos(Vector2i(27, 47)) + Vector2(0, 14)
		elif f == 20:
			var fk := 0
			for key in FLOWER_KEYS:
				for st in 4:
					var i := (52 + st) * W + 22 + fk
					tiles[i] = S_GROWN if st == 3 else S_PLANTED
					crop_type[i] = key
					growth[i] = float(CROPS[key]["grow"]) * [0.05, 0.4, 0.8, 1.0][st]
					watered[i] = true
					_mark_worked(i)
				fk += 1
		elif f == 40:
			_demo_shot("be1")
			_interact()
		elif f == 60:
			_demo_shot("be2")
			print("BEES honig=", forage["honig"])
			get_tree().quit()
		return
	if OS.get_environment("DEMO_WILD") != "":
		if f == 2:
			day_time = DAY_LENGTH * 0.3
			_place_wild_spots()
			print("WGATE ", wgate, " WSTONE ", wstone)
			player = wild_gate_pos() + Vector2(0, 12)
			cam.position = player
			cam.reset_smoothing()
		elif f == 30:
			_demo_shot("wi0_gate")
			_interact()
			print("AREA ", area)
		elif f == 60:
			_demo_shot("wi1_spawn")
			player = wildnis.ORIGIN + Vector2(5 * 16 + 8, 7 * 16 + 28)
			face = Vector2.UP
		elif f == 75:
			_interact()
			print("FIRES ", wildnis.fires.keys())
		elif f == 90:
			_demo_shot("wi2_fire")
			portal_scrolls = 1
			_interact()
			print("DLG ", dlg.get("choices", []).size())
			var mk := 1
			for ci in dlg.get("choices", []).size():
				if str(dlg["choices"][ci].get("wild", "")) == "make":
					mk = ci
			_dlg_pick(mk)
			print("PORTALS ", wildnis.portal_list())
		elif f == 100:
			player = wildnis.ORIGIN + Vector2(60 * 16, 45 * 16)
			cam.position = player
			cam.reset_smoothing()
		elif f == 130:
			_demo_shot("wi3_far")
			player = wildnis.ORIGIN + Vector2(-180 * 16, 140 * 16)
			cam.position = player
			cam.reset_smoothing()
		elif f == 160:
			_demo_shot("wi4_far2")
			selected = 2
			var tgt: Dictionary = {}
			for ck in wildnis.chunks.keys():
				for ob in wildnis.chunks[ck]["objs"]:
					if ob["k"] == "tree1" or ob["k"] == "ftree" or ob["k"] == "pine":
						tgt = ob
						break
				if not tgt.is_empty():
					break
			if not tgt.is_empty():
				player = (tgt["p"] as Vector2) + Vector2(0, 14)
				face = Vector2.UP
				var w0 := wood
				for q in 6:
					wildnis.interact()
				print("WOOD ", wood - w0, " removed ", wildnis.removed.size())
		elif f == 175:
			wildnis.dlg_action({"wild": "home"})
			print("HOME ", area, " ", player.distance_to(waystone_pos()))
		elif f == 200:
			_demo_shot("wi5_home")
			_interact()
			print("WSDLG ", dlg.get("choices", []).size())
			_dlg_pick(0)
			print("BACK ", area)
		elif f == 230:
			_demo_shot("wi6_back")
			var js := JSON.stringify(wildnis.save())
			wildnis.load_from(JSON.parse_string(js))
			print("WSAVE ", wildnis.fires.size(), " ", wildnis.portal_list().size())
			get_tree().quit()
		return
	if OS.get_environment("DEMO_KLASSE") != "":
		var kseq := ["ritter", "magier", "jaeger", "heiler"]
		if f == 2:
			hero.level = 4
			coins = 5000
			potions["heil"] = 7
			potions["energie"] = 3
			home_scrolls = 4
			gear.items["st1"] = 12
			gear.gems["rubin:1"] = 5
			_place_wild_spots()
			day_time = DAY_LENGTH * 0.35
			wildnis.enter()
			hp_max = 60
			hp = 60
			var best: Dictionary = {}
			for ry in range(-2, 3):
				for rx in range(-2, 3):
					for c in wildnis.camps_in(rx, ry):
						if best.is_empty() or Vector2(c["tile"]).length() < Vector2(best["tile"]).length():
							best = c
			player = (best["p"] as Vector2) + Vector2(0, 50)
			cam.position = player
			cam.reset_smoothing()
		elif f == 20:
			_demo_shot("kl0_nocls")
			klassen.use_slot(0)
			hero.level = 12
			menu_open = true
			menu_page = "klasse"
		elif f == 40:
			_demo_shot("kl1_menu")
			ui_click({"t": "klasse", "i": 1})
			for k in 3:
				ui_click({"t": "klearn", "i": 1})
			hud.klasse_sel = 1
			klassen.cards["m_feuerball:0"] = 3
			klassen.cards["m_feuerball:2"] = 1
			ui_click({"t": "kcmb", "i": 0})
			ui_click({"t": "kceq", "i": 1})
		elif f == 55:
			print("KLASSE fp ", klassen.sp_free(), " lv ", klassen.slv, " bar ", klassen.bar, " cards ", klassen.cards, " eq ", klassen.card_eq)
			_demo_shot("kl2_skills")
			menu_page = "inventory"
			hud.inv_cat = 5
		elif f == 70:
			_demo_shot("kl3_kampfinv")
			menu_open = false
		elif f >= 80 and f < 80 + 4 * 100:
			var ph := (f - 80) / 100
			var lf := (f - 80) % 100
			if lf == 0:
				hero.level = 80
				klassen.cls = str(kseq[ph])
				klassen.slv = {}
				klassen.bar.fill("")
				for sk0 in klassen.skills():
					klassen.slv[str(sk0["id"])] = 8
					if str(sk0["k"]) != "pas":
						klassen._auto_bar(str(sk0["id"]))
				klassen.cds = {}
				hp = maxi(hp, 50)
			mana = 900.0
			var tgt := Vector2.ZERO
			for m in wildnis.mobs:
				if m["st"] != "dead" and not bool(m.get("peace", false)):
					tgt = m["p"]
					break
			if tgt != Vector2.ZERO:
				face = (tgt - player).normalized()
			var acts: Array = []
			for sk1 in klassen.skills():
				if str(sk1["k"]) != "pas":
					acts.append(str(sk1["id"]))
			if lf % 12 == 2 and lf / 12 < acts.size():
				act_anim = ""
				klassen.use(str(acts[lf / 12]))
			if lf % 12 == 7 and lf / 12 < acts.size():
				_demo_shot("kl_%s_%d" % [kseq[ph], lf / 12])
		elif f == 490:
			combat_bar = true
			move_to = Vector2.INF
			_bar_click(get_viewport().get_mouse_position())
			print("KLASSE click move_to ", move_to, " tgt ", click_tgt.size())
			move_to = player + Vector2(60, 0)
		elif f == 510:
			print("KLASSE moved to ", player, " dodge ")
			dodge()
		elif f == 520:
			print("KLASSE skills used ", stats.get("fertigkeiten", 0), " hs ", home_scrolls, " dodge_cd ", dodge_cd)
			_demo_shot("kl5_bar")
			use_home_scroll()
		elif f == 540:
			print("KLASSE home area ", area, " dun ", dun, " hs ", home_scrolls, " bar ", combat_bar)
			_demo_shot("kl4_home")
	if OS.get_environment("DEMO_VARS") != "":
		if f == 2:
			_place_wild_spots()
			day_time = DAY_LENGTH * 0.35
			wildnis.enter()
			hp_max = 500
			hp = 500
			hero.level = 120
			player = wildnis.ORIGIN + Vector2(600 * 16, 40 * 16)
			cam.position = player
			cam.reset_smoothing()
		elif f == 10:
			wildnis.mobs.clear()
			var kinds := ["wolf", "goblin", "skeleton", "slime", "spider"]
			for v in dungeon.VARIANTS.size():
				var m: Dictionary = wildnis._add_mob(kinds[v % kinds.size()], player + Vector2(-120 + (v % 5) * 60, -50 + (v / 5) * 70), false)
				m["var"] = v
				m["name"] = dungeon.variant_name(str(dungeon.KINDS[m["kind"]]["name"]), v)
				m["speed"] = 0.0
				m["st"] = "wander"
		elif f == 30:
			_demo_shot("var1_wild")
			for m in wildnis.mobs.duplicate():
				wildnis._kill(m)
			print("VARS progress ", monster_progress())
		elif f == 50:
			_set_area("dungeon")
			dungeon.area_lvl = 150
			for e in dungeon.enemies:
				e["var"] = randi() % dungeon.VARIANTS.size()
			player = (dungeon.enemies[0]["p"] as Vector2) + Vector2(20, 0) if not dungeon.enemies.is_empty() else player
		elif f == 70:
			_demo_shot("var2_dun")
			print("VARS dun ok")
	if OS.get_environment("DEMO_WCAMP") != "":
		if f == 2:
			_place_wild_spots()
			day_time = DAY_LENGTH * 0.35
			wildnis.enter()
			hp_max = 60
			hp = 60
			var best: Dictionary = {}
			for ry in range(-2, 3):
				for rx in range(-2, 3):
					for c in wildnis.camps_in(rx, ry):
						if best.is_empty() or Vector2(c["tile"]).length() < Vector2(best["tile"]).length():
							best = c
			_demo_bio = [best]
			print("CAMP ", best.get("name", "-"), " n ", best.get("n", 0), " tile ", best.get("tile", Vector2i.ZERO))
			player = (best["p"] as Vector2) + Vector2(0, 70)
			cam.position = player
			cam.reset_smoothing()
		elif f == 30:
			var cm := 0
			for m in wildnis.mobs:
				if m.has("camp"):
					cm += 1
			print("CAMP mobs spawned ", cm)
			_demo_shot("wc1_camp")
		elif f == 40 or f == 46 or f == 52:
			hp = hp_max
			for m in wildnis.mobs.duplicate():
				if m.has("camp") and m["st"] != "dead":
					wildnis._hit_mob(m, 999.0)
					break
		elif f == 60:
			hp = hp_max
			for m in wildnis.mobs.duplicate():
				if m.has("camp") and m["st"] != "dead":
					wildnis._hit_mob(m, 999.0)
			var al := 0
			for m in wildnis.mobs:
				if m.has("camp") and m["st"] != "dead":
					al += 1
			print("CAMP after clear alive ", al, " chain ", wildnis.chain_n)
			_demo_shot("wc2_chain")
		elif f > 60 and f < 500:
			hp = hp_max
			if f == 499:
				var al2 := 0
				for m in wildnis.mobs:
					if m.has("camp") and m["st"] != "dead":
						al2 += 1
				print("CAMP respawned ", al2)
				_demo_shot("wc3_respawn")
				menu_open = true
				menu_page = "map"
				hud.map_wild = true
		elif f == 520:
			_demo_shot("wc4_map")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_WMOB") != "":
		if f == 2:
			_place_wild_spots()
			day_time = DAY_LENGTH * 0.35
			wildnis.enter()
			player = wildnis.ORIGIN + Vector2(30 * 16, 30 * 16)
			cam.position = player
			cam.reset_smoothing()
			for k in ["deer", "bunny", "wolf", "boar"]:
				wildnis._add_mob(k, player + Vector2(randf_range(-80, 80), randf_range(-50, 50)), false)
		elif f == 40:
			_demo_shot("wm1_day")
			var deer: Dictionary = wildnis.mobs[0]
			deer["p"] = player + Vector2(14, 0)
			face = Vector2.RIGHT
			var f0 := int(forage.get("fleisch", 0))
			for q in 4:
				wildnis._hit_mob(deer, 99.0)
			print("MEAT ", int(forage.get("fleisch", 0)) - f0)
		elif f == 60:
			day_time = DAY_LENGTH * 0.85
			wildnis.mobs.clear()
			for q in 6:
				wildnis._spawn_one()
			var ks: Array = []
			for m in wildnis.mobs:
				ks.append(m["kind"])
			print("NIGHT ", ks)
			for m in wildnis.mobs:
				m["p"] = player + Vector2(randf_range(-90, 90), randf_range(-60, 60))
		elif f == 90:
			_demo_shot("wm2_night")
			print("HP ", hp)
		elif f == 95:
			day_time = DAY_LENGTH * 0.35
			# nächstes Boss-Nest und Höhle suchen
			var found_n := {}
			var found_c := {}
			for ry in range(-3, 4):
				for rx in range(-3, 4):
					var nt: Vector2i = wildnis.nest_tile(rx, ry)
					if found_n.is_empty() and nt.x > -9000:
						found_n = {"t": nt}
					var ca: Array = wildnis.cave_at(rx, ry)
					if found_c.is_empty() and not ca.is_empty():
						found_c = {"t": ca[0], "k": ca[1]}
			print("NEST ", found_n, " CAVE ", found_c)
			wildnis.mobs.clear()
			if not found_n.is_empty():
				player = wildnis.ORIGIN + Vector2(found_n["t"].x * 16 + 8, found_n["t"].y * 16 + 60)
				cam.position = player
				cam.reset_smoothing()
				set_meta("cave", found_c)
		elif f == 130:
			_demo_shot("wm3_nest")
			for mm in wildnis.mobs:
				print("MOB ", mm["kind"], " ", mm["p"], " st ", mm["st"], " player ", player)
			var bs := 0
			for m in wildnis.mobs:
				if bool(m["boss"]):
					bs += 1
					var c0 := coins
					wildnis._hit_mob(m, 99999.0)
					print("BOSS ", m["name"], " coins+", coins - c0, " done ", wildnis.nests_done.size())
			print("BOSSES ", bs)
		elif f == 140:
			var fc: Dictionary = get_meta("cave")
			if not fc.is_empty():
				player = wildnis.ORIGIN + Vector2(fc["t"].x * 16 + 8, fc["t"].y * 16 + 30)
				cam.position = player
				cam.reset_smoothing()
		elif f == 160:
			_demo_shot("wm4_cave")
			face = Vector2.UP
			_interact()
			print("DUN ", dun, " theme ", dungeon.theme, " foes ", dungeon.force_foes)
		elif f == 200:
			_demo_shot("wm5_inside")
			_leave_dungeon()
			print("BACK ", area, " ", cave_from_wild)
		elif f == 220:
			_demo_shot("wm6_back")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_CROPCARD") != "":
		if f == 2:
			var tx0 := int(player.x / 16.0)
			var ty0 := int(player.y / 16.0) + 2
			for k in 4:
				var ii := (ty0) * W + tx0 + k - 1
				tiles[ii] = S_PLANTED
				crop_type[ii] = CROP_KEYS[k]
				growth[ii] = float(CROPS[CROP_KEYS[k]]["grow"]) * 0.2 * float(k + 1)
				watered[ii] = k % 2 == 0
				if not worked.has(ii):
					worked.append(ii)
			print("CROPCARD tile ", tx0, ",", ty0)
		elif f == 20:
			var wpos := Vector2(int(player.x / 16.0) * 16 + 8, (int(player.y / 16.0) + 2) * 16 + 8)
			var sp2: Vector2 = get_viewport().get_canvas_transform() * wpos
			get_viewport().warp_mouse(sp2)
		elif f == 40:
			_demo_shot("cc1")
			var wpos2 := Vector2((int(player.x / 16.0) + 1) * 16 + 8, (int(player.y / 16.0) + 2) * 16 + 8)
			get_viewport().warp_mouse(get_viewport().get_canvas_transform() * wpos2)
		elif f == 60:
			_demo_shot("cc2")
		elif f == 70:
			get_tree().quit()
		return
	if OS.get_environment("DEMO_WMAP") != "":
		if f == 2:
			_place_wild_spots()
			day_time = DAY_LENGTH * 0.4
			wildnis.enter()
			portal_scrolls = 3
		elif f >= 3 and f < 120:
			# eine Runde durch die Wildnis laufen, damit Gebiete erkundet werden
			var a := float(f) * 0.06
			var tt := Vector2i(int(cos(a) * float(f) * 0.9), int(sin(a) * float(f) * 0.9) + 8)
			player = wildnis.ORIGIN + Vector2(tt.x * 16 + 8, tt.y * 16 + 8)
			for cy in range(-1, 2):
				for cx in range(-1, 2):
					wildnis._chunk(Vector2i(floori(float(tt.x) / 32.0) + cx, floori(float(tt.y) / 32.0) + cy))
			if f == 40:
				wildnis.fires["0,0"] = {"lit": true, "portal": true, "name": "Lagerplatz Eichengrund", "t": [5, 7]}
			wildnis.mobs.clear()
		elif f == 120:
			var bt: Vector2i = wildnis.find_kind(wildnis.SN)
			player = wildnis.ORIGIN + Vector2(bt.x * 16 + 8, bt.y * 16 + 8)
			for cy in range(-2, 3):
				for cx in range(-2, 3):
					wildnis._chunk(Vector2i(floori(float(bt.x) / 32.0) + cx, floori(float(bt.y) / 32.0) + cy))
			wildnis.found_bio["7"] = true
			cam.position = player
			cam.reset_smoothing()
		elif f == 150:
			_demo_shot("wm1_hud")
			menu_open = true
			menu_page = "map"
			hud.map_wild = true
		elif f == 165:
			_demo_shot("wm2_wildmap")
			hud.map_wild = false
		elif f == 175:
			_demo_shot("wm3_farmmap")
			menu_open = false
		elif f == 185:
			get_tree().quit()
		return
	if OS.get_environment("DEMO_WBIO") != "":
		if f == 2:
			_place_wild_spots()
			day_time = DAY_LENGTH * 0.4
			wildnis.enter()
			var kinds := [wildnis.SN, wildnis.AU, wildnis.MU]
			_demo_bio = []
			for kk in kinds:
				var tt: Vector2i = wildnis.find_kind(kk)
				print("BIO ", kk, " at ", tt, " dist ", Vector2(tt).length())
				_demo_bio.append(tt)
		var step := int((f - 4) / 40)
		var sub := (f - 4) % 40
		if f >= 4 and step < 6:
			var tt2: Vector2i = _demo_bio[step % 3]
			if sub == 0:
				if step >= 3:
					day_time = DAY_LENGTH * 0.9
				player = wildnis.ORIGIN + Vector2(tt2.x * 16 + 8, tt2.y * 16 + 8)
				wildnis.mobs.clear()
				cam.position = player
				cam.reset_smoothing()
			elif sub == 30:
				_demo_shot("bio_%d" % step)
				if step == 2:
					print("BIOSAY ", wildnis.found_bio.keys())
					var got := 0
					for ob in wildnis._objs_near(player, 1):
						if ob["k"] in ["gmush", "glowcap", "laub", "icec", "snowman", "kuerbis"] and got < 3:
							var k0: String = ob["k"]
							selected = 2
							wildnis._bio_interact(ob, k0, ob["p"], "axe")
							got += 1
					print("BIOINT ", got)
		if f == 250:
			forage["fleisch"] = 6
			wildnis.dlg_action({"wild": "cook"})
		if f == 262:
			_demo_shot("bio_cook")
			print("RECIPES meat ", RECIPES.filter(func(r): return str(r["id"]) == "wildsteak").size())
			menu_open = false
			# Tür testen
			wood = 100
			wildnis.build_sel = 4
			var dt: Vector2i = wildnis.tile_of(player) + Vector2i(1, 0)
			wildnis.place(dt)
			var bb: Dictionary = wildnis.blocks.get("%d,%d" % [dt.x, dt.y], {})
			bb["c"] = true
			print("DOOR closed blocked ", wildnis.blocked(wildnis.ORIGIN + Vector2(dt.x * 16 + 8, dt.y * 16 + 8)))
			bb["c"] = false
			print("DOOR open blocked ", wildnis.blocked(wildnis.ORIGIN + Vector2(dt.x * 16 + 8, dt.y * 16 + 8)))
			var js := JSON.stringify(wildnis.save())
			wildnis.load_from(JSON.parse_string(js))
			print("BIOSAVE ", wildnis.found_bio.size())
		if f == 270:
			get_tree().quit()
		return
	if OS.get_environment("DEMO_WBUILD") != "":
		if f == 2:
			_place_wild_spots()
			day_time = DAY_LENGTH * 0.4
			wildnis.enter()
			wood = 500
			stone = 300
			var bx := 14
			var by := 4
			wildnis.toggle_build()
			var setb := func(id: String, tx: int, ty: int) -> void:
				for k in wildnis.BLOCKS.size():
					if wildnis.BLOCKS[k][0] == id:
						wildnis.build_sel = k
				wildnis.place(Vector2i(tx, ty))
			for ty in range(by, by + 5):
				for tx in range(bx, bx + 7):
					setb.call("floor_w" if (tx + ty) % 5 != 0 else "floor_s", tx, ty)
			for tx in range(bx, bx + 7):
				setb.call("wall_w" if tx != bx + 2 else "window", tx, by)
				if tx != bx + 3:
					setb.call("wall_s" if tx % 2 == 0 else "wall_w", tx, by + 4)
				else:
					setb.call("door", tx, by + 4)
			for ty in range(by + 1, by + 4):
				setb.call("wall_w", bx, ty)
				setb.call("wall_w", bx + 6, ty)
			setb.call("torch", bx + 1, by + 1)
			setb.call("chest", bx + 5, by + 1)
			setb.call("bed", bx + 2, by + 2)
			for tx in range(bx + 9, bx + 14):
				setb.call("fence", tx, by + 5)
			player = wildnis.ORIGIN + Vector2((bx + 3) * 16 + 8, (by + 7) * 16)
			cam.position = player + Vector2(0, -30)
			cam.reset_smoothing()
			print("BLOCKS ", wildnis.blocks.size(), " wood ", wood, " stone ", stone)
		elif f == 30:
			_demo_shot("wb1_noroof")
			for ty in range(4, 9):
				for tx in range(14, 21):
					for k in wildnis.BLOCKS.size():
						if wildnis.BLOCKS[k][0] == "roof":
							wildnis.build_sel = k
					wildnis.place(Vector2i(tx, ty))
		elif f == 45:
			_demo_shot("wb2_roof")
			print("BLOCKED wall ", wildnis.blocked(wildnis.ORIGIN + Vector2(14 * 16 + 8, 5 * 16 + 8)), " door ", wildnis.blocked(wildnis.ORIGIN + Vector2(17 * 16 + 8, 8 * 16 + 8)))
			player = wildnis.ORIGIN + Vector2(17 * 16 + 8, 6 * 16 + 10)
		elif f == 60:
			_demo_shot("wb3_inside")
			wildnis.remove_block(Vector2i(20, 6))
			var js := JSON.stringify(wildnis.save())
			wildnis.load_from(JSON.parse_string(js))
			print("WSAVE blocks ", wildnis.blocks.size())
		elif f == 70:
			wildnis.toggle_build()
			get_tree().quit()
		return
	if OS.get_environment("DEMO_REFL") != "":
		if f == 2:
			day_time = DAY_LENGTH * 0.3
			var pc0: Vector2 = pond_shapes()[0][0]
			var pr0: Vector2 = pond_shapes()[0][1]
			player = pc0 + Vector2(-30, -pr0.y * 0.92)
			cam.position = pc0
			cam.reset_smoothing()
		elif f == 40:
			_demo_shot("rf1")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_SKY") != "":
		var tl := [0.03, 0.3, 0.55, 0.66, 0.85]
		if f >= 2 and f < 2 + tl.size() * 20:
			var k := (f - 2) / 20
			day_time = DAY_LENGTH * float(tl[k])
			if (f - 2) % 20 == 19:
				_demo_shot("sky%d" % k)
		elif f == 2 + tl.size() * 20:
			force_rain = true
			day_time = DAY_LENGTH * 0.3
		elif f == 2 + tl.size() * 20 + 60:
			_demo_shot("sky_rain_mid")
		elif f == 2 + tl.size() * 20 + 200:
			_demo_shot("sky_rain")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_BDAY") != "":
		if f == 2:
			day = 4
			_calendar()
			day_time = DAY_LENGTH * 0.4
			print("BDAY ", birthday_today("rosa"), " ", season, " ", day_in_season)
			_birthday_morning()
			_set_area("town")
			enter_house("rosa")
		elif f == 30:
			_demo_shot("bd1")
			harvest_inv["rose"] = 2
			var f0 := int(friend.get("rosa", 0))
			give_gift("rosa")
			print("GIFT ", int(friend.get("rosa", 0)) - f0)
		elif f == 44:
			_demo_shot("bd2")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_FUSE") != "":
		if f == 2:
			day_time = DAY_LENGTH * 0.33
			for tk in [["wolf", 4], ["wolf", 4], ["wolf", 0], ["wolf", 0], ["goblin", 2], ["bat", 1]]:
				tame.tamed.append({"k": tk[0], "boss": false, "name": "Wolf" if tk[0] == "wolf" else str(tk[0]).capitalize(), "perk": tame.perk_of(tk[0], false), "lv": tk[1]})
			tame.active = 4
			ensure_ranch_gate()
			player = ranch_gate_pos() + Vector2(0, 6)
			_interact()
			player = stall.ORIGIN + stall.ALTAR + Vector2(0, 12)
			tame.cp = player + Vector2(-16, 6)
		elif f == 30:
			_demo_shot("fu1")
			print("HINT ", stall.hint())
			_interact()
			print("AFTER ", tame.tamed.size(), " ", tame.label(tame.tamed[0]), " ", tame.perks_of(tame.tamed[0]))
			print("HINT2 ", stall.hint())
			_interact()
			print("AFTER2 ", tame.tamed.size())
		elif f == 50:
			_demo_shot("fu2")
			for n in tame.tamed.size():
				if int(tame.tamed[n]["lv"]) == 5:
					tame.set_active(n)
			print("ULT ", tame.ult("kaempfer"), " pw ", tame.pw())
			var js := JSON.stringify(tame.save())
			var ac0: int = tame.active
			tame.load_from(JSON.parse_string(js))
			print("ROUNDTRIP ", tame.tamed.size(), " active ", tame.active == ac0, " ", tame.label(tame.tamed[tame.active]), " ult ", tame.ult("kaempfer"))
			leave_stall()
			_enter_dungeon(4242)
		elif f == 100:
			var cnt := 0
			for e in dungeon.enemies:
				if e["st"] != "dead" and not dungeon.KINDS[e["kind"]].has("peaceful") and cnt < 4:
					e["p"] = player + Vector2(40 + cnt * 10, 10)
					cnt += 1
			tame.ult_t = 0.0
		elif f == 104:
			_demo_shot("fu3")
			_leave_dungeon_demo()
		elif f == 120:
			menu_open = true
			menu_page = "guide"
			guide_cat = 7
			menu_sel = 0
		elif f == 134:
			_demo_shot("fu4")
			menu_sel = 3
		elif f == 146:
			_demo_shot("fu5")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_TAME") != "":
		if f == 2:
			day_time = DAY_LENGTH * 0.33
			for tk in [["slime", true, "Schleimkönig Glibber"], ["goblin", false, "Goblin"], ["bat", false, "Fledermaus"], ["wolf", false, "Wolf"],
					["skeleton", false, "Skelett"], ["bear", true, "Urs der Zottelige"], ["rat", false, "Ratte"]]:
				tame.tamed.append({"k": tk[0], "boss": tk[1], "name": tk[2], "perk": tame.perk_of(tk[0], tk[1])})
			tame.active = 1
			ensure_ranch_gate()
			print("GATE ", ranch_gate)
			player = ranch_gate_pos() + Vector2(10, 22)
			tame.cp = player + Vector2(-16, 4)
			cam.position = player
			cam.reset_smoothing()
		elif f == 30:
			_demo_shot("tm1_gate")
			player = ranch_gate_pos() + Vector2(0, 6)
			print("NEAR ", ranch_gate_near())
			_interact()
			print("AREA ", area)
		elif f == 70:
			_demo_shot("tm2_ranch")
			var a0: Dictionary = stall.animals[0]
			player = stall.ORIGIN + (a0["p"] as Vector2) + Vector2(4, 0)
			_interact()
			print("ACTIVE ", tame.active, " perk ", tame.perk(), " pw ", tame.pw())
		elif f == 90:
			leave_stall()
			admin_on = true
			_enter_dungeon(4242)
		elif f == 140:
			var killed := 0
			for e in dungeon.enemies:
				if e["st"] != "dead" and not dungeon.KINDS[e["kind"]].has("peaceful") and killed < 3:
					e["p"] = player + Vector2(30 + killed * 12, 0)
					dungeon._damage_enemy(e, 999.0, Vector2.RIGHT)
					killed += 1
			print("TAMED ", tame.tamed.size())
		elif f == 150:
			_demo_shot("tm3_dun")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_STALL") != "":
		if f == 2:
			day_time = DAY_LENGTH * 0.35
			for bk in ["coop", "barn"]:
				town.built[bk] = true
			town.pens.append({"k": "pig", "t": Vector2i(60, 40), "fed": false})
			town.pens.append({"k": "sheep", "t": Vector2i(70, 40), "fed": false})
			town.rebuild_dynamic()
			stall.eggs = 5
			stall.milk = 2
			harvest_inv["karotte"] = 10
			player = town.foot("coop") + Vector2(0, 8)
			print("DOOR ", stall_door_near())
			_interact()
			print("AREA ", area)
		elif f == 40:
			_demo_shot("st1_coop")
			player = stall.ORIGIN + Vector2(176, 66)
			_interact()
			print("EGGS ", forage.get("frischei", 0))
		elif f == 50:
			leave_stall()
			player = town.foot("barn") + Vector2(0, 8)
			print("DOOR2 ", stall_door_near())
			_interact()
		elif f == 90:
			_demo_shot("st2_barn")
			player = stall.ORIGIN + Vector2(240, 90)
			_interact()
			print("FED ", town.pens[0]["fed"], town.pens[1]["fed"])
		elif f == 110:
			_demo_shot("st3_barn")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_PANO") != "":
		var spots := [["town", Vector2(129 * 16 + 8, 46 * 16)], ["town", Vector2(118 * 16, 40 * 16)], ["farm", HOUSE_POS + Vector2(40, 70)], ["farm", Vector2(480.0, 380.0)]]
		if f == 2:
			hud.visible = false
			season = 0
			day_time = DAY_LENGTH * 0.32
			for bk in ["coop", "barn", "well"]:
				town.built[bk] = true
			town.rebuild_dynamic()
		var k := (f - 5) / 25
		if f >= 5 and k < spots.size():
			var sp: Array = spots[k]
			if (f - 5) % 25 == 0:
				if area != str(sp[0]):
					_set_area(str(sp[0]))
				player = sp[1]
				cam.position = sp[1]
				cam.reset_smoothing()
			elif (f - 5) % 25 == 24:
				_demo_shot("pano%d" % k)
		elif f >= 5 + spots.size() * 25:
			get_tree().quit()
		return
	if OS.get_environment("DEMO_LOAD") != "":
		if f == 10:
			_start_trans("town")
		elif f == 30:
			_demo_shot("ld1")
		elif f == 48:
			_demo_shot("ld2")
		elif f == 90:
			_start_trans("farm")
		elif f == 115:
			_demo_shot("ld3")
		elif f == 150:
			get_tree().quit()
		return
	if OS.get_environment("DEMO_GIANT") != "":
		if f == 2:
			day_time = DAY_LENGTH * 0.3
			season = 2
			_clear_area(Rect2i(17, 50, 14, 10))
			var ks := ["kuerbis", "kohl", "blumenkohl"]
			for gi in 3:
				for dy in 3:
					for dx in 3:
						var ii := (52 + dy) * W + 18 + gi * 4 + dx
						tiles[ii] = S_GROWN
						crop_type[ii] = ks[gi]
						growth[ii] = 999.0
			_giant_daily(1.0)
			player = Vector2(23 * T + 8, 57 * T + 4)
			face = Vector2.UP
			cam.position = player + Vector2(0, -20)
			cam.reset_smoothing()
			print("GIANTS ", giants.size())
		elif f == 25:
			_demo_shot("gi1")
			for q in 4:
				_hit_giant(52 * W + 18, "axe")
			print("KUERBIS ", harvest_inv.get("kuerbis", 0), " GIANTS ", giants.size())
		elif f == 40:
			_demo_shot("gi2")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_FIELD") != "":
		if f == 2:
			day_time = DAY_LENGTH * 0.3
			season = 0
			player = Vector2(25 * T + 2, 57 * T + 12)
			face_left = false
			face = Vector2.RIGHT
			cam.position = player + Vector2(0, -20)
			cam.reset_smoothing()
			_clear_area(Rect2i(17, 50, 18, 12))
			for ty in range(51, 58):
				for tx in range(19, 31):
					if ty == 51 and tx > 26:
						continue
					if ty == 56 and tx < 26:
						continue
					var ii := ty * W + tx
					tiles[ii] = S_TILLED
					watered[ii] = false
					if ty == 57 and tx < 26:
						tiles[ii] = S_GRASS
						continue
					if ty >= 53 and tx < 29:
						tiles[ii] = S_PLANTED
						crop_type[ii] = "karotte"
						growth[ii] = CROPS["karotte"]["grow"] * float((tx + ty) % 4) / 4.0
						watered[ii] = tx < 23
		elif f == 20:
			_demo_shot("fd1")
			water_aim = _tile_center(57 * W + 26) + Vector2(0, 2)
			water_left = 0.5
			soak_t[57 * W + 26] = 0.0
			watered[57 * W + 26] = true
			act_anim = "water"
		elif f == 28:
			_demo_shot("fd2")
		elif f == 40:
			_demo_shot("fd3")
			if OS.get_environment("DEMO_RAIN") != "":
				force_rain = true
				player.x += 10.0
		elif f == 55:
			_demo_shot("fd4")
			if OS.get_environment("DEMO_STORM") != "":
				bolt_wait = 0.0
		elif f == 57 and OS.get_environment("DEMO_STORM") != "":
			_demo_shot("fd5")
		elif f == 60:
			get_tree().quit()
		return
	if OS.get_environment("DEMO_ORCH") != "":
		if f == 2:
			day_time = DAY_LENGTH * 0.3
			player = Vector2(24 * T, 55 * T)
			cam.position = player
			cam.reset_smoothing()
			var kk := 0
			for row in 2:
				for col in 5:
					var tp := Vector2i(16 + col * 3, 50 + row * 4)
					_clear_area(Rect2i(tp - Vector2i(1, 1), Vector2i(3, 3)))
					orchard.append({"t": tp, "f": FRUIT_ORDER[col], "age": (col if row == 0 else ORCH_DAYS)})
					kk += 1
			_orch_restore()
			for d0 in decor:
				if d0.has("fruit"):
					d0["ripe"] = true
		elif f == 30:
			_demo_shot("or1")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_BOARD") != "":
		if f == 2:
			orders = [{"k": "c:karotte", "n": 6, "pay": 120, "done": false, "who": "Rosa"}, {"k": "f:kaese", "n": 2, "pay": 290, "done": false, "who": "Bruno"},
					{"k": "f:wolle", "n": 4, "pay": 260, "done": false, "who": "Fiona"}]
			harvest_inv["karotte"] = 9
			forage["kaese"] = 1
			player = board_pos() + Vector2(0, 14)
			cam.position = player
			cam.reset_smoothing()
			day_time = DAY_LENGTH * 0.3
		elif f == 30:
			_demo_shot("bo1")
			_interact()
			ach_pop.append({"id": "ernte10", "name": "Fleißiger Lieferant", "desc": "", "reward": 50, "t": 0.0})
		elif f == 50:
			_demo_shot("bo2")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_GH") != "":
		if f == 2:
			town.built["glass"] = true
			town.rebuild_dynamic()
			season = 3
			day_time = DAY_LENGTH * 0.35
			player = town.foot("glass") + Vector2(0, 8)
			cam.position = player
			cam.reset_smoothing()
		elif f == 20:
			_demo_shot("gh0_outside")
			_interact()
		elif f == 30:
			gh_upgrade()
			var k := 0
			for b in GH_BEDS:
				var br: Rect2i = b
				for ty in range(br.position.y, br.end.y):
					for tx in range(br.position.x, br.end.x):
						var i := ty * W + tx
						var key: String = ["tomate", "erdbeere", "kuerbis", "mais", "paprika", "sonnenblume"][k % 6]
						tiles[i] = S_GROWN if k % 3 != 0 else S_PLANTED
						crop_type[i] = key
						growth[i] = float(CROPS[key]["grow"]) * (1.0 if k % 3 != 0 else 0.5)
						watered[i] = k % 2 == 0
						k += 1
			player = Vector2(17 * T, 78 * T)
		elif f == 50:
			player = Vector2(17 * T, 76 * T)
			face = Vector2(0, -1)
			_interact()
		elif f == 60:
			_demo_shot("gh1_inside")
			day_time = DAY_LENGTH * 0.85
		elif f == 80:
			_demo_shot("gh2_night")
			player = Vector2((GH_DOOR.x + 1) * T, (GH_DOOR.y - 1) * T + 8)
		elif f == 82:
			_interact()
		elif f == 95:
			print("GH area after leave: ", area)
			_demo_shot("gh3_back")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_FPETS") != "":
		if f == 2:
			player = Vector2(44 * T, 38 * T)
			cam.position = player
			cam.reset_smoothing()
			for k in 8:
				var ti := 36 * W + 38 + k * 2
				tiles[ti] = S_GROWN if k % 2 == 0 else S_PLANTED
				crop_type[ti] = "fei"
				growth[ti] = 30.0
			for pt in PET_TYPES:
				if pt.has("fantasy"):
					_add_pet(pt, Vector2(40 * T + randf() * 90.0, 36 * T + randf() * 30.0))
			day_time = DAY_LENGTH * 0.3
		elif f == 60:

			_demo_shot("fp1_farm")
			menu_open = true
			menu_page = "guide"
			guide_cat = 1
			menu_sel = 7
		elif f == 74:
			_demo_shot("fp2_guide")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_ANGEL") != "":
		if f == 2:
			fish_log = {"forelle": {"n": 3, "max": 44}, "skalar": {"n": 1, "max": 14}, "krebs": {"n": 2, "max": 22}}
			player = Vector2(DOCK_RECT.position.x * T + 20, DOCK_RECT.position.y * T + 10)
			cam.position = player
			cam.reset_smoothing()
			fish_tile = Vector2i(floori(player.x / T), floori(player.y / T) + 2)
			fish_anchor = player
			fish_state = 2
			fish_pick = "doktorfisch"
			fish_t = 99.0
			fish_zone = 0.62
			fish_tries = 2
		elif f == 30:
			_demo_shot("an1_game")
			fish_state = 0
			menu_open = true
			menu_page = "guide"
			guide_cat = 9
			menu_sel = 0
		elif f == 44:
			_demo_shot("an2_album")
			menu_sel = 2
		elif f == 56:
			_demo_shot("an3_entry")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_FX") != "":
		var fxl := ["gp_levelup", "gp_crown", "gp_heal", "gp_power", "gp_guard", "gp_haste", "gp_firework", "gp_phys", "gp_crit", "gp_fire", "gp_ice", "gp_frost", "gp_bolt", "gp_nature", "gp_blood", "gp_holy", "gp_dark", "gp_kill", "gp_heart", "gp_coins", "gp_smoke"]
		if f == 2:
			_enter_dungeon(33, true, false, false, "wood")
			for en in dungeon.enemies:
				en["p"] = en["p"] + Vector2(5000, 0)
		elif f == 30 or f == 60:
			for i in fxl.size():
				vfx.add(fxl[i], player + Vector2(-150.0 + float(i % 7) * 50.0, -50.0 + float(i / 7) * 70.0), Color(1, 1, 1, 1), 1.0, 0.5)
		elif f == 50:
			vfx.add("gp_levelup", player + Vector2(0.0, -34.0), Color(1, 1, 1, 1), 0.9)
		elif f == 58:
			_demo_shot("fx_lvl")
		elif f == 36:
			_demo_shot("fx1")
		elif f == 70:
			_demo_shot("fx2")
		elif f == 80:
			_leave_dungeon()
			player = Vector2(43 * T + 8, 33 * T)
			for dg in wild.dogs:
				dg["p"] = player + Vector2(30, 10)
				dg["to"] = player + Vector2(200, 10)
				dg["state"] = "walk"
		elif f >= 90 and f <= 96:
			if wild.dogs.size() > 0:
				for dg in wild.dogs:
					dg["state"] = "walk"
				_demo_shot("dog%d" % (f - 90))
		elif f == 97:
			get_tree().quit()
		return
	if OS.get_environment("DEMO_RAIN") != "":
		if f == 2:
			day = 3
			day_time = DAY_LENGTH * (1.77 / 18.0)
			player = Vector2(43 * T + 8, 33 * T)
			cam.position = player
			cam.reset_smoothing()
		elif f == 40:
			_demo_shot("rain1")
		elif f == 120:
			_demo_shot("rain2")
			season = 3
			force_rain = false
		elif f == 200:
			_demo_shot("snow1")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_HOTBAR") != "":
		if f == 2:
			player = Vector2(43 * T + 8, 33 * T)
			for k in CROP_KEYS:
				seeds[k] = 0
			seeds["karotte"] = 5
			seeds["tomate"] = 3
			seeds["mais"] = 2
			_select_slot(TOOLS.size() + 1)
			# ein paar neue Pflanzen in jedem Stadium
			var ks := ["erdbeere", "zwiebel", "brokkoli", "tomate", "paprika", "aubergine", "mais", "lauch"]
			for xi in 8:
				for st in 4:
					var ti := (33 + st * 2) * W + 40 + xi * 2
					tiles[ti] = S_GROWN if st == 3 else S_PLANTED
					crop_type[ti] = ks[xi]
					growth[ti] = [0.1, 0.4, 0.7, 1.0][st] * float(CROPS[ks[xi]]["grow"])
					watered[ti] = true
					if not worked.has(ti):
						worked.append(ti)
			player = Vector2(48 * T, 31 * T)
			cam.position = player
			cam.reset_smoothing()
		elif f == 20:
			_demo_shot("hb1_few")
			for k in CROP_KEYS:
				seeds[k] = 4
			_select_slot(num_slots() - 2)
		elif f == 32:
			_demo_shot("hb2_many")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_TROP") != "":
		if f == 2:
			for tid in ItemsScript.TROPIC_ORDER:
				forage[tid] = 3
			forage["milch"] = 2
			menu_open = true
			menu_page = "cooking"
			for ri in RECIPES.size():
				if RECIPES[ri]["id"] == "hawaii":
					menu_sel = ri
		elif f == 8:
			for ri in RECIPES.size():
				if RECIPES[ri]["id"] == "tropenteller":
					menu_sel = ri
		elif f == 16:
			_demo_shot("tr1_cooking")
			menu_page = "inventory"
			hud.inv_cat = 2
			menu_sel = 0
		elif f == 28:
			_demo_shot("tr2_inventory")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_PILZ") != "":
		if f == 2:
			player = Vector2(43 * T + 8, 33 * T)
			for k in 12:
				shrooms[ItemsScript.SHROOM_ORDER[k * 2]] = 1 + k % 3
		var pshots := [0, 1, 2, 28]
		var pk := f / 20
		if pk >= pshots.size():
			get_tree().quit()
			return
		if f % 20 == 1:
			menu_open = true
			menu_page = "guide"
			guide_cat = 8
			menu_sel = int(pshots[pk])
		elif f % 20 == 15:
			_demo_shot("pz%d" % pk)
		return
	if OS.get_environment("DEMO_BOOK") != "":
		if f == 2:
			player = Vector2(43 * T + 8, 33 * T)
			for kk in ["rat", "bat", "goblin", "skeleton", "wolf", "boar", "worm", "slime", "snake", "ghost", "deer", "mimic", "alienqueen"]:
				stats["kill_" + kk] = 3
			for kk2 in ["eye", "goblin2", "skshield", "imp", "cactus", "bear"]:
				stats["kill_" + kk2] = 2
			stats["boss_wood"] = 1
			stats["boss_goblin"] = 2
			stats["boss_desert"] = 1
		var nm := MON_ORDER.size()
		var shots := [[0, 5], [1, 3], [4, 2], [7, 0], [7, MON_ORDER.find("eye")], [7, MON_ORDER.find("imp")], [7, MON_ORDER.find("cactus")], [7, nm + 7], [7, nm + 8], [7, nm], [7, nm + 12]]
		var kb := f / 22
		if kb >= shots.size() + 1:
			get_tree().quit()
			return
		if f % 22 == 1 and kb < shots.size():
			menu_open = true
			menu_page = "guide"
			guide_cat = int(shots[kb][0])
			menu_sel = int(shots[kb][1])
		elif f % 22 == 17 and kb < shots.size():
			_demo_shot("b%02d_cat%d_%d" % [kb, int(shots[kb][0]), int(shots[kb][1])])
		return
	if OS.get_environment("DEMO_FLOW") != "":
		# Voller Durchlauf der Uralten Gruft: alle 5 Untergebiete, Portal-Regel, Endboss, Rückkehr
		if f == 2:
			admin_on = true
			_start_gruft_2d()
			print("FLOWLOG start dun=", dun, " sub=", dungeon.sub)
		elif f > 2 and f % 20 == 0 and dun and trans_to == "" and pcam.is_empty():
			hp = hp_max
			gruft_t += 1.0
			var sealed0: bool = dungeon.portal_sealed()
			var alive := 0
			for en in dungeon.enemies:
				if en["st"] != "dead" and not en["boss"]:
					alive += 1
			if dungeon.descend_pos != Vector2.ZERO:
				print("FLOWLOG sub=", dungeon.sub, " Portal offen, gehe hinein (end=", dungeon.descend_end, ")")
				if dungeon.sub == 12:
					dungeon.sub = 98   # Sprung ans Ende: Ebene 99, dann Endhüter 100
				player = dungeon.descend_pos + Vector2(0, 12)
				_interact()
			elif sealed0 and not dungeon.is_final():
				for en in dungeon.enemies:
					if en["st"] != "dead" and not en["boss"] and not dungeon.KINDS[en["kind"]].has("peaceful"):
						dungeon._damage_enemy(en, 99999.0, Vector2.RIGHT)
						break
			elif dungeon.is_final():
				var bb: Dictionary = dungeon.boss_alive()
				if alive > 0 and sealed0:
					for en in dungeon.enemies:
						if en["st"] != "dead" and not en["boss"] and not dungeon.KINDS[en["kind"]].has("peaceful"):
							dungeon._damage_enemy(en, 99999.0, Vector2.RIGHT)
							break
				elif not bb.is_empty():
					print("FLOWLOG Boss ", dungeon.boss_name(), " fällt (Ebene ", dungeon.sub, ")")
					dungeon._damage_enemy(bb, 99999.0, Vector2.RIGHT)
					print("FLOWLOG   -> Speicherstand cp=", gruft_cp)
		elif f > 2 and f % 20 == 0 and not dun and trans_to == "":
			print("FLOWLOG Ende cp=", gruft_cp, " area=", area, " gruft_portal=", gruft_portal, " best=", gruft_best, " coins=", coins)
			_demo_shot("flow_end")
			get_tree().quit()
		elif f > 60000:
			print("FLOWLOG TIMEOUT dun=", dun, " sub=", dungeon.sub, " sealed=", dungeon.portal_sealed(), " total=", dungeon.mob_total, " dead=", dungeon.mob_dead, " pend=", dungeon.pending_portal, " desc=", dungeon.descend_pos, " final=", dungeon.is_final(), " boss=", dungeon.boss_alive().is_empty())
			get_tree().quit()
		return
	if OS.get_environment("DEMO_GRUFT2") != "":
		if f == 2:
			admin_on = true
			_start_gruft_2d()
		elif f == 30:
			gruft_t = 47.25
			_demo_shot("gz1_run")
		elif f == 40:
			gruft_t = 75.3
			dungeon.sub = dungeon.last_sub()
			dungeon.descend_end = true
			_leave_dungeon()
		elif f == 70:
			_demo_shot("gz2_result")
		elif f == 75:
			get_tree().quit()
		return
	if OS.get_environment("DEMO_PORTAL") != "":
		if f == 2:
			admin_on = true
			_enter_dungeon(555, true, false, false, "shore")
		elif f == 16:
			_demo_shot("pt1_sealed")
			var need_p: int = dungeon.mob_need()
			var kp := 0
			for en in dungeon.enemies:
				if kp >= need_p - 1:
					break
				if not en["boss"] and not dungeon.KINDS[en["kind"]].has("peaceful"):
					dungeon._damage_enemy(en, 9999.0, Vector2.RIGHT)
					kp += 1
		elif f == 24:
			_demo_shot("pt2_almost")
			for en in dungeon.enemies:
				if not en["boss"] and not dungeon.KINDS[en["kind"]].has("peaceful") and en["st"] != "dead":
					dungeon._damage_enemy(en, 9999.0, Vector2.RIGHT)
					break
		elif f == 44 or f == 66 or f == 96 or f == 130 or f == 175:
			_demo_shot("pt3_f%d" % f)
		elif f == 185:
			get_tree().quit()
		return
	if OS.get_environment("DEMO_ORE") != "":
		if f == 2:
			admin_on = true
			_enter_dungeon(91, false, false, false)
			hp = hp_max
			var oi := 0
			for pp in dungeon.props:
				if pp["kind"] == "ore":
					pp["p"] = player + Vector2(30.0 + 30.0 * float(oi % 3), 30.0 + 26.0 * float(oi / 3))
					pp["ore"] = ItemsScript.ORE_ORDER[(oi * 3) % 8]
					oi += 1
			cam.position = player
			cam.reset_smoothing()
			for en in dungeon.enemies:
				en["p"] = en["p"] + Vector2(4000, 0)
		elif f == 100:
			_demo_shot("or1_vein")
			for oid in ItemsScript.ORE_ORDER:
				add_ore(oid, 4)
			gadgets["sprinkler"] = 2
			wlv["rost"] = 4
			gruft2d = false
			_leave_dungeon()
		elif f == 110:
			menu_open = true
			shop_mode = "smith"
			menu_page = "shop"
			menu_sel = 0
		elif f == 120:
			_demo_shot("or2_smith_weapon")
			for k in _shop_items().size():
				if _shop_items()[k]["kind"] == "gup":
					menu_sel = k
		elif f == 130:
			_demo_shot("or3_smith_gadget")
			menu_page = "inventory"
			hud.inv_cat = 3
			menu_sel = 0
		elif f == 140:
			_demo_shot("or4_inventory")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_STATUS") != "":
		if f == 2:
			admin_on = true
			_enter_dungeon(77, true, false, false, "wood")
			hp = hp_max
			_apply_buff("power", 60.0)
			var placed := 0
			for en in dungeon.enemies:
				if not en["boss"] and placed < 4 and not dungeon.KINDS[en["kind"]].has("peaceful"):
					en["p"] = player + Vector2(-45.0 + 30.0 * placed, -26.0 + 12.0 * (placed % 2))
					en["st_" + ["burn", "freeze", "shock", "bleed"][placed]] = 30.0
					if placed == 1:
						en["slow"] = 30.0
					placed += 1
			cam.position = player
			cam.reset_smoothing()
		elif f % 8 == 0 and f < 100:
			hp = hp_max
			for en in dungeon.enemies:
				en["cd"] = 5.0
				if en.has("st_burn") or en.has("st_freeze") or en.has("st_shock") or en.has("st_bleed"):
					en["hp"] = 999.0
		elif f == 104:
			_demo_shot("st1_enemies")
			_apply_buff("speed", 60.0)
			buffs.erase("power")
			shield_t = 0.0
		elif f == 118:
			_demo_shot("st2_haste")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_GBOSS") != "":
		var gbi := (f - 2) / 30
		if gbi >= 20:
			get_tree().quit()
			return
		var gbf := (f - 2) % 30
		hp = hp_max
		if gbf == 0:
			admin_on = true
			gruft2d = true
			dungeon.gruft_plan(5)
			dungeon.gruft_order = range(20)
			var gbb: String = str(dungeon.GRUFT_BOSSES[gbi][3])
			if not dun:
				_enter_dungeon(5, true, false, false, gbb)
			dungeon.gen(700 + gbi, true, false, 1, false, gbb, 5 * (gbi + 1))
			for en in dungeon.enemies:
				if en["boss"]:
					player = (en["p"] as Vector2) + Vector2(-70, 20)
			cam.position = player
			cam.reset_smoothing()
		elif gbf == 25:
			_demo_shot("gb%02d_%s" % [gbi, str(dungeon.GRUFT_BOSSES[gbi][2])])
		return
	if OS.get_environment("DEMO_BIOMES") != "":
		var gl: Array = dungeon.GRUFT_BIOMES
		var gi := (f - 2) / 50
		if gi >= gl.size():
			get_tree().quit()
			return
		var gf := (f - 2) % 50
		if gf == 0:
			admin_on = true
			gruft2d = true
			dungeon.gruft_plan(5)
			if not dun:
				_enter_dungeon(5, true, false, false, str(gl[gi]))
			dungeon.gen(900 + gi, true, false, 1, false, str(gl[gi]), 3)
			player = dungeon.spawn + Vector2(0, 40)
			cam.position = player
			cam.reset_smoothing()
		elif gf == 14:
			_demo_shot("bi%d_%s_floor" % [gi, str(gl[gi])])
		elif gf == 22:
			dungeon.gen(900 + gi, true, false, 1, false, str(gl[gi]), 5)
			for en in dungeon.enemies:
				if en["boss"]:
					player = (en["p"] as Vector2) + Vector2(-110, 24)
			cam.position = player
			cam.reset_smoothing()
		elif gf == 40:
			_demo_shot("bi%d_%s_boss" % [gi, str(gl[gi])])
		return
	if OS.get_environment("DEMO_BOSSES") != "":
		var bl := ["wood", "shore", "desert", "graveyard"]
		var bi := (f - 2) / 60
		if bi >= bl.size():
			get_tree().quit()
			return
		var ff := (f - 2) % 60
		if ff == 0:
			admin_on = true
			if not dun:
				_enter_dungeon(777 + bi, true, false, false, str(bl[bi]))
			dungeon.gen(777 + bi, true, false, 1, false, str(bl[bi]), 5)
			for en in dungeon.enemies:
				if en["boss"]:
					player = (en["p"] as Vector2) + Vector2(-110, 24)
			cam.position = player
			cam.reset_smoothing()
		elif ff == 12:
			_demo_shot("bs%d_%s_a" % [bi, str(bl[bi])])
		elif ff == 40:
			_demo_shot("bs%d_%s_b" % [bi, str(bl[bi])])
		return
	if OS.get_environment("DEMO_UI") != "":
		var pages := ["", "main", "inventory", "guide", "shop", "achievements", "cooking", "credits"]
		if f == 2:
			player = Vector2(43 * T + 8, 33 * T)
			day_time = DAY_LENGTH * 0.3
			coins = 340
			stats["kills"] = 70
			stats["ernte"] = 120
			stats["bosse"] = 3
			stats["boss_wood"] = 1
			stats["kill_goblin"] = 4
			stats["gefangen"] = 4
			deep_max = 12
			weapons = ["rost", "rubin", "mond", "smaragd", "hammer", "stahl"]
			for ck in CROP_KEYS:
				seeds[ck] = 4
				harvest_inv[ck] = 7
			wood = 25
			stone = 12
			forage["obst"] = 5
			forage["pilz"] = 3
			forage["pfifferling"] = 2
			forage["steinpilz"] = 1
			forage["trueffel"] = 1
			forage["juwel"] = 2
			forage["forelle"] = 3
			forage["goldfisch"] = 1
			forage["milch"] = 4
			forage["frischei"] = 4
			forage["kaese"] = 2
			forage["wolle"] = 3
			forage["stoff"] = 1
			duenger = 2
			dishes[RECIPES[0]["id"]] = 2
			dishes[RECIPES[1]["id"]] = 1
			has_horse = true
			_check_achievements()
			ach_pop.clear()
		var k := f / 25
		if k >= pages.size() + 1:
			get_tree().quit()
			return
		if f % 25 == 1:
			if k < pages.size() and str(pages[k]) != "":
				menu_open = true
				menu_page = pages[k]
				menu_sel = (RECIPES.map(func(rr): return rr["id"]).find("regenbogentorte") if OS.get_environment("DEMO_UI_LAST") != "" else 17) if str(pages[k]) == "cooking" else 5
				shop_mode = "shop"
			elif k == pages.size():
				menu_open = false
				talk("rosa")
				if OS.get_environment("DEMO_GIFT") != "":
					dlg = {"npc": "rosa", "lines": ["Sonnental blüht dank dir auf!"], "i": 0, "t": 99.0, "after": "",
							"choices": [{"label": "Geschenk geben", "gift": true}, {"label": "Tschüss", "bye": true}], "sel": 0}
			else:
				menu_open = false
		elif f % 25 == 22:
			_demo_shot("u%d_%s" % [k, str(pages[k]) if k < pages.size() else "dialog"])
		return
	if OS.get_environment("DEMO_DEPTH") != "":
		_demo_depth(f)
		return
	if OS.get_environment("DEMO_WCLICK") != "":
		if f == 2:
			weapons = ["rost", "rubin", "mond", "smaragd", "hammer", "schatten", "eisspeer", "sternen"]
			_enter_dungeon(4242)
		elif f == 38:
			get_viewport().warp_mouse(hud.weapon_slot_rect(4).get_center() * (Vector2(DisplayServer.window_get_size()) / Vector2(VW, VH)))
		elif f == 40:
			_demo_click(hud.weapon_slot_rect(4).get_center())
		elif f == 44:
			print("WCLICK weapon=", weapon)
			_demo_shot("wc1")
			get_viewport().warp_mouse(hud.weapon_slot_rect(6).get_center() * (Vector2(DisplayServer.window_get_size()) / Vector2(VW, VH)))
		elif f == 54:
			_demo_shot("wc2_tip")
			_leave_dungeon_demo()
		elif f == 70:
			_demo_click(_slot_rect(6).get_center())
		elif f == 74:
			print("WCLICK slot=", selected)
			get_viewport().warp_mouse(_slot_rect(9).get_center() * (Vector2(DisplayServer.window_get_size()) / Vector2(VW, VH)))
		elif f == 84:
			_demo_shot("wc3_farm")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_WTIP") != "":
		if f == 2:
			weapons = ["rost", "rubin", "mond", "smaragd", "hammer", "schatten", "eisspeer", "sternen"]
			_enter_dungeon(4242)
		elif f == 40:
			var vs := get_viewport().get_visible_rect().size
			var n := weapons.size()
			var w := n * 28.0 + 8.0
			get_viewport().warp_mouse(Vector2((vs.x - w) * 0.5 + 5.0 + 5 * 28.0 + 12.0, vs.y - 40.0 + 16.0))
		elif f == 50:
			_demo_shot("wt_tip")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_HORSE") != "":
		_demo_horse(f)
		return
	if OS.get_environment("DEMO_GEST") != "":
		if f == 2:
			_set_area("town")
			player = Vector2(129 * T, 47 * T)
			cam.position = player
			cam.reset_smoothing()
			day_time = DAY_LENGTH * 0.35
			look = [2, 7, 8, 3]
			wear = [5, 0]
			_apply_look(true)
		elif f == 5:
			act_anim = "hammer"
			act_t = 0.0
		elif f == 22:
			_demo_shot("g1")
			act_anim = "reel"
			act_t = 0.0
		elif f == 40:
			_demo_shot("g2")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_FOLK") != "":
		if f == 2:
			_set_area("town")
			player = Vector2(129 * T, 47 * T)
			cam.position = player
			cam.reset_smoothing()
			day_time = DAY_LENGTH * 0.35
		elif f == 6:
			var n := 0
			for fk in folk.folk:
				fk["out"] = true
				fk["path"] = []
				fk["wait"] = 99.0
				fk["p"] = Vector2((121 + (n % 9) * 2) * T, (44 + int(n / 9) * 3 + (n % 2)) * T)
				n += 1
		elif f == 30:
			_demo_shot("folk1")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_LOOK") != "":
		if f == 2:
			menu_open = true
			menu_page = "look"
			look_row = 1
			var t0 := Time.get_ticks_msec()
			look = [3, 5, 1, 1]
			wear = [3, 0]
			_apply_look(false)
			print("RECOLOR idle ms ", Time.get_ticks_msec() - t0)
			t0 = Time.get_ticks_msec()
			_apply_look(true)
			print("RECOLOR all ms ", Time.get_ticks_msec() - t0)
		elif f == 20:
			_demo_shot("look1")
			look = [1, 3, 4, 2]
			wear = [4, 1]
			_apply_look(true)
			look_row = 5
		elif f == 40:
			_demo_shot("look2")
			menu_open = false
			get_tree().quit()
		return
	if OS.get_environment("DEMO_PILE") != "":
		if f == 2:
			_set_area("town")
			season = 2
			var found := Vector2i(-1, -1)
			for ty in range(70, 110):
				for tx in range(106, 140):
					if found.x < 0 and amb._pile_at(tx, ty):
						found = Vector2i(tx, ty)
			print("PILE ", found)
			player = Vector2(found.x * T + 8, found.y * T + 12 + 20); found = found
			cam.position = player
			cam.reset_smoothing()
			day_time = DAY_LENGTH * 0.35
		elif f == 10:
			_demo_shot("pile0")
			face = Vector2(0, -1)
			jump()
			moving = true
		elif f == 22:
			_demo_shot("pile1")
		elif f == 60:
			_demo_shot("pile2")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_TAG") != "":
		if f == 2:
			_set_area("town")
			player = town.door_pos(2) + Vector2(0, 40)
			cam.position = player
			cam.reset_smoothing()
			day_time = DAY_LENGTH * 0.35
			season = int(OS.get_environment("DEMO_TAG")) % 4
		elif f == 40:
			_demo_shot("tag1")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_COBBLE") != "":
		if f == 2:
			_set_area("town")
			player = Vector2(128 * T, 47 * T)
			cam.position = player
			cam.reset_smoothing()
			day_time = DAY_LENGTH * 0.35
		elif f == 30:
			_demo_shot("cb1")
			player = Vector2(120 * T, 13 * T)
			cam.position = player
			cam.reset_smoothing()
		elif f == 50:
			_demo_shot("cb2")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_TOWN3") != "":
		if f == 2:
			_set_area("town")
			player = Vector2(125 * T, 90 * T)
			cam.position = player
			cam.reset_smoothing()
			day_time = DAY_LENGTH * 0.35
		elif f == 30:
			_demo_shot("t1_south")
			player = Vector2(122 * T, 128 * T)
			cam.position = player
			cam.reset_smoothing()
		elif f == 50:
			_demo_shot("t2_northeast")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_SHAKE") != "":
		if f == 2:
			_set_area("town")
			season = int(OS.get_environment("DEMO_SHAKE")) % 4
			day_time = DAY_LENGTH * 0.3
			var best := -1
			var bd := 1e9
			for di in decor.size():
				var dd: Dictionary = decor[di]
				if SHAKE_TREES.has(dd["k"]) and dd["k"] == "ftree" and int(dd["v"]) % 12 >= 4:
					var dist := (dd["p"] as Vector2).distance_to(Vector2(127 * T, 58 * T))
					if dist < bd:
						bd = dist
						best = di
			_demo_tree = best
			var tp: Vector2 = decor[best]["p"]
			player = tp + Vector2(0, 26)
			cam.position = player
			cam.reset_smoothing()
			for k in 14:
				amb.prints.append({"p": player + Vector2(-60 + k * 5, 14 + (k % 2) * 4), "t": 30.0, "life": 30.0, "k": "snow" if season == 3 else "grass", "ang": 0.0, "r": 0})
		elif f == 20:
			_shake_decor(decor[_demo_tree])
		elif f == 32:
			_demo_shot("sh1")
		elif f == 44:
			_demo_shot("sh2")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_NIGHT") != "":
		if f == 2:
			_set_area("town")
			player = Vector2(135 * T, 33 * T)
			cam.position = player
			cam.reset_smoothing()
			day_time = DAY_LENGTH * 0.8
			season = int(OS.get_environment("DEMO_NIGHT")) % 4
		elif f == 12:
			moving = true
		elif f == 30:
			_demo_shot("n1")
			player = Vector2(104 * T, 27 * T)
			cam.position = player
			cam.reset_smoothing()
		elif f == 50:
			_demo_shot("n2")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_CHURCH") != "":
		if f == 2:
			_set_area("town")
			player = Vector2(135 * T, 33 * T)
			cam.position = player
			cam.reset_smoothing()
			day_time = DAY_LENGTH * 0.35
		elif f == 30:
			_demo_shot("c1")
			player = Vector2(126 * T, 47 * T)
			cam.position = player
			cam.reset_smoothing()
		elif f == 50:
			_demo_shot("c2")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_FPLAT") != "":
		var fp: Array = [Vector2(50, 14), Vector2(40, 52), Vector2(60, 49), Vector2(88, 14)]
		if f == 2:
			_set_area("farm")
			player = fp[0] * T
			cam.position = player
			cam.reset_smoothing()
			day_time = DAY_LENGTH * 0.35
		elif f % 25 == 0 and f / 25 >= 1 and f / 25 <= 4:
			_demo_shot("fp%d" % int(f / 25))
			if f / 25 < 4:
				player = fp[f / 25] * T
				cam.position = player
				cam.reset_smoothing()
		elif f > 110:
			get_tree().quit()
		return
	if OS.get_environment("DEMO_PG") != "":
		if f == 2:
			_set_area("town")
			player = Vector2(115 * T, 120 * T)
			cam.position = player
			cam.reset_smoothing()
			day_time = DAY_LENGTH * 0.35
			print("PG ", town.playgrounds)
		elif f == 30:
			_demo_shot("pg1")
			if not town.playgrounds.is_empty():
				var rr: Rect2i = town.playgrounds[0]["rect"]
				player = Vector2((rr.position.x + 5) * T, (rr.end.y + 1) * T)
				cam.position = player
				cam.reset_smoothing()
		elif f == 60:
			_demo_shot("pg2")
			day_time = DAY_LENGTH * 0.7
		elif f == 90:
			_demo_shot("pg3")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_YARD") != "":
		if f == 2:
			_set_area("town")
			player = Vector2(114 * T, 42 * T)
			cam.position = player
			cam.reset_smoothing()
			day_time = DAY_LENGTH * 0.35
		elif f == 30:
			_demo_shot("y1")
			player = Vector2(120 * T, 104 * T)
			cam.position = player
			cam.reset_smoothing()
		elif f == 50:
			_demo_shot("y2")
			player = Vector2(120 * T, 31 * T)
			cam.position = player
			cam.reset_smoothing()
		elif f == 70:
			_demo_shot("y3")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_PLAT") != "":
		if f == 2:
			_set_area("town")
			player = Vector2(138 * T, 16 * T)
			cam.position = player
			cam.reset_smoothing()
			day_time = DAY_LENGTH * 0.35
		elif f == 30:
			_demo_shot("pl1")
			player = Vector2(141 * T, 38 * T)
			cam.position = player
			cam.reset_smoothing()
		elif f == 50:
			_demo_shot("pl2")
			player = Vector2(133 * T, 86 * T)
			cam.position = player
			cam.reset_smoothing()
		elif f == 70:
			_demo_shot("pl3")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_PARK") != "":
		if f == 2:
			_set_area("town")
			player = Vector2(120 * T, 17 * T)
			cam.position = player
			cam.reset_smoothing()
			day_time = DAY_LENGTH * 0.35
		elif f == 30:
			_demo_shot("pk1")
			player = Vector2(146 * T, 50 * T)
			cam.position = player
			cam.reset_smoothing()
		elif f == 50:
			_demo_shot("pk2")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_TOWN2") != "":
		if f == 2:
			_set_area("town")
			player = Vector2(106 * T, 30 * T)
			cam.position = player
			cam.reset_smoothing()
			day_time = DAY_LENGTH * 0.35
		elif f == 30:
			_demo_shot("n1_town")
			player = Vector2(122 * T, 40 * T)
			cam.position = player
			cam.reset_smoothing()
		elif f == 50:
			_demo_shot("n2_town")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_DOCK") != "":
		if f == 2:
			player = Vector2(74 * T + 8, 11 * T + 6)
			face = Vector2(0, 1)
			cam.position = player
			cam.reset_smoothing()
			day_time = DAY_LENGTH * 0.35
			season = 0
		elif f == 30:
			_demo_shot("d1_dock")
			day_time = DAY_LENGTH * 0.85
		elif f == 50:
			_demo_shot("d2_night")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_WGLOW") != "":
		var wl := ["flamme", "frost", "sternen", "schatten", "smaragd", "stahl"]
		if f == 2:
			_enter_dungeon(4242)
		elif f >= 60 and f < 60 + wl.size() * 12:
			var k := (f - 60) / 12
			if (f - 60) % 12 == 0:
				weapon = wl[k]
			elif (f - 60) % 12 == 11:
				print("WGP ", get_viewport().get_canvas_transform() * player)
				_demo_shot("wg_" + str(wl[k]))
		elif f == 60 + wl.size() * 12:
			get_tree().quit()
		return
	if OS.get_environment("DEMO_HERO") != "":
		if f == 2:
			weapons = ["rost", "rubin", "mond", "smaragd"]
			hero.stored = ["hammer", "sternen"]
			for aid in ["helm_eisen", "brust_ritter", "stiefel_leder", "schild_eisen", "helm_gold"]:
				hero.buy(aid)
			hero.gain_xp(300)
			menu_open = true
			menu_page = "held"
		elif f == 25:
			_demo_shot("e1_held")
			menu_open = false
			_enter_dungeon(4242)
		elif f == 100:
			demo_block = Vector2(1.0, -0.6)
		elif f == 110:
			hero.blocking = true
			hero.block_fx = 0.2
			face = Vector2(1, 0)
			face_left = false
		elif f == 112:
			hero.blocking = true
			_demo_shot("e2_block")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_MAP") != "":
		if f == 2:
			player = town.market_pos + Vector2(0, 30)
			_set_area("town")
			cam.position = player
			cam.reset_smoothing()
			day_time = DAY_LENGTH * 0.4
		elif f == 30:
			_demo_shot("m1_market")
			menu_open = true
			menu_page = "map"
		elif f == 50:
			_demo_shot("m2_map")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_BUILD") != "":
		if f == 2:
			town.pending["barn"] = true
			town.fence_kit = 10
			player = Vector2(26 * T, 22 * T)
			cam.position = player
			cam.reset_smoothing()
			day_time = DAY_LENGTH * 0.3
			start_place()
			_demo_ptile = Vector2i(25, 18)
			print("BUILD why=", can_build("barn", _demo_ptile))
		elif f == 30:
			_demo_shot("b1_ghost")
			_clear_area(town.brect("barn", _demo_ptile))
			for ty in range(15, 19):
				for tx in range(22, 29):
					tiles[ty * W + tx] = S_GRASS
			print("BUILD why2=", can_build("barn", _demo_ptile))
		elif f == 40:
			_demo_shot("b2_ok")
			_finish_build("barn", _demo_ptile)
			place_mode = "fence"
			for k in 6:
				var ftp := Vector2i(20 + k, 21)
				_clear_area(Rect2i(ftp.x, ftp.y, 1, 1))
				town.place_fence(ftp)
			for k in 3:
				var ftp2 := Vector2i(20, 18 + k)
				_clear_area(Rect2i(ftp2.x, ftp2.y, 1, 1))
				town.place_fence(ftp2)
			_demo_ptile = Vector2i(28, 21)
		elif f == 60:
			_demo_shot("b3_placed")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_TAME") != "":
		if f == 2:
			pc.food = 10
			var sc: Dictionary = wild.cats[0]
			player = (sc["p"] as Vector2) + Vector2(10, 4)
			cam.position = player
			cam.reset_smoothing()
			day_time = DAY_LENGTH * 0.3
			print("TAME cats=", wild.cats.size(), " dogs=", wild.dogs.size(), " pets=", pc.pets.size())
		elif f == 20:
			pc.tame(pc.stray_near(player))
		elif f == 24:
			_demo_shot("t1_tame")
		elif f == 30:
			for k in 3:
				pc.stray_cd = 0.0
				var sn: Dictionary = pc.stray_near(player)
				if not sn.is_empty():
					pc.tame(sn)
			print("TAME after pets=", pc.pets.size(), " trust=", pc.trust)
		elif f == 60:
			_demo_shot("t2_adopted")
			enter_house()
			for e in [["pet_catbed", 200, 150], ["pet_cattree", 240, 120], ["pet_bowl1", 180, 180], ["pet_mouse", 120, 170], ["pet_doghouse", 60, 140]]:
				interior.home_list.append({"n": e[0], "x": float(e[1]), "y": float(e[2])})
			interior.rebuild_home()
			pc.pets[0]["hunger"] = 15.0
		elif f == 110:
			_demo_shot("t3_house")
			pc.open(0)
		elif f == 125:
			pc.care(1)
		elif f == 135:
			_demo_shot("t4_panel")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_HOUSE") != "":
		if f == 2:
			player = HOUSE_POS + Vector2(40, 120)
			cam.position = player
			cam.reset_smoothing()
			day_time = DAY_LENGTH * 0.3
		elif f == 30:
			_demo_shot("h1_day")
			day_time = DAY_LENGTH * 0.86
		elif f == 50:
			_demo_shot("h2_night")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_VAULT") != "":
		if f == 2:
			enter_house()
			day_time = DAY_LENGTH * 0.3
			admin_on = true
			for wid in ["rubin", "mond", "frost", "kriegsbeil", "feuerzahn", "paladin", "tiefsee", "phoenix", "weltenschlange"]:
				if not weapons.has(wid):
					weapons.append(wid)
			hero.stored = ["blattklinge", "eiszacke", "holzaxt"]
			for aid in ["helm_leder", "brust_jaeger", "stiefel_glutstahl", "helm_drachen", "schild_mond", "schild_kristall", "brust_drachen"]:
				hero.owned.append(aid)
			harvest_inv["karotte"] = 14
			harvest_inv["kohl"] = 6
			seeds["kohl"] = 9
			wood = 33
			stone = 20
			forage["juwel"] = 5
			forage["obst"] = 8
			potions["heil"] = 3
			gadgets["sprinkler"] = 3
			gadgets["ernter"] = 1
			interior.rebuild_home()
			player = interior.ORIGIN + Vector2(188, 160)
		elif f == 20:
			_demo_shot("vt0_room")
			vlt.deposit_all(-1)
			vlt.deposit("w:" + "rost", 1)
			interior.interact()
			menu_open = true
			menu_page = "vault"
			vlt.tab = 0
		elif f == 30:
			_demo_shot("vt1_waffen")
			vlt.tab = 2
		elif f == 38:
			_demo_shot("vt2_essen")
			vlt.tab = 3
		elif f == 46:
			_demo_shot("vt3_ruestung")
			vlt.tab = 1
		elif f == 54:
			_demo_shot("vt4_werkzeug")
			vlt.withdraw("g:sprinkler", 1)
			vlt.withdraw("w:eiszacke", 1)
			vlt.tab = 0
		elif f == 62:
			_demo_shot("vt5_zurueck")
			menu_page = "held"
			hero.owned = hero.ARMOR_ORDER.duplicate()
		elif f == 72:
			_demo_shot("vt6_held")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_RACK") != "":
		if f == 2:
			enter_house()
			hero.stored = ["rubin", "mond", "smaragd"]
			interior.home_list.append({"n": "weaponrack", "x": 120.0, "y": 70.0})
			interior.rebuild_home()
			player = interior.ORIGIN + Vector2(135, 108)
			day_time = DAY_LENGTH * 0.3
		elif f == 20:
			_demo_shot("rack1")
			interior.interact()
		elif f == 40:
			_demo_shot("rack2")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_RETRO") != "":
		if f == 2:
			enter_house()
			interior.floor_i = 7
			for e in [["rt_sofa_cushion", 120, 120], ["rt_coffeetable", 132, 150], ["rt_armchair_green", 70, 128], ["rt_lamp", 175, 110],
					["rt_clock", 40, 100], ["rt_radio", 200, 140], ["rt_stove", 240, 110], ["rt_rug_big", 110, 160], ["rt_bookcase", 300, 170],
					["rt_kitchen", 300, 60], ["rt_plant", 100, 112]]:
				interior.home_list.append({"n": e[0], "x": float(e[1]), "y": float(e[2])})
			interior.rebuild_home()
			day_time = DAY_LENGTH * 0.3
		elif f == 40:
			_demo_shot("r1_day")
			day_time = DAY_LENGTH * 0.85
		elif f == 60:
			_demo_shot("r2_night")
			leave_house()
			season = 2
			player = Vector2(30 * T, 40 * T)
			cam.position = player
			cam.reset_smoothing()
			day_time = DAY_LENGTH * 0.4
		elif f == 90:
			_demo_shot("r3_autumn")
			season = 0
		elif f == 110:
			_demo_shot("r4_birch")
			_enter_dungeon(777)
		elif f == 160:
			for e in dungeon.enemies:
				print("RETRO enemy ", e["kind"])
			_demo_shot("r5_cave")
			get_tree().quit()
		return
	if OS.get_environment("DEMO_EDIT") != "":
		_demo_edit(f)
		return
	if f == 5:
		player = Vector2(43 * T + 8, 33 * T)
		face = Vector2(0, 1)
		seeds["karotte"] = 20
		_clear_area(Rect2i(34, 29, 16, 13))
		for bk in 4:
			wild.birds[bk]["p"] = player + Vector2(-70.0 + bk * 9.0, 40.0 + bk * 3.0)
			wild.birds[bk]["home"] = wild.birds[bk]["p"]
		for crt in wild.critters:
			if crt["k"] == "bunny":
				crt["p"] = player + Vector2(80.0, 50.0)
				crt["to"] = crt["p"]
				crt["a"] = 1.0
				break
	elif f == 20:
		_demo_shot("01_farm_start")
	elif f == 25:
		selected = 0
		_interact()
	elif f == 36:
		_demo_shot("02_dig")
	elif f == 60:
		selected = TOOLS.size()
		_interact()
	elif f == 85:
		selected = 1
		_interact()
	elif f == 92:
		_demo_shot("03_water")
	elif f == 110:
		var tn := _demo_nearest_tree()
		if tn >= 0:
			var tp: Vector2 = decor[tn]["p"]
			player = tp + Vector2(0, 6)
			face = Vector2(0, -1)
		selected = 2
	elif f == 114 or f == 140 or f == 166:
		_interact()
	elif f == 120:
		_demo_shot("04_chop")
	elif f == 200:
		player = Vector2(43 * T + 8, 35 * T)
		for tx in range(38, 47):
			_mark_worked(37 * W + tx)
			_mark_worked(38 * W + tx)
			_mark_worked(39 * W + tx)
			tiles[37 * W + tx] = S_TILLED
			tiles[38 * W + tx] = S_PLANTED
			crop_type[38 * W + tx] = "karotte"
			growth[38 * W + tx] = 10.0
			tiles[39 * W + tx] = S_GROWN
			crop_type[39 * W + tx] = "karotte"
		for type in PET_TYPES:
			_add_pet(type, Vector2(40 * T + randf() * 40.0, 36 * T))
	elif f == 300:
		_demo_shot("05_pets_working")
	elif f == 330:
		player = Vector2(43 * T + 8, 25 * T)
		face = Vector2(0, -1)
	elif f == 336:
		_demo_shot("06_house")
	elif f == 345:
		_open_menu("main")
	elif f == 350:
		_demo_shot("07_menu")
	elif f == 360:
		wood = 12
		stone = 5
		harvest_inv["karotte"] = 3
		harvest_inv["kohl"] = 5
		dishes["pommes"] = 2
		menu_page = "inventory"
	elif f == 366:
		_demo_shot("08_inventory")
	elif f == 368:
		menu_page = "guide"
		guide_cat = 1
		menu_sel = 3
	elif f == 372:
		_demo_shot("08b_guide")
		menu_page = "inventory"
	elif f == 376:
		menu_page = "cooking"
		menu_sel = 5
	elif f == 382:
		_demo_shot("09_cooking")
	elif f == 392:
		menu_open = false
		player = Vector2(43 * T + 8, 34 * T)
		face = Vector2(0, 1)
		day = 3
		_calendar()
	elif f == 400:
		_demo_shot("10_spring")
	elif f == 405:
		day = SEASON_DAYS + 3
		_calendar()
	elif f == 415:
		_demo_shot("11_summer")
	elif f == 420:
		day = SEASON_DAYS * 2 + 3
		_calendar()
	elif f == 430:
		_demo_shot("12_autumn")
	elif f == 435:
		day = SEASON_DAYS * 3 + 3
		_calendar()
	elif f == 445:
		_demo_shot("13_winter")
	elif f == 450:
		day = SEASON_DAYS + 3
		_calendar()
		day_time = DAY_LENGTH * 0.85
	elif f == 460:
		_demo_shot("14_summer_evening")
	elif f == 462:
		day_time = DAY_LENGTH * 0.3
		player = Vector2(74 * T + 8, 22 * T)
		face = Vector2(0, -1)
	elif f == 468:
		_demo_shot("15_pond")
	elif f == 469:
		player = Vector2(74 * T + 8, 21 * T)
		face = Vector2(0, -1)
		fish_tile = Vector2i(74, 17)
		fish_anchor = player
		fish_state = 2
		fish_t = 50.0
	elif f == 470:
		_demo_shot("15b_fishing")
		fish_state = 0
		player = Vector2(30 * T, 42 * T)
	elif f == 475:
		_demo_shot("16_clutter")
	elif f == 477:
		player = Vector2(80 * T, 36 * T)
	elif f == 479:
		_demo_shot("17_quarry")
	elif f == 482:
		player = Vector2(50 * T + 16, 29 * T)
		face = Vector2(0, -1)
		day_time = DAY_LENGTH * 0.2
	elif f == 490:
		_demo_shot("18_shop")
	elif f == 492:
		coins = 400
		wood = 20
		stone = 20
		_open_menu("shop")
		menu_sel = 2
	elif f == 498:
		_demo_shot("19_shop_menu")
	elif f == 500:
		menu_open = false
		player = Vector2(43 * T + 8, 28 * T)
		day_time = DAY_LENGTH * 0.9
		for crt in wild.critters:
			if crt["k"] == "fox":
				crt["p"] = player + Vector2(90.0, 30.0)
				crt["to"] = player + Vector2(110.0, 30.0)
				crt["a"] = 1.0
				break
	elif f == 508:
		_demo_shot("20_night")
	elif f == 510:
		day_time = DAY_LENGTH * 0.2
		player = Vector2(43 * T + 8, 34 * T)
	elif f == 518:
		_demo_shot("21_morning_rays")
	elif f == 522:
		menu_open = true
		menu_page = "look"
		menu_sel = 2
		_set_hair("longhair")
	elif f == 528:
		_demo_shot("22_look")
	elif f == 530:
		menu_open = false
		_set_hair("spikeyhair")
		player = Vector2(34 * T, 36 * T)
	elif f == 545:
		_demo_shot("23_cats")
	elif f == 548:
		player = Vector2(HOUSE_POS.x + float(TEX_HOUSE.get_width()) * 0.5, HOUSE_POS.y + float(TEX_HOUSE.get_height()) + 6.0)
		enter_house()
		player = interior.ORIGIN + Vector2(150.0, 150.0)
	elif f == 556:
		_demo_shot("24_interior")
	elif f == 558:
		player = interior.ORIGIN + Vector2(300.0, 72.0)
	elif f == 566:
		_demo_shot("25_interior_bath")
	elif f == 568:
		player = interior.ORIGIN + Vector2(414.0, 192.0)
	elif f == 576:
		_demo_shot("26_interior_bed")
	elif f == 578:
		leave_house()
	elif f == 580:
		player = Vector2(30 * T, 30 * T)
		face = Vector2(1, 0)
	elif f == 590:
		_demo_shot("30_road_fences")
		for bid in town.BUILD_ORDER:
			_finish_build(bid, town.DEFAULT_TILE[bid])
		player = Vector2(27 * T, 25 * T)
	elif f == 600:
		_demo_shot("31_ranch")
		player = Vector2(63 * T, 23 * T)
	elif f == 610:
		_demo_shot("32_glasshouse")
		player = Vector2(97 * T, 30 * T)
	elif f == 620:
		_demo_shot("33_town_gate")
		player = Vector2(123 * T, 40 * T)
	elif f == 630:
		_demo_shot("34_town_plaza")
		player = Vector2(106 * T, 29 * T)
	elif f == 640:
		_demo_shot("35_town_houses")
		player = town.door_pos(0)
		enter_house("rosa")
	elif f == 650:
		_demo_shot("36_rosa_room")
		talk("rosa")
	elif f == 662:
		_demo_shot("37_dialog")
		dlg = {}
		leave_house()
		harvest_inv["karotte"] = 7
		player = town.door_pos(2)
		enter_house("tom")
	elif f == 670:
		_demo_shot("38_tom_room")
		town.built["well"] = false
		town.rebuild_dynamic()
		open_build_menu()
	elif f == 680:
		_demo_shot("39_build_menu")
		menu_open = false
		leave_house()
		player = town.door_pos(0)
	elif f == 690:
		_demo_shot("40_town_quest_marker")
		menu_open = true
		menu_page = "guide"
		guide_cat = 4
		menu_sel = 1
	elif f == 698:
		_demo_shot("41_guide_town")
		menu_page = "guide"
		guide_cat = 3
		menu_sel = 2
	elif f == 706:
		_demo_shot("42_guide_buildings")
		menu_open = false
	elif f == 710:
		day = 7
		day_time = DAY_LENGTH * 0.8
		area = "farm"
		player = town.CAVE_POS + Vector2(0.0, 30.0)
		face = Vector2(1, 0)
		face_left = false
		_apply_cam_limits_to(cam)
		cam.position = player
		cam.reset_smoothing()
		tool_lv["hoe"] = 2
		tool_lv["axe"] = 3
		selected = 0
		dig_spots.clear()
		dig_spots[floori(player.y / T) * W + floori(player.x / T) + 2] = true
	elif f == 725:
		_demo_shot("43_moon_gate")
	elif f == 728:
		_interact()
	elif f == 733:
		_demo_shot("44_tool_aura")
		weapons = ["rost"]
		_award_weapon("rubin")
	elif f == 745:
		_demo_shot("45_weapon_found")
		banner = {}
		_start_trans("dungeon")
	elif f == 757:
		_demo_shot("46_loading")
	elif f == 840:
		weapons = ["rost", "rubin", "mond", "smaragd"]
		weapon = "mond"
		_enter_dungeon(4242)
	elif f == 860:
		_demo_shot("47_dungeon")
		for en in dungeon.enemies:
			if not en["boss"]:
				en["p"] = player + Vector2(26.0, 0.0)
				en["st"] = "chase"
				break
		face = Vector2(1, 0)
		face_left = false
	elif f == 880:
		_interact()
		for pk in 3:
			dungeon.props.append({"p": player + Vector2(-30.0 + pk * 9.0, 14.0), "kind": "pot", "v": pk, "c": pk, "hp": 1.0, "shake": 0.0})
		dungeon.props.append({"p": player + Vector2(-48.0, 30.0), "kind": "pot", "v": 1, "c": 3, "hp": 1.0, "shake": 0.0})
		dungeon.shots.append({"p": player + Vector2(-60.0, -30.0), "v": Vector2(40.0, 20.0), "t": 0.0, "dmg": 0, "k": "dark"})
		dungeon.shots.append({"p": player + Vector2(70.0, -40.0), "v": Vector2(-50.0, 25.0), "t": 0.0, "dmg": 0, "k": "acid"})
	elif f == 884:
		for pk2 in range(dungeon.props.size() - 1, -1, -1):
			if dungeon.props[pk2]["kind"] == "pot" and int(dungeon.props[pk2]["c"]) == 0:
				dungeon._break_prop(pk2)
	elif f == 888:
		_demo_shot("48_combat")
	elif f == 900:
		for en2 in dungeon.enemies:
			if en2["boss"]:
				player = (en2["p"] as Vector2) + Vector2(-70.0, 0.0)
				en2["st"] = "chase"
		face = Vector2(1, 0)
		weapon = "smaragd"
		cam.position = player
		cam.reset_smoothing()
	elif f == 925:
		_demo_shot("49_boss")
		hp = 6
		for k in dungeon.chests.size():
			dungeon.chests[k]["open"] = false
	elif f == 930:
		_leave_dungeon()
		menu_open = true
		menu_page = "guide"
		guide_cat = 5
		menu_sel = 0
	elif f == 940:
		_demo_shot("50_guide_cave")
		menu_open = false
		tool_lv["hoe"] = 1
		tool_lv["axe"] = 1
		weapons = ["rost"]
		weapon = "rost"
		day = 1
		player = Vector2(126 * T, 49 * T)
		day_time = DAY_LENGTH * 0.9
	elif f == 952:
		_demo_shot("51_town_night")
		force_rain = true
		day_time = DAY_LENGTH * 0.35
		player = Vector2(40 * T, 24 * T)
	elif f == 954:
		pass
	elif f == 958:
		_demo_shot("52_rain")
		force_rain = false
		player = town.FOREST_POS + Vector2(30.0, 14.0)
		cam.position = player
		cam.reset_smoothing()
	elif f >= 960 and f < 960 + DEMO_SOUNDS.size() * 20 and (f - 960) % 20 == 0:
		_play(DEMO_SOUNDS[(f - 960) / 20], 0.0)
	elif f == 960 + DEMO_SOUNDS.size() * 20 + 30:
		day_time = DAY_LENGTH * 0.3
		area = "farm"
		player = town.FOREST_POS + Vector2(30.0, 14.0)
		_apply_cam_limits_to(cam)
		cam.position = player
		cam.reset_smoothing()
	elif f == 960 + DEMO_SOUNDS.size() * 20 + 40:
		_demo_shot("53_forest_gate")
		_enter_dungeon(4321, true)
	elif f == 960 + DEMO_SOUNDS.size() * 20 + 60:
		_demo_shot("54_forest")
		for en in dungeon.enemies:
			if not en["boss"] and not dungeon.KINDS[en["kind"]].has("peaceful"):
				player = (en["p"] as Vector2) + Vector2(-40.0, 0.0)
				break
		cam.position = player
		cam.reset_smoothing()
	elif f == 960 + DEMO_SOUNDS.size() * 20 + 80:
		_demo_shot("55_forest_fight")
		for en2 in dungeon.enemies:
			if en2["boss"]:
				player = (en2["p"] as Vector2) + Vector2(-60.0, 0.0)
		cam.position = player
		cam.reset_smoothing()
	elif f == 960 + DEMO_SOUNDS.size() * 20 + 100:
		_demo_shot("56_forest_boss")
		day_time = DAY_LENGTH * 0.85
	elif f == 960 + DEMO_SOUNDS.size() * 20 + 115:
		_demo_shot("57_forest_night")
	elif f == 960 + DEMO_SOUNDS.size() * 20 + 118:
		_leave_dungeon()
		day_time = DAY_LENGTH * 0.75
		whirl_pos = Vector2(74 * T + 8.0, 17 * T + 8.0)
		whirl_area = "farm"
		whirl_day = day
		player = whirl_pos + Vector2(0.0, 40.0)
		cam.position = player
		cam.reset_smoothing()
	elif f == 960 + DEMO_SOUNDS.size() * 20 + 130:
		_demo_shot("58_whirl")
		_enter_dungeon(777, false, true)
	elif f == 960 + DEMO_SOUNDS.size() * 20 + 148:
		_demo_shot("59_sea")
		for en in dungeon.enemies:
			if not en["boss"] and en["kind"] != "mine":
				player = (en["p"] as Vector2) + Vector2(-40.0, 0.0)
				break
		cam.position = player
		cam.reset_smoothing()
	elif f == 960 + DEMO_SOUNDS.size() * 20 + 165:
		_demo_shot("60_sea_fight")
		for en2 in dungeon.enemies:
			if en2["boss"]:
				player = (en2["p"] as Vector2) + Vector2(-60.0, 0.0)
		cam.position = player
		cam.reset_smoothing()
	elif f == 960 + DEMO_SOUNDS.size() * 20 + 180:
		_demo_shot("61_sea_boss")
	elif f == 960 + DEMO_SOUNDS.size() * 20 + 190:
		print("DEMO DONE")
		get_tree().quit()


# ---------------------------------------------------------------- Selbsttest (CI)

var no_quality := false


func _smoke_test() -> void:
	no_quality = true
	var start_i := floori(player.y / T) * W + floori(player.x / T)
	if solid[start_i]:
		push_error("SMOKE FAIL: Spieler startet in einem festen Feld")
		_smoke_ok = false
	if decor.size() < 100:
		push_error("SMOKE FAIL: Welt hat zu wenig Deko (%d)" % decor.size())
		_smoke_ok = false

	# Steg begehbar, Spielplatz vorhanden, Zugangswege verbunden
	for bt in [Vector2i(118, 119), Vector2i(122, 120), Vector2i(126, 119)]:
		if solid[bt.y * W + bt.x] or ground[bt.y * W + bt.x] != G_WATER:
			push_error("SMOKE FAIL: Steg bei %s nicht begehbar" % str(bt))
			_smoke_ok = false
	if town.playgrounds.is_empty():
		push_error("SMOKE FAIL: kein Spielplatz erzeugt")
		_smoke_ok = false
	# Nachwachsen: Baum fällen -> nach einigen Tagen wieder da (Farm und Stadt)
	for rt in [Vector2i(30, 52), Vector2i(120, 20)]:
		_clear_area(Rect2i(rt.x - 2, rt.y - 2, 5, 5))
		var rp := Vector2(rt.x * T + 8, (rt.y + 1) * T)
		_queue_regrow("ftree", rp, 1)
		var before := decor.size()
		for dd in 12:
			_regrow_tick()
		if decor.size() != before + 1 and _decor_ok(rt.x, rt.y, true):
			push_error("SMOKE FAIL: Baum wuchs nicht nach bei %s" % str(rt))
			_smoke_ok = false
		_clear_area(Rect2i(rt.x - 2, rt.y - 2, 5, 5))
	town.flower_tiles[7 * W + 7] = true
	if not town.pluck_flower(7, 7) or town.pluck_flower(7, 7):
		push_error("SMOKE FAIL: Blume pflücken")
		_smoke_ok = false
	for dd in 4:
		town.regrow_flowers()
	if town.flower_gone.has(7 * W + 7):
		push_error("SMOKE FAIL: Blume wuchs nicht nach")
		_smoke_ok = false
	town.flower_tiles.erase(7 * W + 7)

	# Schütteln: Tannenzapfen und Obst fallen herunter
	var sv := season
	_clear_area(Rect2i(28, 50, 6, 4))
	_add_decor("pine", Vector2(30 * T + 8, 51 * T), 0, false)
	_add_decor("apple", Vector2(32 * T + 8, 51 * T), 0, false)
	season = 0
	amb.falls.clear()
	for dd in 6:
		decor[decor.size() - 2].erase("cd")
		_shake_decor(decor[decor.size() - 2])
	decor[decor.size() - 1]["ripe"] = true
	_shake_decor(decor[decor.size() - 1])
	var has_item := false
	for fd in amb.falls:
		if fd["k"] == "cone" or fd["k"] == "apple":
			has_item = true
	if not has_item:
		push_error("SMOKE FAIL: Beim Schütteln fiel nichts herunter")
		_smoke_ok = false
	season = 3
	decor[decor.size() - 1].erase("snow")
	amb.falls.clear()
	_shake_decor(decor[decor.size() - 1])
	if amb.falls.is_empty() or bool(decor[decor.size() - 1].get("snow", true)):
		push_error("SMOKE FAIL: Schnee fiel nicht vom Baum")
		_smoke_ok = false
	season = sv
	amb.falls.clear()
	_clear_area(Rect2i(28, 50, 6, 4))

	_clear_area(Rect2i(28, 34, 8, 8))
	var a := Vector2i(30, 36)
	var ai := a.y * W + a.x
	selected = 0  # Hacke
	_act_on(a.x, a.y)
	if tiles[ai] != S_TILLED:
		push_error("SMOKE FAIL: Hacke hat nicht gepflügt")
		_smoke_ok = false
	selected = TOOLS.size()  # Karotten-Samen
	_act_on(a.x, a.y)
	if tiles[ai] != S_PLANTED:
		push_error("SMOKE FAIL: Saat wurde nicht gepflanzt")
		_smoke_ok = false
	selected = 1  # Gießkanne
	_act_on(a.x, a.y)
	if not watered[ai]:
		push_error("SMOKE FAIL: Gießkanne hat nicht gegossen")
		_smoke_ok = false
	_grow_tick(100.0)
	if tiles[ai] != S_GROWN:
		push_error("SMOKE FAIL: Karotte nicht gewachsen")
		_smoke_ok = false
	selected = 0
	_act_on(a.x, a.y)  # ernten (mit der Hand, egal welches Werkzeug)
	if harvest_inv["karotte"] != 1:
		push_error("SMOKE FAIL: Ernte landete nicht im Inventar")
		_smoke_ok = false
	_sell_all()
	if coins != 21:
		push_error("SMOKE FAIL: Verkaufen gab falsche Münzen (%d)" % coins)
		_smoke_ok = false

	coins = 400
	wood = 30
	stone = 30
	var shop_items := _shop_items()
	_shop_buy(1)  # Hacke Stufe 2
	if tool_lv["hoe"] != 2 or shop_items.size() < 10:
		push_error("SMOKE FAIL: Händler-Upgrade funktioniert nicht")
		_smoke_ok = false
	coins = 21
	wood = 0
	stone = 0

	harvest_inv["kartoffel"] = 2
	_cook(1)  # Pommes
	if dishes["pommes"] != 1 or harvest_inv["kartoffel"] != 0:
		push_error("SMOKE FAIL: Kochen funktioniert nicht")
		_smoke_ok = false
	_eat()
	if eat_buff <= 0.0:
		push_error("SMOKE FAIL: Essen gibt keinen Schub")
		_smoke_ok = false
	eat_buff = 0.0
	buffs.clear()
	dishes["tee"] = 1
	_eat()
	if float(buffs.get("regen", 0.0)) <= 0.0 and eat_buff <= 0.0:
		push_error("SMOKE FAIL: Tee gibt keinen Effekt")
		_smoke_ok = false
	buffs.clear()
	eat_buff = 0.0

	# Story-Reihe Seeufer: Tor, Annehmen, Entscheidung, Abgabe, Freischaltung
	var q_save := quest_i
	var coins_save := coins
	quest_i = 20
	stats["gebaut"] = 5
	if not story_gate_ok("seeufer") or story_for("fiona").is_empty():
		push_error("SMOKE FAIL: Seeufer-Reihe startet nicht")
		_smoke_ok = false
	_story_talk("fiona")
	if dlg.is_empty() or (dlg["choices"] as Array).size() != 2:
		push_error("SMOKE FAIL: Story-Dialog hat keine Auswahl")
		_smoke_ok = false
	else:
		_dlg_pick(1)
		if not bool(story_taken.get("seeufer", false)) or int(story_flags.get("fiona", 0)) != -1:
			push_error("SMOKE FAIL: Story-Entscheidung wirkt nicht")
			_smoke_ok = false
	cine = {}
	dlg = {}
	if story_state("fiona") != 3:
		push_error("SMOKE FAIL: Erkundung sollte offen sein")
		_smoke_ok = false
	stats["besuch_forest"] = int(stats.get("besuch_forest", 0)) + 3
	var c1 := coins
	_story_turnin("fiona", {})
	if int(story_i.get("seeufer", 0)) != 1 or coins - c1 < 120:
		push_error("SMOKE FAIL: Story-Abgabe Schritt 1 (%d, %d)" % [int(story_i.get("seeufer", 0)), coins - c1])
		_smoke_ok = false
	_story_accept("seeufer")
	stats["gekocht"] = int(stats.get("gekocht", 0)) + 4
	_story_talk("rosa")
	_dlg_pick(1)
	cine = {}
	if not story_done("seeufer") or not travel_ok(TRAVEL[1]) or str(story_flags.get("shore", "")) != "lease":
		push_error("SMOKE FAIL: Seeufer wird nicht freigeschaltet")
		_smoke_ok = false
	if story_gate_ok("wueste") and quest_i < 11:
		push_error("SMOKE FAIL: Wüsten-Tor ignoriert Farmfortschritt")
		_smoke_ok = false
	var dm_save := deep_max
	deep_max = 2
	if story_for("pater").is_empty():
		push_error("SMOKE FAIL: Pater hat keine Gruft-Aufgabe")
		_smoke_ok = false
	deep_max = dm_save
	if not town.NPCS.has("pater") or town.quest_of("pater").size() != 0:
		push_error("SMOKE FAIL: Pater-Daten")
		_smoke_ok = false
	dlg = {}
	story_i.clear()
	story_taken.clear()
	story_flags.clear()
	stats["gebaut"] = 0
	quest_i = q_save
	coins = coins_save

	# Welten: Untergebiete 1-4 mit Treppe, Untergebiet 5 mit Endboss
	for bm in ["wood", "shore", "desert", "graveyard"]:
		for sb in [1, 4, 5]:
			dungeon.gen(1234 + sb, true, false, 1, false, bm, sb)
			var has_boss := false
			for en in dungeon.enemies:
				if en["boss"]:
					has_boss = true
			if sb < 5 and (dungeon.pending_portal == Vector2.ZERO or dungeon.descend_pos != Vector2.ZERO or has_boss):
				push_error("SMOKE FAIL: %s Untergebiet %d ohne Treppe oder mit Boss" % [bm, sb])
				_smoke_ok = false
			if sb == 5 and (not has_boss or dungeon.descend_pos != Vector2.ZERO or dungeon.pending_portal != Vector2.ZERO):
				push_error("SMOKE FAIL: %s Endgebiet ohne Boss" % bm)
				_smoke_ok = false
	dungeon.gen(99, false, true, 1, false, "wood", 2)
	if dungeon.pending_portal == Vector2.ZERO:
		push_error("SMOKE FAIL: Tiefe Untergebiet 2 ohne Treppe")
		_smoke_ok = false
	dungeon.gen(99, false, false, 1, true, "wood", 3)
	if dungeon.pending_portal == Vector2.ZERO:
		push_error("SMOKE FAIL: Raumstation Untergebiet 3 ohne Treppe")
		_smoke_ok = false
	# Portal bleibt versiegelt, bis 80 % der Gegner besiegt sind; danach Kamerafahrt
	var hb_xp: int = hero.xp
	var hb_lv: int = hero.level
	var hb_pts: int = hero.points
	var hb_coins := coins
	var hb_stats := stats.duplicate()
	var hb_ach := ach_done.duplicate()
	var hb_hp := hp
	for bm2 in ["wood", "shore", "desert", "graveyard"]:
		dungeon.gen(777, true, false, 1, false, bm2, 2)
		var need: int = dungeon.mob_need()
		var total: int = dungeon.mob_total
		if total < 4 or need < 3 or need > total:
			push_error("SMOKE FAIL: %s Gegnerzahl %d/%d unplausibel" % [bm2, need, total])
			_smoke_ok = false
		var killed := 0
		var sealed_ok := true
		for en2 in dungeon.enemies:
			if en2["boss"] or dungeon.KINDS[en2["kind"]].has("peaceful"):
				continue
			if killed >= need - 1:
				break
			dungeon._damage_enemy(en2, 9999.0, Vector2.RIGHT)
			killed += 1
		dungeon.update(0.05)
		if dungeon.descend_pos != Vector2.ZERO or not pcam.is_empty():
			sealed_ok = false
		for en3 in dungeon.enemies:
			if not en3["boss"] and not dungeon.KINDS[en3["kind"]].has("peaceful") and en3["st"] != "dead":
				dungeon._damage_enemy(en3, 9999.0, Vector2.RIGHT)
				break
		dungeon.update(0.05)
		if not sealed_ok or dungeon.descend_pos == Vector2.ZERO or pcam.is_empty():
			push_error("SMOKE FAIL: %s Portal-Regel (versiegelt %s, offen %s)" % [bm2, str(sealed_ok), str(dungeon.descend_pos != Vector2.ZERO)])
			_smoke_ok = false
		pcam = {}
		cam.position_smoothing_enabled = true
	hero.xp = hb_xp
	hero.level = hb_lv
	hero.points = hb_pts
	coins = hb_coins
	stats = hb_stats
	ach_done = hb_ach
	hp = hb_hp
	# Neue Gegner und Endboss-Namen
	for nk in ["eye", "goblin2", "skshield", "maw", "wizard", "imp", "cactus"]:
		if not dungeon.tex.has(nk + "_idle") or dungeon.tex[nk + "_idle"] == null:
			push_error("SMOKE FAIL: Gegner-Grafik %s fehlt" % nk)
			_smoke_ok = false
	for bm3 in ["wood", "shore", "desert", "graveyard"]:
		dungeon.gen(31, true, false, 1, false, bm3, 5)
		if dungeon.boss_name() == "" or dungeon.boss_name() == "Hüter":
			push_error("SMOKE FAIL: %s Endboss ohne Namen" % bm3)
			_smoke_ok = false
		if dungeon.arena_r <= 0.0:
			push_error("SMOKE FAIL: %s Endboss ohne Arena" % bm3)
			_smoke_ok = false
	# Monsterbuch
	var mon_e := monster_entries()
	if mon_e.size() != MON_ORDER.size() + BOSS_ORDER.size() + 1:
		push_error("SMOKE FAIL: Monsterbuch hat %d Einträge" % mon_e.size())
		_smoke_ok = false
	dungeon.gen(99, false, false, 1, false, "wood", 1)

	var tree := -1
	for n in decor.size():
		var kind: String = decor[n]["k"]
		if kind == "tree1":
			tree = n
			break
	if tree < 0:
		push_error("SMOKE FAIL: kein Baum in der Welt")
		_smoke_ok = false
	else:
		var tp: Vector2 = decor[tree]["p"]
		var ttx := floori(tp.x / T)
		var tty := floori((tp.y - 1.0) / T)
		var decor_before := decor.size()
		selected = 2  # Axt
		for n in 6:
			_act_on(ttx, tty)
			if decor.size() < decor_before:
				break
		if wood < 4 or decor.size() != decor_before - 1:
			push_error("SMOKE FAIL: Baum fällen gab kein Holz")
			_smoke_ok = false

	# Spieler bewegt sich nicht durch das Haus
	player = Vector2(690, HOUSE_TILES.end.y * T + 8)
	var before_y := player.y
	for n in 60:
		var np := Vector2(player.x, player.y - 2.0)
		if not _blocked(np):
			player = np
	if player.y >= before_y or player.y < (HOUSE_TILES.end.y * T):
		push_error("SMOKE FAIL: Kollision am Haus (%f)" % player.y)
		_smoke_ok = false
	player = SPAWN

	for type in PET_TYPES:
		_add_pet(type, Vector2(28 * T, 40 * T))
	seeds["kohl"] = 2
	var b := 38 * W + 30
	var c := 38 * W + 31
	var d := 38 * W + 32
	_mark_worked(b)
	_mark_worked(c)
	_mark_worked(d)
	tiles[b] = S_TILLED
	tiles[c] = S_PLANTED
	crop_type[c] = "karotte"
	tiles[d] = S_GROWN
	crop_type[d] = "karotte"
	for n in 900:
		_update_pets(0.1)
	if tiles[b] == S_TILLED:
		push_error("SMOKE FAIL: Säer hat nicht gesät")
		_smoke_ok = false
	if not watered[c]:
		push_error("SMOKE FAIL: Gießer hat nicht gegossen")
		_smoke_ok = false
	if tiles[d] == S_GROWN:
		push_error("SMOKE FAIL: Ernter hat nicht geerntet")
		_smoke_ok = false

	var e := 40 * W + 40
	tiles[e] = S_GROWN
	crop_type[e] = "ei"
	var count := pets.size()
	_harvest(e)
	if pets.size() != count + 1:
		push_error("SMOKE FAIL: Pet-Ei gab kein Haustier")
		_smoke_ok = false

	if season != 0 or _crop_in_season("kuerbis"):
		push_error("SMOKE FAIL: Startjahreszeit stimmt nicht")
		_smoke_ok = false
	var kk := 41 * W + 30
	_mark_worked(kk)
	tiles[kk] = S_PLANTED
	crop_type[kk] = "kuerbis"
	day = SEASON_DAYS
	_new_day()  # Sommer: Kürbis geht ein
	if season != 1 or tiles[kk] != S_TILLED:
		push_error("SMOKE FAIL: Jahreszeitenwechsel (Kürbis lebt noch oder falsche Saison)")
		_smoke_ok = false
	day = SEASON_DAYS * 2
	_new_day()
	if season != 2 or not _crop_in_season("kuerbis"):
		push_error("SMOKE FAIL: Herbst stimmt nicht")
		_smoke_ok = false
	day = SEASON_DAYS * 4
	_new_day()
	if season != 0 or year != 2:
		push_error("SMOKE FAIL: Jahreswechsel (Saison %d Jahr %d)" % [season, year])
		_smoke_ok = false
	for s in 4:
		season = s
		queue_redraw()
	day = 1
	_calendar()

	# Guide-Buch
	for gc in GUIDE_CATS.size():
		if guide_list(gc).is_empty():
			push_error("SMOKE FAIL: Guide-Kategorie %d leer" % gc)
			_smoke_ok = false

	# Angeln: Biss und Fang
	fish_tile = Vector2i(40, 36)
	var f0 := 0
	for fk in ["forelle", "karpfen", "goldfisch", "stiefel"]:
		f0 += int(forage[fk])
	fish_state = 2
	fish_anchor = player
	fish_pick = "forelle"
	fish_test_skip = true
	_fish_reel()
	fish_test_skip = false
	var f1 := 0
	for fk in ["forelle", "karpfen", "goldfisch", "stiefel"]:
		f1 += int(forage[fk])
	if f1 != f0 + 1 or fish_state != 0:
		push_error("SMOKE FAIL: Angeln brachte keinen Fang")
		_smoke_ok = false
	forage["forelle"] = 0
	forage["karpfen"] = 0
	forage["goldfisch"] = 0
	forage["stiefel"] = 0

	# Hausinneres: betreten, Wand blockiert, Ausgang, Bett, verlassen
	player = house_door()
	if not near_door():
		push_error("SMOKE FAIL: Haustür nicht erreichbar")
		_smoke_ok = false
	var back := player
	enter_house()
	if not indoor or interior.blocked(interior.spawn()):
		push_error("SMOKE FAIL: Hausinneres (Startposition blockiert)")
		_smoke_ok = false
	if not interior.blocked(interior.ORIGIN + Vector2(100.0, 20.0)):
		push_error("SMOKE FAIL: Hausinneres (Wand nicht fest)")
		_smoke_ok = false
	interior.update()
	if interior.hint == "":
		push_error("SMOKE FAIL: Hausinneres (keine Bedienstelle am Ausgang)")
		_smoke_ok = false
	queue_redraw()
	day_time = DAY_LENGTH * 0.6
	var day0 := day
	sleep_in_bed()
	if day != day0 + 1:
		push_error("SMOKE FAIL: Schlafen hat keinen neuen Tag gebracht")
		_smoke_ok = false
	leave_house()
	if indoor or player.distance_to(back) > 1.0:
		push_error("SMOKE FAIL: Haus verlassen")
		_smoke_ok = false
	day = 1
	_calendar()

	# Mondhöhle: Mondphase, Erzeugung, Kampf, Beute
	var pre_player := player
	var pre_face := face
	day = 7
	day_time = DAY_LENGTH * 0.7
	if not is_full_moon() or not moon_open():
		push_error("SMOKE FAIL: Vollmond sollte die Höhle öffnen")
		_smoke_ok = false
	day_time = DAY_LENGTH * 0.3
	if moon_open():
		push_error("SMOKE FAIL: Höhle am Tag offen")
		_smoke_ok = false
	day = 3
	if is_full_moon():
		push_error("SMOKE FAIL: Vollmond an falschem Tag")
		_smoke_ok = false
	day = 1
	var cave_i := floori(town.CAVE_POS.y / T) * W + floori(town.CAVE_POS.x / T)
	if ground[cave_i] != G_GRASS or solid[cave_i]:
		push_error("SMOKE FAIL: Platz für den Höhleneingang ist nicht frei")
		_smoke_ok = false
	area = "town"
	_set_area("farm")
	if _blocked(player) or _blocked(player + Vector2(-8.0, 0.0)):
		push_error("SMOKE FAIL: Rückkehr aus der Stadt blockiert bei %s" % str(player))
		_smoke_ok = false
	area = "farm"
	_set_area("town")
	if _blocked(player) or _blocked(player + Vector2(8.0, 0.0)):
		push_error("SMOKE FAIL: Stadt-Eingang blockiert bei %s" % str(player))
		_smoke_ok = false
	area = "farm"
	var fg_i := floori((town.FOREST_POS.y + 12.0) / T) * W + floori((town.FOREST_POS.x + 20.0) / T)
	if solid[fg_i]:
		push_error("SMOKE FAIL: Waldeingang blockiert")
		_smoke_ok = false
	for sd in [5, 66, 777, 8888]:
		dungeon.gen(sd, false, true)
		if not dungeon.reachable_all() or dungeon.enemies.is_empty() or dungeon.boss_room < 1:
			push_error("SMOKE FAIL: Tiefe %d fehlerhaft" % sd)
			_smoke_ok = false
		if dungeon.blocked(dungeon.spawn + Vector2(0.0, 22.0)):
			push_error("SMOKE FAIL: Tiefe %d: Startpunkt blockiert" % sd)
			_smoke_ok = false
		dun = true
		player = dungeon.spawn + Vector2(0.0, 22.0)
		for k in 40:
			dungeon.update(0.05)
			inv_t = 0.0
			hp = hp_max
		for n3 in range(dungeon.props.size() - 1, -1, -1):
			dungeon._break_prop(n3)
		for k in 20:
			dungeon.update(0.05)
		dun = false
	inv_t = 0.0
	hp = hp_max
	force_zombie = true
	fish_tile = Vector2i(74, 17)
	fish_state = 2
	_fish_reel()
	if whirl_day != day or not whirl_open():
		push_error("SMOKE FAIL: Zombiefisch öffnet keinen Strudel")
		_smoke_ok = false
	whirl_day = -1
	for sd2 in [5, 77, 4242]:
		dungeon.gen(sd2, false, false, 1, true)
		if not dungeon.reachable_all() or dungeon.enemies.is_empty() or dungeon.boss_room < 1:
			push_error("SMOKE FAIL: Raumstation %d" % sd2)
			_smoke_ok = false
	for sd in [7, 88, 999, 1234, 54321]:
		dungeon.gen(sd, true)
		if not dungeon.reachable_all() or dungeon.enemies.is_empty() or dungeon.boss_room < 1 or dungeon.trees.is_empty():
			push_error("SMOKE FAIL: Wald %d fehlerhaft" % sd)
			_smoke_ok = false
		if dungeon.blocked(dungeon.spawn + Vector2(0.0, 22.0)):
			push_error("SMOKE FAIL: Wald %d: Startpunkt blockiert" % sd)
			_smoke_ok = false
		dun = true
		player = dungeon.spawn + Vector2(0.0, 22.0)
		for k in 30:
			dungeon.update(0.05)
		for n2 in range(dungeon.props.size() - 1, -1, -1):
			dungeon._break_prop(n2)
		for k in 30:
			dungeon.update(0.05)
		inv_t = 0.0
		hp = hp_max
		dun = false
	for sd in [11, 222, 3333, 44444, 555555, 6666666]:
		dungeon.gen(sd)
		if not dungeon.reachable_all() or dungeon.enemies.is_empty() or dungeon.boss_room < 1:
			push_error("SMOKE FAIL: Höhle %d fehlerhaft" % sd)
			_smoke_ok = false
		if dungeon.blocked(dungeon.spawn + Vector2(0.0, 22.0)):
			push_error("SMOKE FAIL: Höhle %d: Startpunkt blockiert" % sd)
			_smoke_ok = false
	dungeon.gen(77)
	dun = true
	area = "dungeon"
	player = dungeon.spawn + Vector2(0.0, 22.0)
	face = Vector2(1, 0)
	var e1: Dictionary = {}
	for en in dungeon.enemies:
		if not en["boss"]:
			e1 = en
			break
	e1["p"] = player + Vector2(14.0, 0.0)
	var hp0: float = e1["hp"]
	dungeon._player_hit()
	if float(e1["hp"]) >= hp0:
		push_error("SMOKE FAIL: Schlag traf nicht")
		_smoke_ok = false
	dungeon._damage_enemy(e1, 99.0, Vector2.RIGHT)
	if e1["st"] != "dead" or dungeon.loot.is_empty():
		push_error("SMOKE FAIL: Gegner fällt nicht oder lässt nichts fallen")
		_smoke_ok = false
	for k in 60:
		dungeon.update(0.05)
	# alle Gegnerarten einmal angreifen lassen, Mimic-Truhe testen
	var n_en: int = dungeon.enemies.size()
	for kind_k in dungeon.KINDS.keys():
		dungeon._spawn_enemy(str(kind_k), player + Vector2(16.0, 0.0), false)
		dungeon._set_state(dungeon.enemies[dungeon.enemies.size() - 1], "attack")
	dungeon.chests.append({"p": player + Vector2(0.0, 6.0), "open": false, "tier": 0, "mimic": true})
	if not dungeon.try_interact() or dungeon.enemies[dungeon.enemies.size() - 1]["kind"] != "mimic":
		push_error("SMOKE FAIL: Mimic-Truhe")
		_smoke_ok = false
	for k in 40:
		dungeon.update(0.05)
		inv_t = 0.0
		hp = hp_max
	dungeon.enemies.resize(n_en)
	dungeon.shots.clear()
	inv_t = 0.0
	hp = hp_max
	var hp1 := hp
	hurt_player(2, player + Vector2(10.0, 0.0))
	hurt_player(2, player + Vector2(10.0, 0.0))
	if hp != hp1 - 2:
		push_error("SMOKE FAIL: Schaden/Unverwundbarkeit")
		_smoke_ok = false
	hp = hp_max
	inv_t = 0.0
	weapons = ["rost"]
	weapon = "rost"
	# Waffen fallen nur aus Endboss-Truhen (Stufe 3) mit 20 %, normale Truhen nie
	var gotn := 0
	var gotb := 0
	for k in 200:
		dungeon.weapon_found = false
		var bn := weapons.size()
		roll_treasure(1, player, true)
		if weapons.size() > bn:
			gotn += 1
		weapons = ["rost"]
		dungeon.weapon_found = false
		roll_treasure(3, player, true)
		if weapons.size() > 1:
			gotb += 1
		weapons = ["rost"]
	if gotn != 0 or gotb < 15 or gotb > 70:
		push_error("SMOKE FAIL: Waffenregel (normal %d, Endboss %d von 200)" % [gotn, gotb])
		_smoke_ok = false
	weapons = ["rost"]
	weapon = "rost"
	banner = {}
	dun = false
	area = "farm"
	_gen_dig_spots()
	if dig_spots.size() < 3:
		push_error("SMOKE FAIL: Fundstellen fehlen")
		_smoke_ok = false
	for rk in ["blumenkohl", "gruenkohl", "pastinake", "weizen"]:
		if not seeds.has(rk) or not crop_tex.has(rk):
			push_error("SMOKE FAIL: seltene Pflanze %s fehlt" % rk)
			_smoke_ok = false
	player = pre_player
	face = pre_face
	# Stadt: Straße begehbar, Häuser betretbar, Gespräch, Auftrag, Bauen
	for tx in range(40, 121):
		if solid[29 * W + tx] or solid[30 * W + tx]:
			push_error("SMOKE FAIL: Straße zur Stadt blockiert bei x=%d" % tx)
			_smoke_ok = false
			break
	area = "town"
	for hi in town.HOUSES.size():
		player = town.door_pos(hi)
		if _blocked(player) or not near_any_door():
			push_error("SMOKE FAIL: Stadthaus %d nicht erreichbar" % hi)
			_smoke_ok = false
		var hid: String = town.HOUSES[hi]["id"]
		enter_house(hid)
		if interior.blocked(interior.spawn()):
			push_error("SMOKE FAIL: Raum %s: Start blockiert" % hid)
			_smoke_ok = false
		interior.update()
		if interior.hint == "":
			push_error("SMOKE FAIL: Raum %s ohne Ausgang" % hid)
			_smoke_ok = false
		talk(hid)
		if dlg.is_empty():
			push_error("SMOKE FAIL: kein Gespräch mit %s" % hid)
			_smoke_ok = false
		dlg = {}
		queue_redraw()
		leave_house()
	harvest_inv["karotte"] = 6
	town.npc_taken["rosa"] = true
	var c0 := coins
	_turn_in("rosa")
	if coins <= c0 or int(town.npc_q.get("rosa", 0)) != 1:
		push_error("SMOKE FAIL: Auftrag abgeben")
		_smoke_ok = false
	shop_mode = "build"
	var bitems := _shop_items()
	if bitems.size() != 11:
		push_error("SMOKE FAIL: Bauliste")
		_smoke_ok = false
	# Waffen per Maus ziehen (Leiste umsortieren, im Ständer verstauen, zurücknehmen)
	var w_bak: Array = weapons.duplicate()
	var st_bak: Array = hero.stored.duplicate()
	var wkeys: Array = WEAPONS.keys()
	weapons = [wkeys[0], wkeys[1], wkeys[2], wkeys[3]]
	hero.stored = []
	if weapons.size() >= 3:
		var w0: String = weapons[0]
		var w2: String = weapons[2]
		hud.hits = [{"r": Rect2(0, 0, 100, 14), "t": "wrow", "i": 0}]
		hud.wzone_act = Rect2(0, 0, 160, 80)
		hud.wzone_sto = Rect2(0, 100, 160, 40)
		var evp := InputEventMouseButton.new()
		evp.button_index = MOUSE_BUTTON_LEFT
		evp.pressed = true
		evp.position = Vector2(10, 5)
		var evr := InputEventMouseButton.new()
		evr.button_index = MOUSE_BUTTON_LEFT
		evr.pressed = false
		evr.position = Vector2(10, 40)
		if not hud.drag_input(evp) or not hud.drag_input(evr) or str(weapons[2]) != w0 or str(weapons[0]) == w0:
			push_error("SMOKE FAIL: Waffe ziehen (umsortieren)")
			_smoke_ok = false
		evr.position = Vector2(10, 110)
		hud.hits = [{"r": Rect2(0, 0, 100, 14), "t": "wrow", "i": 2}]
		var nw := weapons.size()
		if not hud.drag_input(evp) or not hud.drag_input(evr) or weapons.size() != nw - 1 or not hero.stored.has(w0):
			push_error("SMOKE FAIL: Waffe ziehen (verstauen)")
			_smoke_ok = false
		hud.hits = [{"r": Rect2(0, 100, 100, 14), "t": "srow", "i": hero.stored.size() - 1}]
		evp.position = Vector2(10, 105)
		evr.position = Vector2(10, 20)
		if not hud.drag_input(evp) or not hud.drag_input(evr) or weapons.size() != nw or hero.stored.has(w0):
			push_error("SMOKE FAIL: Waffe ziehen (zurücknehmen)")
			_smoke_ok = false
		hud.wdrag = {}
		w2 = w2
	weapons = w_bak
	hero.stored = st_bak
	# Held: Erfahrung, Stufe, Werte, Rüstung, Waffenständer
	var lv0: int = hero.level
	hero.gain_xp(400)
	if hero.level <= lv0 or hero.points <= 0:
		push_error("SMOKE FAIL: Stufenaufstieg")
		_smoke_ok = false
	var hm0: int = hp_max
	hero.add_stat("vit")
	if hp_max != hm0 + 1:
		push_error("SMOKE FAIL: Lebenspunkt")
		_smoke_ok = false
	hero.buy("brust_ritter")
	if hero.armor() < 4:
		push_error("SMOKE FAIL: Rüstung")
		_smoke_ok = false
	weapons = ["rost", "rubin"]
	hero.store_weapon("rubin")
	if weapons.has("rubin") or not hero.stored.has("rubin"):
		push_error("SMOKE FAIL: Waffenständer")
		_smoke_ok = false
	hero.take_weapon("rubin")
	# Gruft als 2D-Level: starten, Endboss simulieren, verlassen
	var gp0: Vector2 = player
	var ga0: String = area
	var gcoins0: int = coins
	var gport0: bool = gruft_portal
	var gbest0: Array = gruft_best.duplicate()
	_start_gruft_2d()
	gruft_t = 83.4
	if not dun or not gruft2d or dungeon.biome != dungeon.gruft_biome(1):
		push_error("SMOKE FAIL: Gruft 2D Start")
		_smoke_ok = false
	else:
		dungeon.sub = dungeon.last_sub()
		dungeon.descend_end = true
		_leave_dungeon()
		if dun or gruft2d or coins < gcoins0 + 300 or not gruft_portal or area != ga0:
			push_error("SMOKE FAIL: Gruft 2D Ende dun=%s g2=%s coins=%d/%d portal=%s area=%s" % [dun, gruft2d, coins, gcoins0, gruft_portal, area])
			_smoke_ok = false
	if gruft_best.size() != gbest0.size() + 1 or absf(float(gruft_best[0]) - 83.4) > 0.01 and gbest0.is_empty():
		push_error("SMOKE FAIL: Gruft 2D Zeit")
		_smoke_ok = false
	gruft_best = gbest0
	gruft_result = {}
	gruft_portal = gport0
	area = ga0
	player = gp0
	# Speicherstand: Eintritt setzt bei Ebene cp+1 fort, Zeit läuft weiter
	gruft_cp = 40
	gruft_cp_t = 500.0
	_start_gruft_2d()
	if not dun or dungeon.sub != 41 or absf(gruft_t - 500.0) > 1.0:
		push_error("SMOKE FAIL: Gruft Speicherstand (Ebene %d, Zeit %f)" % [dungeon.sub, gruft_t])
		_smoke_ok = false
	_leave_dungeon()
	gruft_cp = 0
	gruft_cp_t = 0.0
	gruft_result = {}
	gruft_best = gbest0
	area = ga0
	player = gp0
	# Gruft-Vielfalt: verschiedene Läufe, 20 verschiedene Hüter, Gebietswechsel
	var vd = dungeon
	vd.gruft_plan(1111)
	var o1: Array = vd.gruft_order.duplicate()
	var b1: Array = vd.gruft_biomes.duplicate()
	vd.gruft_plan(2222)
	if o1 == vd.gruft_order and b1 == vd.gruft_biomes:
		push_error("SMOKE FAIL: Gruft-Lauf immer gleich")
		_smoke_ok = false
	var seen_b := {}
	var seen_k := {}
	for fl in range(1, 101):
		seen_b[vd.gruft_biome(fl)] = true
		if fl > 1 and vd.gruft_biome(fl) == vd.gruft_biome(fl - 1) and fl % 5 != 0 and (fl - 1) % 5 != 0:
			push_error("SMOKE FAIL: Gruft gleiche Ebene zweimal %d" % fl)
			_smoke_ok = false
		if fl % 5 == 0:
			var gb: Array = vd.GRUFT_BOSSES[int(vd.gruft_order[fl / 5 - 1])]
			seen_k[str(gb[0])] = true
			if vd.gruft_biome(fl) != str(gb[3]):
				push_error("SMOKE FAIL: Gruft Boss-Gebiet %d" % fl)
				_smoke_ok = false
	if seen_b.size() < 7 or seen_k.size() != 20:
		push_error("SMOKE FAIL: Gruft Vielfalt (%d Gebiete, %d Hüter)" % [seen_b.size(), seen_k.size()])
		_smoke_ok = false
	gruft2d = true
	for vb in vd.GRUFT_BIOMES:
		for vsub in [3, 5]:
			vd.gen(4242 + vsub, true, false, 1, false, vb, vsub)
			var cnt := 0
			for ve in vd.enemies:
				if not bool(ve["boss"]) and ve["st"] != "dead":
					cnt += 1
			if cnt < 3:
				push_error("SMOKE FAIL: Gruft %s Ebene %d hat nur %d Gegner" % [vb, vsub, cnt])
				_smoke_ok = false
			if vsub == 5 and (vd.boss_alive().is_empty() or vd.boss_name() == ""):
				push_error("SMOKE FAIL: Gruft %s Ebene 5 ohne Hüter" % vb)
				_smoke_ok = false
	gruft2d = true
	gruft_pow = 0
	var wd0: float = weapon_dmg("rost")
	gruft_boss_drop("Test")
	if gruft_pow != 1 or weapon_dmg("rost") <= wd0:
		push_error("SMOKE FAIL: Hüter-Trophäe")
		_smoke_ok = false
	gruft_pow = 0
	gruft2d = false
	# Items: alle neuen Waffen haben Bild und Werte, Lagertruhe sortiert selbst
	for wid in ItemsScript.weapon_ids():
		var wd2: Dictionary = WEAPONS[wid]
		if int(wd2["icon"]) >= dungeon.wp_tex.size() or dungeon.wp_tex[int(wd2["icon"])] == null:
			push_error("SMOKE FAIL: Waffenbild %s" % wid)
			_smoke_ok = false
	for aid2 in ItemsScript.ARMOR_NEW_ORDER:
		if not ResourceLoader.exists("res://assets/items/%s.png" % aid2) or not hero.ARMOR.has(aid2):
			push_error("SMOKE FAIL: Rüstungsbild %s" % aid2)
			_smoke_ok = false
	for gid in ItemsScript.GADGET_ORDER:
		if not ResourceLoader.exists("res://assets/items/gad_%s.png" % gid):
			push_error("SMOKE FAIL: Gerätebild %s" % gid)
			_smoke_ok = false
	var wsave: Array = weapons.duplicate()
	var hsave: Array = hero.stored.duplicate()
	var osave: Array = hero.owned.duplicate()
	var gsave: Dictionary = gadgets.duplicate()
	var vsave: Dictionary = vlt.items.duplicate()
	weapons = ["rost", "paladin", "kriegsbeil"]
	weapon = "rost"
	hero.stored = ["tiefsee"]
	hero.owned = ["helm_leder", "brust_drachen"]
	gadgets = {"ernter": 2}
	harvest_inv["karotte"] = 7
	var w0: int = wood
	wood = 12
	vlt.items = {}
	vlt.deposit_all(-1)
	if not (vlt.items.has("w:paladin") and vlt.items.has("w:tiefsee") and vlt.items.has("w:kriegsbeil")) or vlt.items.has("w:rost") \
			or weapons != ["rost"] or not hero.stored.is_empty():
		push_error("SMOKE FAIL: Truhe Waffen %s %s" % [str(vlt.items), str(weapons)])
		_smoke_ok = false
	if vlt.rows_vault(0).size() != 3 or vlt.rows_vault(3).size() != 2 or vlt.rows_vault(1).size() < 2 or vlt.rows_vault(2).is_empty():
		push_error("SMOKE FAIL: Truhe Reiter %s" % str(vlt.items))
		_smoke_ok = false
	if int(vlt.items.get("g:ernter", 0)) != 2 or gadgets.has("ernter") or int(vlt.items.get("f:karotte", 0)) != 7 or int(vlt.items.get("m:holz", 0)) != 12:
		push_error("SMOKE FAIL: Truhe Sonstiges")
		_smoke_ok = false
	vlt.withdraw("g:ernter", 1)
	vlt.withdraw("f:karotte", 3)
	vlt.withdraw("w:paladin", 1)
	if gad_lv("ernter") != 2 or int(harvest_inv["karotte"]) != 3 or not weapons.has("paladin"):
		push_error("SMOKE FAIL: Truhe Herausnehmen")
		_smoke_ok = false
	var vs2: Dictionary = vlt.save()
	vlt.items = {}
	vlt.load_state(vs2)
	if int(vlt.items.get("f:karotte", 0)) != 4:
		push_error("SMOKE FAIL: Truhe Speichern")
		_smoke_ok = false
	# Erze: Kosten ab +3, Kauf verbraucht Erz, Verkaufen lässt Erz liegen, Truhe sortiert Erz in Werkzeug
	var wl_old: Dictionary = wlv.duplicate()
	var fo_old: Dictionary = forage.duplicate()
	var c_old: int = coins
	wlv["rost"] = 3
	var uc := upgrade_cost("rost")
	if (uc["ore"] as Dictionary).is_empty():
		push_error("SMOKE FAIL: Erz-Kosten fehlen")
		_smoke_ok = false
	for oid0 in ItemsScript.ORE_ORDER:
		forage[oid0] = 0
		if not ResourceLoader.exists("res://assets/items/%s.png" % oid0):
			push_error("SMOKE FAIL: Erzbild %s" % oid0)
			_smoke_ok = false
	coins = 99999
	forage["juwel"] = 99
	var it0 := {"kind": "wup", "key": "rost", "coins": 10, "wood": 0, "stone": 0, "gems": 0, "ore": uc["ore"]}
	if shop_affordable(it0):
		push_error("SMOKE FAIL: Erz nicht geprüft")
		_smoke_ok = false
	var oid1: String = (uc["ore"] as Dictionary).keys()[0]
	add_ore(oid1, 5)
	if not shop_affordable(it0):
		push_error("SMOKE FAIL: Erz-Kauf blockiert")
		_smoke_ok = false
	add_ore("erz_gold", 2)
	_sell_all()
	if int(forage["erz_gold"]) != 2:
		push_error("SMOKE FAIL: Erz wurde verkauft")
		_smoke_ok = false
	if vlt.cat_of("o:erz_gold") != 1 or vlt.name_of("o:erz_gold") != "Goldnugget":
		push_error("SMOKE FAIL: Erz in der Truhe")
		_smoke_ok = false
	var orecount := 0
	for oseed in 6:
		dungeon.gen(5000 + oseed, oseed % 2 == 0, false, 1, false, "wood", 2)
		for pp in dungeon.props:
			if pp["kind"] == "ore":
				orecount += 1
	if orecount < 6:
		push_error("SMOKE FAIL: zu wenige Erzadern (%d)" % orecount)
		_smoke_ok = false
	wlv = wl_old
	forage = fo_old
	coins = c_old
	# Pilzalbum: Bilder vorhanden, Fund zählt, 5 Arten geben Belohnung
	for sid0 in ItemsScript.SHROOM_ORDER:
		if not ResourceLoader.exists("res://assets/items/pz_%s.png" % sid0) or not ResourceLoader.exists("res://assets/items/pz_%s_s.png" % sid0):
			push_error("SMOKE FAIL: Pilzbild %s" % sid0)
			_smoke_ok = false
	var sh_old: Dictionary = shrooms.duplicate()
	var c_sh: int = coins
	shrooms = {}
	for k in 4:
		shrooms[ItemsScript.SHROOM_ORDER[k]] = 1
	var tries := 0
	while shrooms.size() < 5 and tries < 500:
		find_shroom(50)
		tries += 1
	if shrooms.size() != 5 or coins < c_sh + 200 or shroom_entries().size() != 31:
		push_error("SMOKE FAIL: Pilzalbum")
		_smoke_ok = false
	shrooms = sh_old
	coins = c_sh
	# Tropenfrüchte: Bilder, Rezepte kochbar, Name und Truhen-Reiter
	for tid0 in ItemsScript.TROPIC_ORDER:
		if not ResourceLoader.exists("res://assets/items/%s.png" % tid0):
			push_error("SMOKE FAIL: Fruchtbild %s" % tid0)
			_smoke_ok = false
	for tr0 in ItemsScript.TROPIC_RECIPES:
		if not ResourceLoader.exists("res://assets/food/%s.png" % str(tr0["icon"])) or not BUFF_OF.has(str(tr0["id"])) or not dishes.has(str(tr0["id"])):
			push_error("SMOKE FAIL: Tropenrezept %s" % str(tr0["id"]))
			_smoke_ok = false
	var hi := -1
	for ri in RECIPES.size():
		if RECIPES[ri]["id"] == "hawaii":
			hi = ri
	var f_old: Dictionary = forage.duplicate()
	var h_old: Dictionary = harvest_inv.duplicate()
	var d_old: int = int(dishes["hawaii"])
	forage["tf_ananas"] = 1
	harvest_inv["kohl"] = 1
	harvest_inv["karotte"] = 1
	_cook(hi)
	if int(dishes["hawaii"]) != d_old + 1 or int(forage["tf_ananas"]) != 0 or forage_name("tf_kokos") != "Kokosnuss" or vlt.cat_of("o:tf_kiwi") != 2:
		push_error("SMOKE FAIL: Hawaii-Pizza kochen")
		_smoke_ok = false
	forage = f_old
	harvest_inv = h_old
	dishes["hawaii"] = d_old
	# Regen-/Schneeschicht darf die Welt nicht zudecken
	if rain_rect.color.a > 0.01 or snow_rect.color.a > 0.01:
		push_error("SMOKE FAIL: Regen-/Schneeschicht nicht durchsichtig")
		_smoke_ok = false
	# Wildnis: Bäume abhacken gibt Holz, Felsen geben Stein
	var dn_old := dun
	var pl_old := player
	var wsel := weapon
	dun = true
	weapon = "rost"
	dungeon.gen(777, true, false, 1, false, "wood", 2)
	var tgt := -1
	for ti2 in dungeon.trees.size():
		if not dungeon.trees[ti2]["edge"] and not dungeon.trees[ti2].has("soft"):
			tgt = ti2
			break
	if tgt < 0:
		push_error("SMOKE FAIL: kein abhackbarer Baum")
		_smoke_ok = false
	else:
		var n_tr: int = dungeon.trees.size()
		player = (dungeon.trees[tgt]["p"] as Vector2) + Vector2(-12, 2)
		face = Vector2(1, 0)
		dungeon.enemies.clear()
		dungeon.loot.clear()
		for hh in 3:
			dungeon._player_hit()
		var nw := 0
		for lt in dungeon.loot:
			if lt["kind"] == "wood":
				nw += 1
		if dungeon.trees.size() != n_tr - 1 or nw < 2:
			push_error("SMOKE FAIL: Baum gibt kein Holz (%d)" % nw)
			_smoke_ok = false
		dungeon.decor.append({"p": player + Vector2(10, 4), "k": "rock_a"})
		dungeon.loot.clear()
		dungeon._player_hit()
		var nst := 0
		for lt2 in dungeon.loot:
			if lt2["kind"] == "stone":
				nst += 1
		if nst < 1:
			push_error("SMOKE FAIL: Fels gibt keinen Stein")
			_smoke_ok = false
	dun = dn_old
	player = pl_old
	weapon = wsel
	# Fantasy-Ei: Fund, Pflanzen, Schlüpfen, Fantasy-Pet gießt mehrere Felder
	var pets_n: int = pets.size()
	var fe0: int = int(seeds.get("fei", 0))
	find_fantasy_egg()
	if int(seeds["fei"]) != fe0 + 1:
		push_error("SMOKE FAIL: Fantasy-Ei nicht erhalten")
		_smoke_ok = false
	var fti := 40 * W + 50
	tiles[fti] = S_GROWN
	crop_type[fti] = "fei"
	_harvest(fti)
	if pets.size() != pets_n + 1 or str((pets[pets.size() - 1] as Dictionary).get("fantasy", "")) == "":
		push_error("SMOKE FAIL: kein Fantasy-Pet geschlüpft")
		_smoke_ok = false
	else:
		var fpet: Dictionary = {}
		for pt9 in PET_TYPES:
			if str(pt9.get("fantasy", "")) == "wasserelf":
				fpet = pt9.duplicate()
		fpet["fantasy"] = "wasserelf"
		var wq: Array = [41 * W + 50, 41 * W + 51, 41 * W + 49]
		for wi in wq:
			tiles[wi] = S_PLANTED
			crop_type[wi] = "karotte"
			watered[wi] = false
		var fake := {"target": wq[0], "role": "giessen", "mult": 3, "fantasy": "wasserelf"}
		_pet_act(fake)
		var wn := 0
		for wi2 in wq:
			if watered[wi2]:
				wn += 1
			tiles[wi2] = S_GRASS
			crop_type[wi2] = ""
		if wn != 3:
			push_error("SMOKE FAIL: Wasserelementar gießt %d statt 3 Felder" % wn)
			_smoke_ok = false
		pets.remove_at(pets.size() - 1)
	seeds["fei"] = fe0
	tiles[fti] = S_GRASS
	# Gewächshaus-Ausbau: 6 Beete
	var ghp_old := gh_plus
	gh_upgrade()
	var gb6: Rect2i = GH_BEDS[5]
	if GH_BEDS.size() != 6 or tiles[gb6.position.y * W + gb6.position.x] == S_GRASS or solid[gb6.position.y * W + gb6.position.x]:
		push_error("SMOKE FAIL: Gewächshaus-Ausbau")
		_smoke_ok = false
	if not ghp_old:
		gh_plus = false
		GH_BEDS = GH_BEDS_BASE.duplicate()
	# Gewächshaus: Beete gepflügt, Winter-Saat erlaubt, Wände fest, rein und raus
	var gb: Rect2i = GH_BEDS[0]
	var gi: int = gb.position.y * W + gb.position.x
	if tiles[gi] == S_GRASS or not solid[GH.position.y * W + GH.position.x] or solid[(GH.position.y + 4) * W + GH.position.x + 3]:
		push_error("SMOKE FAIL: Gewächshaus-Raum")
		_smoke_ok = false
	var ss_old := season
	season = 3
	var gt_old: int = tiles[gi]
	tiles[gi] = S_TILLED
	seeds["tomate"] = int(seeds.get("tomate", 0)) + 1
	var sel_o: int = selected
	sel_seed = "tomate"
	var gpl := player
	var ga := area
	town.built["glass"] = true
	player = town.foot("glass") + Vector2(0, 6)
	area = "farm"
	enter_gh()
	if area != "glass" or _blocked(player):
		push_error("SMOKE FAIL: Gewächshaus betreten")
		_smoke_ok = false
	_plant(gi, "tomate")
	if _wither_out_of_season() != 0 or tiles[gi] != S_PLANTED:
		push_error("SMOKE FAIL: Gewächshaus-Pflanze im Winter eingegangen")
		_smoke_ok = false
	leave_gh()
	if area != "farm":
		push_error("SMOKE FAIL: Gewächshaus verlassen")
		_smoke_ok = false
	tiles[gi] = gt_old
	crop_type[gi] = ""
	season = ss_old
	selected = sel_o
	sel_seed = ""
	player = gpl
	area = ga
	_apply_cam_limits_to(cam)
	# Tiergehege: bauen, füttern, am Morgen Wolle
	var pens_old: Array = town.pens.duplicate(true)
	town.pens = []
	town.add_pen("sheep", Vector2i(20, 50))
	if not town.fence.has(Vector2i(20, 50)) or town.fence.has(Vector2i(23, 54)):
		push_error("SMOKE FAIL: Gehege-Zaun/Tor")
		_smoke_ok = false
	var hv_old: Dictionary = harvest_inv.duplicate()
	harvest_inv["karotte"] = 3
	feed_pen(0)
	var wl0: int = int(forage["wolle"])
	town.daily()
	if int(forage["wolle"]) != wl0 + 3 or bool(town.pens[0]["fed"]) or int(harvest_inv["karotte"]) != 0:
		push_error("SMOKE FAIL: Gehege-Ertrag")
		_smoke_ok = false
	town.remove_pen(0)
	if town.fence.has(Vector2i(20, 50)):
		push_error("SMOKE FAIL: Gehege abbauen")
		_smoke_ok = false
	town.pens = pens_old
	town.rebuild_dynamic()
	harvest_inv = hv_old
	forage["wolle"] = wl0
	# Dünger: gedüngtes Feld wächst schneller und bringt +1
	var fti2 := 42 * W + 60
	var ft_old: int = tiles[fti2]
	tiles[fti2] = S_PLANTED
	crop_type[fti2] = "karotte"
	growth[fti2] = 0.0
	watered[fti2] = true
	fert[fti2] = true
	_mark_worked(fti2)
	_grow_tick(1.0)
	if absf(growth[fti2] - 1.5) > 0.01 and growth[fti2] < 1.4:
		push_error("SMOKE FAIL: Dünger-Wachstum %f" % growth[fti2])
		_smoke_ok = false
	tiles[fti2] = S_GROWN
	var kar0: int = int(harvest_inv["karotte"])
	_harvest(fti2)
	if int(harvest_inv["karotte"]) < kar0 + 2 or fert.has(fti2):
		push_error("SMOKE FAIL: Dünger-Ernte")
		_smoke_ok = false
	harvest_inv["karotte"] = kar0
	tiles[fti2] = ft_old
	# Obstbaum: Setzling wächst in 5 Tagen, trägt dann eigene Früchte
	var orch_old: Array = orchard.duplicate(true)
	orchard = [{"t": Vector2i(20, 58), "f": "kirsche", "age": ORCH_DAYS - 1}]
	var dec_n := decor.size()
	_orch_daily()
	var od := _decor_at(20, 58)
	if od < 0 or str(decor[od].get("fruit", "")) != "kirsche":
		push_error("SMOKE FAIL: Obstbaum ausgewachsen")
		_smoke_ok = false
	else:
		decor[od]["ripe"] = true
		var ob0: int = int(forage["obst"])
		player = Vector2(20 * T + 8, 59 * T + 4)
		face = Vector2(0, -1)
		_hit_decor(od, "hoe")
		if int(forage["obst"]) != ob0 + 4:
			push_error("SMOKE FAIL: Obstbaum pflücken")
			_smoke_ok = false
		forage["obst"] = ob0
		_remove_decor(od)
	orchard = orch_old
	# Bienenstock: Honig über Nacht, ernten; Sprinkler gießt ringsum
	var hives_old: Array = hives.duplicate(true)
	hives = [{"t": Vector2i(22, 58), "honey": 0}]
	var ss0 := season
	season = 1
	_bees_daily()
	if int(hives[0]["honey"]) < 1:
		push_error("SMOKE FAIL: Bienen-Honig")
		_smoke_ok = false
	var hn0: int = int(forage["honig"])
	hive_take(0)
	if int(forage["honig"]) <= hn0:
		push_error("SMOKE FAIL: Honig ernten")
		_smoke_ok = false
	forage["honig"] = hn0
	hives = hives_old
	season = ss0
	var sp_old: Array = sprinklers.duplicate()
	var spi0 := 57 * W + 23
	var spt_old: int = tiles[spi0]
	sprinklers = [Vector2i(22, 57)]
	tiles[spi0] = S_PLANTED
	watered[spi0] = false
	_sprink_daily()
	if not watered[spi0]:
		push_error("SMOKE FAIL: Sprinkler gießt nicht")
		_smoke_ok = false
	tiles[spi0] = spt_old
	sprinklers = sp_old
	# Freundschaft: Geschenk an Rosa, Lieblingssache zählt mehr
	var fr_old: Dictionary = friend.duplicate()
	var gd_old: Dictionary = gift_day.duplicate()
	friend["rosa"] = 0
	var ro0: int = int(harvest_inv.get("rose", 0))
	harvest_inv["rose"] = 1
	give_gift("rosa")
	if int(friend["rosa"]) != 60 or int(harvest_inv["rose"]) != 0:
		push_error("SMOKE FAIL: Geschenk %d" % int(friend["rosa"]))
		_smoke_ok = false
	harvest_inv["rose"] = ro0
	friend = fr_old
	gift_day = gd_old
	dlg = {}
	# Bestellbrett: drei Bestellungen, liefern bezahlt mehr als der Händler
	var ord_old: Array = orders.duplicate(true)
	gen_orders()
	if orders.size() != 3:
		push_error("SMOKE FAIL: Bestellungen erzeugt %d" % orders.size())
		_smoke_ok = false
	orders = [{"k": "c:karotte", "n": 2, "pay": 50, "done": false, "who": "Rosa"}]
	var hk0: int = int(harvest_inv["karotte"])
	harvest_inv["karotte"] = 3
	var cb0 := coins
	board_deliver()
	if coins != cb0 + 50 or int(harvest_inv["karotte"]) != 1 or not bool(orders[0]["done"]):
		push_error("SMOKE FAIL: Bestellung liefern")
		_smoke_ok = false
	coins = cb0
	harvest_inv["karotte"] = hk0
	orders = ord_old
	# Angel-Minispiel: im grünen Bereich gefangen, zweimal daneben = entwischt, Album zählt
	var fl_old: Dictionary = fish_log.duplicate(true)
	fish_log = {}
	var dt_old: float = day_time
	day_time = DAY_LENGTH * 0.3
	seed(4242)   # kein zufälliger Stiefel/Zombiefisch im Test
	fish_pick = "skalar"
	fish_state = 2
	fish_tries = 2
	fish_zone = 0.5
	fish_ph = 0.0
	var sk0: int = int(forage["skalar"])
	_fish_reel()
	if int(forage["skalar"]) != sk0 + 1 or not fish_log.has("skalar"):
		push_error("SMOKE FAIL: Minispiel-Treffer fängt nicht")
		_smoke_ok = false
	fish_state = 2
	fish_tries = 2
	fish_zone = 0.9
	fish_ph = -PI * 0.5
	_fish_reel()
	_fish_reel()
	if fish_state != 0 or int(forage["skalar"]) != sk0 + 1:
		push_error("SMOKE FAIL: Minispiel-Fehlversuche")
		_smoke_ok = false
	for fid0 in ItemsScript.FISH_ORDER:
		if not ResourceLoader.exists("res://assets/items/fi_%s.png" % fid0) or not ResourceLoader.exists("res://assets/items/fi_%s_s.png" % fid0):
			push_error("SMOKE FAIL: Fischbild %s" % fid0)
			_smoke_ok = false
	var salt_seen := {}
	for k in 300:
		salt_seen[ItemsScript.roll_fish("salt", true)] = true
	if salt_seen.size() < 4 or salt_seen.has("forelle"):
		push_error("SMOKE FAIL: Meeresfische")
		_smoke_ok = false
	forage["skalar"] = sk0
	fish_log = fl_old
	day_time = dt_old
	randomize()
	# Schnellleiste: nur vorhandene Saat, Auswahl bleibt am Saatgut, Blättern bei vielen Sorten
	var sd_old: Dictionary = seeds.duplicate()
	var sel_old: int = selected
	for k0 in CROP_KEYS:
		seeds[k0] = 0
	seeds["karotte"] = 2
	seeds["tomate"] = 1
	_select_slot(TOOLS.size() + 1)
	if _slot_seed_key(selected) != "tomate" or num_slots() != TOOLS.size() + 2:
		push_error("SMOKE FAIL: Schnellleiste Auswahl %s" % _slot_seed_key(selected))
		_smoke_ok = false
	seeds["tomate"] = 0
	_sync_slots()
	if _slot_seed_key(selected) != "tomate":
		push_error("SMOKE FAIL: leere Saat verschwindet sofort")
		_smoke_ok = false
	_select_slot(0)
	if seed_view().has("tomate"):
		push_error("SMOKE FAIL: leere Saat bleibt in der Leiste")
		_smoke_ok = false
	for k1 in CROP_KEYS:
		seeds[k1] = 3
	_select_slot(num_slots() - 1)
	if seed_off <= 0 or not _slot_rect(selected).has_point(_slot_rect(selected).get_center()) or _slot_rect(selected).position.x < 0.0:
		push_error("SMOKE FAIL: Schnellleiste blättert nicht")
		_smoke_ok = false
	for kc in CROP_KEYS:
		if not is_egg(kc) and (crop_tex[kc] as Array).size() != 5:
			push_error("SMOKE FAIL: Pflanzenbilder %s" % kc)
			_smoke_ok = false
	seeds = sd_old
	selected = sel_old
	sel_seed = ""
	seed_off = 0
	# Arbeitsgeräte erledigen Hofarbeit
	var ti: int = -1
	for wk in worked:
		if int(wk) / W < FH:
			ti = int(wk)
			break
	if ti >= 0:
		var t_old: int = tiles[ti]
		var ar_old := area
		area = "farm"
		gadgets = {"sprinkler": 5, "ernter": 5}
		tiles[ti] = S_PLANTED
		crop_type[ti] = "karotte"
		watered[ti] = false
		_gadget_tick(30.0)
		if not watered[ti]:
			push_error("SMOKE FAIL: Sprinkler")
			_smoke_ok = false
		tiles[ti] = S_GROWN
		var hv0: int = int(harvest_inv["karotte"])
		_gadget_tick(30.0)
		if tiles[ti] != S_TILLED or int(harvest_inv["karotte"]) <= hv0:
			push_error("SMOKE FAIL: Ernte-Roboter")
			_smoke_ok = false
		tiles[ti] = t_old
		crop_type[ti] = ""
		area = ar_old
	# Beute: jede Seltenheit liefert etwas
	var hs0: int = hero.owned.size()
	for lr in 40:
		gruft_loot(60)
	if hero.owned.size() <= hs0 and gadgets.size() <= 1 and weapons.size() <= 2:
		push_error("SMOKE FAIL: Gruft-Beute")
		_smoke_ok = false
	weapons = wsave
	weapon = "rost"
	hero.stored = hsave
	hero.owned = osave
	gadgets = gsave
	vlt.items = vsave
	wood = w0
	# Werkhof: Ofen bauen, Weizen backen, Brot abholen
	werk.build("ofen")
	harvest_inv["weizen"] = 2
	var br0: int = int(forage["brotlaib"])
	werk.interact("ofen")
	werk.update(100.0)
	werk.interact("ofen")
	if int(forage["brotlaib"]) != br0 + 1 or int(harvest_inv["weizen"]) != 1:
		push_error("SMOKE FAIL: Werkhof Backofen")
		_smoke_ok = false
	harvest_inv["karotte"] = 5
	werk.build("konserve")
	werk.interact("konserve")
	if int(harvest_inv["karotte"]) != 0 or float(werk.state["konserve"]["t"]) <= 0.0:
		push_error("SMOKE FAIL: Konservenfabrik")
		_smoke_ok = false
	var wsv: Dictionary = werk.save()
	werk.state["ofen"]["built"] = false
	werk.load_state(wsv)
	if not bool(werk.state["ofen"]["built"]):
		push_error("SMOKE FAIL: Werkhof speichern")
		_smoke_ok = false
	coins = 2000
	wood = 200
	stone = 200
	for bi in 4:
		_shop_buy(bi)
	for bid in town.BUILD_ORDER:
		if town.pending.has(bid):
			_finish_build(bid, town.DEFAULT_TILE[bid])
	for bid in town.BUILD_ORDER:
		if not bool(town.built[bid]):
			push_error("SMOKE FAIL: %s nicht gebaut" % bid)
			_smoke_ok = false
	var eggs0: int = int(forage["frischei"])
	stall.eggs = 0
	stall.milk = 0
	town.daily()
	# Eier und Milch liegen jetzt im Stall und werden drinnen eingesammelt
	enter_stall("coop")
	player = stall.ORIGIN + Vector2(176, 66)
	stall.interact()
	leave_stall()
	enter_stall("barn")
	for sa in stall.animals:
		if sa["k"] == "cow":
			player = stall.ORIGIN + (sa["p"] as Vector2)
			stall.interact()
	leave_stall()
	if int(forage["frischei"]) != eggs0 + 3 or int(forage["milch"]) < 2:
		push_error("SMOKE FAIL: Tageserträge der Gebäude")
		_smoke_ok = false
	shop_mode = "shop"
	for guide_i in GUIDE_CATS.size():
		if guide_list(guide_i).is_empty():
			_smoke_ok = false
	player = back
	area = "farm"
	for bid in town.BUILD_ORDER:
		town.built[bid] = false
	town.apply_solid()
	coins = 15
	wood = 0
	stone = 0
	harvest_inv["karotte"] = 0
	town.npc_q.clear()
	town.npc_taken.clear()
	forage["frischei"] = 0
	forage["milch"] = 0

	_smoke_frames = 0  # ein paar Bilder weiterlaufen lassen, damit auch _draw() geprüft wird


# ---------------------------------------------------------------- Zeichnen

func _cell(c: Vector2i) -> Rect2:
	return Rect2(c.x, c.y, 16, 16)


const BLADE_BASE := [Color(0.12, 0.42, 0.14), Color(0.1, 0.38, 0.1), Color(0.42, 0.36, 0.08), Color(0.62, 0.72, 0.8)]
const BLADE_TIP := [Color(0.7, 0.98, 0.42), Color(0.62, 0.95, 0.34), Color(0.98, 0.8, 0.3), Color(1.0, 1.0, 1.0)]


## Grashalme, die sich im Wind wiegen (Wellen über die Wiese, stärker bei Böen, weichen dem Spieler aus)
## Großflächige, weiche Farbvariation auf dem Boden (bricht das Kachelmuster auf)
## ---------------------------------------------------------------- Boden-Zwischenspeicher (ground_cache.gd)
## Hof und Stadt: Boden, Randschatten, Lichtflecken und Grashalme werden in Stücken gezeichnet und
## nur neu gemalt, wenn sich darin etwas ändert (Acker, Gießen, Jahreszeit, Regen).
const GC_ORIGIN := Vector2.ZERO
var ground_ver := 0


func gc_cached_area() -> bool:
	return not indoor and not dun and area != "glass" and area != "stall" and area != "wild"


func gc_sig(cx: int, cy: int) -> int:
	var x0 := cx * 16
	var y0 := cy * 16
	if x0 >= W or y0 >= H or x0 + 16 <= 0 or y0 + 16 <= 0:
		return 0
	var xa := maxi(0, x0)
	var xb := mini(W, x0 + 16)
	var hs := [season, is_rainy(), area, user_path.size(), ground_ver]
	for ty in range(maxi(0, y0), mini(H, y0 + 16)):
		var a := ty * W + xa
		var b := ty * W + xb
		hs.append(hash(tiles.slice(a, b)))
		hs.append(hash(watered.slice(a, b)))
		hs.append(hash(ground.slice(a, b)))
	return hash(hs)


func draw_ground_chunk(c: CanvasItem, gx0: int, gy0: int, gx1: int, gy1: int) -> void:
	var x0 := maxi(0, gx0)
	var y0 := maxi(0, gy0)
	var x1 := mini(W - 1, gx1)
	var y1 := mini(H - 1, gy1)
	if x0 > x1 or y0 > y1:
		return
	cv = c
	for ty in range(y0, y1 + 1):
		for tx in range(x0, x1 + 1):
			_draw_ground(tx, ty)
	for ty in range(y0, y1 + 1):
		for tx in range(x0, x1 + 1):
			var ed := 99
			if area == "town":
				ed = mini(mini(ty - 6, H - 7 - ty), W - 1 - tx)
			else:
				ed = mini(mini(tx, ty), FH - 1 - ty)
			if ed < 7 and ground[ty * W + tx] != G_WATER:
				c.draw_rect(Rect2(tx * T, ty * T, T, T), Color(0.02, 0.14, 0.07, float(7 - ed) / 7.0 * 0.5))
	cv = self


## Über allen Boden-Stücken: weiche Licht-/Schattenflecken (sonst schneidet das Nachbarstück sie ab)
func draw_chunk_over(c: CanvasItem, gx0: int, gy0: int, gx1: int, gy1: int) -> void:
	draw_ground_macro_on(c, Rect2(gx0 * T, gy0 * T, (gx1 - gx0 + 1) * T, (gy1 - gy0 + 1) * T))


## Grashalme als Netz (wehen per Shader im Wind und weichen der Figur aus)
func grass_blade_mesh(gx0: int, gy0: int, gx1: int, gy1: int) -> ArrayMesh:
	var vs := PackedVector2Array()
	var cs := PackedColorArray()
	var uvs := PackedVector2Array()
	var bb: Color = BLADE_BASE[season]
	var bt: Color = BLADE_TIP[season]
	for ty in range(maxi(0, gy0), mini(H - 1, gy1) + 1):
		for tx in range(maxi(0, gx0), mini(W - 1, gx1) + 1):
			var i := ty * W + tx
			if ground[i] != G_GRASS or tiles[i] != S_GRASS:
				continue
			if _in_pond(Vector2(tx * T + 8.0, ty * T + 10.0), 4.0):
				continue
			var h: int = tx * 374761393 + ty * 668265263
			h = (h ^ (h >> 13)) * 1274126177
			var hh: int = absi((h ^ (h >> 16)) & 0x7fffffff)
			if hh % 10 > (5 if season == 3 else 8):
				continue
			var nb := 4 if hh % 3 != 0 else 3
			var bx0 := float(tx * T + 2 + hh % 11)
			var by0 := float(ty * T + 5 + (hh / 16) % 9)
			var shade := 0.85 + float((hh / 7) % 5) * 0.07
			var ph := float(hh % 13)
			var c0: Color = bb.lerp(bt, 0.25 * shade)
			var c1: Color = bt.darkened(1.0 - shade) if shade < 1.0 else bt
			for k in nb:
				var bx := bx0 + float(k * 2 - 3)
				var by := by0 + float((k * 5) % 3)
				var ht := 6.0 + float((hh / (3 + k)) % 5)
				var lean := float(((hh >> (k + 2)) % 5) - 2) * 0.5
				var b0 := Vector2(bx, by)
				var mid := Vector2(bx + lean * 0.35, by - ht * 0.55)
				var tip := Vector2(bx + lean, by - ht)
				var cm := c0.lerp(c1, 0.5)
				_blade_quad(vs, cs, uvs, b0, mid, c0, cm, 0.0, 0.35, ph)
				_blade_quad(vs, cs, uvs, mid, tip, cm, c1, 0.35, 1.0, ph)
	if vs.is_empty():
		return null
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = vs
	arr[Mesh.ARRAY_COLOR] = cs
	arr[Mesh.ARRAY_TEX_UV] = uvs
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


func _blade_quad(vs: PackedVector2Array, cs: PackedColorArray, uvs: PackedVector2Array, a: Vector2, b: Vector2, ca: Color, cb: Color, wa: float, wb: float, ph: float) -> void:
	var o := Vector2(0.5, 0.0)
	for q in [[a - o, ca, wa], [a + o, ca, wa], [b + o, cb, wb], [a - o, ca, wa], [b + o, cb, wb], [b - o, cb, wb]]:
		vs.append(q[0])
		cs.append(q[1])
		uvs.append(Vector2(q[2], ph))


func _draw_ground_macro(view: Rect2) -> void:
	draw_ground_macro_on(self, view)


## Große, weiche Licht-/Schattenflecken auf dem Boden (auf beliebige Zeichenfläche)
func draw_ground_macro_on(c: CanvasItem, view: Rect2) -> void:
	var cs := 44.0
	var cx0 := floori(view.position.x / cs) - 1
	var cy0 := floori(view.position.y / cs) - 1
	var cx1 := floori(view.end.x / cs) + 1
	var cy1 := floori(view.end.y / cs) + 1
	if c != self:
		# Boden-Stück: jede Zelle gehört genau einem Stück (sonst doppelt dunkel an den Rändern)
		cx0 = ceili(view.position.x / cs)
		cy0 = ceili(view.position.y / cs)
		cx1 = ceili(view.end.x / cs) - 1
		cy1 = ceili(view.end.y / cs) - 1
	var snow := season == 3
	for cy in range(cy0, cy1 + 1):
		for cx in range(cx0, cx1 + 1):
			var h: int = cx * 73856093 ^ cy * 19349663
			h = absi((h ^ (h >> 13)) * 1274126177) & 0x7fffffff
			if h % 3 == 0:
				continue
			var cc := Vector2((float(cx) + float(h % 100) / 100.0) * cs, (float(cy) + float((h / 100) % 100) / 100.0) * cs)
			var r := 26.0 + float((h / 10000) % 20)
			var dark := (h / 7) % 2 == 0
			var col := Color(0.0, 0.06, 0.02, 0.035) if dark else Color(1.0, 0.95, 0.55, 0.03)
			if snow:
				col = Color(0.3, 0.4, 0.6, 0.03) if dark else Color(1, 1, 1, 0.04)
			c.draw_set_transform(cc, 0.0, Vector2(1.0, 0.75))
			for k in 3:
				c.draw_circle(Vector2.ZERO, r * (1.0 - float(k) * 0.28), col)
			c.draw_set_transform(Vector2.ZERO)


func _draw_grass_blades(x0: int, x1: int, y0: int, y1: int) -> void:
	var pts := PackedVector2Array()
	var cols := PackedColorArray()
	var bb: Color = BLADE_BASE[season]
	var bt: Color = BLADE_TIP[season]
	var amp: float = 0.9 + wild.gust * 2.4
	var wind_t := anim_t * 1.7
	for ty in range(y0, y1 + 1):
		for tx in range(x0, x1 + 1):
			var i := ty * W + tx
			if ground[i] != G_GRASS or tiles[i] != S_GRASS:
				continue
			if _in_pond(Vector2(tx * T + 8.0, ty * T + 10.0), 4.0):
				continue
			var h: int = tx * 374761393 + ty * 668265263
			h = (h ^ (h >> 13)) * 1274126177
			var hh: int = absi((h ^ (h >> 16)) & 0x7fffffff)
			if hh % 10 > (5 if season == 3 else 8):
				continue
			var nb := 4 if hh % 3 != 0 else 3
			var bx0 := float(tx * T + 2 + hh % 11)
			var by0 := float(ty * T + 5 + (hh / 16) % 9)
			var wave := sin(wind_t - float(tx) * 0.22 + float(ty) * 0.07)
			var shade := 0.85 + float((hh / 7) % 5) * 0.07
			for k in nb:
				var bx := bx0 + float(k * 2 - 3)
				var by := by0 + float((k * 5) % 3)
				var ht := 6.0 + float((hh / (3 + k)) % 5)
				var lean := float(((hh >> (k + 2)) % 5) - 2) * 0.5
				var sw: float = (wave * amp + sin(anim_t * 2.6 + float(hh % 13)) * 0.35) * 0.5
				var dpx := bx - player.x
				var dpy := by - player.y
				var d2 := dpx * dpx + dpy * dpy
				if d2 < 196.0:
					sw += signf(dpx) * (14.0 - sqrt(d2)) * 0.35
				var mid := Vector2(bx + (lean + sw) * 0.35, by - ht * 0.55)
				var tip := Vector2(bx + lean + sw, by - ht)
				pts.append(Vector2(bx, by))
				pts.append(mid)
				pts.append(mid)
				pts.append(tip)
				cols.append(bb.lerp(bt, 0.25 * shade))
				cols.append(bt.darkened(1.0 - shade) if shade < 1.0 else bt)
	if pts.size() >= 2:
		draw_multiline_colors(pts, cols, 1.0)


## Kopfsteinpflaster: versetzte Steinreihen mit Fugen und leichten Farbunterschieden
var TEX_COBBLE: Array = []


func _draw_cobble(tx: int, ty: int, pos: Vector2) -> void:
	if TEX_COBBLE.is_empty():
		for nm in ["tx_paving", "tx_paving_red", "tx_sand"]:
			TEX_COBBLE.append(load("res://assets/town/%s.png" % nm))
	var brick: bool = tx >= 134 and tx < 136 and ty >= 28 and ty < 42
	var tex: Texture2D = TEX_COBBLE[1 if brick else 0]
	var tm := Color(1.0, 1.0, 1.0)
	if season == 3:
		tm = Color(0.95, 1.0, 1.12)
	elif season == 2:
		tm = Color(1.05, 0.98, 0.92)
	cv.draw_texture_rect_region(tex, Rect2(pos, Vector2(T, T)), Rect2(float(posmod(tx, 8) * 16), float(posmod(ty, 8) * 16), 16, 16), tm)
	# saubere Kante: dunkle Linie + helle Innenkante dort, wo kein Pflaster angrenzt
	var ec := Color(0.22, 0.2, 0.18, 0.75)
	var el := Color(1, 1, 1, 0.16)
	if not town.cobble(tx, ty - 1):
		cv.draw_rect(Rect2(pos.x, pos.y, T, 1), ec)
		cv.draw_rect(Rect2(pos.x, pos.y + 1, T, 1), el)
	if not town.cobble(tx, ty + 1):
		cv.draw_rect(Rect2(pos.x, pos.y + T - 2, T, 2), ec)
	if not town.cobble(tx - 1, ty):
		cv.draw_rect(Rect2(pos.x, pos.y, 1, T), ec)
		cv.draw_rect(Rect2(pos.x + 1, pos.y, 1, T), el)
	if not town.cobble(tx + 1, ty):
		cv.draw_rect(Rect2(pos.x + T - 2, pos.y, 2, T), ec)
	if season == 3:
		cv.draw_rect(Rect2(pos, Vector2(T, T)), Color(0.94, 0.97, 1.0, 0.18))
	if is_rainy():
		cv.draw_rect(Rect2(pos, Vector2(T, T)), Color(0.1, 0.15, 0.3, 0.12))


## Teiche als glatte Ellipsen statt Kachel-Treppen: [Mitte (Pixel), Radien (Pixel)]
var _pond_shapes: Array = []
func pond_shapes() -> Array:
	if _pond_shapes.is_empty():
		for pd in PONDS:
			_pond_shapes.append([Vector2(float(pd[0]) * T + 8.0, float(pd[1]) * T + 8.0), Vector2(float(pd[2]) * T + 7.0, float(pd[3]) * T + 7.0)])
		for pd in town.ponds:
			_pond_shapes.append([Vector2((float(pd[0]) + 0.5) * T + 8.0, (float(pd[1]) + 0.5) * T + 8.0), Vector2(float(pd[2]) * T + 7.0, float(pd[3]) * T + 7.0)])
	return _pond_shapes


func _in_pond(p: Vector2, margin: float = 0.0) -> bool:
	for ps in pond_shapes():
		var pc: Vector2 = ps[0]
		var pr: Vector2 = ps[1]
		var d := Vector2((p.x - pc.x) / (pr.x + margin), (p.y - pc.y) / (pr.y + margin))
		if d.length_squared() < 1.0:
			return true
	return false


## Teich, der diese Kachel berührt (Index), sonst -1
func pond_at_tile(tx: int, ty: int) -> int:
	var c := Vector2(tx * T + 8.0, ty * T + 8.0)
	var ps := pond_shapes()
	for n in ps.size():
		var pc: Vector2 = ps[n][0]
		var pr: Vector2 = ps[n][1]
		if absf(c.x - pc.x) < pr.x + 12.0 and absf(c.y - pc.y) < pr.y + 12.0:
			return n
	return -1


## Grasreihen einer Ufer-Kachel nur außerhalb der Teich-Ellipse zeichnen. Gibt true zurück, wenn die Kachel erledigt ist.
func _draw_pond_tile(tx: int, ty: int, pos: Vector2, gc: Vector2i, mod: Color) -> bool:
	var n := pond_at_tile(tx, ty)
	if n < 0:
		return false
	var pc: Vector2 = pond_shapes()[n][0]
	var pr: Vector2 = pond_shapes()[n][1]
	var any_in := false
	for row in T:
		var y := pos.y + float(row) + 0.5
		var dy := (y - pc.y) / pr.y
		if absf(dy) >= 1.0:
			cv.draw_texture_rect_region(TEX_TILESET, Rect2(pos.x, pos.y + row, T, 1), Rect2(gc.x, gc.y + row, T, 1), mod)
			continue
		var hw := pr.x * sqrt(1.0 - dy * dy)
		var xa := clampf(pc.x - hw, pos.x, pos.x + T)
		var xb := clampf(pc.x + hw, pos.x, pos.x + T)
		if xb - xa > 0.0:
			any_in = true
		if xa > pos.x:
			cv.draw_texture_rect_region(TEX_TILESET, Rect2(pos.x, pos.y + row, xa - pos.x, 1), Rect2(gc.x, gc.y + row, xa - pos.x, 1), mod)
		if xb < pos.x + T:
			cv.draw_texture_rect_region(TEX_TILESET, Rect2(xb, pos.y + row, pos.x + T - xb, 1), Rect2(gc.x + xb - pos.x, gc.y + row, pos.x + T - xb, 1), mod)
	return any_in


## Spiegelung eines Sprites im Teich: Zeile für Zeile gespiegelt, nur innerhalb der Wasser-Ellipse, leicht wellig
func _reflect(tex: Texture2D, src: Rect2, base: Vector2, pc: Vector2, pr: Vector2, alpha: float, flip: bool = false) -> void:
	var w := src.size.x
	var h := src.size.y
	var x0 := base.x - w * 0.5
	for k in int(h):
		var y := base.y + float(k) + 1.0
		var dy := (y - pc.y) / pr.y
		if absf(dy) >= 1.0:
			continue
		var hw := pr.x * sqrt(1.0 - dy * dy) - 1.5
		var xa := maxf(x0, pc.x - hw)
		var xb := minf(x0 + w, pc.x + hw)
		if xb <= xa:
			continue
		var wave := sin(y * 0.45 + anim_t * 2.2) * 0.8
		var sy := src.position.y + h - 1.0 - float(k)
		var sx0 := xa - x0
		var sx1 := xb - x0
		if flip:
			var t0 := w - sx1
			sx1 = w - sx0
			sx0 = t0
			draw_texture_rect_region(tex, Rect2(xb + wave, y, -(xb - xa), 1), Rect2(src.position.x + sx0, sy, sx1 - sx0, 1), Color(0.75, 0.88, 1.0, alpha * (1.0 - float(k) / h * 0.6)))
		else:
			draw_texture_rect_region(tex, Rect2(xa + wave, y, xb - xa, 1), Rect2(src.position.x + sx0, sy, sx1 - sx0, 1), Color(0.75, 0.88, 1.0, alpha * (1.0 - float(k) / h * 0.6)))


var _refl_n := -1
var _refl_dec := {}
var _refl_prp := {}


func _draw_reflections(view: Rect2) -> void:
	if indoor or dun:
		return
	var al := 0.32 if season != 3 else 0.0
	if al <= 0.0:
		return
	var shapes: Array = pond_shapes()
	if _refl_n != decor.size() + 100000 * town.props.size() + 7 * shapes.size():
		_refl_n = decor.size() + 100000 * town.props.size() + 7 * shapes.size()
		_refl_dec.clear()
		_refl_prp.clear()
	for psi in shapes.size():
		var ps: Array = shapes[psi]
		var pc: Vector2 = ps[0]
		var pr: Vector2 = ps[1]
		if not view.grow(pr.x + 40.0).has_point(pc):
			continue
		var box := Rect2(pc - pr - Vector2(24, 50), pr * 2.0 + Vector2(48, 50))
		# Kandidaten je Teich zwischenspeichern (sonst jedes Bild alle Bäume und Requisiten durchgehen)
		if not _refl_dec.has(psi):
			var dl: Array = []
			for dn in decor.size():
				var dp0: Vector2 = decor[dn]["p"]
				if box.has_point(dp0) and dp0.y <= pc.y:
					dl.append(decor[dn])
			_refl_dec[psi] = dl
			var pl: Array = []
			for prp0 in town.props:
				var pt0: Texture2D = prp0["t"]
				if pt0 == null or prp0.has("anim") or prp0.has("fl") or prp0.has("bed") or prp0.has("hedge"):
					continue
				var pp0: Vector2 = prp0["p"]
				if box.grow(40.0).has_point(pp0):
					pl.append(prp0)
			_refl_prp[psi] = pl
		for d in _refl_dec[psi]:
			var dp: Vector2 = d["p"]
			if not box.has_point(dp) or dp.y > pc.y:
				continue
			var k: String = d["k"]
			var v: int = int(d.get("v", 0))
			if k == "tree1" or k == "apple":
				_reflect(TEX_TREE1, Rect2(_tree_frame(v) * 32, 0, 32, 34), dp + Vector2(0, 2), pc, pr, al)
			elif k == "tree2":
				_reflect(TEX_TREE2, Rect2(_tree_frame(v) * 28, 0, 28, 43), dp + Vector2(0, 2), pc, pr, al)
			elif k == "pine":
				_reflect(TEX_TILESET, PINE_RECT, dp + Vector2(0, 2), pc, pr, al)
		for prp in _refl_prp[psi]:
			var pt: Texture2D = prp["t"]
			var pp: Vector2 = prp["p"]
			var src := Rect2(0, 0, pt.get_width(), pt.get_height())
			if prp.has("cherry"):
				src = Rect2(_tree_frame(int(float(prp["ph"]) * 3.0)) * 32, 0, 32, 34)
			var bp := pp + Vector2(src.size.x * 0.5, src.size.y - 2.0)
			if box.has_point(bp) and bp.y <= pc.y:
				_reflect(pt, src, bp, pc, pr, al)
		# Spielfigur
		if box.has_point(player) and player.y <= pc.y and not riding:
			var ptex: Texture2D = player_tex["idle"]
			var fs := PLAYER_FRAME * PLAYER_HD
			var f := int(player_anim_t * 6.0) % int(ANIM_FRAMES["idle"])
			# nur der sichtbare Teil der Figur (ohne leeren Rand über dem Kopf)
			_reflect_scaled(ptex, Rect2(f * fs.x, 0, fs.x, PLAYER_ANCHOR.y * PLAYER_HD), player, pc, pr, al * 0.9, face_left)


## Spiegelung für hochaufgelöste Bilder (Spielfigur, HD-Faktor 2)
func _reflect_scaled(tex: Texture2D, src: Rect2, base: Vector2, pc: Vector2, pr: Vector2, alpha: float, flip: bool) -> void:
	var k := PLAYER_SCALE / float(PLAYER_HD)
	var w := src.size.x * k
	var h := src.size.y * k
	for row in int(h):
		var y := base.y + float(row) + 1.0
		var dy := (y - pc.y) / pr.y
		if absf(dy) >= 1.0:
			continue
		var hw := pr.x * sqrt(1.0 - dy * dy) - 1.5
		var xa := maxf(base.x - w * 0.5, pc.x - hw)
		var xb := minf(base.x + w * 0.5, pc.x + hw)
		if xb <= xa:
			continue
		var wave := sin(y * 0.45 + anim_t * 2.2) * 0.8
		var sy := src.position.y + src.size.y - (float(row) + 1.0) / k
		var u0 := (xa - (base.x - w * 0.5)) / k
		var u1 := (xb - (base.x - w * 0.5)) / k
		if flip:
			var tmp := src.size.x - u1
			u1 = src.size.x - u0
			u0 = tmp
			draw_texture_rect_region(tex, Rect2(xb + wave, y, -(xb - xa), 1), Rect2(src.position.x + u0, sy, u1 - u0, 1.0 / k), Color(0.75, 0.88, 1.0, alpha))
		else:
			draw_texture_rect_region(tex, Rect2(xa + wave, y, xb - xa, 1), Rect2(src.position.x + u0, sy, u1 - u0, 1.0 / k), Color(0.75, 0.88, 1.0, alpha))


## Ufer: nasser Rand, Schattenkante oben, wandernder Schaumring
func _draw_pond_shores(view: Rect2) -> void:
	var sn := season
	for ps in pond_shapes():
		var pc: Vector2 = ps[0]
		var pr: Vector2 = ps[1]
		if not view.grow(pr.x + 20.0).has_point(pc):
			continue
		var segs := 72
		var ring_out := PackedVector2Array()
		var ring_in := PackedVector2Array()
		for k in segs + 1:
			var a := float(k) / float(segs) * TAU
			var dv := Vector2(cos(a), sin(a))
			ring_out.append(pc + Vector2(dv.x * (pr.x + 1.5), dv.y * (pr.y + 1.5)))
			ring_in.append(pc + Vector2(dv.x * (pr.x - 1.0), dv.y * (pr.y - 1.0)))
		# feuchter, dunkler Uferrand im Gras
		draw_polyline(ring_out, Color(0.18, 0.26, 0.12, 0.45) if sn != 3 else Color(0.7, 0.78, 0.85, 0.5), 3.0)
		draw_polyline(ring_out, Color(0.42, 0.33, 0.2, 0.55) if sn != 3 else Color(0.85, 0.9, 0.95, 0.6), 1.2)
		# Schattenkante am oberen Ufer (Böschung wirft Schatten aufs Wasser)
		var sh := PackedVector2Array()
		for k in 37:
			var a2 := PI + float(k) / 36.0 * PI
			sh.append(pc + Vector2(cos(a2) * (pr.x - 2.5), sin(a2) * (pr.y - 2.5)))
		draw_polyline(sh, Color(0.02, 0.1, 0.2, 0.28), 4.0)
		# Schaum: gestrichelter Ring, der langsam ums Ufer wandert
		if sn != 3:
			for k in segs:
				var ph := sin(float(k) * 0.9 + anim_t * 1.6) * 0.5 + 0.5
				if ph < 0.45:
					continue
				var a3 := float(k) / float(segs) * TAU + anim_t * 0.05
				var a4 := a3 + TAU / float(segs) * 0.8
				var p3 := pc + Vector2(cos(a3) * (pr.x - 1.5), sin(a3) * (pr.y - 1.5))
				var p4 := pc + Vector2(cos(a4) * (pr.x - 1.5), sin(a4) * (pr.y - 1.5))
				draw_line(p3, p4, Color(0.92, 0.98, 1.0, 0.35 + ph * 0.45), 1.2)


## Innenecken der Teiche abrunden: Wasser greift in einem Viertelkreis in die Graskachel
const CONCAVE := [7, 5, 4, 3, 2, 1, 1]


func _draw_concave_water(tx: int, ty: int, pos: Vector2, i: int) -> void:
	var wc := Color(0.33, 0.68, 0.88)
	if season == 3:
		wc = Color(0.78, 0.9, 0.97)
	var foam := Color(0.85, 0.96, 1.0, 0.8)
	for cn in 4:
		var sx: int = 1 if cn % 2 == 1 else -1
		var sy: int = 1 if cn >= 2 else -1
		if ground[i + sx] != G_WATER or ground[i + sy * W] != G_WATER or ground[i + sx + sy * W] != G_WATER:
			continue
		for row in CONCAVE.size():
			var wdt: int = CONCAVE[row]
			var ry: float = pos.y + (float(row) if sy < 0 else float(T - 1 - row))
			var rx: float = pos.x + (0.0 if sx < 0 else float(T - wdt))
			cv.draw_rect(Rect2(rx, ry, wdt, 1), wc)
			var fxp: float = rx + (float(wdt) if sx < 0 else -1.0)
			cv.draw_rect(Rect2(fxp, ry, 1, 1), foam)


## Sandstrand an den Ufern der Stadtteiche
func _draw_shore_sand(tx: int, ty: int, pos: Vector2, i: int) -> void:
	if TEX_COBBLE.is_empty():
		for nm in ["tx_paving", "tx_paving_red", "tx_sand"]:
			TEX_COBBLE.append(load("res://assets/town/%s.png" % nm))
	var tm := Color(1.0, 0.97, 0.92)
	if season == 3:
		tm = Color(0.95, 0.98, 1.05)
	cv.draw_texture_rect_region(TEX_COBBLE[2], Rect2(pos, Vector2(T, T)), Rect2(float(posmod(tx, 8) * 16), float(posmod(ty, 8) * 16), 16, 16), tm)
	# weicher Übergang zum Gras
	var gm: Color = GRASS_MODS[season]
	for k in 3:
		var hx: int = absi((tx * 31 + ty * 17 + k * 7) % 13)
		if ground[i - W] == G_GRASS:
			cv.draw_rect(Rect2(pos.x + hx, pos.y, 2, 1), Color(0.35 * gm.r, 0.6 * gm.g, 0.2 * gm.b, 0.9))
		if ground[i + W] == G_GRASS:
			cv.draw_rect(Rect2(pos.x + hx, pos.y + T - 1, 2, 1), Color(0.35 * gm.r, 0.6 * gm.g, 0.2 * gm.b, 0.9))


## Wege lebendiger machen: Kieselsteine, Schlaglöcher-Flecken und Grasbüschel am Rand
func _draw_path_detail(tx: int, ty: int, pos: Vector2, i: int) -> void:
	var h: int = tx * 374761393 + ty * 668265263
	h = (h ^ (h >> 13)) * 1274126177
	var hh: int = absi((h ^ (h >> 16)) & 0x7fffffff)
	var r: int = hh % 100
	if r < 30:
		var px := pos.x + float((hh >> 8) % 12 + 1)
		var py := pos.y + float((hh >> 12) % 12 + 2)
		cv.draw_rect(Rect2(px, py, 2, 1), Color(0.62, 0.57, 0.52, 0.95))
		cv.draw_rect(Rect2(px, py + 1, 2, 1), Color(0.36, 0.28, 0.24, 0.8))
		cv.draw_rect(Rect2(px, py, 1, 1), Color(0.82, 0.78, 0.7, 0.95))
	elif r < 48:
		cv.draw_rect(Rect2(pos.x + float((hh >> 8) % 11 + 2), pos.y + float((hh >> 13) % 11 + 2), 3, 1), Color(0.5, 0.32, 0.2, 0.5))
	var gm: Color = GRASS_MODS[season]
	var gd := Color(0.22 * gm.r, 0.5 * gm.g, 0.16 * gm.b, 0.95)
	var gl := Color(0.45 * gm.r, 0.72 * gm.g, 0.22 * gm.b, 0.95)
	var o: int = (hh >> 5) % 11 + 2
	if (hh >> 3) % 3 == 0:
		if ty > 0 and ground[i - W] == G_GRASS:
			cv.draw_rect(Rect2(pos.x + o, pos.y - 1, 1, 3), gd)
			cv.draw_rect(Rect2(pos.x + o + 1, pos.y, 1, 2), gl)
		if ty < H - 1 and ground[i + W] == G_GRASS:
			cv.draw_rect(Rect2(pos.x + o, pos.y + T - 2, 1, 3), gd)
			cv.draw_rect(Rect2(pos.x + o + 1, pos.y + T - 2, 1, 2), gl)
	if (hh >> 6) % 3 == 0:
		if tx > 0 and ground[i - 1] == G_GRASS:
			cv.draw_rect(Rect2(pos.x - 1, pos.y + o, 3, 1), gd)
			cv.draw_rect(Rect2(pos.x, pos.y + o + 1, 2, 1), gl)
		if tx < W - 1 and ground[i + 1] == G_GRASS:
			cv.draw_rect(Rect2(pos.x + T - 2, pos.y + o, 3, 1), gd)
			cv.draw_rect(Rect2(pos.x + T - 2, pos.y + o + 1, 2, 1), gl)


func _draw_ground(tx: int, ty: int) -> void:
	var sn: int = season if ty < FH else 1   # im Gewächshaus immer Sommer
	var i := ty * W + tx
	var pos := Vector2(tx * T, ty * T)
	var g: int = ground[i]
	var v: int = gvar[i]
	if (g == G_WATER or g == G_GRASS) and pond_at_tile(tx, ty) >= 0:
		var pgc: Vector2i = GRASS_PLAIN[v % GRASS_PLAIN.size()]
		if _draw_pond_tile(tx, ty, pos, _cell(pgc).position, GRASS_MODS[sn]):
			return
		if g == G_GRASS:
			pass
	if g == G_WATER:
		# Wasserfläche selbst kommt aus water_fx.gd (Shader), hier nur Ufer und Schaum
		var foam := Color(0.85, 0.96, 1.0, 0.85)
		var up: bool = ty > 0 and ground[i - W] != G_WATER
		var dn: bool = ty < H - 1 and ground[i + W] != G_WATER
		var lf: bool = tx > 0 and ground[i - 1] != G_WATER
		var rt: bool = tx < W - 1 and ground[i + 1] != G_WATER
		if up:
			cv.draw_rect(Rect2(pos.x, pos.y, T, 2), foam)
		if dn:
			cv.draw_rect(Rect2(pos.x, pos.y + T - 1, T, 1), Color(0.1, 0.3, 0.6, 0.6))
		if lf:
			cv.draw_rect(Rect2(pos.x, pos.y, 2, T), foam)
		if rt:
			cv.draw_rect(Rect2(pos.x + T - 2, pos.y, 2, T), foam)
		# runde Ufer-Ecken
		var gm: Color = GRASS_MODS[sn]
		var gcl: Vector2i = GRASS_PLAIN[0]
		for cn in 4:
			var cx := cn % 2
			var cy := cn / 2
			if not ((up if cy == 0 else dn) and (lf if cx == 0 else rt)):
				continue
			for st2 in [[0, 7], [1, 5], [2, 4], [3, 3], [4, 2], [5, 1], [6, 1]]:
				var row: int = st2[0]
				var wdt: int = st2[1]
				var rx := pos.x + (0.0 if cx == 0 else float(T - wdt))
				var ry := pos.y + (float(row) if cy == 0 else float(T - 1 - row))
				cv.draw_texture_rect_region(TEX_TILESET, Rect2(rx, ry, wdt, 1), Rect2(gcl.x + rx - pos.x, gcl.y + ry - pos.y, wdt, 1), gm)
				if sn == 3:
					cv.draw_rect(Rect2(rx, ry, wdt, 1), Color(0.94, 0.97, 1.0, 0.82))
				var fx2 := rx + (float(wdt) if cx == 0 else -1.0)
				cv.draw_rect(Rect2(fx2, ry, 1, 1), foam)
		return
	if g == G_PATH and (tx >= 96 or ty >= FH or user_path.has(i)) and town.cobble(tx, ty):
		_draw_cobble(tx, ty, pos)
		return
	if g == G_PATH:
		var dc: Vector2i = DIRT_CELLS[v % DIRT_CELLS.size()]
		cv.draw_texture_rect_region(TEX_TILESET, Rect2(pos, Vector2(T, T)), _cell(dc))
		var edge := Color(0.55, 0.36, 0.2, 0.55)
		if ty > 0 and ground[i - W] == G_GRASS:
			cv.draw_rect(Rect2(pos.x, pos.y, T, 1), edge)
		if ty < H - 1 and ground[i + W] == G_GRASS:
			cv.draw_rect(Rect2(pos.x, pos.y + T - 1, T, 1), edge)
		if tx > 0 and ground[i - 1] == G_GRASS:
			cv.draw_rect(Rect2(pos.x, pos.y, 1, T), edge)
		if tx < W - 1 and ground[i + 1] == G_GRASS:
			cv.draw_rect(Rect2(pos.x + T - 1, pos.y, 1, T), edge)
		_draw_path_detail(tx, ty, pos, i)
		return
	var gc: Vector2i
	if v < 70:
		gc = GRASS_PLAIN[v % GRASS_PLAIN.size()]
	else:
		gc = GRASS_DECO[v % GRASS_DECO.size()]
	cv.draw_texture_rect_region(TEX_TILESET, Rect2(pos, Vector2(T, T)), _cell(gc), GRASS_MODS[sn])
	if tx > 0 and ty > 0 and tx < W - 1 and ty < H - 1:
		_draw_concave_water(tx, ty, pos, i)
	if false and tx >= 97 and tx < W - 1 and ty > 1 and ty < H - 2 and (ground[i - 1] == G_WATER or ground[i + 1] == G_WATER or ground[i - W] == G_WATER or ground[i + W] == G_WATER):
		_draw_shore_sand(tx, ty, pos, i)
	var st: int = tiles[i]
	if sn == 3:
		cv.draw_rect(Rect2(pos, Vector2(T, T)), Color(0.94, 0.97, 1.0, 0.82))
	elif st == S_GRASS and v % 5 == 1:
		# sanft wehende Grashalme (Windwellen ziehen über die Wiese)
		var wave := sin(tx * 0.33 + ty * 0.21)
		var lean := 0.0
		if wave > 0.4:
			lean = 1.0
		elif wave < -0.4:
			lean = -1.0
		var bcols := [Color(0.5, 0.82, 0.32), Color(0.68, 0.82, 0.3), Color(0.9, 0.66, 0.24)]
		var bc: Color = bcols[mini(sn, 2)]
		var bx := pos.x + 3.0 + float(v % 7)
		for k in 2:
			var kx := bx + k * 5.0
			var ky := pos.y + 13.0 - k * 3.0
			cv.draw_rect(Rect2(kx, ky - 3.0, 1, 3), bc.darkened(0.2))
			cv.draw_rect(Rect2(kx + lean, ky - 5.0, 1, 2), bc)
	if st != S_GRASS:
		_draw_field(tx, ty, i, pos, v)


## Umgegrabener Acker: nahtlose Furchen, nur an den Feldrändern eine Kante.
var field_tex: Array = []
func _draw_field(tx: int, ty: int, i: int, pos: Vector2, v: int) -> void:
	if field_tex.is_empty():
		for n in 4:
			field_tex.append([load("res://assets/farm/field_dry_%d.png" % n), load("res://assets/farm/field_wet_%d.png" % n)])
	var wet: bool = watered[i] or (is_rainy() and season != 3 and not in_gh(tx, ty))
	var pair: Array = field_tex[absi(v) % 4]
	cv.draw_texture(pair[1] if wet else pair[0], pos)
	# frisch gegossen: Feuchte zieht sichtbar ein (dunkler Fleck wächst)
	var wt: float = soak_t.get(i, -1.0)
	if wt >= 0.0:
		var k := clampf(wt / 0.6, 0.0, 1.0)
		cv.draw_texture(pair[0], pos, Color(1, 1, 1, 1.0 - k))
	var up: bool = ty > 0 and tiles[i - W] != S_GRASS
	var dn: bool = ty < H - 1 and tiles[i + W] != S_GRASS
	var lf: bool = tx > 0 and tiles[i - 1] != S_GRASS
	var rt: bool = tx < W - 1 and tiles[i + 1] != S_GRASS
	var rim := Color(0.36, 0.22, 0.14, 0.85) if not wet else Color(0.24, 0.14, 0.1, 0.9)
	var lip := Color(0.55, 0.36, 0.24) if not wet else Color(0.36, 0.22, 0.16)
	if not up:
		cv.draw_rect(Rect2(pos.x, pos.y, T, 1), rim)
		cv.draw_rect(Rect2(pos.x, pos.y + 1, T, 1), Color(0, 0, 0, 0.12))
	if not dn:
		cv.draw_rect(Rect2(pos.x, pos.y + T - 3, T, 2), lip)
		cv.draw_rect(Rect2(pos.x, pos.y + T - 1, T, 1), rim)
	if not lf:
		cv.draw_rect(Rect2(pos.x, pos.y, 1, T), rim)
	if not rt:
		cv.draw_rect(Rect2(pos.x + T - 1, pos.y, 1, T), rim)
	# Grasbüschel hängen an den Außenecken über den Rand
	var gc := Color(0.42, 0.68, 0.3)
	if not up and not lf:
		cv.draw_rect(Rect2(pos.x, pos.y, 2, 1), gc)
		cv.draw_rect(Rect2(pos.x, pos.y, 1, 2), gc)
	if not up and not rt:
		cv.draw_rect(Rect2(pos.x + T - 2, pos.y, 2, 1), gc)
		cv.draw_rect(Rect2(pos.x + T - 1, pos.y, 1, 2), gc)
	if not dn and not lf:
		cv.draw_rect(Rect2(pos.x, pos.y + T - 2, 1, 2), gc)
	if not dn and not rt:
		cv.draw_rect(Rect2(pos.x + T - 1, pos.y + T - 2, 1, 2), gc)


func _draw_crop(i: int, pos: Vector2) -> void:
	if giant_cells.has(i):
		return
	var state: int = tiles[i]
	if state != S_PLANTED and state != S_GROWN:
		return
	var key: String = crop_type[i]
	var need: float = CROPS[key]["grow"]
	var t := clampf(growth[i] / need, 0.0, 1.0)
	var base := pos + Vector2(8, 13)
	if is_egg(key):
		var bob := 0.0
		if state == S_GROWN:
			bob = -absf(sin(anim_t * 5.0)) * 2.0
		var etx: Texture2D = egg_tex(key, int(growth_var(i)))
		var sz := etx.get_size()
		if key == "fei":
			var gl := 0.5 + 0.5 * sin(anim_t * 3.0 + float(i))
			draw_circle(base + Vector2(0, -6), 8.0 + gl * 2.0, Color(1.0, 0.9, 0.5, 0.15))
		draw_texture(etx, Vector2(base.x - sz.x * 0.5, base.y - sz.y + bob))
		return
	var list: Array = crop_tex[key]
	var stage := 3
	if state == S_PLANTED:
		stage = 0 if t < 0.25 else (1 if t < 0.5 else (2 if t < 0.8 else 3))
	var tex: Texture2D = list[stage]
	var s := tex.get_size()
	var sway := 0.0
	if stage >= 2:
		sway = _wind_px(pos.x * 0.3, 1.0)
	var bt: float = crop_bounce.get(i, -1.0)
	if bt >= 0.0:
		# Federn: kurz stauchen, dann nachschwingen
		var amp := exp(-bt * 6.0) * sin(bt * 26.0)
		draw_set_transform(base, amp * 0.12, Vector2(1.0 + amp * 0.12, 1.0 - amp * 0.16))
		draw_texture(tex, Vector2(-s.x * 0.5 + sway, -s.y))
		draw_set_transform(Vector2.ZERO)
	else:
		draw_texture(tex, Vector2(base.x - s.x * 0.5 + sway, base.y - s.y))
	# reife Pflanzen funkeln ab und zu (Hinweis: ernten!)
	if state == S_GROWN:
		var ph := fmod(anim_t * 0.7 + float(i % 97) * 0.37, 3.0)
		if ph < 0.5:
			var a := sin(ph / 0.5 * PI)
			var sp := Vector2(base.x - 4.0 + float(i % 9), base.y - s.y + 2.0 + float(i % 5))
			var sc := Color(1.0, 0.98, 0.75, 0.9 * a)
			draw_rect(Rect2(sp.x - 2, sp.y, 5, 1), sc)
			draw_rect(Rect2(sp.x, sp.y - 2, 1, 5), sc)
			draw_rect(Rect2(sp.x - 1, sp.y - 1, 3, 3), Color(1, 1, 1, 0.5 * a))


func _draw_fishing() -> void:
	var tip := player + Vector2((8.0 if not face_left else -8.0), -17.0)
	var bob := Vector2(fish_tile.x * T + 8.0, fish_tile.y * T + 8.0)
	var dip := 0.0
	var tt := float(Time.get_ticks_msec()) / 1000.0
	if fish_state == 2:
		dip = 2.0 + sin(tt * 40.0)
		draw_arc(bob, 5.0 + fmod(tt * 14.0, 6.0), 0.0, TAU, 14, Color(1, 1, 1, 0.7), 1.0)
	else:
		dip = sin(tt * 3.0) * 0.8
	bob.y += dip
	var mid := (tip + bob) * 0.5 + Vector2(0.0, 6.0)
	draw_polyline(PackedVector2Array([tip, mid, bob]), Color(1, 1, 1, 0.75), 1.0)
	draw_rect(Rect2(tip.x - 1, tip.y - 1, 2, 2), Color(0.45, 0.3, 0.15))
	draw_circle(bob, 2.5, Color(0.95, 0.95, 0.95))
	draw_rect(Rect2(bob.x - 2.5, bob.y - 3.0, 5, 3), Color(0.85, 0.18, 0.15))
	if fish_state == 2:
		_text_bang(player + Vector2(0, -34))


func _text_bang(p: Vector2) -> void:
	draw_rect(Rect2(p.x - 2, p.y - 8, 4, 8), Color(1.0, 0.25, 0.2))
	draw_rect(Rect2(p.x - 2, p.y + 2, 4, 3), Color(1.0, 0.25, 0.2))


func collect_portals(out: Array) -> void:
	if indoor:
		return
	var ctr := cam.get_screen_center_position()
	if area == "dungeon":
		dungeon.portals(out, ctr)
		return
	var op := 0.75 + 0.25 * sin(anim_t * 3.0)
	if area == "farm" and moon_open() and ctr.distance_to(town.CAVE_POS) < 420.0:
		out.append([town.CAVE_POS + Vector2(0.0, -15.0), 10.0 + op, Color(0.55, 0.7, 1.0, 0.95), 1.3])
	if whirl_open() and ctr.distance_to(whirl_pos) < 420.0:
		out.append([whirl_pos, 22.0 + op * 2.0, Color(0.25, 1.0, 0.75, 0.9), 0.55])
	if meteor_open() and ctr.distance_to(meteor_pos) < 420.0:
		out.append([meteor_pos + Vector2(0, -2), 12.0 + op * 1.5, Color(0.35, 1.0, 0.55, 0.95), 0.55])


# Funken, die spiralförmig ins Portal gesaugt werden
func portal_sparks(c: CanvasItem, p: Vector2, rad: float, col: Color) -> void:
	for i in 10:
		var ph := fmod(anim_t * 0.6 + float(i) * 0.1, 1.0)
		var ang := float(i) * 2.4 + anim_t * 2.0 + ph * 4.0
		var rr := rad * (1.6 - ph * 1.3)
		var sp := p + Vector2(cos(ang) * rr, sin(ang) * rr * 0.6)
		var a := sin(ph * PI)
		c.draw_rect(Rect2(sp.x - 1.0, sp.y - 1.0, 2.0, 2.0), Color(col.r, col.g, col.b, a * 0.9))
		c.draw_rect(Rect2(sp.x - 0.5, sp.y - 0.5, 1.0, 1.0), Color(1, 1, 1, a))


func draw_farm_vfx(c: CanvasItem) -> void:
	if indoor or area == "dungeon":
		return
	var ctr := cam.get_screen_center_position()
	if area == "farm" and moon_open() and ctr.distance_to(town.CAVE_POS) < 420.0:
		vfx.frame(c, "ring", town.CAVE_POS + Vector2(0.0, -6.0), anim_t, Color(0.6, 0.8, 1.0, 0.5), 0.42)
		portal_sparks(c, town.CAVE_POS + Vector2(0.0, -12.0), 16.0, Color(0.6, 0.8, 1.0))
	if whirl_open() and ctr.distance_to(whirl_pos) < 420.0:
		portal_sparks(c, whirl_pos, 26.0, Color(0.4, 1.0, 0.8))
	if area == "town" and ctr.distance_to(town.FOUNTAIN_POS) < 380.0:
		vfx.frame(c, "bubbles", town.FOUNTAIN_POS, fmod(anim_t, 1.6), Color(0.55, 0.8, 1.0, 0.55), 0.38)
	for dk in dig_spots.keys():
		var dpos: Vector2 = _tile_center(int(dk))
		if absf(dpos.x - ctr.x) < 340.0 and absf(dpos.y - ctr.y) < 200.0:
			vfx.frame(c, "spark", dpos + Vector2(0.0, -4.0), fmod(anim_t * 0.6 + float(int(dk) % 13) * 0.37, 2.4), Color(0.7, 0.9, 1.0, 0.5), 0.16)


func _draw_forest_gate() -> void:
	var fp: Vector2 = town.FOREST_POS
	var tm: Color = TREE_MODS[season]
	# weicher Waldschatten
	for k in 6:
		draw_circle(Vector2(6.0, fp.y - 20.0 + float(k) * 10.0 - 30.0), 40.0 - float(k) * 2.0, Color(0.05, 0.12, 0.05, 0.08))
	# dichter Baumrand oberhalb und unterhalb des Pfades
	var spots := [Vector2(8, -78), Vector2(30, -70), Vector2(52, -64), Vector2(12, -52), Vector2(34, -46),
			Vector2(6, -26), Vector2(58, -38), Vector2(10, 40), Vector2(32, 48), Vector2(54, 44), Vector2(18, 64),
			Vector2(44, 70), Vector2(4, 82)]
	for k in spots.size():
		var tp: Vector2 = fp + (spots[k] as Vector2) - Vector2(fp.x, 0.0)
		var f := (int(anim_t * 2.0) + k) % 4
		var vm: Color = tm * TREE_VAR[k % 4] * Color(0.9, 0.95, 0.9)
		if k % 3 == 0:
			draw_texture_rect_region(TEX_TILESET, Rect2(tp.x - 7, tp.y - 33, 14, 35), PINE_RECT, vm)
		elif k % 3 == 1:
			draw_texture_rect_region(TEX_TREE1, Rect2(tp.x - 16, tp.y - 32, 32, 34), Rect2(f * 32, 0, 32, 34), vm)
		else:
			draw_texture_rect_region(TEX_TREE2, Rect2(tp.x - 14, tp.y - 41, 28, 43), Rect2(f * 28, 0, 28, 43), vm)
	# Holzbogen über dem Weg
	var wc := Color("6b4426")
	draw_rect(Rect2(fp.x - 18, fp.y - 34, 4, 36), wc)
	draw_rect(Rect2(fp.x + 14, fp.y - 34, 4, 36), wc)
	draw_rect(Rect2(fp.x - 22, fp.y - 38, 44, 8), Color("a9773f"))
	draw_rect(Rect2(fp.x - 22, fp.y - 38, 44, 1), Color("d6b07a"))
	draw_rect(Rect2(fp.x - 22, fp.y - 31, 44, 1), Color("5a3820"))
	var f2: Font = hud._get_font()
	draw_string(f2, Vector2(fp.x - 22, fp.y - 31.5), "Wildwald", HORIZONTAL_ALIGNMENT_CENTER, 44.0, 8, Color(0.3, 0.17, 0.1))
	for k in 4:
		draw_rect(Rect2(fp.x - 20 + k * 12, fp.y - 30 + (k % 2) * 2, 2, 4 + k % 3), Color(0.3, 0.55, 0.25))


func _draw_cave_gate() -> void:
	var ct: Texture2D = town.tx_("cave")
	var cp: Vector2 = town.CAVE_POS
	var pulse := 0.5 + 0.5 * sin(anim_t * 2.5)
	draw_circle(cp + Vector2(0.0, -14.0), 34.0 + pulse * 4.0, Color(0.5, 0.6, 1.0, 0.10))
	draw_circle(cp + Vector2(0.0, -14.0), 22.0, Color(0.6, 0.7, 1.0, 0.12))
	draw_texture(ct, Vector2(cp.x - ct.get_width() * 0.5, cp.y - ct.get_height()))
	draw_set_transform(cp + Vector2(0.0, -6.0), 0.0, Vector2(1.0, 0.6))
	draw_circle(Vector2.ZERO, 9.0, Color(0.7, 0.8, 1.0, 0.3 + pulse * 0.25))
	draw_circle(Vector2.ZERO, 5.0, Color(1.0, 1.0, 1.0, 0.45 + pulse * 0.3))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


var status_tex := {}


## Zustands-Effekt (16 Bilder 64x64 im 4x4-Blatt) zeichnen
func draw_status(kind: String, pos: Vector2, sc: float = 0.5, a: float = 0.9, phase: float = 0.0) -> void:
	if not status_tex.has(kind):
		status_tex[kind] = load("res://assets/vfx/status/%s.png" % kind)
	var tx: Texture2D = status_tex[kind]
	if tx == null:
		return
	var fr := int((anim_t + phase) * 14.0) % 16
	var sz := 64.0 * sc
	draw_texture_rect_region(tx, Rect2(pos - Vector2(sz, sz) * 0.5, Vector2(sz, sz)), Rect2(float(fr % 4) * 64.0, float(fr / 4) * 64.0, 64, 64),
			Color(1, 1, 1, a))


const BUFF_FX := {"speed": "haste", "regen": "regen", "power": "rage", "guard": "armor", "lucky": "blessed", "xp": "blessed"}


## Aktive Stärkungen als Aura am Helden (wechselt alle 2 s, wenn mehrere aktiv sind)
func _draw_buff_aura() -> void:
	var act: Array = []
	for bk in ["speed", "regen", "power", "guard", "lucky", "xp"]:
		if buff_left(bk) > 0.0:
			act.append(BUFF_FX[bk])
	if shield_t > 0.0:
		act.append("shield")
	if act.is_empty():
		return
	var k: String = str(act[int(anim_t / 2.0) % act.size()])
	var fade := 0.55 + 0.15 * sin(anim_t * 3.0)
	draw_status(k, player + Vector2(0.0, -12.0 - jump_z()), 0.55, fade)


func _draw_player() -> void:
	if title_open:
		return
	gear.draw_pet(self)
	_draw_buff_aura()
	if riding and not dun and not indoor:
		_draw_horse(player, true)
		# Reiter im Sattel: Leerlauf-Bild, leicht wippend
		var bob := roundf(sin(horse_t * (20.0 if running else 15.0)) * 1.0) if moving else 0.0
		var rtex: Texture2D = player_tex["idle"]
		var rf := int(player_anim_t * 6.0) % int(ANIM_FRAMES["idle"])
		draw_set_transform(player + Vector2(-2.0 if not face_left else 2.0, -21.0 + bob), 0.0, Vector2(-1.0 if face_left else 1.0, 1.0) * PLAYER_SCALE)
		draw_texture_rect_region(rtex, Rect2(-PLAYER_ANCHOR, PLAYER_FRAME), Rect2(rf * PLAYER_FRAME.x * PLAYER_HD, 0, PLAYER_FRAME.x * PLAYER_HD, PLAYER_FRAME.y * PLAYER_HD))
		draw_wear(wear, "idle", rf, -PLAYER_ANCHOR)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	var jz := jump_z()
	var sh_k := 1.0 - jz / JUMP_H * 0.45
	draw_set_transform(player, 0.0, Vector2(sh_k, 0.4 * sh_k))
	draw_circle(Vector2.ZERO, 6.0, Color(0, 0, 0, 0.25 * sh_k))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	var anim := "idle"
	if act_anim != "":
		anim = act_anim
	elif jump_t > 0.0:
		anim = "jump"
	elif dun and inv_t > 0.6:
		anim = "hurt"
	elif moving:
		anim = "run" if running else "walk"
	elif idle_t > 6.0 and fmod(idle_t, 9.0) < 4.5:
		anim = "waiting"
	var frames: int = ANIM_FRAMES[anim]
	var f: int
	if act_anim != "":
		f = mini(int(act_t * float(ANIM_FPS[anim])), frames - 1)
	elif anim == "jump":
		f = clampi(int((1.0 - jump_t / JUMP_TIME) * float(frames)), 0, frames - 1)
	elif anim == "hurt":
		f = clampi(int((0.9 - inv_t) / 0.3 * float(frames)), 0, frames - 1)
	else:
		f = int(player_anim_t * float(ANIM_FPS[anim])) % frames
	# lebendige Haltung: Atmen im Stand, Wippen beim Laufen, Stauchen bei der Landung
	var pscale := Vector2(1.0, 1.0)
	var prot := 0.0
	var poff := Vector2(0.0, -roundf(jz))
	if anim == "idle" or anim == "waiting":
		var br := sin(player_anim_t * 2.6) * 0.025
		pscale = Vector2(1.0 - br * 0.5, 1.0 + br)
	elif anim == "walk" or anim == "run":
		var ph: float = player_anim_t * (float(ANIM_FPS[anim]) * 0.5) * PI
		prot = sin(ph) * (0.03 if anim == "walk" else 0.06) + (0.06 if running else 0.0) * (-1.0 if face_left else 1.0)
	if land_t > 0.0:
		var lk := land_t / 0.18
		pscale = Vector2(1.0 + 0.18 * lk, 1.0 - 0.2 * lk)
	elif jump_t > 0.0:
		var jk := 1.0 - jump_t / JUMP_TIME
		var st := 0.12 * (1.0 - absf(jk - 0.5) * 2.0)
		pscale = Vector2(1.0 - st * 0.6, 1.0 + st)
	var tex: Texture2D = player_tex[anim]
	var src := Rect2(f * PLAYER_FRAME.x * PLAYER_HD, 0, PLAYER_FRAME.x * PLAYER_HD, PLAYER_FRAME.y * PLAYER_HD)
	# Sonnenschatten der Figur (gleiche Richtung wie bei Bäumen und Häusern)
	if not dun and not indoor and area != "stall" and shadow_a > 0.02:
		var fx := -PLAYER_SCALE if face_left else PLAYER_SCALE
		draw_set_transform_matrix(Transform2D(Vector2(fx, 0), Vector2(sun_sk, -sun_len) * PLAYER_SCALE, player.round()))
		draw_texture_rect_region(tex, Rect2(-PLAYER_ANCHOR, PLAYER_FRAME), src, Color(0.05, 0.08, 0.2, shadow_a * 0.9 * sh_k))
		draw_set_transform_matrix(Transform2D.IDENTITY)
	var pmod := Color(1, 1, 1, 1)
	if dun and inv_t > 0.0 and int(inv_t * 16.0) % 2 == 0:
		pmod = Color(1.6, 0.8, 0.8, 0.6)
	# Leuchtende Aura: aufgewertetes Werkzeug oder verzaubertes Schwert
	if act_anim != "" and not dun and not indoor and selected < TOOLS.size():
		var tgc: Color = tool_glow(str(TOOLS[selected]["id"]))
		if tgc.a > 0.0:
			var gp := player + face * 11.0 + Vector2(0.0, -10.0)
			var gs := 0.5 + 0.5 * sin(anim_t * 20.0)
			draw_circle(gp, 11.0 + gs * 2.0, Color(tgc.r, tgc.g, tgc.b, 0.16))
			draw_circle(gp, 6.0, Color(tgc.r, tgc.g, tgc.b, 0.22))
			draw_arc(gp, 9.0 + gs * 2.0, 0.0, TAU, 16, Color(tgc.r, tgc.g, tgc.b, 0.6), 1.0)
	if dun:
		var wgl: float = WEAPONS[weapon]["glow"]
		if wgl > 0.0:
			var wcol: Color = WEAPONS[weapon]["col"]
			draw_circle(player + Vector2(0.0, -12.0), 16.0 + sin(anim_t * 5.0) * 1.5, Color(wcol.r, wcol.g, wcol.b, 0.07 * (1.0 + wgl)))
	if dun and dungeon.mode == "sea":
		var dan := "idle"
		if act_anim != "":
			dan = "rush"
		elif moving:
			dan = "swim"
		if inv_t > 0.5:
			dan = "hurt"
		var dtx: Texture2D = diver_tex[dan]
		var dn := int(dtx.get_width() / 80)
		var dfr := int(anim_t * (14.0 if dan == "rush" else 9.0)) % dn
		var bob := sin(anim_t * 2.5) * 1.5
		draw_set_transform(player + Vector2(0.0, -10.0 + bob), sin(anim_t * 1.7) * 0.06, Vector2((-1.0 if face_left else 1.0) * 0.42, 0.42))
		draw_texture_rect_region(dtx, Rect2(-40, -40, 80, 80), Rect2(dfr * 80, 0, 80, 80), pmod)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		var wst := _weapon_pose()
		var armed: bool = dun or (area == "wild" and (act_anim == "attack" or (act_anim == "" and wildnis.danger_near())))
		var behind: bool = armed and not wst.is_empty() and bool(wst["behind"])
		if behind:
			_draw_weapon(wst)
		if not indoor or area == "stall":
			if armed:
				gear.draw_plus_aura(self, player, int(wlv.get(weapon, 0)), anim_t)
			gear.draw_wings(self, player + poff, face_left, anim_t, moving)
		draw_set_transform(player + poff, prot, Vector2((-1.0 if face_left else 1.0) * pscale.x, pscale.y) * PLAYER_SCALE)
		draw_texture_rect_region(tex, Rect2(-PLAYER_ANCHOR, PLAYER_FRAME), src, pmod)
		draw_wear(wear, anim, f, -PLAYER_ANCHOR)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		if not riding:
			draw_set_transform(player, 0.0, Vector2(PLAYER_SCALE, PLAYER_SCALE))
			hero.draw_on_player(Vector2.ZERO, face_left, poff / PLAYER_SCALE)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		if armed and not wst.is_empty() and not behind:
			_draw_weapon(wst)
	if act_anim == "attack":
		var wd: Dictionary = WEAPONS[weapon]
		var wc: Color = wd["col"]
		var wg: float = wd["glow"]
		var prog := clampf(act_t / 0.45, 0.0, 1.0)
		if prog > 0.2 and prog < 0.85:
			var u := (prog - 0.2) / 0.6
			var base := atan2(face.y, face.x)
			var a1 := base - 1.3 + 2.6 * minf(u, 1.0)
			var a0 := a1 - 1.3
			var rad: float = float(wd["reach"]) * 0.75
			var ctr := player + Vector2(0.0, -10.0)
			for k in 4:
				var al := (0.55 - float(k) * 0.12) * (0.35 + 0.65 * wg)
				draw_arc(ctr, rad - float(k) * 2.5, a0, a1, 16, Color(wc.r, wc.g, wc.b, al), 3.0 - float(k) * 0.5, true)
			if wg > 0.0:
				draw_circle(ctr + Vector2.from_angle(a1) * rad, 4.0, Color(wc.r, wc.g, wc.b, 0.5))


## Haltung der aktuellen Waffe: beim Schlag schwingt die echte Waffe im Bogen, sonst hängt sie in der Hand.
func _weapon_pose() -> Dictionary:
	if (not dun and area != "wild") or (dun and dungeon.mode == "sea"):
		return {}
	var base := atan2(face.y, face.x)
	var hand := player + (Vector2(0.0, -8.0) + face * 2.0) * PLAYER_SCALE
	var ang: float
	var swing := false
	if act_anim == "attack":
		var prog := clampf(act_t / 0.45, 0.0, 1.0)
		var u := smoothstep(0.12, 0.62, prog)
		ang = lerpf(base - 1.7, base + 1.35, u)
		if prog > 0.75:
			ang = lerpf(base + 1.35, base + 0.9, (prog - 0.75) / 0.25)
		swing = prog > 0.15 and prog < 0.7
	else:
		# ruhig in der Hand, Spitze leicht nach vorn-unten, wippt beim Laufen
		var sx := -1.0 if face_left else 1.0
		ang = atan2(0.9, 0.55 * sx) + sin(anim_t * (10.0 if moving else 2.0)) * (0.12 if moving else 0.04)
		hand = player + Vector2(4.0 * sx, -7.0) * PLAYER_SCALE
		if face.y < 0.0:
			hand = player + Vector2(-5.0 * sx, -9.0) * PLAYER_SCALE
	return {"hand": hand, "ang": ang, "swing": swing, "behind": sin(ang) < -0.35 or (act_anim == "" and face.y < 0.0)}


var last_wpose := {}


## Leuchten der Waffe im additiven Effekt-Layer (vfx.gd): Aura um die Klinge in der Elementfarbe.
func draw_weapon_glow(c: CanvasItem) -> void:
	if last_wpose.is_empty() or not (dun or area == "wild"):
		return
	var st: Dictionary = last_wpose
	last_wpose = {}
	var wd: Dictionary = WEAPONS[weapon]
	var wg: float = wd["glow"]
	var wc: Color = wd["col"]
	var tx: Texture2D = dungeon.wp_tex[int(wd["icon"])]
	var hand: Vector2 = st["hand"]
	var ang: float = st["ang"]
	var sc := 0.42 + float(wd["reach"]) / 260.0
	# Aufwertung: ab +5 leuchtet die Waffe, immer stärker bis +20
	gear.draw_plus_glow(c, hand, ang, sc, tx, int(wlv.get(weapon, 0)), anim_t)
	var pul := 0.75 + 0.25 * sin(anim_t * 5.0) + 0.1 * sin(anim_t * 17.0)
	var dirv := Vector2.from_angle(ang)
	if wg <= 0.0:
		# einfache Metallklinge: wandernder Lichtreflex
		var gl := fmod(anim_t * 0.6, 2.0)
		if gl < 0.35:
			var p := hand + dirv * (6.0 + gl / 0.35 * 18.0) * sc * 1.6
			c.draw_circle(p, 2.5, Color(1, 1, 1, 0.5 * sin(gl / 0.35 * PI)))
		return
	# Glühen entlang der Klinge
	for k in 5:
		var p := hand + dirv * (8.0 + k * 5.0) * sc * 1.5
		c.draw_circle(p, 3.5 + k * 0.4, Color(wc.r, wc.g, wc.b, 0.06 * wg * pul))
	# Kontur-Aura: Klingenbild leicht versetzt, additiv
	for o in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1)]:
		c.draw_set_transform(hand + o, ang + PI * 0.25, Vector2(sc, sc))
		c.draw_texture_rect(tx, Rect2(-4, -28, 32, 32), false, Color(wc.r, wc.g, wc.b, 0.32 * wg * pul))
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# Elementkern an der Spitze
	var tip := hand + dirv * 26.0 * sc * 1.4
	c.draw_circle(tip, 2.0 + pul, Color(wc.r, wc.g, wc.b, 0.22 * wg))
	c.draw_circle(tip, 1.0, Color(1, 1, 1, 0.45 * wg * pul))


## Ruhige Element-Partikel an der Klinge, auch ohne Schlag.
func _weapon_idle_fx(hand: Vector2, ang: float, sc: float) -> void:
	var wd: Dictionary = WEAPONS[weapon]
	var wg: float = wd["glow"]
	if wg <= 0.0 or parts.size() > 300 or randf() > 0.12 + wg * 0.18:
		return
	var p := hand + Vector2.from_angle(ang) * randf_range(8.0, 30.0) * sc * 1.4
	var wc: Color = wd["col"]
	match weapon:
		"rubin", "flamme", "drachenspeer":
			_puff(p, Color(1.0, randf_range(0.35, 0.75), 0.12, 0.9), Vector2(randf_range(-6, 6), randf_range(-38, -20)), 0.5, 1.4, -2.0)
		"frost", "eisspeer":
			parts.append({"p": p, "v": Vector2(randf_range(-6, 6), randf_range(4, 14)), "t": 0.0, "life": 0.9, "col": Color(0.85, 0.97, 1.0), "g": 0.0, "s": 1.0, "shape": 0, "grow": 0.0})
		"smaragd":
			parts.append({"p": p, "v": Vector2(randf_range(-10, 10), randf_range(-16, -6)), "t": 0.0, "life": 1.0, "col": Color(0.5, 1.0, 0.55), "g": -6.0, "s": 1.0, "shape": 0, "grow": 0.0})
		"schatten":
			_puff(p, Color(0.35, 0.2, 0.75, 0.75), Vector2(randf_range(-8, 8), randf_range(-12, 4)), 0.8, 2.0, 2.0)
		"sternen", "mond":
			if randf() < 0.5:
				parts.append({"p": p, "v": Vector2(randf_range(-6, 6), randf_range(-14, -4)), "t": 0.0, "life": 0.7, "col": Color(wc.r, wc.g, wc.b, 0.85), "g": 0.0, "s": 1.0, "shape": 0, "grow": 0.0})
			else:
				parts.append({"p": p, "v": Vector2(randf_range(-8, 8), randf_range(-12, 0)), "t": 0.0, "life": 0.8, "col": Color(1, 1, 1), "g": 0.0, "s": 1.0, "shape": 0, "grow": 0.0})
		_:
			parts.append({"p": p, "v": Vector2(randf_range(-8, 8), randf_range(-14, -4)), "t": 0.0, "life": 0.7, "col": wc, "g": 0.0, "s": 1.0, "shape": 0, "grow": 0.0})


func _draw_weapon(st: Dictionary) -> void:
	last_wpose = st
	var wd: Dictionary = WEAPONS[weapon]
	var tx: Texture2D = dungeon.wp_tex[int(wd["icon"])]
	var hand: Vector2 = st["hand"]
	var ang: float = st["ang"]
	var wc: Color = wd["col"]
	var wg: float = wd["glow"]
	var sc := 0.42 + float(wd["reach"]) / 260.0
	# Die Bilder zeigen die Klinge nach rechts oben (-45°), Griff unten links
	draw_set_transform(hand, ang + PI * 0.25, Vector2(sc, sc))
	if wg > 0.0:
		var pul := 0.6 + 0.4 * sin(anim_t * 6.0)
		draw_texture_rect(tx, Rect2(-5, -29, 34, 34), false, Color(wc.r, wc.g, wc.b, 0.35 * wg * pul))
	draw_texture_rect(tx, Rect2(-4, -28, 32, 32), false)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_weapon_idle_fx(hand, ang, sc)
	gear.plus_particles(hand, ang, sc, int(wlv.get(weapon, 0)))
	if bool(st["swing"]):
		var tip := hand + Vector2.from_angle(ang) * 26.0 * sc
		_weapon_fx(tip, wc, wg)


## Waffeneffekte an der Klingenspitze, je nach Waffe
func _weapon_fx(tip: Vector2, wc: Color, wg: float) -> void:
	if randf() > 0.35 + wg * 0.5:
		return
	match weapon:
		"rubin", "flamme", "drachenspeer":
			_puff(tip, Color(1.0, randf_range(0.4, 0.7), 0.15, 0.9), Vector2(randf_range(-20, 20), randf_range(-40, -10)), 0.45, 1.8, -1.5)
		"frost", "eisspeer":
			_puff(tip, Color(0.8, 0.95, 1.0, 0.9), Vector2(randf_range(-25, 25), randf_range(-10, 20)), 0.6, 1.4, -0.8)
		"smaragd":
			_puff(tip, Color(0.4, 1.0, 0.5, 0.85), Vector2(randf_range(-20, 20), randf_range(-30, 5)), 0.6, 1.6, -1.0)
		"mond":
			_puff(tip, Color(0.95, 0.97, 1.0, 0.9), Vector2(randf_range(-15, 15), randf_range(-15, 15)), 0.5, 1.4, -1.2)
		"schatten":
			_puff(tip, Color(0.45, 0.3, 0.9, 0.85), Vector2(randf_range(-15, 15), randf_range(-10, 10)), 0.7, 2.4, 1.5)
		"sternen":
			_puff(tip, Color(0.6, 1.0, 0.95, 0.95), Vector2(randf_range(-25, 25), randf_range(-25, 25)), 0.5, 1.4, -1.0)
		"hammer":
			_puff(tip, Color(0.75, 0.62, 0.45, 0.7), Vector2(randf_range(-20, 20), randf_range(-15, 0)), 0.4, 2.0, -0.5)
		_:
			if wg > 0.0:
				_puff(tip, Color(wc.r, wc.g, wc.b, 0.85), Vector2(randf_range(-18, 18), randf_range(-25, 5)), 0.45, 1.5, -1.0)


func _draw_pet(pet: Dictionary) -> void:
	var fs: int = pet["frame"]
	var anchor: Vector2 = pet["anchor"]
	var pos: Vector2 = pet["pos"]
	var tex: Texture2D = pet["tex"]
	var f := 0
	var hop := 0.0
	if pet["moving"]:
		f = int(float(pet["anim"]) * 7.0) % 4
		hop = -roundf(absf(sin(float(pet["anim"]) * 9.0)) * 2.0)
	else:
		f = int(float(pet["anim"]) * 2.0) % 4
	var flip: bool = pet["flip"]
	var sleeping: bool = day_time / DAY_LENGTH > 0.78 and not pet["moving"]
	if float(pet["joy"]) > 0.0:
		hop = -roundf(absf(sin(float(pet["anim"]) * 12.0)) * 4.0)
		f = int(float(pet["anim"]) * 10.0) % 4
	var sq := Vector2.ONE
	if sleeping:
		f = 0
		sq = Vector2(1.0 + 0.04 * sin(float(pet["anim"]) * 2.0), 1.0 - 0.04 * sin(float(pet["anim"]) * 2.0))
	var h := pet_hearts(pet)
	if h >= 5:
		var gp := 0.5 + 0.5 * sin(float(pet["anim"]) * 3.0)
		draw_circle(pos + Vector2(0, -6), 11.0 + gp * 2.0, Color(1.0, 0.85, 0.35, 0.14))
	draw_set_transform(pos.round() + Vector2(0, hop), 0.0, Vector2((-1.0 if flip else 1.0) * sq.x, sq.y))
	draw_texture_rect_region(tex, Rect2(-anchor, Vector2(fs, fs)), Rect2(f * fs, 0, fs, fs))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if h >= 5 and int(float(pet["anim"]) * 1.5) % 4 == 0:
		draw_rect(Rect2(pos + Vector2(sin(float(pet["anim"]) * 5.0) * 7.0, -18.0), Vector2(1, 1)), Color(1, 1, 0.7))
	var fnt: Font = hud.world_font()
	if sleeping:
		var zt := fmod(float(pet["anim"]) * 0.5 + float(int(pet["id"])) * 0.3, 1.0)
		draw_string(fnt, pos + Vector2(4.0 + zt * 4.0, -anchor.y + 2.0 - zt * 10.0), "z", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(1, 1, 1, 0.8 * sin(zt * PI)))
	# Sprechblase
	var em: String = pet["emote"]
	var name_vis: bool = not indoor and not pet_near().is_empty() and int(pet_near()["id"]) == int(pet["id"])
	if em != "" and float(pet["joy"]) > 0.0:
		var erow: Array = {"heart": [0, 24], "food": [6, 27], "smile": [9, 12], "gift": [7, 24]}.get(em, [0, 24])
		var ef := int(float(pet["anim"]) * 6.0) % 3
		# Steht das Namensschild da, schwebt die Sprechblase darüber
		draw_texture_rect_region(folk.emote_tex, Rect2(pos + Vector2(-7, -anchor.y - (30.0 if name_vis else 18.0) + hop), Vector2(14, 14)),
				Rect2((int(erow[1]) + ef) * 32, int(erow[0]) * 32, 32, 32))
	# Name und Herzen, wenn man nah dran ist
	if name_vis:
		var nm := str(pet["pname"])
		var nw := fnt.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x + 8.0
		draw_rect(Rect2(pos.x - nw * 0.5, pos.y - anchor.y - 13.0, nw, 11.0), Color(0.08, 0.05, 0.13, 0.6))
		draw_string(fnt, pos + Vector2(-40, -anchor.y - 3), nm, HORIZONTAL_ALIGNMENT_CENTER, 80, 8, Color(0, 0, 0, 0.6))
		draw_string(fnt, pos + Vector2(-40, -anchor.y - 4), nm, HORIZONTAL_ALIGNMENT_CENTER, 80, 8, Color(1, 1, 1, 0.95))
		for k in 5:
			var hx := pos.x - 12.0 + k * 5.0
			var hy := pos.y + 3.0
			var hc := Color(1.0, 0.35, 0.5) if k < h else Color(0.2, 0.2, 0.25, 0.7)
			draw_rect(Rect2(hx, hy, 2, 2), hc)
			draw_rect(Rect2(hx + 2, hy, 2, 2), hc)
			draw_rect(Rect2(hx + 0.5, hy + 2, 3, 1), hc)
			draw_rect(Rect2(hx + 1.5, hy + 3, 1, 1), hc)


## Dünne dunkle Kontur um Objekte (Bäume, Häuser, Deko): Silhouette 1 Pixel versetzt in 4 Richtungen
var outline_on := true
const OUTLINE_COL := Color(0.05, 0.04, 0.09, 0.55)


func ol_tex(t: Texture2D, pos: Vector2) -> void:
	if not outline_on:
		return
	for o in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
		draw_texture(t, pos + o, OUTLINE_COL)


func ol_region(t: Texture2D, r: Rect2, src: Rect2) -> void:
	if not outline_on:
		return
	for o in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
		draw_texture_rect_region(t, Rect2(r.position + o, r.size), src, OUTLINE_COL)


func _draw_decor(d: Dictionary) -> void:
	var kind: String = d["k"]
	var p: Vector2 = d["p"]
	var v: int = d["v"]
	var shake: float = d["shake"]
	if shake > 0.0:
		p.x += roundf(sin(shake * 70.0) * 1.5)
	var tmod: Color = TREE_MODS[season]
	var vmod: Color = tmod * TREE_VAR[v % 4]
	if season == 3 and not dun and ((kind == "ftree" and v % 12 >= 4) or kind == "pine"):
		_draw_spruce(d, p)
		return
	if kind == "box":
		draw_texture(TEX_CRATE, Vector2(p.x - 8, p.y - 16))
	elif kind == "stove":
		draw_texture_rect_region(TEX_TILESET, Rect2(p.x - 14, p.y - 14, 16, 16), _cell(ROCK_CELLS[0]))
		draw_texture_rect_region(TEX_TILESET, Rect2(p.x - 2, p.y - 14, 16, 16), _cell(ROCK_CELLS[0]))
		var ff := int(anim_t * 7.0) % 3
		draw_texture_rect_region(TEX_CAMPFIRE, Rect2(p.x - 8, p.y - 30, 16, 32), Rect2(ff * 16, 0, 16, 32))
		if int(anim_t * 10.0) % 6 == 0 and randf() < 0.5:
			_puff(Vector2(p.x + randf_range(-3, 3), p.y - 22), Color(1.0, 0.65, 0.25), Vector2(randf_range(-5, 5), -22), 0.8, 1.0, -0.8)
	elif season == 2 and not dun and (kind == "tree2" or (kind == "tree1" and v % 2 == 1)):
		# Herbst: animierter Laubbaum (16 Bilder), wiegt sich im Wind
		if TEX_TREE_AUT == null:
			TEX_TREE_AUT = load("res://assets/sunnyside/tree_autumn_anim.png")
		var fa := (int(anim_t * (6.0 + wild.gust * 8.0)) + v * 3) % 16
		var tv: Color = TREE_VAR[v % 4]
		_cast_shadow(TEX_TREE_AUT, Rect2(fa * 64, 0, 64, 64), Vector2(p.x, p.y), 48.0, 48.0)
		draw_texture_rect_region(TEX_TREE_AUT, Rect2(p.x - 24, p.y - 46, 48, 48), Rect2(fa * 64, 0, 64, 64), tv)
	elif kind == "ftree":
		if TEX_FTREE.is_empty():
			for fi in 4:
				TEX_FTREE.append(load("res://assets/town/ft%d.png" % fi))
			for pi2 in 8:
				TEX_FTREE.append(load("res://assets/town/pn%d.png" % pi2))
		var ft: Texture2D = TEX_FTREE[v % 12]
		var fsz: Vector2 = ft.get_size()
		var fsw: float = _wind_tilt(p.x, 1.0)
		var fmod: Color = Color(1, 1, 1)
		if season == 2:
			fmod = Color(1.25, 0.9, 0.62)
		elif season == 3:
			fmod = Color(0.86, 0.95, 1.1)
		elif season == 0 and v % 12 == 0:
			fmod = Color(1.05, 1.08, 0.98)
		if v % 12 >= 4 and season == 2:
			fmod = Color(1.12, 1.0, 0.8)
		_cast_shadow(ft, Rect2(0, 0, fsz.x, fsz.y), Vector2(p.x, p.y), fsz.x * 0.8, fsz.y * 0.8)
		draw_set_transform(Vector2(p.x, p.y + 3), fsw, Vector2.ONE)
		ol_tex(ft, Vector2(-fsz.x * 0.5, -fsz.y))
		draw_texture(ft, Vector2(-fsz.x * 0.5, -fsz.y), fmod)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	elif kind == "tree1" and v % 4 == 3 and not dun:
		# Birke (Tiny Wonder Farm), wiegt sich im Wind um den Stamm
		if TEX_BIRCH.is_empty():
			TEX_BIRCH = [load("res://assets/sunnyside/tree_birch1.png"), load("res://assets/sunnyside/tree_birch2.png")]
		var bt: Texture2D = TEX_BIRCH[int(p.x / 16.0) % 2]
		_cast_shadow(bt, Rect2(0, 0, 35, 60), Vector2(p.x, p.y), 29.0, 50.0)
		var bsw: float = _wind_tilt(p.x, 1.6)
		draw_set_transform(Vector2(p.x, p.y + 1), bsw, Vector2.ONE)
		draw_texture_rect(bt, Rect2(-14.5, -50, 29, 50), false, vmod)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	elif kind == "tree1" or kind == "apple":
		var f := _tree_frame(v)
		_cast_shadow(TEX_TREE1, Rect2(f * 32, 0, 32, 34), Vector2(p.x, p.y), 32.0, 34.0)
		ol_region(TEX_TREE1, Rect2(p.x - 16, p.y - 32, 32, 34), Rect2(f * 32, 0, 32, 34))
		draw_texture_rect_region(TEX_TREE1, Rect2(p.x - 16, p.y - 32, 32, 34), Rect2(f * 32, 0, 32, 34), vmod)
		if kind == "apple" and d["ripe"] and season != 3:
			var ac: Color = FRUITS[d["fruit"]][1] if d.has("fruit") else Color(0.92, 0.16, 0.14)
			for fo in [Vector2(-10, -25), Vector2(4, -29), Vector2(-3, -20), Vector2(7, -21), Vector2(-7, -15), Vector2(10, -13)]:
				var fp: Vector2 = p + fo
				draw_rect(Rect2(fp + Vector2(0, 1), Vector2(3, 2)), ac.darkened(0.35))
				draw_rect(Rect2(fp, Vector2(3, 2)), ac)
				draw_rect(Rect2(fp, Vector2(1, 1)), ac.lightened(0.5))
	elif kind == "tree2":
		var f2 := _tree_frame(v)
		_cast_shadow(TEX_TREE2, Rect2(f2 * 28, 0, 28, 43), Vector2(p.x, p.y), 28.0, 43.0)
		ol_region(TEX_TREE2, Rect2(p.x - 14, p.y - 41, 28, 43), Rect2(f2 * 28, 0, 28, 43))
		draw_texture_rect_region(TEX_TREE2, Rect2(p.x - 14, p.y - 41, 28, 43), Rect2(f2 * 28, 0, 28, 43), vmod)
	elif kind == "pine":
		var sway := _wind_px(float(v), 1.0)
		_cast_shadow(TEX_TILESET, PINE_RECT, Vector2(p.x, p.y), 14.0, 35.0)
		ol_region(TEX_TILESET, Rect2(p.x - 7 + sway, p.y - 33, 14, 35), PINE_RECT)
		draw_texture_rect_region(TEX_TILESET, Rect2(p.x - 7 + sway, p.y - 33, 14, 35), PINE_RECT, vmod)
	elif kind == "bush2":
		p.x += _wind_px(p.x * 0.07, 0.6)
		var br: Rect2 = BUSH2_RECTS[v % 2]
		draw_texture_rect_region(TEX_TILESET, Rect2(p.x - br.size.x * 0.5, p.y - br.size.y + 2, br.size.x, br.size.y),
				br, vmod)
	elif kind == "berry_r" or kind == "berry_o":
		p.x += _wind_px(p.x * 0.07, 0.6)
		var rr: Rect2 = BERRY_RECTS[kind] if d["ripe"] else BUSH2_RECTS[0]
		draw_texture_rect_region(TEX_TILESET, Rect2(p.x - 12, p.y - 19, 24, 21), rr, tmod)
	elif kind == "boulder":
		var bc: Color = ROCK_TINT[floori(v / 2.0) % 3]
		draw_texture_rect_region(TEX_TILESET, Rect2(p.x - 16, p.y - 28, 32, 32), _cell(ROCK_CELLS[v % 2]), bc)
	elif kind == "log":
		draw_rect(Rect2(p.x - 11, p.y - 8, 22, 8), Color(0.42, 0.27, 0.14))
		draw_rect(Rect2(p.x - 11, p.y - 8, 22, 2), Color(0.56, 0.38, 0.21))
		draw_rect(Rect2(p.x - 11, p.y - 2, 22, 2), Color(0.3, 0.19, 0.1))
		for k in 3:
			draw_rect(Rect2(p.x - 5 + k * 6, p.y - 7, 1, 5), Color(0.33, 0.21, 0.11))
		draw_rect(Rect2(p.x - 12, p.y - 8, 3, 8), Color(0.82, 0.64, 0.4))
		draw_rect(Rect2(p.x - 11, p.y - 6, 1, 4), Color(0.58, 0.4, 0.22))
	elif kind == "mushroom":
		var mname: String = ["pilz", "pfifferling", "steinpilz", "pilz"][v % 4]
		var mt: Texture2D = hud._item_tex(mname)
		draw_texture_rect(mt, Rect2(p.x - 8, p.y - 15, 16, 16), false)
	elif kind == "shop":
		_draw_shop(p)
	elif kind == "shopx":
		pass
	else:
		var c: Vector2i
		if kind == "bush":
			c = BUSH_CELLS[v]
		elif kind == "rock":
			c = ROCK_CELLS[v % 2]
		elif kind == "stump":
			c = STUMP_CELLS[v]
		else:
			if season == 3:
				return
			c = FLOWER_CELLS[v]
		if kind == "bush" or kind == "flower":
			p.x += _wind_px(p.x * 0.09 + p.y * 0.05, 0.6)
		var dmod := tmod if kind == "bush" else Color.WHITE
		if kind == "rock":
			dmod = ROCK_TINT[floori(v / 2.0) % 3]
		draw_texture_rect_region(TEX_TILESET, Rect2(p.x - 8, p.y - 16, 16, 16), _cell(c), dmod)
	if season == 3 and not dun and bool(d.get("snow", true)) and (SHAKE_TREES.has(kind) or kind == "bush2" or kind == "berry_r" or kind == "berry_o" or kind == "bush"):
		_draw_decor_snow(d, p)


func _draw_shop(p: Vector2) -> void:
	var wcol := Color(0.45, 0.29, 0.15)
	draw_rect(Rect2(p.x - 17, p.y - 36, 3, 36), wcol)
	draw_rect(Rect2(p.x + 14, p.y - 36, 3, 36), wcol)
	draw_rect(Rect2(p.x - 14, p.y - 30, 28, 18), Color(0.3, 0.2, 0.12))
	# Händler hinter dem Tresen
	var mf := int(anim_t * 6.0) % 9
	draw_texture_rect_region(merch_tex, Rect2(p.x - 48 + 1, p.y - 39 - 9, 96, 64),
			Rect2(mf * 96, 0, 96, 64), Color(1.0, 0.9, 1.12))
	# Markise
	for k in 9:
		var c := Color(0.82, 0.2, 0.2) if k % 2 == 0 else Color(0.96, 0.92, 0.84)
		draw_rect(Rect2(p.x - 18 + k * 4, p.y - 42, 4, 8), c)
		draw_rect(Rect2(p.x - 18 + k * 4, p.y - 34, 4, 2), c.darkened(0.18))
	# Tresen vorne, Ware an den Seiten
	draw_rect(Rect2(p.x - 16, p.y - 9, 32, 9), Color(0.55, 0.36, 0.19))
	draw_rect(Rect2(p.x - 16, p.y - 9, 32, 2), Color(0.72, 0.5, 0.28))
	draw_rect(Rect2(p.x - 16, p.y - 2, 32, 2), Color(0.35, 0.22, 0.11))
	draw_texture_rect(crop_tex["kuerbis"][4], Rect2(p.x - 16, p.y - 20, 12, 12), false)
	draw_texture_rect(crop_tex["karotte"][4], Rect2(p.x + 5, p.y - 20, 12, 12), false)
	draw_string(ThemeDB.fallback_font, Vector2(p.x - 14, p.y - 2), "Händler", HORIZONTAL_ALIGNMENT_CENTER, 28, 6,
			Color(1.0, 0.92, 0.6))
	# Sprechblase, wenn man in der Nähe ist
	if player.distance_to(p) < 56.0:
		draw_texture(TEX_CHAT, Vector2(p.x - 8, p.y - 58 + roundf(sin(anim_t * 4.0))))


func _draw_ambient(view: Rect2) -> void:
	var dusk := day_time / DAY_LENGTH
	# Insekten und Vögel
	if not is_rainy():
		wild.draw_air(view)
	amb.draw_air(view)
	_draw_whirl()
	_draw_meteor()
	_draw_weather(view)
	# Glühwürmchen (Sommerabende)
	if season == 1 and dusk > 0.62:
		var c0 := Vector2i(floori(player.x / 320.0), floori(player.y / 240.0))
		for cx in range(c0.x - 1, c0.x + 2):
			for cy in range(c0.y - 1, c0.y + 2):
				for k in 8:
					var h := (cx * 73856093) ^ (cy * 19349663) ^ (k * 83492791)
					var fb := Vector2(cx * 320.0 + float(absi(h) % 320), cy * 240.0 + float(absi(h / 7) % 240))
					var fp := fb + Vector2(sin(anim_t * 0.5 + k * 1.7) * 24.0, cos(anim_t * 0.6 + k) * 14.0)
					var glow := 0.4 + 0.6 * absf(sin(anim_t * 2.0 + k + cx))
					draw_rect(Rect2(fp.round(), Vector2(2, 2)), Color(0.9, 1.0, 0.4, glow))
	# Pollen und Blütenblätter in der Luft (Tag, Frühling/Sommer), Lichtstrahlen am Morgen und Abend
	if (season == 0 or season == 1) and dusk > 0.06 and dusk < 0.66 and not is_rainy() and not dun:
		var c1 := Vector2i(floori(player.x / 320.0), floori(player.y / 240.0))
		for cx in range(c1.x - 1, c1.x + 2):
			for cy in range(c1.y - 1, c1.y + 2):
				for k in 10:
					var h2 := (cx * 92837111) ^ (cy * 689287499) ^ (k * 283923481)
					var pb := Vector2(cx * 320.0 + float(absi(h2) % 320), cy * 240.0 + float(absi(h2 / 11) % 240))
					var pp := pb + Vector2(fmod(anim_t * (3.0 + float(k % 3)) + float(k) * 40.0, 60.0) - 30.0 + sin(anim_t * 0.9 + k) * 6.0, sin(anim_t * 0.7 + k * 2.1) * 10.0)
					var pa := 0.25 + 0.35 * absf(sin(anim_t * 1.3 + k + cx))
					var pcol := Color(1.0, 0.85, 0.9, pa) if season == 0 and k % 3 == 0 else Color(1.0, 1.0, 0.8, pa)
					draw_rect(Rect2(pp.round(), Vector2(1, 1)), pcol)
	if dusk < 0.2 or (dusk > 0.5 and dusk < 0.66):
		var ra := 0.05 if dusk < 0.2 else 0.04
		for k in 5:
			var rx := view.position.x + view.size.x * (0.1 + 0.2 * float(k)) + sin(anim_t * 0.2 + k) * 8.0
			draw_colored_polygon(PackedVector2Array([Vector2(rx, view.position.y), Vector2(rx + 26, view.position.y),
					Vector2(rx - 70, view.end.y), Vector2(rx - 100, view.end.y)]), Color(1.0, 0.95, 0.7, ra))
	_draw_parts()


## Wetter und Jahreszeiten-Partikel (weltfest, um die Kamera gewickelt).
func _draw_whirl() -> void:
	if not whirl_open():
		return
	draw_set_transform(whirl_pos, 0.0, Vector2(1.0, 0.55))
	for k in 4:
		var rr := 6.0 + float(k) * 6.0 + fmod(anim_t * 8.0, 6.0)
		var a0 := anim_t * (2.0 + float(k) * 0.5)
		draw_arc(Vector2.ZERO, rr, a0, a0 + 4.2, 16, Color(0.6, 1.0, 0.9, 0.55 - float(k) * 0.1), 2.0)
	draw_circle(Vector2.ZERO, 5.0, Color(0.05, 0.2, 0.25, 0.8))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_weather(view: Rect2) -> void:
	var vw := view.size.x
	var vh := view.size.y
	if flash > 0.55 and bolt_pts.size() > 1:
		draw_polyline(bolt_pts, Color(0.75, 0.85, 1.0, 0.5), 5.0)
		draw_polyline(bolt_pts, Color(1, 1, 1, 1), 2.0)
		draw_circle(bolt_pts[bolt_pts.size() - 1], 10.0, Color(1, 1, 1, 0.6))
	if flash > 0.0:
		draw_rect(view, Color(0.9, 0.93, 1.0, flash * 0.35))
	if is_rainy():
		for k in 170:
			var h := (k * 7919) % 1000
			var spd := 260.0 + float(h % 90)
			var bx := float((k * 37 + h) % 997) / 997.0 * vw * 1.3
			var by := float((k * 53 + h * 3) % 991) / 991.0 * vh
			var x := view.position.x + fposmod(bx - anim_t * spd * 0.25, vw)
			var y := view.position.y + fposmod(by + anim_t * spd, vh)
			draw_line(Vector2(x, y), Vector2(x - 2.0, y - 7.0), Color(0.75, 0.85, 1.0, 0.45), 1.0)
		for k in 26:
			var cyc := fmod(anim_t * 1.6 + float(k) * 0.137, 1.0)
			var sh := k * 2654435761 + int(anim_t * 1.6 + float(k) * 0.137) * 40503
			var sx := view.position.x + float(absi(sh) % 1000) / 1000.0 * vw
			var sy := view.position.y + float(absi(sh / 1000) % 1000) / 1000.0 * vh
			var ti := floori(sy / T) * W + floori(sx / T)
			if ti >= 0 and ti < ground.size():
				var gnd: int = ground[ti]
				var rr := 1.0 + cyc * (5.0 if gnd == G_WATER else 3.0)
				draw_set_transform(Vector2(sx, sy), 0.0, Vector2(1.0, 0.5))
				draw_arc(Vector2.ZERO, rr, 0.0, TAU, 12, Color(0.85, 0.92, 1.0, 0.55 * (1.0 - cyc)), 1.0)
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	var n := 0
	var cols: Array = []
	var fall := 20.0
	if season == 0:
		n = 26
		cols = [Color(1.0, 0.75, 0.85), Color(1.0, 0.88, 0.92), Color(1.0, 1.0, 1.0)]
		fall = 14.0
	elif season == 1:
		n = 10
		cols = [Color(1.0, 1.0, 0.9, 0.8)]
		fall = 6.0
	elif season == 2:
		n = 34
		cols = [Color("d9822b"), Color("b8502a"), Color("e6b13a"), Color("8c5a2b")]
		fall = 22.0
	else:
		n = 90
		cols = [Color(1, 1, 1, 0.95), Color(0.9, 0.95, 1.0, 0.8)]
		fall = 26.0
	for k in n:
		var h := (k * 7919 + 13) % 1000
		var bx := float((k * 131 + h) % 997) / 997.0 * vw
		var by := float((k * 71 + h * 7) % 991) / 991.0 * vh
		var sp := fall * (0.6 + float(h % 50) / 60.0)
		var sway := sin(anim_t * (1.0 + float(h % 7) * 0.15) + float(k)) * (14.0 if season != 3 else 6.0)
		var x := view.position.x + fposmod(bx + sway + anim_t * (12.0 if season == 2 else 5.0), vw)
		var y := view.position.y + fposmod(by + anim_t * sp, vh)
		var col: Color = cols[k % cols.size()]
		if season == 2:
			var flip := absf(sin(anim_t * 3.0 + float(k)))
			draw_rect(Rect2(Vector2(x, y).round(), Vector2(maxf(1.0, roundf(3.0 * flip)), 2)), col)
		elif season == 3:
			var sz := 1.0 if k % 3 else 2.0
			draw_rect(Rect2(Vector2(x, y).round(), Vector2(sz, sz)), col)
		elif season == 1:
			var fl := 0.4 + 0.6 * absf(sin(anim_t + float(k)))
			draw_rect(Rect2(Vector2(x, y).round(), Vector2(1, 1)), Color(col.r, col.g, col.b, col.a * fl))
		else:
			draw_rect(Rect2(Vector2(x, y).round(), Vector2(2, 1)), col)


func _draw_parts() -> void:
	for pt in parts:
		var pp: Vector2 = pt["p"]
		var pc: Color = pt["col"]
		var life: float = pt["life"]
		var ptime: float = pt["t"]
		pc.a = 1.0 - ptime / life
		var ps: float = pt["s"]
		var shape: int = pt.get("shape", 0)
		var gr: float = pt.get("grow", 0.0)
		if shape == 1:
			var pr: float = ps + gr * ptime
			pc.a *= 0.55
			draw_circle(pp.round(), pr, pc)
		elif shape == 2:
			var rr: float = ps + gr * ptime
			if pt.has("flat"):
				draw_set_transform(pp.round(), 0.0, Vector2(1.0, 0.5))
				draw_arc(Vector2.ZERO, rr, 0.0, TAU, 20, pc, 1.0)
				draw_set_transform(Vector2.ZERO)
			else:
				draw_arc(pp.round(), rr, 0.0, TAU, 20, pc, 1.0)
		elif shape == 3:
			var vv: Vector2 = pt["v"]
			draw_line(pp, pp - vv.normalized() * 4.0, pc, 1.5)
			draw_rect(Rect2(pp.round() - Vector2(0.5, 0.5), Vector2(1, 1)), Color(1, 1, 1, pc.a))
		else:
			draw_rect(Rect2(pp.round(), Vector2(ps, ps)), pc)

func _draw_dungeon() -> void:
	var center := cam.get_screen_center_position()
	var view := Rect2(center - Vector2(VW, VH) * 0.5 - Vector2(24, 48), Vector2(VW + 48, VH + 96))
	dungeon.draw_world(view)
	var ents: Array = []
	ents.append([player.y, 0, -1])
	if tame.active >= 0 and not (dungeon.mode == "sea"):
		ents.append([tame.cp.y, -83, 0])
	dungeon.collect(view, ents)
	ents.sort_custom(_ent_less)
	for e in ents:
		if int(e[1]) == 0:
			_draw_player()
		elif int(e[1]) == -83:
			tame.draw_comp()
		else:
			dungeon.draw_ent(int(e[1]), int(e[2]))
	_draw_parts()
	dungeon.draw_spells()
	dungeon.draw_pops()


func _draw_wild() -> void:
	var center := cam.get_screen_center_position()
	var view := Rect2(center - Vector2(VW, VH) * 0.5 - Vector2(32, 32), Vector2(VW + 64, VH + 64))
	wildnis.draw(view)
	var ents: Array = [[player.y, 0, -1]]
	if tame.active >= 0:
		ents.append([tame.cp.y, 83, 0])
	wildnis.collect(view, ents)
	ents.sort_custom(func(a, b): return a[0] < b[0])
	for e in ents:
		var kk: int = int(e[1])
		if kk == 0:
			_draw_player()
		elif kk == 83:
			tame.draw_comp()
		else:
			wildnis.draw_ent(kk, e[2])
	wildnis.draw_roofs(view)
	wildnis.draw_overlay(view)
	wildnis.draw_ghost()
	_draw_parts()
	wildnis.draw_pops()
	_draw_weather(view)
	if wildnis.flash > 0.0:
		draw_rect(view, Color(0.8, 0.9, 1.0, wildnis.flash * 0.5))


func _draw_stall() -> void:
	stall.draw_back()
	var ents: Array = [[player.y, 0, -1]]
	stall.collect(ents)
	ents.sort_custom(_ent_less)
	for e in ents:
		if int(e[1]) == 0:
			_draw_player()
		else:
			stall.draw_ent(int(e[1]), int(e[2]))
	_draw_parts()
	stall.draw_front()


func _draw() -> void:
	if dun:
		_draw_dungeon()
		return
	if area == "stall":
		_draw_stall()
		return
	if area == "wild":
		_draw_wild()
		return
	var center := cam.get_screen_center_position()
	var view := Rect2(center - Vector2(VW, VH) * 0.5 - Vector2(24, 48), Vector2(VW + 48, VH + 96))
	var x0 := maxi(0, floori(view.position.x / T))
	var x1 := mini(W - 1, floori(view.end.x / T))
	var y0 := maxi(0, floori(view.position.y / T))
	var y1 := mini(H - 1, floori(view.end.y / T))

	if indoor:
		interior.draw_back()
	if area == "glass":
		_draw_gh_back(view)
		x0 = maxi(x0, GH.position.x)
		x1 = mini(x1, GH.end.x - 1)
		y0 = maxi(y0, GH.position.y)
		y1 = mini(y1, GH.end.y - 1)
	var cached: bool = gc_cached_area()
	if not cached:
		for ty in range(y0, y1 + 1):
			for tx in range(x0, x1 + 1):
				_draw_ground(tx, ty)
	if area == "glass":
		_draw_gh_wall()
	# Acker-Früchte: nur bearbeitete Felder im Bild (statt alle Kacheln)
	var vis_w: Array = []
	for wi in worked:
		var wtx: int = int(wi) % W
		var wty: int = int(wi) / W
		if wtx >= x0 and wtx <= x1 and wty >= y0 and wty <= y1:
			vis_w.append(int(wi))
	for fk in fert.keys():
		var fi := int(fk)
		if not vis_w.has(fi) and fi % W >= x0 and fi % W <= x1 and fi / W >= y0 and fi / W <= y1:
			vis_w.append(fi)
	vis_w.sort()
	for wi2 in vis_w:
		var cpos := Vector2((wi2 % W) * T, (wi2 / W) * T)
		if fert.has(wi2):
			_draw_fert(wi2, cpos)
		_draw_crop(wi2, cpos)

	if not indoor and area != "glass":
		_draw_reflections(view)
		_draw_pond_shores(view)
	wild.draw_water(view)
	if area == "farm" and not indoor:
		wild.draw_birds(view)
	if not indoor:
		town.draw_ground_layer(view)
		amb.draw_ground(view)
		for dk in dig_spots.keys():
			var dp2: Vector2 = _tile_center(int(dk)) + Vector2(0.0, 4.0)
			if view.has_point(dp2):
				DungeonScript.draw_dig_spot(self, dp2, anim_t, Color(0.7, 0.9, 1.0))
	if not indoor and area == "farm":
		_draw_pond_life(view)

	# Dinge nach Tiefe (y) sortiert zeichnen
	var ents: Array = []
	ents.append([player.y, 0, -1])
	for n in pets.size():
		var pp: Vector2 = pets[n]["pos"]
		ents.append([pp.y, 1, n])
	ents.append([HOUSE_POS.y + float(TEX_HOUSE.get_height()) - 2.0, 3, 0])
	if indoor and interior.mode == "home":
		for n in pc.pets.size():
			ents.append([interior.ORIGIN.y + (pc.pets[n]["p"] as Vector2).y, 21, n])
	if indoor:
		for n in interior.items.size():
			var iy: float = interior.items[n]["y"]
			ents.append([interior.ORIGIN.y + iy, 6, n])
	if area == "farm" and not indoor:
		for n in wild.dogs.size():
			var dgp: Vector2 = wild.dogs[n]["p"]
			if view.grow(30.0).has_point(dgp) and not bool(wild.dogs[n].get("gone", false)):
				ents.append([dgp.y, 20, n])
	for n in wild.cats.size():
		if bool(wild.cats[n].get("gone", false)):
			continue
		var cpos: Vector2 = wild.cats[n]["p"]
		ents.append([cpos.y, 5, n])
	for n in wild.gulls.size():
		var gp: Vector2 = wild.gulls[n]["p"]
		ents.append([gp.y, 4, n])
	if has_horse and not riding and not indoor:
		ents.append([horse_pos.y, 16, 0])
	if area == "farm" and not indoor:
		for n in wild.critters.size():
			var crp: Vector2 = wild.critters[n]["p"]
			if view.has_point(crp):
				ents.append([crp.y, 14, n])
	for n in decor.size():
		var dp: Vector2 = decor[n]["p"]
		if dp.x > view.position.x - 16.0 and dp.x < view.end.x + 16.0 \
				and dp.y > view.position.y and dp.y < view.end.y + 48.0:
			ents.append([dp.y, 2, n])
	if not indoor:
		town.collect(view, ents)
		werk.collect(view, ents)
		if tame.active >= 0 and not riding:
			ents.append([tame.cp.y, 83, 0])
		if area == "farm" and ranch_gate.x >= 0 and view.grow(60.0).has_point(ranch_gate_pos()):
			ents.append([ranch_gate_pos().y, 84, 0])
		if area == "farm" and wgate.x >= 0 and view.grow(60.0).has_point(wild_gate_pos()):
			ents.append([wild_gate_pos().y, 85, 0])
		if area == "farm" and wstone.x >= 0 and view.grow(60.0).has_point(waystone_pos()):
			ents.append([waystone_pos().y, 86, 0])
		if area == "farm" and view.grow(60.0).has_point(GRUFT_POS):
			ents.append([GRUFT_POS.y, 19, 0])
		if area == "farm" and view.grow(40.0).has_point(board_pos()):
			ents.append([board_pos().y, 77, 0])
		if area == "farm":
			for hk in hives.size():
				var hp2 := _hive_pos(hives[hk]["t"])
				if view.grow(40.0).has_point(hp2):
					ents.append([hp2.y, 80, hk])
			for gk in giants.size():
				var gp3 := giant_pos(gk)
				if view.grow(60.0).has_point(gp3):
					ents.append([gp3.y, 82, gk])
			for sk2 in sprinklers.size():
				var spp := Vector2((sprinklers[sk2] as Vector2i).x * T + 8, ((sprinklers[sk2] as Vector2i).y + 1) * T - 1)
				if view.grow(40.0).has_point(spp):
					ents.append([spp.y, 81, sk2])
			for ok2 in orchard.size():
				if int(orchard[ok2]["age"]) < ORCH_DAYS:
					var op := _orch_pos(orchard[ok2]["t"])
					if view.grow(40.0).has_point(op):
						ents.append([op.y, 79, ok2])
			for sk in scares.size():
				var sp := Vector2((scares[sk] as Vector2i).x * T + 8, ((scares[sk] as Vector2i).y + 1) * T - 1)
				if view.grow(40.0).has_point(sp):
					ents.append([sp.y, 78, sk])
		seasonal.collect(view, ents)
		folk.collect(view, ents)
		if area == "farm" and moon_open():
			ents.append([town.CAVE_POS.y, 12, 0])
		if area == "farm":
			ents.append([town.FOREST_POS.y, 13, 0])
	ents.sort_custom(_ent_less)
	for e in ents:
		var kind: int = e[1]
		if kind == 0:
			_draw_player()
		elif kind == 1:
			_draw_pet(pets[e[2]])
		elif kind == 2:
			_draw_decor(decor[e[2]])
		elif kind == 4:
			wild.draw_gull(wild.gulls[e[2]])
		elif kind == 5:
			wild.draw_cat(wild.cats[e[2]])
		elif kind == 20:
			wild.draw_dog(wild.dogs[e[2]])
		elif kind == 21:
			pc.draw_pet(e[2])
		elif kind == 14:
			wild.draw_critter(wild.critters[e[2]])
		elif kind == 15:
			seasonal.draw_item(e[2])
		elif kind == 16:
			_draw_horse(horse_pos, false)
		elif kind == 17:
			folk.draw(e[2])
		elif kind == 18:
			werk.draw(e[2])
		elif kind == 77:
			_draw_board()
		elif kind == 78:
			_draw_scare(e[2])
		elif kind == 79:
			_draw_sapling(e[2])
		elif kind == 82:
			_draw_giant(e[2])
		elif kind == 83:
			tame.draw_comp()
		elif kind == 84:
			_draw_ranch_gate()
		elif kind == 85:
			_draw_wild_gate()
		elif kind == 86:
			_draw_waystone()
		elif kind == 80:
			_draw_hive(e[2])
		elif kind == 81:
			_draw_sprink(e[2])
		elif kind == 19:
			_draw_gruft_gate()
		elif kind == 6:
			interior.draw_item(e[2])
		elif kind == 7:
			town.draw_prop(e[2])
		elif kind == 12:
			_draw_cave_gate()
		elif kind == 13:
			_draw_forest_gate()
		else:
			draw_texture(TEX_HOUSE, HOUSE_POS)
			var sf := int(anim_t * 10.0) % 30
			draw_texture_rect_region(TEX_SMOKE, Rect2(HOUSE_POS.x + 57, HOUSE_POS.y - 28, 15, 37),
					Rect2(sf * 15, 0, 15, 37), Color(1, 1, 1, 0.85))
	_draw_bees(view)
	if area == "glass":
		_draw_gh_front(view)
	if indoor:
		interior.draw_front()
	else:
		_draw_place_ghost()
		_draw_ambient(view)
		town.draw_overlay(view)
		if fish_state > 0:
			_draw_fishing()
	for e in fx:
		var fp: Vector2 = e["pos"]
		var ft: float = e["t"]
		for k in 3:
			var f3 := int((ft + k * 0.07) * 12.0)
			if f3 >= 0 and f3 < 6:
				var off := Vector2(-7 + k * 7, -6 - k * 4)
				draw_texture_rect_region(TEX_GLINT, Rect2((fp + off).round(), Vector2(7, 7)), Rect2(f3 * 7, 0, 7, 7))


# ---------------------------------------------------------------- Uralte Gruft (3D-Bonus)

func gruft_near() -> bool:
	return area == "farm" and not indoor and not dun and player.distance_to(GRUFT_POS + Vector2(0, 6)) < 26.0


func gruft_hint() -> String:
	if not gruft_near():
		return ""
	if gruft_portal or admin_on:
		if gruft_cp > 0 and gruft_cp < 100:
			return "Uralte Gruft: weiter ab Ebene %d  (Umschalt+E: Neustart)" % (gruft_cp + 1)
		return "Uralte Gruft betreten"
	return "Portal - versiegelt"




var gruft_cp := 0                 # Speicherstand: zuletzt besiegter Hüter (Ebene 10, 20, ...)
var gruft_cp_t := 0.0             # Laufzeit zu diesem Speicherstand
var gruft_seed := 0
var gruft_pow := 0                # Hüter-Trophäen dieses Gruft-Laufs (je +10 % Schaden, ab 4 weniger Schaden)
var gruft_cp_pow := 0
var gruft_deep := 0               # tiefste erreichte Gruft-Ebene
var gruft_t := 0.0             # Laufzeit der 2D-Gruft (Sekunden)
var gruft_result: Dictionary = {}   # {"t": Zeit, "show": Sekunden seit Sieg}
var gruft2d := false          # Uralte Gruft als 2D-Level (statt 3D) aktiv
var gruft_from_town := false


## Uralte Gruft als normales 2D-Level (5 Untergebiete, Friedhofs-Gegner, Endboss).
func _start_gruft_2d() -> void:
	gruft_from_town = area == "town"
	gruft2d = true
	gruft_t = 0.0
	gruft_result = {}
	var resume_ok: bool = gruft_cp > 0 and gruft_cp < 100 and gruft_seed != 0 and not Input.is_key_pressed(KEY_SHIFT)
	if not resume_ok:
		gruft_seed = randi() | 1
		var cs: int = Coop.dun_seed_of("gruft")
		if cs != 0:
			gruft_seed = cs
		gruft_cp = 0
		gruft_cp_t = 0.0
		gruft_cp_pow = 0
	gruft_pow = gruft_cp_pow if resume_ok else 0
	dungeon.gruft_plan(gruft_seed)
	coop_dun_tag = "gruft"
	_enter_dungeon(gruft_seed, true, false, false, dungeon.gruft_biome(1))
	var resumed := false
	if resume_ok:
		resumed = true
		gruft_t = gruft_cp_t
		dungeon.sub = gruft_cp
		_next_sub()
	elif gruft_cp > 0:
		gruft_cp = 0
		gruft_cp_t = 0.0
	var bz := ""
	if not gruft_best.is_empty():
		bz = "  Bestzeit: %s" % fmt_time(float(gruft_best[0]))
	if resumed:
		_say("Uralte Gruft: weiter ab Ebene %d (Speicherstand). Mit Umschalttaste beim Betreten startest du neu." % (gruft_cp + 1))
	else:
		_say("Uralte Gruft: 100 Ebenen, alle 5 ein Hüter, alle 10 ein Speicherstand. Die Zeit läuft!%s  Tiefste Ebene: %d" % [bz, gruft_deep])


func _gruft_win_rewards() -> void:
	gruft_cp = 0
	gruft_cp_pow = 0
	gruft_pow = 0
	gruft_cp_t = 0.0
	gruft_record(gruft_t)
	gruft_result = {"t": gruft_t, "show": 0.0}
	_stat_add("gruft", 1)
	coins += 300
	forage["juwel"] = int(forage["juwel"]) + 3
	hero.gain_xp(120)
	if not gruft_portal:
		gruft_portal = true
		_say("Siegelstein gefunden: Das Portal am Hof ist jetzt offen! Zeit: %s" % fmt_time(gruft_t))
	else:
		_say("Gruft bezwungen in %s! +300 Münzen, +3 Juwelen" % fmt_time(gruft_t))
	var cand: Array = []
	for wid in WEAPON_ORDER:
		if not _has_weapon(wid) and int(WEAPONS[wid].get("tier", 1)) >= 2:
			cand.append(wid)
	if not cand.is_empty() and randf() < 0.2:
		_award_weapon(str(cand[randi() % cand.size()]))
	else:
		play_jingle("victory")
	_check_achievements()


## Die Uralte Gruft ist immer das 2D-Level. Das frühere 3D-Bonuslevel ist auf Wunsch komplett abgeschaltet.
func start_gruft() -> void:
	if gruft != null:
		return
	_start_gruft_2d()


func fmt_time(sec: float) -> String:
	var ms := int(sec * 100.0)
	return "%d:%02d,%02d" % [ms / 6000, (ms / 100) % 60, ms % 100]


func gruft_record(sec: float) -> void:
	gruft_best.append(sec)
	gruft_best.sort()
	while gruft_best.size() > 10:
		gruft_best.pop_back()


func end_gruft(result: String, c: int, gm: int, kills: int, floor_n: int, run_t: float = 0.0) -> void:
	var cg := c
	var gg := gm
	var text := ""
	if result == "win":
		cg += 300
		gg += 3
		_stat_add("gruft", 1)
		if not gruft_portal:
			gruft_portal = true
			_say("Siegelstein gefunden: Das Portal am Hof ist jetzt offen!")
		text = "Gruft bezwungen in %s! +%d Münzen, +%d Juwelen" % [fmt_time(run_t), cg, gg]
	else:
		cg = c / 2
		gg = gm / 2
		text = ("Aus der Gruft geflohen" if result == "quit" else "In der Gruft besiegt") + " - Beute: %d Münzen, %d Juwelen" % [cg, gg]
	coins += cg
	forage["juwel"] = int(forage["juwel"]) + gg
	_stat_add("kills", kills)
	hero.gain_xp(kills * 6 + (120 if result == "win" else 0))
	if gruft != null:
		gruft.queue_free()
	gruft = null
	visible = true
	for c2 in _gruft_hidden:
		(c2 as CanvasLayer).visible = true
	_gruft_hidden.clear()
	if story_done("gruft") and area == "town":
		player = town.CELLAR_POS + Vector2(0, 26)
	else:
		area = "farm"
		player = GRUFT_POS + Vector2(0, 22)
	cam.position = player
	cam.reset_smoothing()
	_say(text)
	if result == "win":
		var cand: Array = []
		for wid in WEAPON_ORDER:
			if not _has_weapon(wid) and int(WEAPONS[wid].get("tier", 1)) >= 2:
				cand.append(wid)
		if not cand.is_empty() and randf() < 0.2:
			_award_weapon(str(cand[randi() % cand.size()]))
		else:
			play_jingle("victory")
		fxe("gruft_done", player)
	_check_achievements()
	_save_game()


func _draw_gruft_gate() -> void:
	var p := GRUFT_POS
	var open := (gruft_portal or admin_on)
	var tt := anim_t
	if TEX_GATE == null:
		TEX_GATE = load("res://assets/dungeon/abyssal_gate.png")
	# Schatten, dann das bemooste Felstor (SHADOW Series - Abyssal Gate)
	draw_set_transform(p + Vector2(0, 1), 0.0, Vector2(1.0, 0.3))
	draw_circle(Vector2.ZERO, 46.0, Color(0, 0, 0, 0.28))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var gs := 0.62
	draw_texture_rect(TEX_GATE, Rect2(p.x - 80.0 * gs, p.y - 59.0 * gs, 160.0 * gs, 59.0 * gs), false)
	var hole := p + Vector2(0, -6.0)
	if open:
		# wirbelndes Portal im Torbogen
		var pul := 0.5 + 0.5 * sin(tt * 3.0)
		draw_circle(hole, 9.0, Color(0.2, 0.9, 1.0, 0.18 + 0.12 * pul))
		for k in 3:
			var a0 := tt * (2.0 + k) + k * 2.1
			draw_arc(hole, 4.0 + k * 2.2, a0, a0 + 2.4, 10, Color(0.5, 1.0, 1.0, 0.75 - k * 0.2), 1.0)
		if randf() < 0.15:
			_puff(hole + Vector2(randf_range(-6, 6), randf_range(-4, 4)), Color(0.4, 1.0, 0.95, 0.8), Vector2(randf_range(-6, 6), -18), 0.9, 1.2, -0.8)
	else:
		# Siegel: violetter Bannkreis vor dem Eingang
		draw_circle(hole, 7.5, Color(0.25, 0.12, 0.4, 0.85))
		draw_arc(hole, 7.5, 0.0, TAU, 18, Color(0.7, 0.5, 1.0, 0.5 + 0.3 * sin(tt * 2.0)), 1.0)
		draw_line(hole + Vector2(-4, -4), hole + Vector2(4, 4), Color(0.75, 0.6, 1.0, 0.8), 1.0)
		draw_line(hole + Vector2(4, -4), hole + Vector2(-4, 4), Color(0.75, 0.6, 1.0, 0.8), 1.0)
	# Schild
	var f: Font = hud.world_font()
	draw_string(f, Vector2(p.x - 40, p.y - 40), "Uralte Gruft", HORIZONTAL_ALIGNMENT_CENTER, 80, 8,
			Color(0.6, 1.0, 1.0, 0.9) if open else Color(0.8, 0.75, 0.95, 0.8))


func _demo_click(p: Vector2) -> void:
	var k := Vector2(DisplayServer.window_get_size()) / Vector2(VW, VH)
	get_viewport().warp_mouse(p * k)
	for pressed in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = pressed
		ev.position = p * k
		ev.global_position = p * k
		Input.parse_input_event(ev)


func _leave_dungeon_demo() -> void:
	_leave_dungeon()


## Wo früher das riesige Haus stand, wächst jetzt ein kleiner Garten (nur einmal, wenn die Fläche leer ist)
func _garden_old_house() -> void:
	for d in decor:
		var dp: Vector2 = d["p"]
		if OLD_HOUSE_AREA.has_point(Vector2i(floori(dp.x / T), floori((dp.y - 1.0) / T))):
			return
	var rng := RandomNumberGenerator.new()
	rng.seed = 4711
	for tp in [Vector2i(41, 11), Vector2i(51, 10), Vector2i(47, 9)]:
		var ti: int = tp.y * W + tp.x
		if not solid[ti] and not occ.has(ti) and ground[ti] == G_GRASS:
			_add_decor("apple", Vector2(tp.x * T + 8, (tp.y + 1) * T), rng.randi() % 4, true)
	for ty in range(OLD_HOUSE_AREA.position.y, OLD_HOUSE_AREA.end.y):
		for tx in range(OLD_HOUSE_AREA.position.x, OLD_HOUSE_AREA.end.x):
			if HOUSE_TILES.grow(1).has_point(Vector2i(tx, ty)):
				continue
			var i := ty * W + tx
			if solid[i] or occ.has(i) or ground[i] != G_GRASS:
				continue
			var r := rng.randf()
			if r < 0.2:
				_add_decor("flower", Vector2(tx * T + 8 + rng.randi_range(-3, 3), (ty + 1) * T), rng.randi() % 6, false)
			elif r < 0.27:
				_add_decor("bush", Vector2(tx * T + 8, (ty + 1) * T), rng.randi() % 3, false)


# ---------------------------------------------------------------- Frei bauen (Gebäude und Zäune)

## Baumodus (Taste P): Leiste unten, 1-8 oder Mausrad wählt, Linksklick setzt, Rechtsklick entfernt
const BUILD_PAL := ["fence", "path", "remove", "scare", "orchard", "hive", "sprink", "pen:sheep", "pen:pig", "pen:cow", "pen:duck", "build:well", "build:coop", "build:barn", "build:glass", "ghplus"]
## Obstbäume selbst pflanzen: Setzling wächst in 5 Tagen zum Obstbaum, der danach immer wieder trägt
const FRUITS := {
	"apfel": ["Apfel", Color(0.92, 0.16, 0.14)], "kirsche": ["Kirsche", Color(0.62, 0.05, 0.16)],
	"birne": ["Birne", Color(0.78, 0.85, 0.25)], "pflaume": ["Pflaume", Color(0.45, 0.2, 0.6)],
	"orange": ["Orange", Color(1.0, 0.58, 0.12)],
}
const FRUIT_ORDER := ["apfel", "kirsche", "birne", "pflaume", "orange"]
const ORCH_COST := 200
const ORCH_DAYS := 5
var orchard: Array = []     # {"t": Vector2i, "f": Frucht, "age": Tage}
var orch_next := 0


func orchard_at(tp: Vector2i) -> int:
	for k in orchard.size():
		if orchard[k]["t"] == tp:
			return k
	return -1


func _orch_pos(tp: Vector2i) -> Vector2:
	return Vector2(tp.x * T + 8, (tp.y + 1) * T - 2)


## Ausgewachsener Baum wird ein echter Obstbaum (Dekor "apple" mit eigener Fruchtfarbe)
func _orch_grow_up(k: int) -> void:
	var o: Dictionary = orchard[k]
	var tp: Vector2i = o["t"]
	solid[tp.y * W + tp.x] = false
	_add_decor("apple", _orch_pos(tp), int(tp.x * 3 + tp.y), true)
	var dd: Dictionary = decor[decor.size() - 1]
	dd["fruit"] = o["f"]
	dd["orch"] = true
	dd["ripe"] = false


func _orch_daily() -> void:
	for k in orchard.size():
		var o: Dictionary = orchard[k]
		if int(o["age"]) < ORCH_DAYS:
			o["age"] = int(o["age"]) + 1
			if int(o["age"]) >= ORCH_DAYS:
				_orch_grow_up(k)
				_say("Dein %sbaum ist ausgewachsen und trägt bald Früchte!" % FRUITS[o["f"]][0])


## Nach dem Laden: ausgewachsene Bäume wieder als Dekor einsetzen
func _orch_restore() -> void:
	for k in orchard.size():
		var o: Dictionary = orchard[k]
		var tp: Vector2i = o["t"]
		var di := _decor_at(tp.x, tp.y)
		if di >= 0:
			_remove_decor(di)
		if int(o["age"]) >= ORCH_DAYS:
			_orch_grow_up(k)
		else:
			solid[tp.y * W + tp.x] = true


func _draw_sapling(k: int) -> void:
	var o: Dictionary = orchard[k]
	var p := _orch_pos(o["t"])
	var sc: float = 0.35 + 0.12 * float(o["age"])
	draw_set_transform(p, 0.0, Vector2(1.0, 0.35))
	draw_circle(Vector2.ZERO, 9.0 * sc, Color(0, 0, 0, 0.2))
	draw_set_transform(p, _wind_tilt(p.x, 1.2), Vector2(sc, sc))
	draw_texture_rect_region(TEX_TREE1, Rect2(-16, -34, 32, 34), Rect2(0, 0, 32, 34))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# Stützpfahl und Namensschildchen
	draw_rect(Rect2(p.x + 5, p.y - 14, 1, 14), Color(0.45, 0.3, 0.18))
	draw_rect(Rect2(p.x + 3, p.y - 6, 5, 3), Color(0.92, 0.88, 0.75))
	draw_rect(Rect2(p.x + 4, p.y - 5, 3, 1), FRUITS[o["f"]][1])


## Vogelscheuchen (Farm Craft): 2 Stoff + 5 Holz, Felder im Umkreis von 6 wachsen 20 % schneller
var scares: Array = []
# ------------------------------------------------------------------ Bienen, Sprinkler, Erntefest
## Bienenstock: jeden Morgen +1 Honig (max 3), mit Blumen/Sonnenblumen in der Nähe +1. Bienen fliegen sichtbar umher.
## Ernten mit E - ohne Imkeranzug stechen die Bienen (halbe Ausbeute).
var hives: Array = []        # {"t": Vector2i, "honey": int}
var sprinklers: Array = []   # Vector2i
var fest_done := -1          # Tag des zuletzt besuchten Erntefests
const HIVE_COST := 250
const FLOWER_KEYS := ["margerite", "tulpe", "hyazinthe", "rose", "lilie", "hortensie", "orchidee"]
const SPRINK_COST := 120
var TEX_HIVE: Texture2D = null
var TEX_SPRINK: Texture2D = null
var TEX_HONEY: Texture2D = null


func hive_at(tp: Vector2i) -> int:
	for k in hives.size():
		if hives[k]["t"] == tp:
			return k
	return -1


func _hive_pos(tp: Vector2i) -> Vector2:
	return Vector2(tp.x * T + 8, (tp.y + 1) * T - 1)


func hive_near() -> int:
	if area != "farm" or indoor or dun:
		return -1
	for k in hives.size():
		if player.distance_to(_hive_pos(hives[k]["t"])) < 22.0:
			return k
	return -1


func _bloom_near(tp: Vector2i) -> int:
	var n := 0
	for ty in range(tp.y - 5, tp.y + 6):
		for tx in range(tp.x - 5, tp.x + 6):
			if tx < 0 or ty < 0 or tx >= W or ty >= FH:
				continue
			var i := ty * W + tx
			if tiles[i] != S_GRASS and (crop_type[i] == "sonnenblume" or tiles[i] == S_GROWN or FLOWER_KEYS.has(crop_type[i])):
				n += 1
			elif town.flower_tiles.has(i):
				n += 1
	return n


func _bees_daily() -> void:
	if season == 3:
		return
	for h in hives:
		var add := 1
		if _bloom_near(h["t"]) >= 6:
			add += 1
		h["honey"] = mini(3, int(h["honey"]) + add)


func _imker() -> bool:
	return str(hero.equip.get("brust", "")) == "brust_imker"


func hive_take(k: int) -> void:
	var h: Dictionary = hives[k]
	var n: int = int(h["honey"])
	if n <= 0:
		_say("Noch kein Honig - die Bienen sammeln noch" if season != 3 else "Im Winter ruhen die Bienen")
		_play("nope", -8.0)
		return
	h["honey"] = 0
	var p := _hive_pos(h["t"])
	if not _imker() and randf() < 0.6:
		n = maxi(1, n / 2)
		_say("Autsch! Die Bienen stechen - mit Imkeranzug (Bruno) wäre das nicht passiert. +%d Honig" % n)
		shake_t = 0.25
		_play("robohit", -6.0, 1.5)
		fxe("bee_sting", player)
	else:
		if _imker():
			n += 1
		_say("+%d Honig geerntet%s" % [n, " - der Imkeranzug schützt dich" if _imker() else ""])
		_play("harvest", -4.0, 1.2)
	forage["honig"] = int(forage.get("honig", 0)) + n
	fxe("honey", p)
	_stat_add("honig", n)


func _draw_hive(k: int) -> void:
	if TEX_HIVE == null:
		TEX_HIVE = load("res://assets/factory/beehive.png")
	var h: Dictionary = hives[k]
	var p := _hive_pos(h["t"])
	draw_set_transform(p, 0.0, Vector2(1.0, 0.35))
	draw_circle(Vector2.ZERO, 10.0, Color(0, 0, 0, 0.22))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var tp := p - Vector2(9, 24)
	ol_tex(TEX_HIVE, tp)
	draw_texture(TEX_HIVE, tp)
	# Honigstand als kleine Tropfen am Dach
	for n in int(h["honey"]):
		draw_rect(Rect2(p.x - 5 + n * 4, p.y - 19, 2, 2), Color(1.0, 0.72, 0.15))
		draw_rect(Rect2(p.x - 5 + n * 4, p.y - 17, 2, 1 + (n % 2)), Color(0.95, 0.6, 0.1))
	if int(h["honey"]) >= 3:
		var bob := sin(anim_t * 4.0) * 1.5
		if TEX_HONEY == null:
			TEX_HONEY = load("res://assets/items/honig.png")
		draw_circle(Vector2(p.x, p.y - 33 + bob), 9.0, Color(1.0, 0.85, 0.4, 0.25))
		draw_texture(TEX_HONEY, Vector2(p.x - 7, p.y - 40 + bob))


## Bienen: kleine Flieger, die um den Stock und zu Blüten in der Nähe schwirren
func _draw_bees(view: Rect2) -> void:
	if season == 3 or area != "farm" or indoor or dun:
		return
	var night := _is_night()
	for k in hives.size():
		var c := _hive_pos(hives[k]["t"]) + Vector2(0, -12)
		if not view.grow(80.0).has_point(c):
			continue
		var nb := 2 if night else 7
		for b in nb:
			var ph := float(b) * 1.37 + float(k) * 2.1
			var sp := 0.9 + 0.25 * float(b % 3)
			var t := anim_t * sp + ph
			var r := 10.0 + 26.0 * (0.5 + 0.5 * sin(t * 0.37 + ph))
			if night:
				r = 6.0
			var bp := c + Vector2(cos(t) * r + sin(t * 2.3) * 4.0, sin(t * 1.3) * r * 0.55 + cos(t * 3.1) * 3.0)
			bp = bp.round()
			draw_rect(Rect2(bp + Vector2(0, 2), Vector2(3, 1)), Color(0, 0, 0, 0.12))
			draw_rect(Rect2(bp, Vector2(3, 2)), Color(1.0, 0.82, 0.12))
			draw_rect(Rect2(bp + Vector2(1, 0), Vector2(1, 2)), Color(0.15, 0.1, 0.05))
			if int(anim_t * 30.0 + b) % 2 == 0:
				draw_rect(Rect2(bp + Vector2(0, -1), Vector2(1, 1)), Color(1, 1, 1, 0.85))
				draw_rect(Rect2(bp + Vector2(2, -1), Vector2(1, 1)), Color(1, 1, 1, 0.85))


func _draw_sprink(k: int) -> void:
	if TEX_SPRINK == null:
		TEX_SPRINK = load("res://assets/factory/sprinkler.png")
	var sv: Vector2i = sprinklers[k]
	var p := Vector2(sv.x * T + 8, (sv.y + 1) * T - 1)
	ol_tex(TEX_SPRINK, p - Vector2(6, 14))
	draw_texture(TEX_SPRINK, p - Vector2(6, 14))
	# morgens sprüht er
	var dn := day_time / DAY_LENGTH
	if dn > 0.08 and dn < 0.16 and season != 3:
		for n in 10:
			var a := anim_t * 4.0 + float(n) * TAU / 10.0
			var rr := fmod(anim_t * 30.0 + float(n) * 7.0, 22.0)
			draw_rect(Rect2(p + Vector2(cos(a) * rr, -12 + sin(a) * rr * 0.5 + rr * 0.3), Vector2(1, 1)), Color(0.6, 0.85, 1.0, 0.85))


## Sprinkler gießen jeden Morgen die 8 Felder ringsum
func _sprink_daily() -> void:
	for sv in sprinklers:
		var c: Vector2i = sv
		for dy in range(-1, 2):
			for dx in range(-1, 2):
				var tx := c.x + dx
				var ty := c.y + dy
				if tx < 0 or ty < 0 or tx >= W or ty >= H:
					continue
				var i := ty * W + tx
				if tiles[i] == S_PLANTED:
					watered[i] = true


## Erntefest am letzten Tag jeder Jahreszeit (außer Winter): beste Ernte am Bestellbrett zeigen
func fest_today() -> bool:
	return (day % SEASON_DAYS) == 0 and season != 3


func fest_show() -> void:
	if fest_done == day:
		_say("Beim Erntefest warst du heute schon - nächste Jahreszeit wieder!")
		return
	var best := ""
	var score := 0
	for key in CROP_KEYS:
		if is_egg(key):
			continue
		var sc: int = int(harvest_inv.get(key, 0)) * maxi(8, int(CROPS[key]["sell"]))
		if sc > score:
			score = sc
			best = key
	if best == "":
		_say("Für das Erntefest brauchst du geerntete Feldfrüchte")
		_play("nope", -6.0)
		return
	fest_done = day
	var medal := "Teilnahme"
	var prize := 40
	if score >= 900:
		medal = "Gold"
		prize = 600
		find_fantasy_egg()
	elif score >= 450:
		medal = "Silber"
		prize = 280
	elif score >= 150:
		medal = "Bronze"
		prize = 120
	coins += prize
	_say("Erntefest: deine %d %s holen %s! +%d Münzen" % [int(harvest_inv[best]), CROPS[best]["name"], medal, prize])
	play_jingle("victory")
	fxe("fest", board_pos())
	_stat_add("erntefest", 1)
const SCARE_R := 6
var TEX_SCARE: Texture2D = null


func scare_bonus(i: int) -> float:
	var tx := i % W
	var ty := int(i / W)
	for sc in scares:
		var sv: Vector2i = sc
		if absi(sv.x - tx) <= SCARE_R and absi(sv.y - ty) <= SCARE_R:
			return 1.2
	return 1.0


func _draw_scare(k: int) -> void:
	if TEX_SCARE == null:
		TEX_SCARE = load("res://assets/factory/scarecrow.png")
	var sv: Vector2i = scares[k]
	var p := Vector2(sv.x * T + 8, (sv.y + 1) * T - 1)
	draw_set_transform(p, 0.0, Vector2(1.0, 0.35))
	draw_circle(Vector2.ZERO, 6.0, Color(0, 0, 0, 0.22))
	draw_set_transform(Vector2(p.x, p.y), _wind_tilt(p.x, 0.6) * 0.5, Vector2.ONE)
	ol_tex(TEX_SCARE, Vector2(-7, -25))
	draw_texture(TEX_SCARE, Vector2(-7, -25))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
var build_open := false
## Bauleiste in Reitern: Q/E wechselt den Reiter, 1-6 wählt darin
const BUILD_CATS := [
	["Felder", ["fence", "path", "sprink", "scare", "remove"]],
	["Tiere", ["pen:sheep", "pen:pig", "pen:cow", "pen:duck", "hive"]],
	["Bäume & Bauten", ["orchard", "build:well", "build:coop", "build:barn", "build:glass", "ghplus"]],
]
var build_cat := 0


func build_cat_items() -> Array:
	var out: Array = []
	for m in BUILD_CATS[build_cat][1]:
		out.append(BUILD_PAL.find(m))
	return out


func build_cat_set(c: int) -> void:
	build_cat = (c + BUILD_CATS.size()) % BUILD_CATS.size()
	var first: int = build_cat_items()[0]
	if BUILD_PAL[first] != "ghplus":
		build_pick(first)
var build_sel := 0
var user_path := {}


func build_label(k: int) -> Array:
	var m: String = BUILD_PAL[k]
	if m == "fence":
		return ["Zaun", "town:fence_1_0", ("%d Bausatz" % town.fence_kit) if town.fence_kit > 0 else "1 Holz"]
	if m == "path":
		return ["Weg", "town:tx_paving", "1 Stein"]
	if m == "remove":
		return ["Abreißen", "", "R-Klick"]
	if m == "scare":
		return ["Scheuche", "fac:scarecrow", "2 Stoff"]
	if m == "ghplus":
		return ["Glashaus+", "town:greenhouse", "steht" if gh_plus else "600 M"]
	if m == "hive":
		return ["Bienen", "fac:beehive", "%d M" % HIVE_COST]
	if m == "sprink":
		return ["Sprinkler", "fac:sprinkler", "%d M 5 St" % SPRINK_COST]
	if m == "orchard":
		return ["Obstbaum", "item:obst", "%s %d M" % [FRUITS[FRUIT_ORDER[orch_next]][0], ORCH_COST]]
	if m.begins_with("pen:"):
		var pi: Dictionary = town.PEN_INFO[m.substr(4)]
		var ptex := {"sheep": "item:wolle", "pig": "item:trueffel", "cow": "item:milch", "duck": "item:ei"}[m.substr(4)] as String
		return [{"sheep": "Schafe", "pig": "Schweine", "cow": "Kühe", "duck": "Enten"}[m.substr(4)], ptex, "%d M" % int(pi["coins"])]
	var id := m.substr(6)
	var bi: Dictionary = town.BUILD_INFO[id]
	var tn: String = {"well": "well", "barn": "barn", "coop": "coop", "glass": "greenhouse"}[id]
	if bool(town.built[id]):
		return [{"well": "Brunnen", "coop": "Hühner", "barn": "Scheune", "glass": "Glashaus"}[id], "town:" + tn, "steht"]
	if town.pending.has(id):
		return [{"well": "Brunnen", "coop": "Hühner", "barn": "Scheune", "glass": "Glashaus"}[id], "town:" + tn, "bezahlt"]
	return [{"well": "Brunnen", "coop": "Hühner", "barn": "Scheune", "glass": "Glashaus"}[id], "town:" + tn, "%d M" % int(bi["coins"])]


func build_pick(k: int) -> void:
	# Obstbaum ein zweites Mal wählen: nächste Fruchtsorte
	if build_open and BUILD_PAL[clampi(k, 0, BUILD_PAL.size() - 1)] == "orchard" and place_mode == "orchard":
		orch_next = (orch_next + 1) % FRUIT_ORDER.size()
		_say("Obstbaum: %s" % FRUITS[FRUIT_ORDER[orch_next]][0])
	if BUILD_PAL[clampi(k, 0, BUILD_PAL.size() - 1)] == "ghplus":
		buy_ghplus()
		return
	build_sel = clampi(k, 0, BUILD_PAL.size() - 1)
	place_mode = BUILD_PAL[build_sel]
	for ck in BUILD_CATS.size():
		if (BUILD_CATS[ck][1] as Array).has(place_mode):
			build_cat = ck
	if place_mode.begins_with("build:") and bool(town.built[place_mode.substr(6)]):
		_say("%s steht schon auf deinem Hof" % town.BUILD_INFO[place_mode.substr(6)]["name"])
	_play("select", -8.0, 1.2)


func start_place() -> void:
	if area != "farm" or indoor or dun:
		_say("Bauen geht nur draußen auf deinem Hof")
		return
	build_open = true
	for id in town.BUILD_ORDER:
		if town.pending.has(id):
			build_pick(BUILD_PAL.find("build:" + id))
			_say("Baumodus: %s aufstellen - Platz anklicken. 1-7 wählt, Esc/P beendet." % town.BUILD_INFO[id]["name"])
			return
	build_pick(0)
	_say("Baumodus: Zäune, Wege und Gebäude. Linksklick bauen, Rechtsklick abreißen, 1-7 wählen, Esc/P beendet.")


func continue_build() -> void:
	pass


func _end_build() -> void:
	place_mode = ""
	build_open = false
	_say("Bauen beendet")


func pen_rect_hit(a: Vector2i, b: Vector2i) -> bool:
	return Rect2i(a - Vector2i(1, 1), town.PEN_SIZE + Vector2i(2, 2)).intersects(Rect2i(b, town.PEN_SIZE))


func pen_ok(tp: Vector2i) -> bool:
	for ty in range(tp.y, tp.y + town.PEN_SIZE.y):
		for tx in range(tp.x, tp.x + town.PEN_SIZE.x):
			var why := _tile_free(Vector2i(tx, ty))
			if (why != "" and why != "decor") or ground[ty * W + tx] != G_GRASS or town.fence.has(Vector2i(tx, ty)):
				return false
	return true


## Gehege füttern: 3 Feldfrüchte (die häufigsten zuerst)
func feed_pen(k: int) -> void:
	var pen: Dictionary = town.pens[k]
	var pinf: Dictionary = town.PEN_INFO[pen["k"]]
	if bool(pen["fed"]):
		_say("Die Tiere sind satt - morgen früh gibt es %s" % forage_name(str(pinf["prod"])))
		return
	var need := 3
	var have := 0
	for key in CROP_KEYS:
		if not is_egg(key):
			have += int(harvest_inv.get(key, 0))
	if have < need:
		_say("Futter fehlt: du brauchst 3 geerntete Feldfrüchte")
		_play("nope", -6.0)
		return
	while need > 0:
		var best := ""
		for key in CROP_KEYS:
			if not is_egg(key) and int(harvest_inv.get(key, 0)) > 0 and (best == "" or int(harvest_inv[key]) > int(harvest_inv[best])):
				best = key
		harvest_inv[best] = int(harvest_inv[best]) - 1
		need -= 1
	pen["fed"] = true
	_say("%s gefüttert - morgen früh gibt es %s" % [pinf["name"], forage_name(str(pinf["prod"]))])
	_play("cz_gift_love", -6.0)
	fxe("feed", town.pen_gate(k))


# ------------------------------------------------------------------ Bestellbrett
## Jeden Morgen 3 Bestellungen aus Sonnental: Hofwaren liefern, dafür gibt es mehr als beim Händler.
const BOARD_TILE := Vector2i(37, 24)
var orders: Array = []      # {"k": "c:karotte" / "f:kaese", "n": Menge, "pay": Münzen, "done": bool}
const ORDER_POOL := ["c:karotte", "c:kartoffel", "c:kohl", "c:kuerbis", "c:tomate", "c:erdbeere", "c:mais", "c:weizen", "c:paprika",
	"c:zwiebel", "c:sonnenblume", "c:rose", "c:tulpe", "c:margerite", "c:orchidee", "f:frischei", "f:milch", "f:wolle", "f:kaese", "f:stoff", "f:brotlaib", "f:konserve", "f:obst"]
const ORDER_WHO := ["Rosa", "Bruno", "Tom", "Fiona", "Tina", "Pater Anselm", "die Schule", "das Gasthaus"]


func board_pos() -> Vector2:
	return Vector2(BOARD_TILE.x * T + 8, (BOARD_TILE.y + 1) * T)


func board_near() -> bool:
	return area == "farm" and not indoor and not dun and player.distance_to(board_pos()) < 26.0


func order_name(k: String) -> String:
	return str(CROPS[k.substr(2)]["name"]) if k.begins_with("c:") else forage_name(k.substr(2))


func order_have(k: String) -> int:
	return int(harvest_inv.get(k.substr(2), 0)) if k.begins_with("c:") else int(forage.get(k.substr(2), 0))


func _order_price(k: String) -> int:
	if k.begins_with("c:"):
		return maxi(8, int(CROPS[k.substr(2)]["sell"]))
	return int(FORAGE_PRICE.get(k.substr(2), 20))


## Neue Bestellungen: Hofwaren, die man schon herstellen kann, kommen öfter dran
func gen_orders() -> void:
	orders = []
	var pool: Array = []
	for k in ORDER_POOL:
		var ks: String = k
		if ks.begins_with("c:") and not CROPS.has(ks.substr(2)):
			continue
		pool.append(ks)
		if order_have(ks) > 0 or (ks.begins_with("c:") and int(seeds.get(ks.substr(2), 0)) > 0):
			pool.append(ks)
	pool.shuffle()
	var used := {}
	for k in pool:
		if orders.size() >= 3:
			break
		if used.has(k):
			continue
		used[k] = true
		var price := _order_price(k)
		var n: int = clampi(int(300.0 / float(price)), 1, 8) if k.begins_with("c:") else clampi(int(400.0 / float(price)), 1, 5)
		orders.append({"k": k, "n": n, "pay": int(float(price * n) * 1.6) + 20, "done": false, "who": ORDER_WHO[randi() % ORDER_WHO.size()]})


## Am Brett: alle Bestellungen liefern, für die genug da ist
func board_deliver() -> void:
	var done := 0
	var pay := 0
	for o in orders:
		if bool(o["done"]):
			continue
		var k: String = o["k"]
		if order_have(k) >= int(o["n"]):
			if k.begins_with("c:"):
				harvest_inv[k.substr(2)] = int(harvest_inv[k.substr(2)]) - int(o["n"])
			else:
				forage[k.substr(2)] = int(forage[k.substr(2)]) - int(o["n"])
			o["done"] = true
			coins += int(o["pay"])
			pay += int(o["pay"])
			done += 1
	if done > 0:
		_say("%d Bestellung%s geliefert: +%d Münzen" % [done, "" if done == 1 else "en", pay])
		_play("cz_coins_collect", -4.0)
		_float_text("+%d Münzen" % pay)
		fxe("board", board_pos())
		_stat_add("bestellungen", done)
	else:
		var open := 0
		for o2 in orders:
			if not bool(o2["done"]):
				open += 1
		_say("Für die Bestellungen fehlt noch Ware" if open > 0 else "Alles geliefert - morgen früh gibt es neue Bestellungen")
		_play("page", -6.0)


func _draw_board() -> void:
	var p := board_pos()
	draw_set_transform(p, 0.0, Vector2(1.0, 0.35))
	draw_circle(Vector2.ZERO, 12.0, Color(0, 0, 0, 0.22))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var wood_d := Color(0.36, 0.22, 0.13)
	var wood_l := Color(0.62, 0.42, 0.24)
	draw_rect(Rect2(p.x - 11, p.y - 16, 3, 16), wood_d)
	draw_rect(Rect2(p.x + 8, p.y - 16, 3, 16), wood_d)
	var b := Rect2(p.x - 14, p.y - 32, 28, 18)
	draw_rect(b.grow(1.0), Color(0.15, 0.1, 0.08))
	draw_rect(b, wood_l)
	draw_rect(Rect2(b.position, Vector2(b.size.x, 2)), wood_l.lightened(0.2))
	draw_rect(Rect2(b.position.x - 2, b.position.y - 3, b.size.x + 4, 3), wood_d)
	for k in orders.size():
		var o: Dictionary = orders[k]
		var np := Vector2(b.position.x + 2 + k * 9, b.position.y + 4 + (k % 2))
		var pc := Color(0.98, 0.96, 0.88) if not bool(o["done"]) else Color(0.7, 0.85, 0.7)
		draw_rect(Rect2(np, Vector2(7, 10)), pc)
		draw_rect(Rect2(np + Vector2(1, 3), Vector2(5, 1)), Color(0.5, 0.45, 0.4))
		draw_rect(Rect2(np + Vector2(1, 5), Vector2(4, 1)), Color(0.5, 0.45, 0.4))
		draw_rect(Rect2(np + Vector2(3, 0), Vector2(1, 1)), [Color(0.9, 0.2, 0.2), Color(0.2, 0.5, 0.9), Color(0.95, 0.75, 0.2)][k % 3])
	var open := false
	for o2 in orders:
		if not bool(o2["done"]):
			open = true
	if open:
		var bob := sin(anim_t * 3.0) * 1.5
		draw_circle(Vector2(p.x + 12, p.y - 36 + bob), 4.0, Color(1.0, 0.8, 0.25))
		draw_string(hud._get_font(), Vector2(p.x + 10, p.y - 32 + bob), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.2, 0.12, 0.05))


## Dünger (aus dem Komposter): Feld wächst 50 % schneller und bringt +1 Ernte
var duenger := 0
var fert := {}


func fertilize() -> void:
	if dun or indoor:
		return
	if duenger <= 0:
		_say("Kein Dünger - im Werkhof einen Komposter bauen (3 Feldfrüchte -> 2 Dünger)")
		_play("nope", -8.0)
		return
	var t := _target_tile()
	if t.x < 0 or t.y < 0 or t.x >= W or t.y >= H:
		return
	var i := t.y * W + t.x
	if tiles[i] == S_GRASS or ground[i] != G_GRASS:
		_say("Dünger nur auf gepflügte oder bepflanzte Felder streuen")
		_play("nope", -8.0)
		return
	if fert.has(i):
		_say("Hier ist schon gedüngt")
		return
	fert[i] = true
	duenger -= 1
	_mark_worked(i)
	_play("plant", -6.0, 0.8)
	_burst(_tile_center(i) + Vector2(0, 2), "dust")
	fxe("fertilize", _tile_center(i))
	_say("Gedüngt! Wächst schneller und bringt mehr Ernte (%d Dünger übrig)" % duenger)


func _draw_fert(i: int, pos: Vector2) -> void:
	for k in 5:
		var hx: int = absi((i * 7 + k * 5) % 13) + 1
		var hy: int = absi((i * 3 + k * 11) % 12) + 2
		draw_rect(Rect2(pos + Vector2(hx, hy), Vector2(1, 1)), Color(0.2, 0.32, 0.12, 0.9))
		draw_rect(Rect2(pos + Vector2(hx + 1, hy), Vector2(1, 1)), Color(0.55, 0.42, 0.22, 0.9))


func _set_user_path(tp: Vector2i, on: bool) -> void:
	var i := tp.y * W + tp.x
	if on:
		ground[i] = G_PATH
		user_path[i] = true
	else:
		ground[i] = G_GRASS
		user_path.erase(i)


var _demo_ptile := Vector2i(-1, -1)


func _place_tile() -> Vector2i:
	if _demo_ptile.x >= 0:
		return _demo_ptile
	var m := get_global_mouse_position()
	if place_mode in ["fence", "path", "remove", "scare", "orchard", "hive", "sprink"]:
		return Vector2i(floori(m.x / T), floori(m.y / T))
	if place_mode.begins_with("pen:"):
		return Vector2i(floori(m.x / T) - 3, floori(m.y / T) - 2)
	return Vector2i(floori(m.x / T), floori(m.y / T) + 1)


func _tile_free(tp: Vector2i) -> String:
	if tp.x < 1 or tp.y < 1 or tp.x >= 95 or tp.y >= FH - 1:
		return "edge"
	var i := tp.y * W + tp.x
	if town.reserved(tp.x, tp.y) or HOUSE_TILES.grow(1).has_point(tp) or SHOP_AREA.has_point(tp):
		return "reserved"
	if ground[i] == G_WATER or solid[i]:
		return "solid"
	var dci := _decor_at(tp.x, tp.y)
	if dci >= 0 and ["box", "stove", "shop", "shopx"].has(str(decor[dci]["k"])):
		return "solid"
	if occ.has(i) or dci >= 0:
		return "decor"
	if tiles[i] != S_GRASS:
		return "field"
	return ""


func can_build(id: String, tile: Vector2i) -> String:
	var r: Rect2i = town.brect(id, tile)
	for ty in range(r.position.y, r.end.y):
		for tx in range(r.position.x, r.end.x):
			var why := _tile_free(Vector2i(tx, ty))
			if why != "" and why != "decor":
				return why
	return ""


func _finish_build(id: String, tile: Vector2i) -> void:
	town.bpos[id] = tile
	town.built[id] = true
	town.pending.erase(id)
	_clear_area(town.brect(id))
	town.rebuild_dynamic()
	_stat_add("gebaut", 1)


func _place_mouse(event: InputEventMouseButton) -> void:
	if not event.pressed:
		return
	var tp := _place_tile()
	if place_mode == "remove" or (build_open and event.button_index == MOUSE_BUTTON_RIGHT and not place_mode.begins_with("build:")):
		if event.button_index != MOUSE_BUTTON_LEFT and event.button_index != MOUSE_BUTTON_RIGHT:
			return
		var hvi: int = hive_at(tp)
		if hvi >= 0:
			hives.remove_at(hvi)
			solid[tp.y * W + tp.x] = false
			coins += HIVE_COST / 2
			_say("Bienenstock abgebaut (Hälfte zurück)")
			_play("chop", -6.0)
			return
		var spi: int = sprinklers.find(tp)
		if spi >= 0:
			sprinklers.remove_at(spi)
			solid[tp.y * W + tp.x] = false
			stone += 5
			_say("Sprinkler abgebaut")
			_play("stone", -6.0)
			return
		var oki: int = orchard_at(tp)
		if oki >= 0:
			if int(orchard[oki]["age"]) >= ORCH_DAYS:
				var odi := _decor_at(tp.x, tp.y)
				if odi >= 0:
					_remove_decor(odi)
			solid[tp.y * W + tp.x] = false
			orchard.remove_at(oki)
			wood += 3
			_say("Obstbaum entfernt (+3 Holz)")
			_play("chop", -4.0, 0.9)
			return
		var ski: int = scares.find(tp)
		if ski >= 0:
			scares.remove_at(ski)
			solid[tp.y * W + tp.x] = false
			forage["stoff"] = int(forage["stoff"]) + 1
			wood += 2
			_say("Vogelscheuche abgebaut")
			_play("chop", -6.0, 1.1)
			return
		var pk: int = town.pen_at(tp)
		if pk >= 0 and town.pen_ring(town.pens[pk]["t"]).has(tp):
			var pinf: Dictionary = town.PEN_INFO[town.pens[pk]["k"]]
			coins += int(pinf["coins"]) / 2
			wood += int(pinf["wood"]) / 2
			town.remove_pen(pk)
			_say("%s abgebaut (Hälfte zurück)" % pinf["name"])
			_play("chop", -4.0, 0.9)
			return
		if town.remove_fence(tp):
			wood += 1
			_play("chop", -6.0, 1.2)
			_burst(Vector2(tp.x * T + 8, tp.y * T + 8), "dust")
			fxe("place", Vector2(tp.x * T + 8, tp.y * T + 8))
		elif user_path.has(tp.y * W + tp.x):
			_set_user_path(tp, false)
			stone += 1
			_play("stone", -6.0, 1.2)
			_burst(Vector2(tp.x * T + 8, tp.y * T + 8), "dust")
			fxe("place", Vector2(tp.x * T + 8, tp.y * T + 8))
		return
	if place_mode == "hive" or place_mode == "sprink":
		if event.button_index != MOUSE_BUTTON_LEFT:
			return
		var whyh := _tile_free(tp)
		if (whyh != "" and whyh != "decor") or ground[tp.y * W + tp.x] != G_GRASS or tiles[tp.y * W + tp.x] != S_GRASS:
			_say("Hier ist kein Platz - eine freie Wiesenkachel wählen")
			_play("nope", -8.0)
			return
		if place_mode == "hive":
			if coins < HIVE_COST:
				_say("Ein Bienenstock kostet %d Münzen" % HIVE_COST)
				_play("nope", -8.0)
				return
			coins -= HIVE_COST
			hives.append({"t": tp, "honey": 1})
			_say("Bienenstock steht! Blumen und Sonnenblumen in der Nähe bringen mehr Honig.")
		else:
			if coins < SPRINK_COST or stone < 5:
				_say("Ein Sprinkler kostet %d Münzen und 5 Stein" % SPRINK_COST)
				_play("nope", -8.0)
				return
			coins -= SPRINK_COST
			stone -= 5
			sprinklers.append(tp)
			_say("Sprinkler steht! Er gießt jeden Morgen die 8 Felder ringsum.")
		_clear_area(Rect2i(tp, Vector2i(1, 1)))
		solid[tp.y * W + tp.x] = true
		_play("chop", -4.0, 1.1)
		fxe("build_done", Vector2(tp.x * T + 8, tp.y * T))
		return
	if place_mode == "orchard":
		if event.button_index != MOUSE_BUTTON_LEFT:
			return
		var whyo := _tile_free(tp)
		if (whyo != "" and whyo != "decor") or ground[tp.y * W + tp.x] != G_GRASS or tiles[tp.y * W + tp.x] != S_GRASS:
			_say("Obstbäume brauchen eine freie Wiese")
			_play("nope", -8.0)
			return
		for o in orchard:
			var ot: Vector2i = o["t"]
			if absi(ot.x - tp.x) < 2 and absi(ot.y - tp.y) < 2:
				_say("Zu nah am nächsten Baum - eine Kachel Abstand lassen")
				_play("nope", -8.0)
				return
		if coins < ORCH_COST:
			_say("Ein Obstbaum-Setzling kostet %d Münzen" % ORCH_COST)
			_play("nope", -8.0)
			return
		coins -= ORCH_COST
		_clear_area(Rect2i(tp, Vector2i(1, 1)))
		var fk: String = FRUIT_ORDER[orch_next]
		orchard.append({"t": tp, "f": fk, "age": 0})
		solid[tp.y * W + tp.x] = true
		_play("plant", -4.0)
		_burst(_orch_pos(tp), "dust")
		fxe("plant", _orch_pos(tp))
		_say("%sbaum gepflanzt! In %d Tagen ist er groß." % [FRUITS[fk][0], ORCH_DAYS])
		return
	if place_mode == "scare":
		if event.button_index != MOUSE_BUTTON_LEFT:
			return
		var whys := _tile_free(tp)
		if whys != "" and whys != "decor":
			_say("Hier kann keine Vogelscheuche stehen")
			_play("nope", -8.0)
			return
		if int(forage.get("stoff", 0)) < 2 or wood < 5:
			_say("Eine Vogelscheuche braucht 2 Stoff (Nähtisch) und 5 Holz")
			_play("nope", -8.0)
			return
		forage["stoff"] = int(forage["stoff"]) - 2
		wood -= 5
		_clear_area(Rect2i(tp, Vector2i(1, 1)))
		scares.append(tp)
		solid[tp.y * W + tp.x] = true
		_play("chop", -4.0, 0.9)
		fxe("build_done", Vector2(tp.x * T + 8, tp.y * T))
		_say("Vogelscheuche steht! Felder im Umkreis wachsen 20 % schneller.")
		return
	if place_mode.begins_with("pen:"):
		if event.button_index != MOUSE_BUTTON_LEFT:
			return
		var kind := place_mode.substr(4)
		var pinf2: Dictionary = town.PEN_INFO[kind]
		if not pen_ok(tp):
			_say("Hier ist kein Platz für ein Gehege (7 x 5 freie Wiese)")
			_play("nope", -8.0)
			return
		if coins < int(pinf2["coins"]) or wood < int(pinf2["wood"]):
			_say("Für %s brauchst du %d Münzen und %d Holz" % [pinf2["name"], int(pinf2["coins"]), int(pinf2["wood"])])
			_play("nope", -6.0)
			return
		coins -= int(pinf2["coins"])
		wood -= int(pinf2["wood"])
		_clear_area(Rect2i(tp, town.PEN_SIZE))
		town.add_pen(kind, tp)
		fxe("build_done", Vector2((tp.x + 3.5) * T, (tp.y + 2.5) * T))
		_play("cz_cow_moo" if kind == "cow" else "cz_gift_love", -4.0)
		_say("%s gebaut! Mit E am Gehege füttern (3 Feldfrüchte), am Morgen gibt es den Ertrag." % pinf2["name"])
		_stat_add("gebaut", 1)
		return
	if place_mode == "path":
		if event.button_index != MOUSE_BUTTON_LEFT:
			return
		var whyp := _tile_free(tp)
		if whyp != "" or ground[tp.y * W + tp.x] != G_GRASS:
			_say("Hier geht kein Weg" if whyp != "decor" else "Erst Platz machen - Busch, Baum oder Stein entfernen")
			_play("nope", -8.0)
			return
		if stone < 1:
			_say("Für den Weg brauchst du 1 Stein")
			_play("nope", -8.0)
			return
		stone -= 1
		_set_user_path(tp, true)
		_play("stone", -6.0, 1.3)
		_burst(Vector2(tp.x * T + 8, tp.y * T + 10), "dust")
		fxe("place", Vector2(tp.x * T + 8, tp.y * T + 10))
		return
	if place_mode == "fence":
		if event.button_index != MOUSE_BUTTON_LEFT:
			return
		var why := _tile_free(tp)
		if why != "" or tp.distance_to(Vector2i(player / T)) > 12.0:
			_say("Hier geht kein Zaun" if why != "decor" else "Erst Platz machen - Busch, Baum oder Stein entfernen")
			_play("nope", -8.0)
			return
		if town.fence_kit <= 0 and wood < 1:
			_say("Für einen Zaun brauchst du 1 Holz")
			_play("nope", -8.0)
			return
		if town.place_fence(tp):
			if town.fence_kit > 0:
				town.fence_kit -= 1
			else:
				wood -= 1
			_play("chop", -4.0, 1.4)
			if town.fence_kit <= 0 and wood <= 0 and not build_open:
				place_mode = ""
				_say("Alle Zäune gesetzt")
		return
	if event.button_index == MOUSE_BUTTON_RIGHT:
		if build_open:
			build_pick(0)
		else:
			place_mode = ""
		return
	if event.button_index != MOUSE_BUTTON_LEFT:
		return
	var id := place_mode.substr(6)
	if bool(town.built[id]):
		_say("%s steht schon auf deinem Hof" % town.BUILD_INFO[id]["name"])
		_play("nope", -8.0)
		return
	var why2 := can_build(id, tp)
	if why2 != "":
		var msg := {"decor": "Erst Platz machen: Bäume, Steine und Büsche wegräumen", "field": "Da sind Felder im Weg",
				"solid": "Da steht schon etwas", "reserved": "Dieser Platz ist besetzt", "edge": "Zu nah am Rand"}
		_say(str(msg.get(why2, "Hier geht es nicht")))
		_play("nope", -6.0)
		return
	if not town.pending.has(id):
		var bi: Dictionary = town.BUILD_INFO[id]
		if coins < int(bi["coins"]) or wood < int(bi["wood"]) or stone < int(bi["stone"]):
			_say("Für %s fehlt noch etwas: %d Münzen, %d Holz, %d Stein" % [bi["name"], int(bi["coins"]), int(bi["wood"]), int(bi["stone"])])
			_play("nope", -6.0)
			return
		coins -= int(bi["coins"])
		wood -= int(bi["wood"])
		stone -= int(bi["stone"])
	_finish_build(id, tp)
	if build_open:
		build_pick(0)
	else:
		place_mode = ""
	fxe("build_done", town.foot(id))
	_play("stone", -2.0, 0.8)
	_say("%s steht! Schön geworden." % town.BUILD_INFO[id]["name"])


func _draw_place_ghost() -> void:
	if place_mode == "" or area != "farm" or indoor:
		return
	var tp := _place_tile()
	var pulse := 0.5 + 0.5 * sin(anim_t * 5.0)
	if place_mode.begins_with("pen:"):
		var okn := pen_ok(tp)
		var cn := Color(0.45, 1.0, 0.55) if okn else Color(1.0, 0.4, 0.35)
		var pr := Rect2(tp.x * T, tp.y * T, town.PEN_SIZE.x * T, town.PEN_SIZE.y * T)
		draw_rect(pr, Color(cn.r, cn.g, cn.b, 0.18 + 0.08 * pulse))
		draw_rect(pr, cn, false, 1.0)
		for rt in town.pen_ring(tp):
			draw_texture(town.tx_("fence_1_0"), Vector2(rt.x * T, rt.y * T), Color(1, 1, 1, 0.5))
		return
	if place_mode == "hive" or place_mode == "sprink":
		var okh: bool = (_tile_free(tp) in ["", "decor"]) and ground[tp.y * W + tp.x] == G_GRASS and tiles[tp.y * W + tp.x] == S_GRASS
		var ch := Color(0.45, 1.0, 0.55) if okh else Color(1.0, 0.4, 0.35)
		if place_mode == "sprink":
			draw_rect(Rect2((tp.x - 1) * T, (tp.y - 1) * T, 3 * T, 3 * T), Color(0.4, 0.7, 1.0, 0.15))
			draw_rect(Rect2((tp.x - 1) * T, (tp.y - 1) * T, 3 * T, 3 * T), Color(0.4, 0.7, 1.0, 0.6), false, 1.0)
		draw_rect(Rect2(tp.x * T, tp.y * T, T, T), Color(ch.r, ch.g, ch.b, 0.3 + 0.1 * pulse))
		draw_rect(Rect2(tp.x * T, tp.y * T, T, T), ch, false, 1.0)
		return
	if place_mode == "orchard":
		var oko: bool = (_tile_free(tp) in ["", "decor"]) and ground[tp.y * W + tp.x] == G_GRASS and tiles[tp.y * W + tp.x] == S_GRASS
		var co := Color(0.45, 1.0, 0.55) if oko else Color(1.0, 0.4, 0.35)
		draw_rect(Rect2(tp.x * T, tp.y * T, T, T), Color(co.r, co.g, co.b, 0.3 + 0.1 * pulse))
		draw_rect(Rect2(tp.x * T, tp.y * T, T, T), co, false, 1.0)
		draw_circle(Vector2(tp.x * T + 8, tp.y * T - 6), 3.0, FRUITS[FRUIT_ORDER[orch_next]][1])
		return
	if place_mode == "scare":
		var oks: bool = _tile_free(tp) in ["", "decor"]
		var cs := Color(0.45, 1.0, 0.55) if oks else Color(1.0, 0.4, 0.35)
		draw_rect(Rect2((tp.x - SCARE_R) * T, (tp.y - SCARE_R) * T, (SCARE_R * 2 + 1) * T, (SCARE_R * 2 + 1) * T), Color(cs.r, cs.g, cs.b, 0.07))
		draw_rect(Rect2((tp.x - SCARE_R) * T, (tp.y - SCARE_R) * T, (SCARE_R * 2 + 1) * T, (SCARE_R * 2 + 1) * T), Color(cs.r, cs.g, cs.b, 0.5), false, 1.0)
		draw_rect(Rect2(tp.x * T, tp.y * T, T, T), Color(cs.r, cs.g, cs.b, 0.3 + 0.1 * pulse))
		return
	if place_mode == "path" or place_mode == "remove":
		var okp: bool = (_tile_free(tp) == "" and ground[tp.y * W + tp.x] == G_GRASS) if place_mode == "path" else (town.fence.has(tp) or user_path.has(tp.y * W + tp.x))
		var cp := Color(0.4, 1.0, 0.5) if okp else Color(1.0, 0.4, 0.35)
		if place_mode == "remove" and okp:
			cp = Color(1.0, 0.6, 0.3)
		draw_rect(Rect2(tp.x * T, tp.y * T, T, T), Color(cp.r, cp.g, cp.b, 0.25 + 0.1 * pulse))
		draw_rect(Rect2(tp.x * T, tp.y * T, T, T), cp, false, 1.0)
		return
	if place_mode == "fence":
		var ok := _tile_free(tp) == ""
		var c := Color(0.4, 1.0, 0.5) if ok else Color(1.0, 0.4, 0.35)
		draw_rect(Rect2(tp.x * T, tp.y * T, T, T), Color(c.r, c.g, c.b, 0.25 + 0.1 * pulse))
		draw_rect(Rect2(tp.x * T, tp.y * T, T, T), c, false, 1.0)
		draw_texture(town.tx_("fence_1_0"), Vector2(tp.x * T, tp.y * T), Color(1, 1, 1, 0.6))
		return
	var id := place_mode.substr(6)
	var ok2 := can_build(id, tp) == ""
	var col := Color(0.45, 1.0, 0.55) if ok2 else Color(1.0, 0.4, 0.35)
	var r: Rect2i = town.brect(id, tp)
	for ty in range(r.position.y, r.end.y):
		for tx in range(r.position.x, r.end.x):
			var bwhy := _tile_free(Vector2i(tx, ty))
			var bad := bwhy != "" and bwhy != "decor"
			var cc := Color(1.0, 0.4, 0.35) if bad else Color(0.45, 1.0, 0.55)
			draw_rect(Rect2(tx * T, ty * T, T, T), Color(cc.r, cc.g, cc.b, 0.22 + 0.1 * pulse))
			draw_rect(Rect2(tx * T, ty * T, T, T), Color(cc.r, cc.g, cc.b, 0.6), false, 1.0)
	var tname: String = {"well": "well", "barn": "barn", "coop": "coop", "glass": "greenhouse"}[id]
	var t: Texture2D = town.tx_(tname)
	var foot := Vector2(tp.x * 16 + 8, tp.y * 16) + Vector2(0, 3)
	draw_texture(t, foot - Vector2(roundf(t.get_width() * 0.5), t.get_height()), Color(col.r, col.g, col.b, 0.7))


# ---------------------------------------------------------------- Teichleben, Angelsteg

var lilies: Array = []
var reeds: Array = []
var TEX_DOCK: Texture2D = null


func on_dock_now() -> bool:
	return area == "farm" and not indoor and DOCK_RECT.grow(0).has_point(Vector2i(floori(player.x / T), floori((player.y - 2.0) / T)))


## Seerosen auf dem Wasser, Schilf am Ufer (fest verteilt, damit es jedes Mal gleich aussieht)
func _gen_pond_life() -> void:
	lilies.clear()
	reeds.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = 777
	for ty in H:
		for tx in W:
			var i := ty * W + tx
			if DOCK_RECT.grow(1).has_point(Vector2i(tx, ty)):
				continue
			var shore := 0
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var nx: int = tx + d.x
				var ny: int = ty + d.y
				if nx >= 0 and ny >= 0 and nx < W and ny < H and ground[ny * W + nx] == G_WATER:
					shore += 1
			if ground[i] == G_WATER:
				if shore >= 3 and rng.randf() < 0.07:
					lilies.append([Vector2(tx * T + rng.randf_range(3, 13), ty * T + rng.randf_range(4, 12)), rng.randf() < 0.4, rng.randf() * 6.0])
			elif shore > 0 and ground[i] == G_GRASS and rng.randf() < 0.28:
				reeds.append([Vector2(tx * T + rng.randf_range(2, 14), ty * T + rng.randf_range(8, 15)), rng.randi_range(3, 5), rng.randf() * 6.0])


func _draw_pond_life(view: Rect2) -> void:
	var winter := season == 3
	for l in lilies:
		var lp: Vector2 = l[0]
		if not view.has_point(lp):
			continue
		var bob := sin(anim_t * 1.3 + float(l[2])) * 0.6
		var c := Color(0.25, 0.6, 0.3) if not winter else Color(0.55, 0.65, 0.6)
		draw_set_transform(lp + Vector2(bob, 0), float(l[2]), Vector2(1.0, 0.65))
		draw_circle(Vector2.ZERO, 4.0, c)
		draw_circle(Vector2(1, -1), 3.0, c.lightened(0.15))
		draw_colored_polygon(PackedVector2Array([Vector2.ZERO, Vector2(4.5, -1.5), Vector2(4.5, 1.5)]), Color(0.2, 0.45, 0.65, 0.9))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		if bool(l[1]) and season < 2:
			draw_circle(lp + Vector2(bob - 0.5, -1.5), 1.6, Color(1.0, 0.75, 0.85))
			draw_rect(Rect2(lp + Vector2(bob - 1, -2.5), Vector2(1, 1)), Color(1.0, 0.95, 0.5))
	for rd in reeds:
		var rp: Vector2 = rd[0]
		if not view.has_point(rp):
			continue
		var sw: float = sin(anim_t * (1.6 + wild.gust * 3.0) + float(rd[2])) * (1.0 + wild.gust * 2.0)
		var rc := Color(0.3, 0.55, 0.22) if season != 2 else Color(0.62, 0.5, 0.25)
		if winter:
			rc = Color(0.6, 0.55, 0.4)
		for k in int(rd[1]):
			var bx := rp.x - 2.0 + float(k) * 1.5
			var hh := 7.0 + float((k * 3) % 4)
			draw_line(Vector2(bx, rp.y), Vector2(bx + sw * (hh / 9.0), rp.y - hh), rc, 1.0)
			if k == 1 and season != 3:
				draw_rect(Rect2(bx + sw * 0.8 - 0.5, rp.y - hh - 1.0, 2, 3), Color(0.42, 0.27, 0.15))
	# Angelsteg mit Laterne und Angelkiste
	if TEX_DOCK == null:
		TEX_DOCK = load("res://assets/sunnyside/dock.png")
	var dp := Vector2(DOCK_RECT.position.x * T, DOCK_RECT.position.y * T - 8.0)
	if view.grow(80.0).has_point(dp):
		draw_rect(Rect2(dp + Vector2(4, TEX_DOCK.get_height() - 2), Vector2(40, 4)), Color(0.05, 0.15, 0.3, 0.35))
		draw_texture(TEX_DOCK, dp)
		# Angelkiste und Eimer
		draw_rect(Rect2(dp + Vector2(4, 20), Vector2(9, 6)), Color(0.45, 0.28, 0.15))
		draw_rect(Rect2(dp + Vector2(4, 20), Vector2(9, 1)), Color(0.62, 0.42, 0.22))
		draw_rect(Rect2(dp + Vector2(36, 30), Vector2(6, 6)), Color(0.55, 0.6, 0.66))
		draw_rect(Rect2(dp + Vector2(36, 30), Vector2(6, 1)), Color(0.75, 0.8, 0.86))
		# Laterne am Stegende
		var lp2 := dp + Vector2(42, 52)
		draw_rect(Rect2(lp2 + Vector2(0, -12), Vector2(1, 12)), Color(0.25, 0.18, 0.12))
		var night := day_time / DAY_LENGTH > 0.68
		draw_rect(Rect2(lp2 + Vector2(-1.5, -16), Vector2(4, 4)), Color(1.0, 0.85, 0.45) if night else Color(0.35, 0.3, 0.25))
		if night:
			draw_circle(lp2 + Vector2(0.5, -14), 9.0 + sin(anim_t * 3.0), Color(1.0, 0.8, 0.4, 0.15))


## Untergrund unter den Füßen für passende Schrittgeräusche
func _surface() -> String:
	if dun:
		return {"space": "metal", "forest": "foliage", "sea": "sand"}.get(dungeon.mode, "stone")
	if indoor:
		return "wood"
	if on_dock_now():
		return "wood"
	var tx := floori(player.x / T)
	var ty := floori((player.y - 2.0) / T)
	if tx < 0 or ty < 0 or tx >= W or ty >= H:
		return "grass"
	var gt: int = ground[ty * W + tx]
	if gt == G_PATH:
		return "gravel"
	if season == 3:
		return "snow"
	return "grass"



# ---------------------------------------------------------------- Online-Koop (scripts/coop.gd)

func coop_world_dict() -> Dictionary:
	var sd := _save_dict()
	var out := {}
	for k in Coop.SHARED:
		if sd.has(k):
			out[k] = sd[k]
	return out


func coop_player_name() -> String:
	return str(Coop.my_name)


## Zu einem Mitspieler gehen: gleiches Gebiet, anderes Gebiet draußen oder direkt in seine Höhlenebene
func coop_goto(id: int) -> void:
	if not Coop.players.has(id):
		return
	var st: Array = Coop.players[id]["st"]
	if st.size() < 15:
		return
	var nm := str(Coop.players[id]["name"])
	var tp := Vector2(float(st[0]), float(st[1]))
	var ta := str(st[2])
	if Coop.OWN_AREAS.has(ta):
		_say("%s ist auf seinem eigenen Hof - triff ihn in Sonnental, der Wildnis oder einer Höhle" % nm)
		_play("nope", -6.0)
		return
	if bool(st[3]):
		_say("%s ist gerade in einem Haus - warte kurz, bis er wieder draußen ist" % nm)
		_play("nope", -6.0)
		return
	if dun and not (ta == "dungeon" and str(st[11]) == dungeon.inst_key()):
		_say("Verlasse erst die Höhle")
		_play("nope", -6.0)
		return
	if indoor:
		_say("Geh erst nach draußen")
		_play("nope", -6.0)
		return
	menu_open = false
	if riding:
		_dismount()
	if ta == "dungeon":
		var tag := str(st[13])
		var key := str(st[11]).split("|")
		if not dun:
			if tag.begins_with("wcave") or tag == "x" or tag == "" or key.size() < 5:
				_say("%s ist in einer Höhle der Wildnis - nimm denselben Eingang" % nm)
				_play("nope", -6.0)
				return
			if tag == "gruft":
				_say("%s ist in der Uralten Gruft - starte die Gruft, dann seid ihr in derselben" % nm)
				_play("nope", -6.0)
				return
			ret_area = area
			ret_pos = player
			coop_force_seed = int(st[12])
			_set_area(tag)
			# gleiche Tiefe wie der Mitspieler
			if dungeon.mode == "cave" and int(key[3]) > 1:
				_go_floor(int(key[3]))
			elif dungeon.mode != "cave" and int(key[2]) > 1:
				dungeon.sub = int(key[2]) - 1
				_next_sub()
		if dungeon.inst_key() != str(st[11]):
			_say("Ihr seid nicht in derselben Ebene gelandet - folge %s über die Treppe" % nm)
			return
		player = tp + Vector2(12, 0)
		if dungeon.blocked(player):
			player = tp
	else:
		if not (ta in ["farm", "town", "wild"]):
			_say("%s ist gerade %s - dort kann man nicht hinreisen" % [nm, {"stall": "im Stall", "glass": "im Gewächshaus"}.get(ta, "unterwegs")])
			_play("nope", -6.0)
			return
		if area != ta:
			if area == "wild":
				wildnis.leave()
			if ta == "wild":
				_place_wild_spots()
				wildnis.enter()
			elif area != ta:
				_set_area(ta)
		player = tp + Vector2(12, 0)
		if area != "wild":
			_unstick()
	cam.position = player
	cam.reset_smoothing()
	fxe("coop_jump", player)
	_play("powerup", -8.0, 1.3)
	_say("Bei %s angekommen" % nm)


## Was andere von mir sehen: Ort, Bewegung, Aussehen, Name
func coop_state() -> Array:
	var anim := "idle"
	if act_anim != "":
		anim = act_anim
	elif moving:
		anim = "run" if running else "walk"
	var frames: int = ANIM_FRAMES.get(anim, 1)
	var f: int
	if act_anim != "":
		f = mini(int(act_t * float(ANIM_FPS[anim])), frames - 1)
	else:
		f = int(player_anim_t * float(ANIM_FPS.get(anim, 8))) % frames
	var dk := ""
	var dl := ""
	if dun:
		dk = dungeon.inst_key()
		dl = dungeon.area_name() if dungeon.mode != "cave" else dungeon.theme_name()
		if dungeon.mode != "cave":
			dl += " · %d" % dungeon.sub
	return [snappedf(player.x, 0.1), snappedf(player.y, 0.1), area, indoor, anim, f, face_left, hair, look, coop_player_name(), snappedf(jump_z(), 0.1),
			dk, dungeon.root_seed if dun else 0, coop_dun_tag if dun else "", snappedf(dungeon.lvl_t, 0.1) if dun else 0.0, dl, hp, hp_max, gear.wing, klassen.cls, hero.level]


## Uhrzeit und Tag kommen beim Gast vom Gastgeber
func coop_clock(d: int, t: float) -> void:
	if d > day:
		while day < d:
			day_time = 0.0
			_new_day()
		sleep_t = maxf(sleep_t, 1.0)
	if absf(day_time - t) > 2.0:
		day_time = t
	else:
		day_time = lerpf(day_time, t, 0.5)


func coop_set_tile(i: int, st: int, crop: String, gr: float, wat: bool) -> void:
	if i < 0 or i >= tiles.size():
		return
	if not worked.has(i):
		_mark_worked(i)
	var was: int = tiles[i]
	tiles[i] = st
	crop_type[i] = crop
	growth[i] = gr
	watered[i] = wat
	if was != st:
		var p := Vector2((i % W) * 16 + 8, int(i / W) * 16 + 8)
		_burst(p, "dust")
		fxe("hoe", p, 0.6)


func coop_add_decor(k: String, p: Vector2, v: int) -> void:
	if not DECOR_HP.has(k):
		return
	_add_decor(k, p, v, _decor_blocks(k))


## Eigener Spielstand (eigener Hof!) + die gemeinsame Welt des Gastgebers (Wildnis, Uhrzeit)
func _coop_merged() -> Dictionary:
	var merged: Dictionary = _read_save(slot_path(Coop.own_slot)).duplicate(true)
	for k in Coop.SHARED:
		if Coop.world.has(k):
			merged[k] = Coop.world[k]
	return merged


## Gast speichert nur seine eigenen Sachen - in seinen eigenen Spielstand
func _coop_save_personal(data: Dictionary) -> void:
	var path := slot_path(Coop.own_slot)
	var own := _read_save(path)
	var out: Dictionary = data.duplicate()
	for k in Coop.SHARED:
		if own.has(k):
			out[k] = own[k]
	out["saved_at"] = int(Time.get_unix_time_from_system())
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(out))


func coop_enter_guest() -> void:
	menu_open = false
	skip_title = true
	set_process(false)
	get_tree().call_deferred("reload_current_scene")


func coop_back_home() -> void:
	cur_slot = Coop.own_slot
	skip_title = true
	set_process(false)
	get_tree().call_deferred("reload_current_scene")
