-- Runs hair_growth.luau against a small fake of the game. luau tests/run.luau
local HGmod = require("../scripts/hair_growth")
local HG = HGmod :: any
local LUCIA, JASON, LOOKS, HAIR = 0xD058819F, 0x072B3FF4, 0x3DB5F65A, 0x864B03AE
local BASE = "44E21C90"
local S7, S8 = 0x5063C02A, 0x59A05B59 -- the first in the lists
local G: any = {}
local function p(form, item) return "0x" .. form .. string.format("%08X", item) end
local CLOTHES, COLOR = 0x11112222, 0x33334444
local CLASSIC, BEACHY, BUZZ, BOB, BUN, CORN, PONY = 0xE5B081A3, 0x935C3E48, 0x1D013211, 0xDEEA2F5C, 0xBF6FF707, 0xE8CB50F5, 0xA6BEB8F3

local function reset(hair, payload)
	G = { t = 0, day = 100.0, who = LUCIA, mission = false, cam = true, money = 1000, gen = (G.gen or 0) + 1, blob = payload,
		lists = {}, next = 1, storage = G.storage or { days = 7, pubic_days = 7, pace = 2 }, logs = {}, loaded = {}, bad = {}, wipe = false,
		ped = { [LUCIA] = { p(BASE, CLOTHES), p(BASE, hair), p(BASE, COLOR), p(BASE, 0x1058A252) }, [JASON] = { p(BASE, CLOTHES), p(BASE, 0x4C4ECAE2) } } }
	G.lists[900] = table.clone(G.ped[LUCIA]); G.lists[901] = table.clone(G.ped[JASON])
end
local function find(l, item) for i, x in l do if tonumber(string.sub(x, -8), 16) == item then return i end end return nil end
local N: any = {
	["VISE::_ADD_CASH"] = function(_, d) assert(d == 0); return G.money end,
	["VISE::_GET_BANK_BALANCE"] = function() return 5 end,
	["PLAYER::PLAYER_PED_ID"] = function() return "ped" end,
	["PLAYER::_GET_PLAYER_CHARACTER_HASH"] = function() return G.who end,
	["VISE::_IS_MISSION_ACTIVE"] = function() return G.mission end,
	["STREAMING::IS_PLAYER_SWITCH_IN_PROGRESS"] = function() return false end,
	["CAMERA::IS_SCREEN_FADED_OUT"] = function() return false end,
	["CAMERA::IS_GAMEPLAY_CAM_RENDERING"] = function() return G.cam end,
	["ENTITY::IS_ENTITY_DEAD"] = function() return false end,
	["PED::IS_PED_IN_ANY_VEHICLE"] = function() return false end,
	["CLOCK::GET_CLOCK_YEAR"] = function() return 2026 end, ["CLOCK::GET_CLOCK_MONTH"] = function() return G.month or 0 end,
	["CLOCK::GET_CLOCK_DAY_OF_MONTH"] = function() return nil end,
	["MISC::_REQUEST_OUTFIT_COLLECTION"] = function() G.next += 1; G.lists[G.next] = {}; return G.next end,
	["MISC::_RELEASE_OUTFIT_COLLECTION"] = function(l) assert(l < 900 and G.lists[l], "released twice or not ours"); G.lists[l] = nil end,
	["MISC::_COPY_PED_OUTFIT_TO_COLLECTION"] = function(_, l) G.lists[l] = table.clone(G.ped[G.who]); return true end,
	["VISE::_GET_OUTFIT_COLLECTION_ITEM"] = function(l, i) return G.lists[l][i + 1] or "0x0000000000000000" end,
	["MISC::_GET_KIT_CATEGORY"] = function(i) return if i == CLOTHES then 1 elseif i == COLOR then 2 elseif i == 0x0BADC010 or i == 0x0BADC020 then 0x83BC550A else HAIR end,
	["PERSCHAR::_GET_HANDLE_OF_PERSCHAR_OUTFIT"] = function(w, s) assert(s == LOOKS); return if w == LUCIA then 900 else 901 end,
	["MISC::_REMOVE_OUTFIT_COLLECTION_ITEM"] = function(l, i) local k = find(G.lists[l], i); if k then table.remove(G.lists[l], k) end; return k ~= nil end,
	["MISC::_INSERT_OUTFIT_COLLECTION_ITEM"] = function(l, x) if G.bad[string.sub(x, -8)] then return false end; table.insert(G.lists[l], x); return true end,
	["VISE::_LOAD_OUTFIT_COLLECTION"] = function() return true end,
	["MISC::_GET_APPEARANCE_OF_OUTFIT_COLLECTION"] = function(l) return "look" .. l end,
	["MISC::_HAS_OUTFIT_REQUEST_LOADED"] = function() return not G.slow end,
	["INVENTORY::_APPLY_INVENTORY_ITEM_TO_PED"] = function(_, look) if not G.wipe then G.ped[G.who] = table.clone(G.lists[tonumber(string.sub(look, 5))]) end; G.applied = (G.applied or 0) + 1; return true end,
}
local function split() -- day of the year to a date in 2026
	local m, d = 0, math.floor(G.day)
	for i, n in { 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 } do if d < n then m = i - 1; break end; d -= n end
	return m, d + 1
