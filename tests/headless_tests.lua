-- tests/headless_tests.lua
-- Headless unit tests for Flip30, run with LuaJIT (the same VM LÃ–VE ships):
--
--   luajit tests/headless_tests.lua
--
-- Pure-logic modules only (world, player, spawner, storage, rulemanager).
-- Anything that needs love.graphics/love.audio is exercised in-engine
-- via `love . --screenshot` instead.

package.path = "./?.lua;" .. package.path
math.randomseed(12345)

local failures = 0
local passes = 0

local function check(condition, label)
  if condition then
    passes = passes + 1
  else
    failures = failures + 1
    io.write("FAIL: " .. label .. "\n")
  end
end

local world = require("src.world")
local player = require("src.player")
local spawner = require("src.spawner")
local storage = require("src.storage")
local rulemanager = require("src.rulemanager")

-- ---------------------------------------------------------------- world
world.reset()
check(world.fall_speed == 200, "world default fall_speed")
check(world.gravity == 1 and world.fall_direction == 1 and world.speed_mul == 1, "world neutral defaults")
check(world.currentFallSpeed() == 200, "currentFallSpeed at t=0")
world.update(10)
check(math.abs(world.currentFallSpeed() - (200 + 6 * 10)) < 1e-6, "fall speed grows with elapsed")
check(world.currentSpawnInterval() <= 0.8, "spawn interval shrinks with elapsed")
world.elapsed = 1000
check(world.currentSpawnInterval() >= world.spawn_interval_min / world.speed_mul, "spawn interval respects the floor")
world.reset()
check(world.elapsed == 0 and world.currentFallSpeed() == 200, "world.reset restores defaults")

-- combo multiplier
check(world.comboMultiplier(0) == 1, "combo 0 is level 1")
check(world.comboMultiplier(3) == 1, "combo 3 is level 1")
check(world.comboMultiplier(4) == 2, "combo 4 is level 2")
check(world.comboMultiplier(8) == 3, "combo 8 is level 3")
check(world.comboMultiplier(16) == 5, "combo 16 is level 5")
check(world.comboMultiplier(100) == 5, "combo 100 caps at level 5")
check(world.comboMultiplier(-1) == 1, "combo negative is level 1")
check(world.comboMultiplier(nil) == 1, "combo nil is level 1")

-- spawn_rate_mul scales the interval
world.reset()
world.spawn_rate_mul = 2
check(world.currentSpawnInterval() <= 0.4, "HUJAN halves spawn interval")
world.reset()

-- score_mul does not break defaults
world.reset()
check(world.score_mul == 1, "score_mul defaults to 1")
world.reset()

-- ---------------------------------------------------------------- storage
check(storage.parse("123") == 123, "storage.parse integer")
check(storage.parse("  42\n") == 42, "storage.parse trims whitespace")
check(storage.parse("9.9") == 9, "storage.parse truncates floats")
local st = storage.parseStats("120 3400 55")
check(st.time == 120 and st.score == 3400 and st.food == 55, "parseStats parses three fields")
st = storage.parseStats("garbage")
check(st.time == 0 and st.score == 0 and st.food == 0, "parseStats rejects garbage")
st = storage.parseStats("12")
check(st.time == 0 and st.score == 0 and st.food == 0, "parseStats rejects short input")
st = storage.parseStats(nil)
check(st.time == 0 and st.score == 0 and st.food == 0, "parseStats rejects nil")

