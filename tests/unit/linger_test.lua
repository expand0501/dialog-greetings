-- Offline test of LINGER_THEMES: Zhorik speaks only when the player stays (tools\lua-test.ps1 -Mod dialog-greetings).
local T = require("harness")

local LINE = "bar_guard_prohodi"
local opt, callbacks, played, event = { stare = false }, {}, {}, nil
local db = { storage = {} }
local dist_sqr, sees, relation, combat
local pos = { distance_to_sqr = function() return dist_sqr end }
local function object(id)
	return {
		id = function() return id end, name = function() return "npc" end,
		position = function() return pos end, alive = function() return true end,
		see = function() return sees end, relation = function() return relation end,
	}
end
local xr_meet = { init_meet = function(npc, ini, section, st)
	st.meet_section, st.close_snd_hello = section, { { LINE } }
end }
local xr_sound = { sound_table = {}, set_sound_play = function(id, sound) played[#played + 1] = sound end }
local mod = T.load_script("dlg_greet", {
	xr_conditions = {}, xr_sound = xr_sound, sound_theme = { theme = {} },
	ui_mcm = { get = function(path) return opt[string.match(path, "/(.+)$")] end },
	dlg_greet_mono = { FACTIONS = {}, configure = function() end, unload_all = function() end },
	db = db, xr_meet = xr_meet, printf = function() end,
	game_object = { enemy = 2 }, state_mgr = { is_npc_in_combat = function() return combat end },
	CreateTimeEvent = function(_, _, sec, f, ...)
		if not event then event = { sec = sec, f = f, args = { ... } } end
	end,
	RegisterScriptCallback = function(name, fn) callbacks[name] = fn end,
})
mod.on_game_start()

local ini = { section_exist = function() return true end, line_exist = function() return true end }
local function approach()
	played, event = {}, nil
	dist_sqr, sees, relation, combat = 4, true, 0, false
	db.actor = object(0)
	local npc, st = object(7), {}
	db.storage[7] = { object = npc, meet = st }
	xr_meet.init_meet(npc, ini, "meet@bar_guard_2", st)
	xr_sound.set_sound_play(7, LINE)
end
local function fire() return event.f(unpack(event.args)) end

local function case(name, change, count)
	T.test(name, function()
		approach()
		T.eq(#played, 0, "silent on approach")
		T.eq(event and event.sec, 6, "delay")
		change()
		T.eq(fire(), true, "event is done")
		T.eq(#played, count, "lines")
	end)
end
case("stays: one line", function() end, 1)
case("walked on: silent", function() dist_sqr = 26 end, 0)
case("out of sight: silent", function() sees = false end, 0)
case("enemy: silent", function() relation = 2 end, 0)
case("fight: silent", function() combat = true end, 0)
case("npc offline: silent", function() db.storage[7] = nil end, 0)
case("no actor: silent", function() db.actor = nil end, 0)

T.test("mute_hello off: vanilla, at once, no event", function()
	opt.mute_hello = false
	callbacks.on_option_change()
	approach()
	T.eq(#played, 1, "line")
	T.eq(event, nil, "event")
end)

return T.run()