end
N["CLOCK::GET_CLOCK_MONTH"] = function() return (split()) end
N["CLOCK::GET_CLOCK_DAY_OF_MONTH"] = function() local _, d = split(); return d end
N["CLOCK::GET_CLOCK_HOURS"] = function() return math.floor(G.day % 1 * 24) end
N["CLOCK::GET_CLOCK_MINUTES"] = function() return math.floor(G.day % 1 * 1440 + 1e-6) % 60 end
HG.hooks = {
	native = function(name, _, ...) local f = N[name]; assert(f, "no " .. name); return f(...) end,
	save_get = function() return G.gen, G.blob, G.why end, save_set = function(_, g, x) assert(g == G.gen); G.saved = x end,
	get = function(k) return G.storage[k] end, set = function(k, v) G.storage[k] = v end,
	log = function(x) table.insert(G.logs, x) end, random = function(_) return 1 end,
}
local function run(s) for _ = 1, s * 4 do HG.tick(0.25) end end
local function hair() for _, x in G.ped[G.who] do local i = tonumber(string.sub(x, -8), 16); if i ~= CLOTHES and i ~= COLOR and i ~= 0x0BADC010 and i ~= 0x0BADC020 and i ~= 0x1058A252 and i ~= 0x391C3F74 then return i, string.sub(x, 3, 10) end end return 0 end
local function put(item, looks, form) local l = G.ped[G.who]; local h = hair(); l[find(l, h)] = p(form or BASE, item)
	if looks then local k = G.lists[if G.who == LUCIA then 900 else 901]; for i, x in k do if tonumber(string.sub(x, -8), 16) == h then k[i] = p(BASE, item) end end end end
local function st() return HG.states()[if G.who == LUCIA then "lucia" else "jason"] end
local function eq(a, b, what) if a ~= b then for _, l in G.logs do print("   ", l) end; error(what .. ": " .. tostring(a) .. " is not " .. tostring(b), 2) end end
local function test(name, f) f(); print("ok  " .. name) end