local top = storage.parseScores("10,50,30")
check(#top == 3 and top[1] == 50 and top[2] == 30 and top[3] == 10, "parseScores sorts descending")
top = storage.parseScores("99,88,77,66,55,44")
check(#top == 5 and top[1] == 99 and top[5] == 55, "parseScores keeps only five scores")
top = storage.parseScores("garbage")
check(#top == 0, "parseScores rejects garbage")
top = storage.parseScores(nil)
check(#top == 0, "parseScores rejects nil")
check(storage.parse("abc") == 0, "storage.parse corrupt string")

-- wrap movement: player can cross the arena edge and appear on the other side
player.reset()
player.update(0.25, false, true, 1, true)
player.x = 790
player.update(0.5, false, true, 1, true)
check(player.x >= 0 and player.x < 200, "wrap around the right edge")
player.x = 10
player.update(0.5, true, false, 1, true)
check(player.x > 600 and player.x < 800, "wrap around the left edge")
player.reset()
check(storage.parse("") == 0, "storage.parse empty string")
check(storage.parse("-7") == 0, "storage.parse negative score")
check(storage.parse(nil) == 0, "storage.parse nil")

-- ---------------------------------------------------------------- player
player.reset()
check(player.x == (800 - 40) / 2, "player reset centers x")
player.update(0.5, true, false, 1)
check(player.x == (800 - 40) / 2 - 200, "player moves left at base speed")
player.x = 0
player.update(1, true, false, 1)
check(player.x == 0, "player clamps at left wall")
player.x = 790
player.update(1, false, true, 1)
check(player.x == 760, "player clamps at right wall")
player.reset()
player.dir = -1
player.update(0.5, true, false, 1)
check(player.x == (800 - 40) / 2 + 200, "KONTROL TERBALIK-style dir flip")
player.reset()
player.always_move = true
player.update(0.5, false, false, 1)
check(player.x == (800 - 40) / 2 + 200, "TIDAK BISA BERHENTI keeps moving right")
player.reset()

-- ---------------------------------------------------------------- spawner
spawner.reset()
check(#spawner.objects == 0 and spawner.timer > 0, "spawner reset")
local spawned = false
for _ = 1, 600 do
  spawner.update(1 / 60)
  if #spawner.objects > 0 then
    spawned = true
    break
  end
end
check(spawned, "spawner spawns within 10 simulated seconds")
spawner.reset()
table.insert(spawner.objects, { kind = spawner.FOOD, x = 400, y = 700, size = 22 })
local events = spawner.update(1 / 60)
check(#events == 1 and events[1].type == "object_escaped", "off-screen food emits food_escaped")
check(#spawner.objects == 0, "off-screen food is culled")
spawner.reset()
table.insert(spawner.objects, { kind = spawner.FOOD, x = 400, y = 540, size = 22 })
local hits = spawner.collectHits({ x = 380, y = 520, w = 40, h = 40 })
check(#hits == 1 and hits[1].kind == spawner.FOOD, "collectHits detects overlap")
spawner.reset()
table.insert(spawner.objects, { kind = spawner.ENEMY, x = 10, y = 10, size = 22 })
hits = spawner.collectHits({ x = 380, y = 520, w = 40, h = 40 })
check(#hits == 0 and #spawner.objects == 1, "collectHits ignores distant objects")

-- food must stay reachable even when gold and enemy chances are maxed out
local spawn_rng = require("src.rng")
spawn_rng.set_seed(7)
world.reset()
world.gold_mul = 4
world.enemy_chance_mul = 1.8
spawner.configure({ enemy_chance = 0.55, spawn_mul = 1 })
spawner.reset()
local kind_counts = { food = 0, gold = 0, enemy = 0, pickup = 0 }
for _ = 1, 400 do
  spawner.update(0.8)
  for _, obj in ipairs(spawner.objects) do
    kind_counts[obj.kind] = (kind_counts[obj.kind] or 0) + 1
  end
  spawner.objects = {}
end
check(kind_counts.food > 0, "food still spawns at max gold and enemy chances")
check(kind_counts.gold > 0, "gold spawns at max gold chance")
world.reset()
spawner.configure(require("src.modes").get("classic"))
spawner.reset()

-- ---------------------------------------------------------- rulemanager
local function snapshot()
  return {
    fall_speed = world.fall_speed,
    fall_speed_growth = world.fall_speed_growth,
    spawn_interval = world.spawn_interval,
    spawn_interval_decay = world.spawn_interval_decay,
    spawn_interval_min = world.spawn_interval_min,
    speed_mul = world.speed_mul,
    gravity = world.gravity,
    fall_direction = world.fall_direction,
    enemy_gives_points = world.enemy_gives_points,
    enemy_points = world.enemy_points,
    enemy_escape_penalty = world.enemy_escape_penalty,
    enemy_life_damage = world.enemy_life_damage,
    swap_colors = world.swap_colors,
    darkness = world.darkness,
    spawn_rate_mul = world.spawn_rate_mul,
    score_mul = world.score_mul,
    wrap = world.wrap,
    gold_mul = world.gold_mul,
    enemy_chance_mul = world.enemy_chance_mul,
    pickup_mul = world.pickup_mul,
    freeze_timer = world.freeze_timer,
    combo_step = world.combo_step,
    score_per_sec = world.score_per_sec,
    no_penalty = world.no_penalty,
    enemy_speed_mul = world.enemy_speed_mul,
    magnet = world.magnet,
    time_bonus = world.time_bonus,
    xp_mul = world.xp_mul,
    coin_mul = world.coin_mul,
    revive = world.revive,
    dir = player.dir,
    w = player.w,
    always_move = player.always_move,
    last_dir = player.last_dir,
  }
end

local function snapshots_equal(a, b)
  for key, value in pairs(a) do
    if b[key] ~= value then
      return false, key
    end
  end
  return true
end

local bundled_rule_files = {
  "rules/reverse_controls.lua",
  "rules/gravity_off.lua",
  "rules/gravity_up.lua",
  "rules/enemy_points.lua",
  "rules/swap_colors.lua",
  "rules/dark_room.lua",
  "rules/all_fast.lua",
  "rules/no_stop.lua",
  "rules/double_spawn.lua",
  "rules/double_score.lua",
  "rules/big_player.lua",
  "rules/small_player.lua",
  "rules/gravity_turbulent.lua",
  "rules/ghost_objects.lua",
  "rules/slow_time.lua",
  "rules/wrap_player.lua",
  "rules/gold_rain.lua",
  "rules/combo_fast.lua",
  "rules/enemy_rain.lua",
  "rules/item_rain.lua",
  "rules/passive_score.lua",
  "rules/no_penalty.lua",
  "rules/freeze.lua",
  "rules/magnet.lua",
  "rules/time_bonus.lua",
  "rules/xp_double.lua",
  "rules/coin_double.lua",
  "rules/revive.lua",
  "rules/enemy_slow.lua",
  "rules/rule_lock.lua",
}

local ctx = { world = world, player = player, spawner = spawner, ui = nil, sfx = nil }

local bundled_rules = {}
for _, path in ipairs(bundled_rule_files) do
  local chunk, load_err = loadfile(path)
  check(chunk ~= nil, "loadfile " .. path .. ": " .. tostring(load_err))
  if chunk then
    local ok, rule = pcall(chunk)
    check(ok and type(rule) == "table", "rule file returns a table: " .. path)
    if ok and type(rule) == "table" then
      table.insert(bundled_rules, rule)
    end
  end
end
check(#bundled_rules == #bundled_rule_files, "all bundled rules load")

for _, rule in ipairs(bundled_rules) do
  world.reset()
  player.reset()
  -- every bundled rule must carry a non-empty hint
  check(type(rule.hint) == "string" and #rule.hint > 0, "hint present: " .. tostring(rule.name))
  local before = snapshot()
  local ok_apply, err_apply = pcall(rule.apply, ctx)
  check(ok_apply, "apply does not error: " .. tostring(rule.name) .. " (" .. tostring(err_apply) .. ")")
  local ok_revert, err_revert = pcall(rule.revert, ctx)
  check(ok_revert, "revert does not error: " .. tostring(rule.name) .. " (" .. tostring(err_revert) .. ")")
  local same, differing_key = snapshots_equal(before, snapshot())
  check(same, "apply/revert restores state for " .. rule.name .. " (differs: " .. tostring(differing_key) .. ")")
end

-- registerRule validation
check(rulemanager.registerRule(nil, "bad-1") == false, "registerRule rejects nil")
check(rulemanager.registerRule({}, "bad-2") == false, "registerRule rejects nameless rule")
check(rulemanager.registerRule({ name = "x" }, "bad-3") == false, "registerRule rejects missing apply/revert")

-- v2 modules
local rng = require("src.rng")
rng.set_seed(42)
local r1 = rng.random()
rng.set_seed(42)
local r2 = rng.random()
check(r1 == r2, "rng seed reproduces values")
check(rng.random(1, 6) >= 1 and rng.random(1, 6) <= 6, "rng range")

local modes = require("src.modes")
check(modes.count() == 7, "seven game modes")
check(modes.get("blitz").time_limit == 60, "blitz time limit")
check(modes.get("zen").enemy_chance == 0, "zen has no enemies")

local enemies = require("src.enemies")
check(enemies.get("fast").speed_mul > 1, "fast enemy speed")
check(enemies.get("armored").hp == 2, "armored enemy hp")
check(enemies.pick(0, 0, rng) == nil, "no enemy when chance is zero")

local pickups = require("src.pickups")
check(pickups.get("shield").duration > 0, "shield duration")
check(pickups.pick(0, rng) == nil, "no pickup when chance is zero")

local abilities = require("src.abilities")
local ab = abilities.new()
check(abilities.try_dash(ab) == true, "dash available")
check(abilities.try_dash(ab) == false, "dash cooldown")
abilities.update(ab, 1, true)
check(ab.focus < abilities.FOCUS_MAX, "focus drains")

local settings = require("src.settings")
local st2 = settings.parse("music_volume=0.5\nshake=0.25")
check(st2.music_volume == 0.5 and st2.shake == 0.25, "settings parse")
check(settings.parse(nil).music_volume == 0.18, "settings default")

local progression = require("src.progression")
local profile = progression.new()
progression.add_xp(profile, 150)
check(profile.level == 2, "level up")
check(progression.xp_for_level(2) == 150, "xp curve")

local achievements = require("src.achievements")
check(#achievements.list == 20, "twenty achievements")
local summary = {
  runs = 1,
  best = 100,
  combo = 4,
  time = 60,
  gold = 0,
  rules_seen = 0,
  mods = 0,
  modes = {},
  bosses = 0,
  shields = 0,
  dashes = 0,
  purchases = 0,
}
local unlocked = achievements.check_all(profile, summary)
check(#unlocked >= 3, "achievements unlock")

local shop = require("src.shop")
check(shop.get("heal").cost == 20, "shop item cost")

local replay = require("src.replay")
local rec = replay.new()
replay.begin(rec, 99, "classic")
replay.record(rec, 3, 123)
check(rec.frames[1] == 3 and rec.seed == 99, "replay records")
check(rec.positions[1] == 123, "replay records positions")
replay.begin(rec, 99, "classic")
check(rec.ghost_positions and rec.ghost_positions[1] == 123, "same seed keeps ghost")
replay.begin(rec, 100, "classic")
check(rec.ghost_positions == nil, "new seed clears ghost")

local boss_mod = require("src.boss")
local bs = boss_mod.new()
boss_mod.update(bs, 121)
check(bs.active and bs.hp == 10, "boss activates")
for _ = 1, 10 do
  boss_mod.hit(bs)
end
check(not bs.active, "boss defeated")

local codex = require("src.codex")
local entries = codex.build({ rules = bundled_rules })
check(#entries == #bundled_rules, "codex lists all rules")

check(settings.parse("bad=1").music_volume == 0.18, "settings ignores unknown keys")
check(progression.parse(nil).level == 1, "profile parse nil")

local campaign = require("src.campaign")
check(campaign.count() == 8, "eight campaign chapters")
check(campaign.complete(campaign.get(1), 100, 0, 0), "chapter 1 complete")
check(not campaign.complete(campaign.get(1), 99, 0, 0), "chapter 1 needs score")

local bosspatterns = require("src.bosspatterns")
check(bosspatterns.count() == 5, "five boss patterns")
check(bosspatterns.get(5).hp == 30, "final boss hp")

local multiplayer = require("src.multiplayer")
local mp = multiplayer.new()
multiplayer.begin(mp, "coop")
mp.p1.score, mp.p2.score = 10, 20
check(multiplayer.winner(mp) == 2, "versus winner")

local cosmetics = require("src.cosmetics")
check(#cosmetics.list == 8, "eight skins")
check(not cosmetics.unlocked(3, 8), "skin locked")

local hazards = require("src.hazards")
local hz = hazards.new_state()
hazards.update(hz, 1, 200)
check(hz.laser > 0, "laser activates after 30s")

local crafting = require("src.crafting")
local custom = crafting.compile("always", "double")
check(custom and custom.name == "BUATAN", "craft rule")

local conditional = crafting.compile("low_life", "double")
local fake_world = require("src.world")
local fake_ctx = { world = fake_world, game = { lives = 3, combo = 0 } }
fake_world.reset()
conditional.apply(fake_ctx)
check(fake_world.score_mul == 1, "craft condition idle at full lives")
fake_ctx.game.lives = 1
conditional.update(fake_ctx, 0)
check(fake_world.score_mul == 2, "craft condition applies at low lives")
fake_ctx.game.lives = 3
conditional.update(fake_ctx, 0)
check(fake_world.score_mul == 1, "craft condition reverts at full lives")
conditional.revert(fake_ctx)
check(crafting.compile("always", "nope") == nil, "craft rejects bad effect")
check(crafting.compile("nope", "double") == nil, "craft rejects bad condition")

local seen_profile = progression.new()
seen_profile.seen_rules["SEMUA 2X CEPAT"] = true
seen_profile.seen_rules["HANTU"] = true
local seen_text = progression.serialize(seen_profile)
local seen_round = progression.parse(seen_text)
check(seen_round.seen_rules["SEMUA 2X CEPAT"] == true, "seen rules roundtrip")
check(seen_round.seen_rules["HANTU"] == true, "seen rules second entry")

local leaderboard = require("src.leaderboard")
local board = leaderboard.parse("01/01/2026\n100\n50")
check(board.scores[1] == 100 and board.scores[2] == 50, "leaderboard parse")

local tournament = require("src.tournament")
local tr = tournament.new()
tournament.begin(tr, { "A", "B", "C", "D", "E", "F", "G", "H" })
local a, b = tournament.pair(tr)
check(a.name == "A" and b.name == "H", "tournament pair")

local design = require("src.design")
check(design.grade(1000, 120, 20) == "S", "grade S")
check(design.grade(0, 0, 0) == "D", "grade D")
check(design.ease_out(0.5) > 0.5, "ease out")

local anim = require("src.anim")
anim.clear()
local obj = { value = 0 }
anim.to(obj, "value", 10, 1, design.ease_out)
anim.update(0.5)
check(obj.value > 0 and obj.value < 10, "anim tween")
anim.update(0.5)
check(obj.value == 10 and anim.count() == 0, "anim done")

local transition = require("src.transition")
transition.start(nil, 0.2)
transition.update(0.1)
check(transition.active and transition.phase == "out", "transition out")
transition.update(0.1)
check(transition.phase == "in", "transition in")

local toast = require("src.toast")
toast.clear()
toast.push("test")
toast.update(0.1)
check(#toast.items == 1, "toast push")

local recap = require("src.recap")
local rp = recap.new()
recap.begin(rp)
recap.sample(rp, 10, 1)
local graded = recap.finish(rp, 500, 60, 8, { A = true })
check(graded.grade == "S" or graded.grade == "A", "recap grade")

local theme_editor = require("src.theme_editor")
local accent, preset = theme_editor.current()
check(accent and preset, "theme current")

local modmanager = require("src.modmanager_v2")
local mods = modmanager.scan(nil, { { rule = { name = "A", tags = { "speed" } } } })
check(#mods == 1 and mods[1].enabled, "mod manager scan")
check(modmanager.toggle(mods, 1).enabled == false, "mod toggle")
local tag = modmanager.conflict({
  { name = "A", tags = { "speed" }, enabled = true },
  { name = "B", tags = { "speed" }, enabled = true },
})
check(tag == "speed", "mod conflict")

local sharecard = require("src.sharecard")
local card = sharecard.build({ mode = "CLASSIC", score = 100, grade = "A", time = 60, combo = 4, seed = 42 })
check(card.grade == "A" and card.combo == "x2", "share card")
check(sharecard.text(card):find("SKOR 100") ~= nil, "share text")

local commandpalette = require("src.commandpalette")
local action, index = commandpalette.find("settings")
check(index and action.name == "PENGATURAN", "palette find")

local mixer = require("src.mixer")
local mix = { music_volume = 0.2 }
mixer.ensure(mix)
check(mix.bass_gain == 1 and mix.mid_gain == 1, "mixer defaults")
mixer.adjust(mix, 1, 0.2)
check(mix.bass_gain > 1, "mixer adjust")
check(mixer.music_volume(mix) > 0.2, "mixer volume")

local inputmap = require("src.inputmap")
local keymap = inputmap.new()
check(keymap.left == "a", "default key")
inputmap.bind(keymap, "left", "j")
check(inputmap.matches(keymap, "left", "j"), "remap key")

local gamepad = require("src.gamepad")
check(type(gamepad.connected()) == "number", "gamepad count")

local touch = require("src.touch")
check(touch.read(100, 500).left == true, "touch left")
check(touch.read(700, 500).right == true, "touch right")

local saveutil = require("src.saveutil")
check(#saveutil.list_files() >= 10, "save file list")

local ser = inputmap.serialize(keymap)
local restored = inputmap.parse(ser)
check(restored.left == "j" and restored.right == "d", "inputmap roundtrip")
check(inputmap.parse(nil).left == "a", "inputmap parse nil")
check(inputmap.parse("left=q\nbogus=x").left == "q", "inputmap parse partial")

local parsed_profile = progression.parse("campaign_progress=4\nskin=3\naccent=2\npreset=2")
check(
  parsed_profile.campaign_progress == 4
    and parsed_profile.skin == 3
    and parsed_profile.accent == 2
    and parsed_profile.preset == 2,
  "profile polish fields parse"
)
local saved_profile = progression.serialize(parsed_profile)
check(saved_profile:find("campaign_progress=4") ~= nil, "profile polish fields serialize")

-- swap cycle: reset state and flip 40 times, must never crash or stick
rulemanager.rules = {}
for _, rule in ipairs(bundled_rules) do
  rulemanager.registerRule(rule, "bundled")
end
rulemanager.active = {}
rulemanager.last_name = nil
rulemanager.max_active = 1
rulemanager.timer = 30

for i = 1, 40 do
  rulemanager.swap(ctx)
  check(rulemanager.timer == rulemanager.rule_duration, "swap resets timer (iteration " .. i .. ")")
  check(#rulemanager.active <= 1, "max_active respected (iteration " .. i .. ")")
  if #rulemanager.active == 1 and i > 1 then
    -- gravity rules share a tag; only one can be active at a time anyway
    check(rulemanager.active[1].name == rulemanager.last_name, "active rule tracked")
  end
end

-- tag conflict: two gravity rules must never be active together
rulemanager.rules = {}
for _, rule in ipairs(bundled_rules) do
  if rule.name == "GRAVITASI MATI" or rule.name == "GRAVITASI NAIK" then
    rulemanager.registerRule(rule, "bundled")
  end
end
rulemanager.active = {}
rulemanager.last_name = nil
rulemanager.max_active = 2
rulemanager.swap(ctx)
check(#rulemanager.active == 1, "tag conflict prevents two gravity rules active at once")

-- two-minute escalation: two tag-disjoint rules activate together
rulemanager.rules = {}
for _, rule in ipairs(bundled_rules) do
  rulemanager.registerRule(rule, "bundled")
end
rulemanager.active = {}
rulemanager.last_name = nil
rulemanager.max_active = 2
rulemanager.swap(ctx)
check(#rulemanager.active == 2, "two-minute escalation picks two rules")
if #rulemanager.active == 2 then
  local a, b = rulemanager.active[1], rulemanager.active[2]
  local clash = false
  for _, t in ipairs(a.tags or {}) do
    for _, u in ipairs(b.tags or {}) do
      if t == u then
        clash = true
      end
    end
  end
  check(not clash, "two-minute escalation never picks two same-tag rules")
end
-- a gravity pair can never be chosen even at max_active = 2
rulemanager.rules = {}
for _, rule in ipairs(bundled_rules) do
  if rule.name == "GRAVITASI MATI" or rule.name == "GRAVITASI NAIK" then
    rulemanager.registerRule(rule, "bundled")
  end
end
rulemanager.active = {}
rulemanager.last_name = nil
rulemanager.max_active = 2
rulemanager.swap(ctx)
check(#rulemanager.active == 1, "max_active=2 still blocks the gravity pair")
-- restore full state for the next scenario
rulemanager.rules = {}
for _, rule in ipairs(bundled_rules) do
  rulemanager.registerRule(rule, "bundled")
end
rulemanager.active = {}
rulemanager.last_name = nil
rulemanager.max_active = 1
rulemanager.swap(ctx)
check(#rulemanager.active == 1, "max_active=1 restores single rule")

-- resetToDefaults restores player and world after rules were applied
rulemanager.max_active = 1
rulemanager.swap(ctx) -- applies GRAVITASI MATI or NAIK
rulemanager.resetToDefaults(ctx)
check(world.gravity == 1 and world.fall_direction == 1, "resetToDefaults clears gravity rules")
check(player.dir == 1 and not player.always_move, "resetToDefaults restores player")
check(#rulemanager.active == 0 and rulemanager.last_name == nil, "resetToDefaults clears rule state")

-- ---------------------------------------------------------------- summary
io.write(string.format("\n%d passed, %d failed\n", passes, failures))
os.exit(failures == 0 and 0 or 1)
