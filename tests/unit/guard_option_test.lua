-- Offline test of the raised-weapon options on meet storages (tools\lua-test.ps1 -Mod dialog-greetings).
-- In-game counterpart: autotest scenario guard_option (run.ps1 -Suite dg).
local T = require("harness")

local opt = {}
local callbacks = {}
local db = { storage = {} }
local xr_meet = {
	init_meet = function(npc, ini, section, st) st.meet_section = section end,
}
local warns = function() return true end
local xr_conditions = { actor_has_weapon = warns, stealth_squad_weapon_warn = warns }
local lines = {}
local themes = { meet_wait = {}, meet_hello = {} }
local playing = {}
local starts = true
local xr_sound = { sound_table = playing }
xr_sound.set_sound_play = function(id, sound)
	if starts and playing[id] == nil then playing[id] = themes[sound] end
end
local here = { distance_to_sqr = function() return 0 end }
local npc = { position = function() return here end, name = function() return "stalker" end }
local mod = T.load_script("dlg_greet", {
	xr_conditions = xr_conditions,
	xr_sound = xr_sound,
	sound_theme = { theme = themes },
	ui_mcm = { get = function(path) return opt[string.match(path, "/(.+)$")] end },
	dlg_greet_mono = { FACTIONS = {}, configure = function() end, unload_all = function() end },
	db = db,
	xr_meet = xr_meet,
	printf = function(fmt, ...) lines[#lines + 1] = string.format(fmt, ...) end,
	RegisterScriptCallback = function(name, fn) callbacks[name] = fn end,
})
opt.stare = false
mod.on_game_start()

local ini = { section_exist = function() return true end, line_exist = function() return false end }
-- condlist "{=actor_has_weapon} threat_na, nil"
local function list()
	return { { "threat_na", { { "actor_has_weapon", 3 } } }, { "nil" } }
end
local function online(id, section)
	local st = { close_anim = list() }
	local orig = st.close_anim
	xr_meet.init_meet(nil, ini, section, st)
	db.storage[id] = { meet = st }
	return st, orig
end
local generic, generic_orig = online(1, "meet@generic_lager")
local guard, guard_orig = online(2, "meet@bar_zastava")

local function set(weapon, guard_weapon)
	opt.no_weapon_reaction, opt.no_guard_weapon_reaction = weapon, guard_weapon
	callbacks.on_option_change()
end

-- every switch state, switched live; the guard following the generic option was a bug in 1.2.2 - 1.4.2
for _, s in ipairs({ { true, false }, { true, true }, { false, true }, { false, false }, { true, false } }) do
	T.test(string.format("generic option %s, guard option %s", tostring(s[1]), tostring(s[2])), function()
		set(s[1], s[2])
		T.eq(generic.close_anim ~= generic_orig, s[1], "generic filtered")
		T.eq(guard.close_anim ~= guard_orig, s[2], "guard filtered")
	end)
end

callbacks.actor_on_first_update()   -- hooks Stealth Overhaul's conditions

-- a Skadovsk guard: known by his logic section only, his meet is the generic one
db.storage[4] = { section_logic = "logic@zat_a2_guarder_1" }
local skadovsk = { close_anim = list() }
local skadovsk_orig = skadovsk.close_anim
xr_meet.init_meet({ id = function() return 4 end }, ini, "meet@generic_lager", skadovsk)
db.storage[4].meet = skadovsk

local function who(id) return { id = function() return id end } end
for _, s in ipairs({ { true, false }, { true, true }, { false, true }, { false, false } }) do
	T.test(string.format("Stealth Overhaul condition: generic %s, guard %s", tostring(s[1]), tostring(s[2])), function()
		set(s[1], s[2])
		T.eq(xr_conditions.stealth_squad_weapon_warn(nil, who(1)), not s[1], "generic warns")
		T.eq(xr_conditions.stealth_squad_weapon_warn(nil, who(2)), not s[2], "guard warns")
		T.eq(xr_conditions.stealth_squad_weapon_warn(nil, who(4)), not s[2], "logic guard warns")
		T.eq(skadovsk.close_anim ~= skadovsk_orig, s[2], "logic guard filtered")
	end)
end

local function count(text)
	local n = 0
	for _, l in ipairs(lines) do
		if string.find(l, text, 1, true) then n = n + 1 end
	end
	return n
end

T.test("debug log: muted line once, started line only when it starts", function()
	db.actor = npc
	db.storage[3] = { object = npc }
	opt.debug, opt.mute_wait = true, true
	callbacks.on_option_change()
	for _ = 1, 3 do xr_sound.set_sound_play(3, "meet_wait") end
	T.eq(count("muted meet_wait"), 1, "muted")
	opt.mute_wait = false
	callbacks.on_option_change()
	starts = false
	xr_sound.set_sound_play(3, "meet_wait")
	T.eq(count("plays sound"), 0, "refused")
	starts = true
	for _ = 1, 3 do xr_sound.set_sound_play(3, "meet_wait") end
	T.eq(count("plays sound"), 1, "started")
end)

return T.run()