test("clock days", function()
	eq(HG.day_number(1970, 0, 1), 719468, "epoch"); eq(HG.day_number(2024, 2, 1) - HG.day_number(2024, 1, 28), 2, "leap")
	eq(HG.day_number(2027, 0, 1) - HG.day_number(2026, 11, 31), 1, "new year")
end)
test("first look takes the worn style, nothing changes", function()
	reset(CLASSIC); run(40); eq(st().len, 8, "length"); eq(st().kind, "S", "type"); eq(st().pubic, 2, "pubic"); eq(G.applied, nil, "applied")
	eq(G.storage.pubic_lucia, 2, "stage for the body mod"); eq(G.storage.pubic_jason, nil, "Jason unknown")
end)
test("grows after 7 days, keeps colour and clothes, writes the stored looks", function()
	reset(BOB); run(40); eq(st().len, 6, "length"); G.day += 6.9; run(20); eq(hair(), BOB, "too early"); G.day += 0.2; run(20)
	eq(st().len, 7, "length"); eq(hair(), S7, "straight lob"); assert(find(G.ped[LUCIA], COLOR) and find(G.ped[LUCIA], CLOTHES))
	assert(find(G.lists[900], S7) and not find(G.lists[900], BOB)); eq(st().was, 0, "done"); eq(G.applied, 1, "once")
	eq(st().pubic, 3, "pubic grew")
end)
test("a save brings its hair back; an older one the older hair", function()
	local saved = G.saved; reset(BOB, saved); run(40); eq(st().len, 7, "length"); eq(st().hair, S7, "style")
end)
test("something put the old style on without storing it: ours comes back", function()
	reset(BOB); run(40); G.day += 7; run(20); put(BOB, false); run(20); eq(hair(), S7, "back"); eq(st().len, 7, "length")
end)
test("gives up after three tries", function()
	reset(BOB); run(40); G.wipe = true; G.day += 7; run(120); eq(G.applied, 3, "tries"); eq(st().len, 7, "length kept")
end)
test("barber (paid): shorter cuts", function()
	reset(CLASSIC); run(40); G.cam = false; run(5); put(BOB, true); G.money -= 80; run(5); eq(st().len, 8, "not while in the shop"); G.cam = true; run(20)
	eq(st().len, 6, "cut"); eq(hair(), BOB, "stays"); eq(G.applied, nil, "not touched")
end)
test("mirror (free): style changes, length stays, next step replaces it", function()
	reset(S7); run(40); G.cam = false; run(5); put(BOB, true); run(5); G.cam = true; run(20); eq(st().len, 7, "length"); eq(st().hair, BOB, "style")
	G.day += 7; run(20); eq(st().len, 8, "length"); eq(hair(), S8, "random loose style")
end)
test("bun keeps the length, is replaced at the next step by a loose style", function()
	reset(S7); run(40); put(0x75E3010B, true); run(20); eq(st().len, 7, "length"); G.day += 7; run(20); eq(hair(), S8, "loose")
end)
test("restyle to wavy grows wavy; buzz cut goes back to the natural type", function()
	reset(CLASSIC); run(40); G.money -= 10; put(BEACHY, true); run(20); eq(st().kind, "W", "wavy")
	G.money -= 10; put(BUZZ, true); run(20); eq(st().len, 2, "buzz"); eq(st().kind, "S", "natural"); G.day += 7; run(20); eq(st().len, 3, "3"); eq(hair(), 0x1435EDB4, "pixie")
	G.storage.natural_lucia = "C"; reset(CLASSIC); run(40); G.money -= 1; put(BUZZ, true); run(20); eq(st().kind, "C", "curly"); G.storage.natural_lucia = nil
end)
test("gap keeps the style, then goes on; the end stays the end", function()
	reset(0xDB36E947); run(40); eq(st().kind, "C", "curly"); G.day += 7; run(20); eq(hair(), 0xDB36E947, "gap at 4"); eq(st().len, 4, "4"); G.day += 7; run(20); eq(hair(), 0x9AB945D0, "5")
	G.day += 60; run(20); eq(st().len, 9, "9"); eq(hair(), 0x990817B3, "voluminous"); G.day += 60; run(20); eq(hair(), 0x990817B3, "end")
	reset(CLASSIC); run(40); G.day += 60; run(20); eq(st().len, 9, "9"); eq(hair(), CLASSIC, "none at 9 for straight")
end)
test("a style with a headband brings it and takes it along", function()
	reset(S7); run(40); HG.hooks.random = function() return 2 end; G.day += 7; run(20); eq(hair(), 0x140A2F46, "lob"); assert(find(G.ped[LUCIA], 0x391C3F74), "headband on")
	HG.hooks.random = function() return 1 end; HG.chosen({ who = LUCIA, name = "Lucia", key = "lucia", table = 1 }, st(), CLASSIC, 0, "mirror"); G.lists[900] = table.clone(G.ped[LUCIA]); G.lists[900][find(G.lists[900], 0x140A2F46)] = p(BASE, CLASSIC)
	run(20); eq(hair(), CLASSIC, "classic"); eq(find(G.ped[LUCIA], 0x391C3F74), nil, "headband off")
end)
test("not in a mission, not under a mask, not in a shop", function()
	reset(BOB); run(40); G.mission = true; G.day += 7; run(20); eq(hair(), BOB, "mission"); G.mission = false; run(25); eq(hair(), BOB, "30 s after"); run(30); eq(hair(), S7, "then")
	reset(BOB); run(40); put(BOB, false, "5981C47E"); G.day += 7; run(20); eq(hair(), BOB, "mask"); local s = G.saved; reset(BOB, s); run(40); eq(hair(), S7, "off, after a load too")
end)
test("tied up hair is still the same style", function()
	reset(BOB); run(40); put(BOB, false, "C9DA2588"); run(20); eq(st().len, 6, "len"); G.day += 7; run(20); local h, f = hair(); eq(h, S7, "grew"); eq(f, BASE, "loose")
end)
test("clothes changed while loading: tried again, not taken off", function()
	reset(BOB); run(40); G.slow = true; G.day += 7; run(10); assert(G.applied == nil); table.insert(G.ped[LUCIA], p(BASE, CLOTHES)); G.slow = false; run(20)
	eq(hair(), S7, "on"); local n = 0; for _, x in G.ped[LUCIA] do if x == p(BASE, CLOTHES) then n += 1 end end; eq(n, 2, "clothes")
end)
test("RaceMenu: taken over once it is closed", function()
	reset(BOB); run(40); HG.on_menu({ t = "open\t1", i = 1 }); put(CLASSIC, false); run(20); eq(st().len, 6, "open"); HG.on_menu({ t = "open\t0", i = 1 }); run(20); eq(st().len, 8, "closed"); eq(hair(), CLASSIC, "kept")
end)
test("Jason grows too while Lucia is played", function()
	reset(BOB); run(40); G.who = JASON; run(20); eq(st().len, 5, "5"); eq(st().kind, "W", "wavy"); G.who = LUCIA; run(10); G.day += 7; run(20); G.who = JASON; run(30); eq(st().len, 6, "6"); eq(hair(), 0xD6B0B4D1, "wavy 6")
end)
test("switched off", function()
	G.storage.on = false; G.storage.pubic_on = false; reset(BOB); run(40); G.day += 30; run(20); eq(hair(), BOB, "off"); eq(G.storage.pubic_lucia, nil, "no stage"); G.storage.on = nil; G.storage.pubic_on = nil
end)
test("clock set back changes nothing; a refused style leaves her hair", function()
	reset(BOB); run(40); G.day -= 20; run(20); eq(st().len, 6, "6"); G.day += 7; run(20); eq(st().len, 7, "7")
	reset(BOB); run(40); G.bad[string.format("%08X", S7)] = true; G.day += 7; run(60); eq(hair(), BOB, "kept"); assert(find(G.lists[900], BOB))
end)
test("unreadable save data", function()
	for _, x in { "", "1", "1|x|lucia", "2|5|lucia,3", "1|5|lucia,3,0,S,zz,0,0,0", "1|-1|lucia,3,0,Q,1,0,0,0" } do local s = HG.decode(x); eq(next(s), nil, x) end
	local s, at = HG.decode("1|5.5|lucia,99,-3,W,E5B081A3,00000000,9,1"); eq(s.lucia.len, 9, "len"); eq(s.lucia.pubic, 3, "pubic"); eq(at, 5.5, "clock")
end)
test("every type has a way up for both", function()
	for t, long in { 9, 8 } do for _, k in { "S", "W", "C" } do local n = 0; for len = 1, long do n += #HG.cell({ table = t }, k, len) end; assert(n > 3); print("   ", t, k, n) end end
end)
-- A small stand-in for RaceMenu's library: keeps the rows, and plays the player.
local function menu()
	local M: any = { rows = {}, pages = {}, on_ = {}, sets = 0, said = {} }
	function M.page(about)
		local page: any = { about = about, n = 0 }
		M.pages[about.page] = page
		function page:group(name) self.heading = name end
		for _, kind in { "slider", "switch", "list", "bar", "text", "link", "hair", "button" } do
			page[kind] = function(self, id, a, f)
				assert(not M.rows[id], "twice: " .. id); self.n += 1; assert(#a.name <= 60 and #(a.hint or "") <= 200, "too long: " .. id)
				local row: any = { value = a.value, options = a.options, off = a.off, only = a.only, to = a.to, page = self, base = a.base, f = f, group = self.heading }
				function row:set(v, text) self.value = v; self.text = text; M.sets += 1 end
				function row:update(c) for k, v in c do self[k] = v end end
				M.rows[id] = row; return row
			end
		end
		function page:show() self.shown = true end
		return page
	end
	function M.say(text) table.insert(M.said, text) end
	function M.on(what, f) M.on_[what] = f end
	function M.open() HG.on_opened(true); M.on_.opened({}) end
	function M.close() HG.on_opened(false); M.on_.closed({}) end
	function M.put(id, v, how) local row = M.rows[id]; assert(row and not row.off, id); local old = row.value; row.value = v; row.f(v, { how = how or "change", old = old }) end
	return M
end
local M = menu(); HG.add_pages(M)
local function clean() for _, k in { "days", "natural_lucia", "sort", "pubic_days", "on" } do G.storage[k] = nil end G.storage.days, G.storage.pubic_days = 7, 7 end
test("settings page: both pages, shows what is so", function()
	reset(BOB); assert(M.pages.lucia.shown and M.pages.jason.shown); assert(M.pages.lucia.n <= 300 and M.pages.jason.n <= 300); print("   ", M.pages.lucia.n, M.pages.jason.n, "rows")
	eq(M.rows.pubic_lucia.off, true, "nothing to trim yet"); run(40); eq(M.rows.length_lucia.value, 6, "length"); eq(M.rows.length_lucia.text, "6 of 9", "text"); eq(M.rows.kind_lucia.value, "Straight", "type")
	eq(M.rows.next_lucia.value, "In 7.0 game days", "next"); eq(#M.rows.pubic_lucia.options, 3, "stages up to now"); eq(M.rows.pubic_lucia.value, 3, "natural"); eq(M.rows.length_jason.text, "Not known yet", "Jason")
	local n = M.sets; run(20); eq(M.sets, n, "nothing sent when nothing changed"); G.day += 6.5; run(5); eq(M.rows.next_lucia.value, "In 12 game hours", "hours")
end)
test("settings page: speed and switch count for both and are kept", function()
	reset(BOB); run(40); M.open(); M.put("days_lucia", 2); eq(M.rows.days_jason.value, 2, "the other page"); eq(G.storage.days, 7, "not for every frame"); M.close(); eq(G.storage.days, 2, "kept")
	G.day += 2; run(20); eq(st().len, 7, "grew"); eq(hair(), S7, "on"); reset(BOB); run(40); eq(M.rows.days_lucia.value, 2, "after a load")
	M.open(); M.put("on_jason", false); M.close(); G.day += 9; run(20); eq(st().len, 6, "off"); eq(M.rows.next_lucia.value, "Growing is off", "said"); clean()
end)
test("settings page: natural type", function()
	reset(BOB); run(40); M.open(); M.put("natural_lucia", 2); M.put("natural_lucia", 3); eq(st().kind, "C", "follows"); eq(M.rows.kind_lucia.value, "Curly", "said"); M.put("natural_lucia", 1, "discard"); eq(st().kind, "S", "back")
	M.put("natural_lucia", 3); M.close(); eq(G.storage.natural_lucia, "C", "kept"); G.day += 21; run(20); eq(hair(), 0x990817B3, "curly 9")
	clean(); reset(BEACHY); run(40); eq(st().kind, "W", "wavy"); M.open(); M.put("natural_lucia", 2); M.put("natural_lucia", 3); eq(st().kind, "W", "styled hair stays wavy"); M.close(); clean()
	reset(BUZZ); run(40); M.open(); M.put("natural_lucia", 3); M.close(); eq(st().kind, "C", "buzz cut follows"); clean()
end)
local L = { who = LUCIA, name = "Lucia", key = "lucia", table = 1 }
local function k(h, e) return string.format("%08X%08X", h, e or 0) end
local NPC = 0x12345678
test("own lists: add, take out, kept, back to the standard", function()
	clean(); HG.reload(); local n = #HG.keys(L, "S", 7); HG.edit(L, "S", 7, k(S7), false); HG.edit(L, "S", 7, k(NPC), true, { name = "NPC Hair 5", key = "12345678:44E21C90", form = 0x44E21C90 }); eq(#HG.keys(L, "S", 7), n, "one out, one in")
	reset(BOB); run(80); eq(G.storage.styles.lucia.S7[n], k(NPC), "kept"); eq(G.storage.extra_styles[k(NPC)].name, "NPC Hair 5", "name"); eq(G.storage.styles.lucia.S6, nil, "untouched lists stay out")
	HG.hooks.random = function(m) return m end; G.day += 7; run(20); HG.hooks.random = function() return 1 end; eq(hair(), NPC, "grows into hair of others"); eq(st().len, 7, "7"); run(20); eq(hair(), NPC, "stays")
	reset(NPC); run(40); eq(st().len, 7, "worn at the start: its length is known"); eq(st().kind, "S", "type")
	HG.edit(L, "S", 7, k(NPC), false); HG.edit(L, "S", 7, k(S7), true); eq(HG.keys(L, "S", 7)[1] ~= nil, true); run(80); eq(G.storage.styles.lucia.S7, nil, "same as the standard again")
end)
test("own lists: at two lengths the nearest counts; an updo can be grown into; an empty list is a gap", function()
	reset(BOB); run(40); HG.edit(L, "S", 8, k(BOB), true); st().len = 8; HG.chosen(L, st(), BOB, 0, "barber"); eq(st().len, 8, "nearest"); HG.edit(L, "S", 8, k(BOB), false)
	for _, key in table.clone(HG.keys(L, "S", 7)) do HG.edit(L, "S", 7, key, false) end; eq(#HG.keys(L, "S", 7), 0, "empty"); reset(BOB); run(80); G.day += 7; run(20); eq(hair(), BOB, "gap"); eq(st().len, 7, "7")
	HG.edit(L, "S", 7, k(BUN), true); reset(BOB); run(80); G.day += 7; run(20); eq(hair(), BUN, "bun"); G.storage.styles = nil; HG.reload()
end)
test("the sorting of 0.2.0 is taken over once", function()
	G.storage.styles = nil; G.storage.sort = { [string.format("%08X", S7)] = "W" }; reset(BOB); HG.reload(); assert(not table.find(HG.keys(L, "S", 7), k(S7)) and table.find(HG.keys(L, "W", 7), k(S7))); eq(G.storage.sort, nil, "gone"); assert(G.storage.styles.lucia.W7)
	for _, bad in { 5, { lucia = 3 }, { lucia = { S7 = "x", Q1 = {}, S6 = { "zz", 4, k(BOB), k(BOB) } } } } do G.storage.styles = bad; HG.reload() end; eq(#HG.keys(L, "S", 6), 1, "broken entries are left out"); G.storage.styles = nil; HG.reload()
end)
local ODD, FEATHER = 0x0BADF00D, 0x0BADCAFE
test("the pages of types and lengths", function()
	reset(BOB); run(40); eq(M.pages.lucia_S.about.under, M.pages.lucia, "below"); eq(M.rows.styles_S_lucia.to, M.pages.lucia_S, "link"); eq(M.pages.lucia_S.n, 9, "lengths"); eq(M.pages.jason_C.n, 8, "Jason's")
	eq(M.rows.styles_S6_lucia.text, "4 styles", "count"); eq(M.rows.styles_C7_lucia.text, "None", "gap"); eq(#M.rows.styles_S6_lucia.only, 4, "only"); eq(M.rows.styles_S_lucia.text, "14 styles", "all of a type")
	assert(table.find(M.rows.styles_S8_lucia.only, "A67523E5"), "a set by what it is sold as"); assert(table.find(M.rows.styles_W7_lucia.only, "D5DC5561"), "one with a pin too")
end)
test("picked in the menu: other people's hair in a form and with a band of its own", function()
	reset(BOB); run(40); M.open(); local pieces = { { item = ODD, variant = 0x11223344, slot = HAIR }, { item = FEATHER, variant = 1, slot = 0x5438003C } }
	local odd = { key = "0BADF00D:11223344", name = "NPC Hair 9", pieces = pieces }
	for _, one in table.clone(M.rows.styles_S7_lucia.only) do local h = tonumber(one, 16); M.rows.styles_S7_lucia.f({ key = one .. ":44E21C90", name = "x", pieces = { { item = h, variant = 0x44E21C90, slot = HAIR } } }, false) end
	eq(M.rows.styles_S7_lucia.text, "None", "emptied"); M.rows.styles_S7_lucia.f(odd, true); eq(M.rows.styles_S7_lucia.text, "1 style", "one"); M.close(); eq(G.storage.extra_styles[k(ODD, FEATHER)].form, 0x11223344, "form kept")
	local saved; HG.reload(); run(5); eq(M.rows.styles_S7_lucia.only[1], "0BADF00D:11223344", "asked for by its own key"); G.day += 7; run(20); local h, f = hair(); eq(h, ODD, "on"); eq(f, "11223344", "in its form"); assert(find(G.ped[LUCIA], FEATHER), "band"); eq(st().extra, FEATHER, "known")
	run(30); eq(hair(), ODD, "stays"); saved = G.saved; reset(ODD, saved); table.remove(G.ped[LUCIA], find(G.ped[LUCIA], ODD)); table.insert(G.ped[LUCIA], p("11223344", ODD)); table.insert(G.ped[LUCIA], p(BASE, FEATHER)); run(40); eq(st().hair, ODD, "after a load"); G.day += 7; run(20); eq(hair(), S8, "and out of it"); eq(find(G.ped[LUCIA], FEATHER), nil, "band off")
	G.storage.styles = nil; G.storage.extra_styles = nil; HG.reload()
end)
test("hair colours: a style never brings one, and what was saved with one still works", function()
	local RED, BLUE = 0x0BADC010, 0x0BADC020
	reset(BOB); run(40); M.open()
	for _, key in table.clone(HG.keys(L, "S", 7)) do HG.edit(L, "S", 7, key, false) end
	local odd = { key = "0BAD5E70:44E21C90", name = "Red Set", pieces = { { item = ODD, variant = 0x44E21C90, slot = HAIR }, { item = RED, variant = 1, slot = 0x83BC550A } } }
	M.rows.styles_S7_lucia.f(odd, true); eq(HG.keys(L, "S", 7)[1], k(ODD), "without the colour"); M.close(); run(5)
	-- saved by 0.3.2: the colour is in the key
	G.storage.styles = { lucia = { S7 = { k(ODD, RED) } } }; G.storage.extra_styles = { [k(ODD, RED)] = { name = "Red Set", key = "0BAD5E70:44E21C90", form = 0x44E21C90 } }
	HG.reload(); run(5); eq(M.rows.styles_S7_lucia.only[1], "0BAD5E70:44E21C90", "still in the list")
	reset(BOB); G.ped[LUCIA][3] = p(BASE, BLUE); G.lists[900][3] = p(BASE, BLUE); run(40); G.day += 7; run(20)
	eq(hair(), ODD, "grown into"); eq(find(G.ped[LUCIA], RED), nil, "not its colour"); assert(find(G.ped[LUCIA], BLUE) and find(G.lists[900], BLUE), "hers stays")
	eq(st().len, 7, "length"); local len, kinds, name = HG.known(L, ODD, 0, 3); eq(len, 7, "known"); eq(kinds, "S", "type"); eq(name, "Red Set", "name")
	reset(BOB); G.ped[LUCIA][3] = p(BASE, RED); run(40); G.day += 7; run(20); assert(find(G.ped[LUCIA], RED), "also when hers is the same")
	odd.pieces[2] = nil; M.open(); M.rows.styles_S7_lucia.f(odd, true); eq(#HG.keys(L, "S", 7), 1, "not twice"); M.rows.styles_S7_lucia.f(odd, false); eq(#HG.keys(L, "S", 7), 0, "taken out"); M.close()
	G.storage.styles = nil; G.storage.extra_styles = nil; HG.reload()
end)
test("the worn hair is not known: its length is the list it is put into", function()
	reset(ODD); run(40); eq(st().len, 4, "guess"); M.open(); local f = M.rows.styles_W8_lucia.f; local one = { key = "0BADF00D:44E21C90", name = "Half Up", pieces = { { item = ODD, variant = 0x44E21C90, slot = HAIR } } }
	f(one, true); eq(st().len, 8, "said"); eq(st().kind, "W", "type"); M.rows.styles_W6_lucia.f(one, true); eq(st().len, 8, "a second list changes nothing"); M.close(); run(20); eq(st().len, 8, "kept"); eq(hair(), ODD, "untouched")
	G.storage.styles = nil; G.storage.extra_styles = nil; HG.reload()
end)
test("test button: a whole cycle the real way, then all as before", function()
	reset(BOB); run(40); G.day += 3; run(5); local before = G.saved; local ped, looks = table.clone(G.ped[LUCIA]), table.clone(G.lists[900]); M.said = {}; G.applied = 0
	M.open(); M.rows.test_lucia.f(""); run(5); local seen, last_one, t = {}, nil, 0
	while t < 200 do run(1); t += 1; local h = hair(); if h ~= last_one then table.insert(seen, h); last_one = h end; if #M.said > 0 and string.find(M.said[#M.said], "worked") then break end end
	print("   ", t, "s,", #seen, "styles"); for _, x in M.said do print("   ", x) end
	eq(seen[1], BUZZ, "from the buzz cut"); eq(#seen, 8, "seven styles and the old one"); eq(hair(), BOB, "old hair"); assert(string.find(M.said[#M.said], "7 of 7"), "all worked"); assert(t < 100, "a minute or so")
	run(20); eq(G.saved, before, "the save's data never changed"); eq(st().len, 6, "length"); eq(math.floor(st().days + 0.5), 3, "days"); eq(#G.ped[LUCIA], #ped, "nothing more on her"); eq(#G.lists[900], #looks, "nor in the looks"); G.day += 4.1; run(20); eq(st().len, 7, "grows on")
end)
test("test button: the menu, a load, another character and a style that fails", function()
	reset(BOB); run(40); M.rows.test_lucia.f(""); run(25); assert(hair() ~= BOB, "going"); M.open(); run(2); M.close(); run(20); eq(hair(), BOB, "stopped by the menu"); eq(st().len, 6, "6")
	M.rows.test_lucia.f(""); run(25); local saved, now = G.saved, hair(); assert(now ~= BOB); reset(now, saved); run(40); eq(hair(), BOB, "back after a load"); eq(st().len, 6, "6")
	M.rows.test_lucia.f(""); run(25); G.who = JASON; run(20); G.who = LUCIA; run(20); eq(hair(), BOB, "back after a switch"); eq(st().len, 6, "6")
	M.said = {}; G.bad["1435EDB4"] = true; M.rows.test_lucia.f(""); run(130); eq(hair(), BOB, "back"); assert(string.find(M.said[#M.said], "6 of 7"), M.said[#M.said]); G.bad = {}
	G.storage.on = false; HG.reload(); M.said = {}; M.rows.test_lucia.f(""); run(110); assert(string.find(M.said[#M.said], "7 of 7"), "also when growing is off"); eq(hair(), BOB, "back"); G.storage.on = nil; HG.reload()
	put(BOB, false, "C9DA2588"); run(10); M.rows.test_lucia.f(""); run(110); local h, f = hair(); eq(h, BOB, "bob"); eq(f, "C9DA2588", "tied as before")
	M.rows.test_lucia.f(""); run(20); put(CLASSIC, true); run(20); eq(hair(), CLASSIC, "the player's choice stays"); eq(st().hair, CLASSIC, "and counts")
	G.who = JASON; run(40); M.rows.test_jason.f(""); run(130); eq(hair(), 0x4C4ECAE2, "Jason too"); G.who = LUCIA
end)
test("settings page: trim and shave", function()
	reset(BOB); run(40); G.day += 3; run(5); eq(st().pubic, 2, "natural"); M.open(); M.put("pubic_lucia", 1); eq(st().pubic, 0, "shaved"); run(3); eq(#M.rows.pubic_lucia.options, 3, "same list while open")
	M.put("pubic_lucia", 3, "undo"); eq(st().pubic, 2, "undone"); assert(math.abs(st().pubic_days - 3) < 0.01, "its days as well"); M.put("pubic_lucia", 1); M.close(); run(5); eq(#M.rows.pubic_lucia.options, 1, "only shaved now"); eq(G.storage.pubic_lucia, 0, "told to the body mod")
	G.day += 7; run(20); eq(st().pubic, 1, "grows back"); eq(#M.rows.pubic_lucia.options, 2, "two"); eq(M.rows.pubic_lucia.value, 2, "light")
end)
test("a length that is due while the menu is open still grows", function()
	reset(BOB); run(40); M.open(); G.day += 7; run(10); eq(hair(), BOB, "waits"); M.close(); run(20); eq(hair(), S7, "on"); eq(st().len, 7, "7")
end)
test("new times: a new player, an old file, and times of the player's own", function()
	local kept, lists = G.storage, { lucia = { S7 = { k(BOB) } } }
	local function check(from, days, pubic, what)
		G.storage = from; from.styles = lists; HG.reload(); HG.write()
		eq(from.days, days, what .. " head"); eq(from.pubic_days, pubic, what .. " pubic"); eq(from.pace, 2, what .. " mark"); eq(from.styles, lists, what .. " lists"); eq(#lists.lucia.S7, 1, what .. " list")
	end
	check({}, 14, 3, "new"); check({ days = 7, pubic_days = 7 }, 14, 3, "old"); check({ days = 5, pubic_days = 9.5 }, 5, 9.5, "own"); check({ days = 7, pubic_days = 20 }, 14, 20, "half own")
	check({ days = 7, pubic_days = 7, pace = 2 }, 7, 7, "chosen later")
	G.storage = { days = 7, pubic_days = 7 }; reset(BOB); run(40); HG.write(); G.day += 13.5; run(20); eq(st().len, 6, "13.5 days"); eq(st().pubic, 3, "full"); G.day += 0.6; run(20); eq(st().len, 7, "14 days")
	G.storage = kept; HG.reload()
end)
print("all passed")
