--!strict
-- Hair Growth: Lucia's and Jason's hair grows with the game's clock.
--
-- Each of them has a hidden hair length from 1 to 9, the game's own length numbers. At every new number the hair becomes
-- a random loose style of the type it grows in (straight, wavy, curly) and that length. How long it is, the type and the
-- style are kept in the story save, so an older save brings back the hair of that save.
-- Pubic hair grows on its own timer. The body mod (vi_body) reads that stage from this script's storage file.
--
-- Settings: on the Hair page of RaceMenu (0.20.1 or newer), kept in scripts/.data/hair_growth.json. See README.md.
local VERSION = "0.3.4"
local NAME = "Hair Growth"

local LUCIA, JASON = 0xD058819F, 0x072B3FF4
type Lead = { who: number, name: string, key: string, table: number }
local LEADS: { Lead } = {
	{ who = LUCIA, name = "Lucia", key = "lucia", table = 1 },
	{ who = JASON, name = "Jason", key = "jason", table = 2 },
}

local LOOKS = 0x3DB5F65A -- the stored list of body, hair and makeup, which the game dresses from
local HAIR = 0x864B03AE -- the place of the hair itself
local BAND = 0x5438003C -- and of what belongs to some styles
local COLOUR = 0x83BC550A -- of the hair colour. Some looks of the shops bring one; the player's stays
local BASE, TIED = 0x44E21C90, 0xC9DA2588 -- the forms of a hairstyle; any other is for hats and masks
local NO_PIECE = "0x0000000000000000"

-- Pubic hair pieces and their stage: 0 shaved, 1 light, 2 natural, 3 full.
local PUBIC: { [number]: number } = {
	[0x7E843F4D] = 1, [0x1058A252] = 2, [0x87F58D72] = 2, [0x3ABED547] = 3,
	[0xAB811A72] = 1, [0x76978833] = 2, [0x5A0A328B] = 3,
}
local PUBIC_FULL = 3

-- 1 Lucia / 2 Jason, hair piece, headband or flower, types, the game's length, may be grown into, name,
-- the set it is sold as if that is another item, else 0.
-- Types: S straight, W wavy, C curly; U worn up (mirror or barber), B braided (barber only).
type Style = { any }
local STYLES: { Style } = {
	{ 1, 0x1D013211, 0, "SWC", 2, true, "Buzz Cut", 0 },
	{ 1, 0xE2796878, 0, "W", 3, true, "Wavy Pixie Cut", 0 },
	{ 1, 0xDB36E947, 0, "C", 3, true, "Curly Pixie Cut", 0 },
	{ 1, 0x655EF880, 0, "S", 6, true, "Long Bangs Pixie Cut", 0 },
	{ 1, 0x1435EDB4, 0, "S", 3, true, "Undercut Pixie Cut", 0 },
	{ 1, 0x9321322F, 0, "U", 4, false, "Short Undercut High Ponytail", 0 },
	{ 1, 0xD5CE1398, 0, "S", 5, true, "Short Slick Back", 0 },
	{ 1, 0xE177AC06, 0, "S", 4, true, "Shaggy Ear Tuck", 0 },
	{ 1, 0x5063C02A, 0, "S", 7, true, "Choppy Mullet", 0 },
	{ 1, 0x9AB945D0, 0, "C", 5, true, "Undercut Curly Bob", 0 },
	{ 1, 0xCAD7DF59, 0, "C", 6, true, "Side Part Curly Bob", 0 },
	{ 1, 0xF627EE5C, 0, "S", 6, true, "Shoulder Length Swept Back", 0 },
	{ 1, 0xAE3555CF, 0, "W", 6, true, "Cecilia Chop", 0 },
	{ 1, 0xFC0BF729, 0, "W", 6, true, "Shoulder Length Textured Bob", 0 },
	{ 1, 0x0A04CD26, 0, "W", 4, true, "Flicked Bob & Top Braids", 0 },
	{ 1, 0xEAC54D48, 0, "W", 6, true, "Tousled Lob & Bangs", 0 },
	{ 1, 0xB213371A, 0, "W", 7, true, "Shoulder Length Wavy Side Part", 0 },
	{ 1, 0x61EE1141, 0, "W", 7, true, "Wavy Side Part & Gold Pin", 0xD5DC5561 },
	{ 1, 0x77B53CCF, 0, "W", 7, true, "Wavy Side Part & Black Pin", 0xDF486839 },
	{ 1, 0xF1CC5E21, 0, "S", 7, true, "Straight Lob", 0 },
	{ 1, 0xC803C0B1, 0, "S", 6, true, "Long High-Volume Center Part", 0 },
	{ 1, 0x935C3E48, 0, "W", 8, true, "Beachy Waves", 0 },
	{ 1, 0xFBE074E4, 0, "W", 8, true, "90s Beachy Waves", 0 },
	{ 1, 0xD037834B, 0, "W", 8, true, "Long Wavy & Choppy Bangs", 0 },
	{ 1, 0x1B4DBFC8, 0, "W", 8, true, "Long Wavy Side Part", 0 },
	{ 1, 0xFDC422D2, 0, "W", 8, true, "Long Wavy & Side Braids", 0 },
	{ 1, 0x59A05B59, 0, "S", 8, true, "Straight Middle Part Clipped", 0 },
	{ 1, 0xBF9D1D54, 0, "U", 8, false, "Long Straight & Loose Bun", 0 },
	{ 1, 0x59A58B7F, 0, "U", 8, false, "Long Wavy & Loose Bun", 0 },
	{ 1, 0x0532D9D4, 0, "U", 8, false, "Wavy High Ponytail & Braids", 0 },
	{ 1, 0x990817B3, 0, "C", 9, true, "Voluminous Curls", 0 },
	{ 1, 0xB85B7B98, 0, "U", 8, false, "Long Curly Ponytail", 0 },
	{ 1, 0x8092D98E, 0, "B", 9, false, "Goddess Box Braids", 0 },
	{ 1, 0xC0C178E0, 0, "B", 8, false, "Long Braided Cornrows", 0 },
	{ 1, 0x877BA630, 0, "B", 8, false, "Dutch Braid Cornrows", 0 },
	{ 1, 0xBD0EE48C, 0, "B", 8, false, "Dutch Braids", 0 },
	{ 1, 0x32E4D122, 0, "U", 5, false, "Short Ponytail & Bangs", 0 },
	{ 1, 0xF2DD4D8D, 0, "U", 8, false, "Messy Ponytail & Bangs", 0 },
	{ 1, 0xCC198669, 0, "U", 8, false, "High Ponytail & Loose Strands", 0 },
	{ 1, 0xB82FE78D, 0, "U", 8, false, "Curly High Bun & Center Part", 0 },
	{ 1, 0x1A13788B, 0, "U", 8, false, "Straight Side Ponytail", 0 },
	{ 1, 0x91BA6DBB, 0, "U", 8, false, "Straight Side Ponytail & Pin", 0xF83D3604 },
	{ 1, 0x5AE90019, 0, "U", 8, false, "Straight Side Ponytail & Clip", 0xE69792B9 },
	{ 1, 0xFE4ADA00, 0, "U", 9, false, "High Top Ponytail & Baby Hair", 0 },
	{ 1, 0x0C517518, 0, "U", 8, false, "Wavy High Ponytail", 0 },
	{ 1, 0xE2FDC745, 0, "U", 6, false, "High Top Knot & Bangs", 0 },
	{ 1, 0x75E3010B, 0, "U", 7, false, "High Loose Bun & Wavy Framing", 0 },
	{ 1, 0xCB7BAB03, 0, "U", 7, false, "High Pinned Bun & Wavy Framing", 0xDD5B5249 },
	{ 1, 0x302A68D6, 0, "U", 7, false, "Clasped Bun & Wavy Bangs", 0x4C3B26B0 },
	{ 1, 0xFA00B62E, 0, "U", 6, false, "Bun & Forehead Curl", 0 },
	{ 1, 0x07F3877B, 0, "U", 6, false, "Bun & Asymmetrical Side Fringe", 0 },
	{ 1, 0x79C707CF, 0, "U", 6, false, "Loose Bun & Stray Curls", 0 },
	{ 1, 0x36DAEACE, 0, "U", 7, false, "Top Knot & Twist Framing", 0 },
	{ 1, 0xCFAEF1BA, 0, "B", 7, false, "Thick Cornrows & Low Bun", 0 },
	{ 1, 0x8FA094EF, 0, "U", 5, false, "Spiky Bun", 0 },
	{ 1, 0x8F1EA0DA, 0, "U", 6, false, "Spiky Twin Buns", 0 },
	{ 1, 0x8BFE8FC2, 0, "B", 5, false, "French Braid Updo", 0 },
	{ 1, 0x090CCD62, 0, "B", 8, false, "Sleek Braided Cornrows", 0 },
	{ 1, 0x140A2F46, 0x391C3F74, "S", 8, true, "Straight Lob & Wide Headband, Black", 0xA67523E5 },
	{ 1, 0x140A2F46, 0x79A1407D, "S", 8, false, "Straight Lob & Wide Headband, Cedar", 0x3BFACEDA },
	{ 1, 0x140A2F46, 0xB807BD4D, "S", 8, false, "Straight Lob & Wide Headband, Taupe", 0x29BD2A5F },
	{ 1, 0xBD0EE48C, 0xFE12BFF8, "B", 8, false, "Dutch Braids & Tied Headband, Adorn Print", 0x41DD638C },
	{ 1, 0xBD0EE48C, 0xB4172C0E, "B", 8, false, "Dutch Braids & Tied Headband, Black Paisley", 0x1E259C1D },
	{ 1, 0xBD0EE48C, 0xA1E107A2, "B", 8, false, "Dutch Braids & Tied Headband, Leopard Print", 0x304FC071 },
	{ 1, 0x7605D5AE, 0xD6377845, "U", 7, false, "Top Knot & Hair Tie, Adorn Print", 0x88EB8E49 },
	{ 1, 0x7605D5AE, 0x42A6D0F6, "U", 7, false, "Top Knot & Hair Tie, Black Paisley", 0x33C163F6 },
	{ 1, 0x7605D5AE, 0xC7F0DBB8, "U", 7, false, "Top Knot & Hair Tie, Leopard Print", 0x08FE0E70 },
	{ 1, 0x0ED3B80B, 0x1A77F8C2, "U", 8, false, "Twin Bun & Tied Headband, Leopard Print", 0xC03607FF },
	{ 1, 0x0ED3B80B, 0xEB211A15, "U", 8, false, "Twin Bun & Tied Headband, Cream Paisley", 0x947D308E },
	{ 1, 0x0ED3B80B, 0x07CDD36E, "U", 8, false, "Twin Bun & Tied Headband, Cherry Hearts", 0xCD6EA270 },
	{ 1, 0x0ED3B80B, 0x65E02187, "U", 8, false, "Twin Bun & Headband, Sage Paisley", 0x866E9471 },
	{ 1, 0x0ED3B80B, 0xD272FAA7, "U", 8, false, "Twin Bun & Headband, Blue Dotty", 0x96D13416 },
	{ 1, 0x0ED3B80B, 0xA0B09723, "U", 8, false, "Twin Bun & Headband, Cream Paisley", 0x8513909B },
	{ 1, 0xDEEA2F5C, 0, "S", 6, true, "Straight Bob", 0 },
	{ 1, 0xF37F3A4B, 0, "U", 6, false, "Short Straight Ponytail", 0 },
	{ 1, 0x9121FB18, 0, "U", 8, false, "Wavy Topknot", 0 },
	{ 1, 0xA6BEB8F3, 0, "U", 8, false, "Wavy Ponytail", 0 },
	{ 1, 0x4C940760, 0, "U", 8, false, "Straight High Ponytail", 0 },
	{ 1, 0x04978C49, 0, "U", 8, false, "Long Straight Ponytail", 0 },
	{ 1, 0xBF6FF707, 0, "U", 8, false, "Sleek Bun", 0 },
	{ 1, 0xE8CB50F5, 0, "B", 9, false, "Braided Cornrows", 0 },
	{ 1, 0xE5B081A3, 0, "S", 8, true, "Straight Classic", 0 },
	{ 1, 0x69D7CBBD, 0, "SWC", 2, false, "Black Ear Web Buzz Cut", 0 },
	{ 1, 0xACBF2958, 0, "S", 3, true, "Pixie Cut", 0 },
	{ 1, 0xB6D181AF, 0xAFA8B4C2, "U", 7, false, "Floral Bun & Wavy Framing", 0x27CB6724 },
	{ 1, 0xBD5DE29F, 0, "U", 5, false, "Spiky Bun & Framing", 0 },
	{ 1, 0x0060FE0E, 0, "U", 7, false, "High Bun & MyMy Clip", 0x254BC70B },
	{ 1, 0x61ADDDBE, 0, "U", 8, false, "Rose High Twin Buns", 0 },
	{ 1, 0xCDB118A2, 0, "W", 8, false, "Lilac-Brown 90s Beachy Waves", 0 },
	{ 1, 0x89A8D826, 0, "C", 6, true, "Voluminous Curly Lob", 0 },
	{ 2, 0xCCE8414E, 0, "SWC", 1, true, "Induction Cut", 0 },
	{ 2, 0xA0FB660A, 0, "S", 2, true, "Skin Fade Buzz Cut", 0 },
	{ 2, 0x5042810F, 0, "S", 2, true, "Textured Caesar Cut", 0 },
	{ 2, 0xA0803A27, 0, "S", 3, true, "French Crop", 0 },
	{ 2, 0x6DECE159, 0, "S", 3, true, "Flat Top", 0 },
	{ 2, 0xAEF8B93E, 0, "S", 3, true, "Short Undercut Pompadour", 0 },
	{ 2, 0x755EAF1B, 0, "S", 3, true, "High Fade Side Swept", 0 },
	{ 2, 0x5B6E6FF1, 0, "S", 4, true, "Undercut Slick Back", 0 },
	{ 2, 0xD8C4D7B9, 0, "S", 3, true, "Shaved Close Mohawk", 0 },
	{ 2, 0xD4D9B2D2, 0, "C", 2, true, "Mid Fade Mohawk", 0 },
	{ 2, 0x7D4F9F5E, 0, "W", 3, true, "Faux Hawk", 0 },
	{ 2, 0x43376406, 0, "S", 4, true, "Close Sides Tousled Quiff", 0 },
	{ 2, 0xC3B55DBD, 0, "S", 2, true, "Spiky Fringe Flick", 0 },
	{ 2, 0x9A08DDDE, 0, "S", 3, true, "Crew Cut & Light Spikes", 0 },
	{ 2, 0x8F309024, 0, "W", 3, true, "Tousled Caesar Cut", 0 },
	{ 2, 0xDBF7CD16, 0, "S", 3, true, "Front Swept Textured Faux Hawk", 0 },
	{ 2, 0x3CF07332, 0, "S", 3, true, "Backswept Spiky", 0 },
	{ 2, 0x2800EF5A, 0, "S", 4, true, "Tousled Quiff", 0 },
	{ 2, 0xD86ED7CB, 0, "W", 3, true, "Textured Bed Head", 0 },
	{ 2, 0x78A8F1D5, 0, "S", 3, true, "Undercut Side Part Quiff", 0 },
	{ 2, 0xAE893A57, 0, "S", 4, true, "Short Slick Back", 0 },
	{ 2, 0x98834A42, 0, "C", 4, true, "Beachy Waves", 0 },
	{ 2, 0xB54C9127, 0, "S", 4, true, "90s Preppy", 0 },
	{ 2, 0xDB488B59, 0, "S", 4, true, "Textured Spiky", 0 },
	{ 2, 0xE77F53FC, 0, "S", 4, true, "Side Part Curtains", 0 },
	{ 2, 0xD6B0B4D1, 0, "W", 6, true, "Mid Length Wavy Ear Tuck", 0 },
	{ 2, 0x963F2722, 0, "W", 6, true, "Flowing Off-Center Part", 0 },
	{ 2, 0x63B962EE, 0, "S", 4, true, "Mid Length Slick Back", 0 },
	{ 2, 0x645AA814, 0, "S", 6, true, "Long Straight Ear Tuck", 0 },
	{ 2, 0xA21A9B35, 0, "S", 5, true, "Slick Back Ear Tuck", 0 },
	{ 2, 0x4FDCECF8, 0, "W", 7, true, "Wavy Center Part", 0 },
	{ 2, 0xC3AEC1FA, 0, "W", 6, true, "Long Wavy Ear Tuck", 0 },
	{ 2, 0x4BCCDD45, 0, "S", 8, true, "Long Straightened", 0 },
	{ 2, 0xAB945CBE, 0, "U", 5, false, "Undercut Top Knot", 0 },
	{ 2, 0xB5C4CB2A, 0, "B", 4, false, "Braided Cornrows Top Knot", 0 },
	{ 2, 0xC8C8B6D7, 0, "U", 6, false, "Straight Rear Knot", 0 },
	{ 2, 0x3B76E107, 0, "S", 6, true, "Skullet", 0 },
	{ 2, 0x73DC9FB7, 0, "W", 7, true, "Mullet Faux Hawk", 0 },
	{ 2, 0x211EC1B3, 0, "W", 5, true, "Wavy Mullet", 0 },
	{ 2, 0x8EFB448A, 0, "W", 7, true, "Backswept Mullet", 0 },
	{ 2, 0xF002201B, 0, "S", 5, true, "Messy Mullet", 0 },
	{ 2, 0x43404776, 0, "W", 6, true, "Shaggy Mullet", 0 },
	{ 2, 0xD7C5362A, 0, "W", 5, true, "Surf Center Part", 0 },
	{ 2, 0x99F3DAD5, 0, "C", 6, true, "Shaggy Rock Star", 0 },
	{ 2, 0x2EE74408, 0, "B", 4, false, "Cornrows Fade", 0 },
	{ 2, 0x1037C777, 0, "B", 4, false, "Beaded Cornrows Fade", 0 },
	{ 2, 0x6D1EE72F, 0, "B", 5, false, "Braided Cornrows", 0 },
	{ 2, 0x4FB4048F, 0, "B", 7, false, "Skinny Box Braids", 0 },
	{ 2, 0xA16F66BC, 0, "B", 6, false, "Tied Box Braids", 0 },
	{ 2, 0xFF092F84, 0, "B", 7, false, "Zigzag Cornrows", 0 },
	{ 2, 0x1DB87671, 0, "SW", 2, true, "Buzz Cut", 0 },
	{ 2, 0x6324C736, 0, "S", 2, true, "Caesar Cut", 0 },
	{ 2, 0xCC9F8AB2, 0, "S", 3, true, "Crew Cut", 0 },
	{ 2, 0xC25487C9, 0, "S", 3, true, "Straight Quiff", 0 },
	{ 2, 0xAE3D0233, 0, "S", 3, true, "Messy Fringe Side Swept", 0 },
	{ 2, 0x1A89F2EA, 0, "W", 6, true, "Wavy Slick Back", 0 },
	{ 2, 0xE2E1E38B, 0, "W", 5, true, "Shaggy Side Fringe", 0 },
	{ 2, 0x89D3BD7C, 0, "S", 6, true, "Straight Side Part", 0 },
	{ 2, 0xC81A2FCB, 0, "S", 6, true, "Long Slick Back", 0 },
	{ 2, 0x317DA28B, 0, "SW", 2, false, "Rose Buzz Cut", 0 },
	{ 2, 0x6A8A0AAB, 0, "SW", 2, false, "Rainbow Leopard Buzz Cut", 0 },
	{ 2, 0x5FF9F58B, 0, "SW", 2, false, "Green & Red Shards Buzz Cut", 0 },
	{ 2, 0x55EA8B7B, 0, "B", 4, false, "Red Braided Cornrows Top Knot", 0 },
	{ 2, 0x30D31103, 0, "S", 7, true, "Platinum Undercut Mullet", 0 },
	{ 2, 0x8B49EECC, 0, "W", 3, true, "Light Blonde Wavy Spikes", 0 },
	{ 2, 0x684BD597, 0, "S", 4, false, "Blonde-Brown Side Part Curtains", 0 },
	{ 2, 0x4C4ECAE2, 0, "W", 5, true, "Layered Flow", 0 },
	{ 1, 0x96AA2F0D, 0, "U", 7, false, "High Top Knot", 0 },
}

local HG = {}
HG.hooks = {} :: any -- tests: native, save_get, save_set, get, set, log, random

local function log(text: string)
	if HG.hooks.log then
		HG.hooks.log(text)
	else
		vise.log("hair_growth: " .. text)
	end
end

local warned: { [string]: boolean } = {}
local function call(name: string, sig: string, ...: any): any
	local ok, v = pcall(HG.hooks.native or vise.native.call :: any, name, sig, ...)
	if ok then
		return v
	end
	if not warned[name] then
		warned[name] = true
		log(name .. " failed: " .. string.sub(tostring(v), 1, 150))
	end
	return nil
end

local function random(n: number): number
	return (HG.hooks.random or math.random)(n)
end

-- ============================================================================
-- Styles
-- ============================================================================
local function style_key(hair: number, extra: number): string
	return string.format("%08X%08X", hair, extra)
end

local by_key: { [string]: Style } = {}
local by_hair: { [string]: Style } = {}
local extras: { [number]: boolean } = {}
for _, s in STYLES do
	by_key[style_key(s[2], s[3])] = s
	by_hair[style_key(s[1], s[2])] = by_hair[style_key(s[1], s[2])] or s
	if s[3] ~= 0 then
		extras[s[3]] = true
	end
end

-- A band or flowers that only come with a style of the player's.
function HG.know_extra(key: string)
	local extra = tonumber(string.sub(key, 9), 16) or 0
	if extra ~= 0 then
		extras[extra] = true
	end
end

local function loose(kinds: string): boolean
	return string.find(kinds, "[SWC]") ~= nil
end

-- ============================================================================
-- Settings (one file for all saves)
-- ============================================================================
-- Growing times: 1 game week is about 1 month of life. Before 0.3.4 both were 7 days.
local DAYS, PUBIC_DAYS, OLD_DAYS, PACE = 14.0, 3.0, 7.0, 2

local set = {
	on = true,
	days = DAYS, -- game days for one length
	pubic_on = true,
	pubic_days = PUBIC_DAYS, -- game days for one stage
	natural = { lucia = "S", jason = "S" } :: { [string]: string },
	-- The player's own lists: "lucia" -> "S6" (type and length) -> styles, each as hair and headband. A list that the
	-- player never touched is not in here and comes from STYLES.
	cells = {} :: { [string]: { [string]: { string } } },
	-- Styles that are not in STYLES, as those of other people: name, the menu's own key, and the form of the hair.
	extra = {} :: { [string]: { name: string, key: string, form: number } },
}

local function stored(key: string): any
	local ok, v = pcall(HG.hooks.get or vise.storage.get :: any, key)
	return if ok then v else nil
end

local function store(key: string, value: any)
	local ok, err = pcall(HG.hooks.set or vise.storage.set :: any, key, value)
	if not ok then
		log("could not store " .. key .. ": " .. string.sub(tostring(err), 1, 100))
	end
end

local function days_of(v: any, or_else: number): number
	return if type(v) == "number" and v == v then math.clamp(v, 0.1, 365.0) else or_else
end

local lists_new = true -- the lists were read from the file: the menu has to have them

local function load_settings()
	set.on = stored("on") ~= false
	set.days = days_of(stored("days"), DAYS)
	set.pubic_on = stored("pubic_on") ~= false
	set.pubic_days = days_of(stored("pubic_days"), PUBIC_DAYS)
	-- Once: a file from before 0.3.4 holds the old times as if they were chosen. Other times are the player's own and stay.
	if stored("pace") == nil then
		set.days = if set.days == OLD_DAYS then DAYS else set.days
		set.pubic_days = if set.pubic_days == OLD_DAYS then PUBIC_DAYS else set.pubic_days
	end
	for _, lead in LEADS do
		local n = stored("natural_" .. lead.key)
		set.natural[lead.key] = if n == "W" or n == "C" then n else "S"
	end
	local extra = stored("extra_styles")
	set.extra = {}
	for key, one in if type(extra) == "table" then extra else {} do
		if type(key) == "string" and string.find(key, "^%x+$") and #key == 16 and type(one) == "table" and type(one.name) == "string" and type(one.key) == "string" then
			set.extra[key] = { name = one.name, key = one.key, form = if type(one.form) == "number" then one.form else BASE }
			HG.know_extra(key)
		end
	end
	local cells = stored("styles")
	set.cells = {}
	for _, lead in LEADS do
		local own: { [string]: { string } } = {}
		local from = if type(cells) == "table" then cells[lead.key] else nil
		for cell, list in if type(from) == "table" then from else {} do
			if type(cell) == "string" and string.find(cell, "^[SWC][1-9]$") and type(list) == "table" then
				local keys: { string } = {}
				for _, key in list do
					if type(key) == "string" and string.find(key, "^%x+$") and #key == 16 and not table.find(keys, key) then
						table.insert(keys, key)
					end
				end
				own[cell] = keys
			end
		end
		set.cells[lead.key] = own
	end
	local sort = stored("sort")
	if type(sort) == "table" and cells == nil then
		HG.from_sort(sort)
	end
	lists_new = true
end

-- The file with every setting in it, so there is something to edit.
local function write_settings()
	store("on", set.on)
	store("days", set.days)
	store("pubic_on", set.pubic_on)
	store("pubic_days", set.pubic_days)
	store("pace", PACE)
	for _, lead in LEADS do
		store("natural_" .. lead.key, set.natural[lead.key])
	end
end

-- What the player changed on the settings page. A slider calls for every frame it is dragged, so it is written a little later.
local FLUSH_S = 1.0
local unsaved: { [string]: any } = {}
local unsaved_s = 0.0

local function flush()
	for key, value in unsaved do
		store(key, value)
	end
	table.clear(unsaved)
	unsaved_s = 0.0
end

local function store_later(key: string, value: any)
	unsaved[key] = value
end

local LONGEST = { 9, 8 }

-- The styles of a list as the mod brings it.
local function standard(lead: Lead, kind: string, len: number): { string }
	local keys: { string } = {}
	for _, s in STYLES do
		if s[1] == lead.table and s[5] == len and s[6] and string.find(s[4], kind, 1, true) then
			table.insert(keys, style_key(s[2], s[3]))
		end
	end
	return keys
end

-- The styles in a list, the player's own if there is one.
function HG.keys(lead: Lead, kind: string, len: number): { string }
	return (set.cells[lead.key] or {})[kind .. len] or standard(lead, kind, len)
end

local function style_of(lead: Lead, key: string): Style
	local s = by_key[key]
	if s then
		return s
	end
	local hair, extra = tonumber(string.sub(key, 1, 8), 16) or 0, tonumber(string.sub(key, 9), 16) or 0
	local own = set.extra[key]
	return { lead.table, hair, extra, "-", 0, false, if own then own.name else string.format("style %08X", hair), 0 }
end

-- Where a style stands in a list. With a hair colour it is the same style as without.
function HG.find(keys: { string }, key: string): number?
	local function plain(k: string): string
		local extra = tonumber(string.sub(k, 9), 16) or 0
		return if extra ~= 0 and HG.is_colour(extra) then string.sub(k, 1, 8) .. "00000000" else k
	end
	local want = plain(key)
	for n, k in keys do
		if plain(k) == want then
			return n
		end
	end
	return nil
end

-- Puts styles into a list or takes them out. `about` is for one that STYLES does not have.
function HG.edit(lead: Lead, kind: string, len: number, key: string, inside: boolean, about: { name: string, key: string, form: number }?)
	local keys = table.clone(HG.keys(lead, kind, len))
	local at = HG.find(keys, key)
	if inside and not at then
		table.insert(keys, key)
	end
	while at and not inside do -- also the same hair with a colour, from before 0.3.3
		table.remove(keys, at)
		at = HG.find(keys, key)
	end
	if inside and about and not by_key[key] then
		set.extra[key] = about
		HG.know_extra(key)
		store_later("extra_styles", set.extra)
	end
	local own = set.cells[lead.key] or {}
	set.cells[lead.key] = own
	local same = standard(lead, kind, len)
	local equal = #same == #keys
	for _, k in keys do
		equal = equal and table.find(same, k) ~= nil
	end
	own[kind .. len] = if equal then nil else keys
	store_later("styles", set.cells)
end

-- 0.2.0 kept the types of each style instead.
function HG.from_sort(sort: { [any]: any })
	for _, lead in LEADS do
		for _, s in STYLES do
			local kinds = sort[string.format("%08X", s[2])]
			if s[1] == lead.table and s[6] and type(kinds) == "string" then
				for _, kind in { "S", "W", "C" } do
					local inside = string.find(kinds, kind, 1, true) ~= nil
					if inside ~= (string.find(s[4], kind, 1, true) ~= nil) then
						HG.edit(lead, kind, s[5], style_key(s[2], s[3]), inside)
					end
				end
			end
		end
	end
	if next(sort) then
		log("the sorting of 0.2.0 is taken over")
	end
	flush()
	store("sort", nil)
end

-- What a style counts as: its length, its types and its name. In the player's lists it can stand at several lengths;
-- then the one nearest to `len` counts. Types are "" for hair worn up or braided.
function HG.known(lead: Lead, hair: number, extra: number, len: number): (number?, string, string)
	local st = by_key[style_key(hair, extra)] or by_hair[style_key(lead.table, hair)]
	local key = if st then style_key(st[2], st[3]) else style_key(hair, extra)
	local best: number? = nil
	local kinds, listed = "", key
	for at = 1, LONGEST[lead.table] do
		local here = ""
		for _, kind in { "S", "W", "C" } do
			local n = HG.find(HG.keys(lead, kind, at), key)
			if n then
				here ..= kind
				listed = HG.keys(lead, kind, at)[n]
			end
		end
		if here ~= "" and (best == nil or math.abs(at - len) < math.abs(best - len)) then
			best, kinds = at, here
		end
	end
	if best then
		return best, kinds, style_of(lead, listed)[7]
	elseif st then
		return st[5], if loose(st[4]) then st[4] else "", st[7]
	end
	return nil, "", style_of(lead, key)[7]
end

-- The styles hair of this type and length can grow into, without the one worn now.
function HG.cell(lead: Lead, kind: string, len: number, but: number?): { Style }
	local list: { Style } = {}
	for _, key in HG.keys(lead, kind, len) do
		local s = style_of(lead, key)
		if s[2] ~= but then
			table.insert(list, s)
		end
	end
	return list
end

-- ============================================================================
-- What is kept in the save
-- ============================================================================
type State = {
	len: number, -- true length
	days: number, -- game days since the last step
	kind: string, -- the type it grows in
	hair: number, -- the style that should be worn: hair piece
	extra: number, -- and its headband or flower
	pubic: number,
	pubic_days: number,
	was: number, -- the hair piece it has grown out of, until the new style is on; else 0
}
local states: { [string]: State } = {}
local clock_at: number? = nil -- game days at the last look

function HG.encode(): string
	local parts = { "1", string.format("%.4f", clock_at or -1.0) }
	for _, lead in LEADS do
		local s = states[lead.key]
		if s then
			table.insert(parts, string.format("%s,%d,%.4f,%s,%08X,%08X,%d,%.4f,%08X", lead.key, s.len, s.days, s.kind, s.hair, s.extra, s.pubic, s.pubic_days, s.was))
		end
	end
	return table.concat(parts, "|")
end

function HG.decode(payload: string?): ({ [string]: State }, number?)
	local out: { [string]: State } = {}
	local parts = string.split(payload or "", "|")
	if parts[1] ~= "1" then
		return out, nil
	end
	local at = tonumber(parts[2])
	for i = 3, #parts do
		local f = string.split(parts[i], ",")
		local len, days, hair, extra = tonumber(f[2]), tonumber(f[3]), tonumber(f[5] or "", 16), tonumber(f[6] or "", 16)
		local pubic, pubic_days = tonumber(f[7]), tonumber(f[8])
		if len and days and hair and extra and pubic and pubic_days and (f[4] == "S" or f[4] == "W" or f[4] == "C") then
			out[f[1]] = {
				len = math.clamp(math.floor(len), 1, 9), days = math.max(0.0, days), kind = f[4], hair = hair, extra = extra,
				pubic = math.clamp(math.floor(pubic), 0, PUBIC_FULL), pubic_days = math.max(0.0, pubic_days),
				was = tonumber(f[9] or "", 16) or 0,
			}
		end
	end
	return out, if at and at >= 0.0 then at else nil
end

-- ============================================================================
-- The game's clock, in days
-- ============================================================================
function HG.day_number(y: number, m: number, d: number): number -- m from 0
	local month = m + 1
	local yy = if month <= 2 then y - 1 else y
	local era = math.floor(yy / 400)
	local yoe = yy - era * 400
	local doy = math.floor((153 * (month + (if month > 2 then -3 else 9)) + 2) / 5) + d - 1
	return era * 146097 + yoe * 365 + math.floor(yoe / 4) - math.floor(yoe / 100) + doy
end

local function clock(): number?
	local y, m = call("CLOCK::GET_CLOCK_YEAR", "->i32"), call("CLOCK::GET_CLOCK_MONTH", "->i32")
	local d, h = call("CLOCK::GET_CLOCK_DAY_OF_MONTH", "->i32"), call("CLOCK::GET_CLOCK_HOURS", "->i32")
	local min = call("CLOCK::GET_CLOCK_MINUTES", "->i32")
	if type(y) ~= "number" or type(m) ~= "number" or type(d) ~= "number" or type(h) ~= "number" or type(min) ~= "number" then
		return nil
	end
	if y < 1970 or m < 0 or m > 11 or d < 1 or d > 31 or h < 0 or h > 23 or min < 0 or min > 59 then
		return nil
	end
	return HG.day_number(y, m, d) + h / 24.0 + min / 1440.0
end

-- ============================================================================
-- What is worn
-- ============================================================================
type Worn = { hair: number, form: number, extra: number, pubic: number, sign: string }

local function let_go(list: number)
	call("MISC::_RELEASE_OUTFIT_COLLECTION", "i32->", list)
end

local places: { [number]: number } = {}
local function place(item: number): number
	local p = places[item]
	if not p then
		p = call("MISC::_GET_KIT_CATEGORY", "u32->u32", item)
		if type(p) ~= "number" then
			return 0
		end
		places[item] = p
	end
	return p
end

function HG.is_colour(item: number): boolean
	return place(item) == COLOUR
end

-- Hair, what belongs to it and the pubic stage in a list; nil when the list cannot be read.
local function read(list: number): Worn?
	local w: Worn = { hair = 0, form = 0, extra = 0, pubic = 0, sign = "" }
	local all: { string } = {}
	for i = 0, 255 do
		local piece = call("VISE::_GET_OUTFIT_COLLECTION_ITEM", "i32,i32->u64", list, i)
		if type(piece) ~= "string" then
			return nil
		end
		if piece == NO_PIECE then
			break
		end
		local item = tonumber(string.sub(piece, -8), 16) :: number
		table.insert(all, piece)
		if extras[item] and place(item) ~= COLOUR then
			w.extra = item
		elseif PUBIC[item] then
			w.pubic = PUBIC[item]
		elseif w.hair == 0 and place(item) == HAIR then
			w.hair = item
			w.form = tonumber(string.sub(piece, 3, -9), 16) or 0
		end
	end
	if #all == 0 then
		return nil
	end
	w.sign = table.concat(all, ",")
	return w
end

local function new_list(ped: any): number?
	local list = call("MISC::_REQUEST_OUTFIT_COLLECTION", "->i32")
	if type(list) ~= "number" or list % 65536 == 65535 then
		return nil
	end
	if call("MISC::_COPY_PED_OUTFIT_TO_COLLECTION", "h,i32->b", ped, list) ~= true then
		let_go(list)
		return nil
	end
	return list
end

local function look_at(ped: any): Worn?
	local list = new_list(ped)
	if not list then
		return nil
	end
	local w = read(list)
	let_go(list)
	return w
end

local function looks_list(who: number): number?
	local list = call("PERSCHAR::_GET_HANDLE_OF_PERSCHAR_OUTFIT", "u32,u32->i32", who, LOOKS)
	return if type(list) == "number" and list ~= 0 and list % 65536 ~= 65535 then list else nil
end

HG.old_form = {} :: { [string]: number } -- how the hair was worn before a test

-- The form a hairstyle is put on in. Only some hair of other people has no Base.
local function form_of(hair: number, extra: number): number
	local own = set.extra[style_key(hair, extra)]
	return if own then own.form else HG.old_form[style_key(hair, extra)] or BASE
end

-- Puts the style in a list in place of the hair in it. Hair colour is a piece of its own and stays.
local function swap(list: number, w: Worn, hair: number, extra: number): boolean
	if w.hair ~= 0 then
		call("MISC::_REMOVE_OUTFIT_COLLECTION_ITEM", "i32,u32->b", list, w.hair)
	end
	if call("MISC::_INSERT_OUTFIT_COLLECTION_ITEM", "i32,u64->b", list, string.format("0x%08X%08X", form_of(hair, extra), hair)) ~= true then
		if w.hair ~= 0 then
			call("MISC::_INSERT_OUTFIT_COLLECTION_ITEM", "i32,u64->b", list, string.format("0x%08X%08X", w.form, w.hair))
		end
		return false
	end
	if extra ~= 0 and place(extra) == COLOUR then
		extra = 0
	end
	if w.extra ~= 0 and w.extra ~= extra then
		call("MISC::_REMOVE_OUTFIT_COLLECTION_ITEM", "i32,u32->b", list, w.extra)
	end
	if extra ~= 0 and w.extra ~= extra then
		call("MISC::_INSERT_OUTFIT_COLLECTION_ITEM", "i32,u64->b", list, string.format("0x%08X%08X", BASE, extra))
	end
	return true
end

-- ============================================================================
-- Putting a style on
-- ============================================================================
local LOAD_S = 6.0
type Change = { list: number, look: any, waited: number, sign: string, lead: Lead, hair: number, extra: number }
local change: Change? = nil

local function drop_change()
	if change then
		let_go(change.list)
		change = nil
	end
end

local function name_of(lead: Lead, hair: number, extra: number): string
	local _, _, name = HG.known(lead, hair, extra, 1)
	return name
end

local function start_change(ped: any, lead: Lead, hair: number, extra: number): boolean
	local list = new_list(ped)
	local w = if list then read(list) else nil
	if not list or not w then
		if list then
			let_go(list)
		end
		return false
	end
	if not swap(list, w, hair, extra) then
		log(string.format("the game did not take %s (%08X)", name_of(lead, hair, extra), hair))
		let_go(list)
		return false
	end
	if call("VISE::_LOAD_OUTFIT_COLLECTION", "i32->b", list) ~= true then
		log("the game did not load " .. name_of(lead, hair, extra))
		let_go(list)
		return false
	end
	change = { list = list, look = nil, waited = 0.0, sign = w.sign, lead = lead, hair = hair, extra = extra }
	return true
end

-- True once the change is over, one way or the other.
local function finish_change(c: Change, ped: any, step: number)
	c.waited += step
	c.look = c.look or call("MISC::_GET_APPEARANCE_OF_OUTFIT_COLLECTION", "i32->h", c.list)
	if c.look == nil or call("MISC::_HAS_OUTFIT_REQUEST_LOADED", "h->b", c.look) ~= true then
		if c.waited >= LOAD_S then
			log(name_of(c.lead, c.hair, c.extra) .. " did not load in time")
			drop_change()
		end
		return
	end
	-- Something else was put on while it loaded: our list would take that off again.
	local now = look_at(ped)
	if now and now.sign == c.sign then
		call("INVENTORY::_APPLY_INVENTORY_ITEM_TO_PED", "h,h,b->b", ped, c.look, false)
		local looks = looks_list(c.lead.who)
		local w = if looks then read(looks) else nil
		local kept = looks ~= nil and w ~= nil and swap(looks, w, c.hair, c.extra)
		log(string.format("%s: %s is put on%s", c.lead.name, name_of(c.lead, c.hair, c.extra), if kept then "" else ", but not in the stored looks"))
	end
	drop_change()
end

-- ============================================================================
-- Growing
-- ============================================================================
-- Adds the days that passed. A new length brings a new style, also in place of one chosen in a mirror.
function HG.grow(lead: Lead, s: State, days: number)
	if set.on then
		local from = s.len
		s.days += days
		while s.days >= set.days and s.len < LONGEST[lead.table] do
			s.days -= set.days
			s.len += 1
		end
		if s.len >= LONGEST[lead.table] then
			s.days = 0.0
		end
		-- Several steps at once: the longest one that has a style. A gap keeps the style until the next step.
		for len = s.len, from + 1, -1 do
			local list = HG.cell(lead, s.kind, len, s.hair)
			if #list > 0 then
				local new = list[random(#list)]
				s.was = if s.was ~= 0 then s.was else s.hair
				s.hair, s.extra = new[2], new[3]
				log(string.format("%s: length %d (%s), grows into %s", lead.name, s.len, s.kind, new[7]))
				return
			end
		end
		if s.len > from then
			log(string.format("%s: length %d (%s), no new style here, keeps %s", lead.name, s.len, s.kind, name_of(lead, s.hair, s.extra)))
		end
	end
end

local function grow_pubic(lead: Lead, s: State, days: number)
	if not set.pubic_on then
		return
	end
	s.pubic_days += days
	while s.pubic_days >= set.pubic_days and s.pubic < PUBIC_FULL do
		s.pubic_days -= set.pubic_days
		s.pubic += 1
		log(string.format("%s: pubic hair stage %d", lead.name, s.pubic))
	end
	if s.pubic >= PUBIC_FULL then
		s.pubic_days = 0.0
	end
end

-- The player chose a style. Where: "barber" cuts to it, "mirror" only changes the style, "editor" sets the length to it.
function HG.chosen(lead: Lead, s: State, hair: number, extra: number, where: string)
	s.hair, s.extra, s.was = hair, extra, 0
	local len, kinds, name = HG.known(lead, hair, extra, s.len)
	if not len then
		log(string.format("%s: %08X is not in the list of styles, the length stays %d", lead.name, hair, s.len))
		return
	end
	if kinds == "" then
		s.len = math.max(s.len, len)
	else
		if len > s.len or (len < s.len and where ~= "mirror") then
			s.len, s.days = len, 0.0
		end
		if s.len <= 2 then
			s.kind = set.natural[lead.key]
		elseif not string.find(kinds, s.kind, 1, true) then
			s.kind = string.sub(kinds, 1, 1)
		end
	end
	log(string.format("%s: %s chosen (%s), length %d, grows %s", lead.name, name, where, s.len, s.kind))
end

-- ============================================================================
-- Every look at her
-- ============================================================================
local LOOK_S = 1.0
local CALM_S = 5.0 -- normal play for this long before anything is taken over or put on
local AFTER_LOAD_S = 12.0 -- the game and other mods dress her first
local AFTER_MISSION_S = 30.0
local TRIES = 3
local STILL_S = 3.0 -- another style must stay on this long

local gen = -1
local wait, calm, hold = 0.0, 0.0, 0.0
local other, other_s = 0, 0.0 -- a style that is not ours, and for how long
local tries, given_up = 0, 0
local tries_for = 0 -- the style those tries were for
local last: Lead? = nil
local fresh = false -- a save was just loaded: what it says about her hair counts
local menu, menu_used = false, false -- RaceMenu open now / since her hair was last as it should be
local money: number? = nil -- when her hair was last as it should be
local written = ""
local told = false

local function played(): (any, Lead?)
	local ped = call("PLAYER::PLAYER_PED_ID", "->h")
	local who = call("PLAYER::_GET_PLAYER_CHARACTER_HASH", "i32->u32", 0)
	if ped ~= nil then
		for _, lead in LEADS do
			if lead.who == who then
				return ped, lead
			end
		end
	end
	return nil, nil
end

-- Normal play on foot. Shops, mirrors, showers and scenes use a camera of their own.
local function normal(ped: any): boolean
	if call("VISE::_IS_MISSION_ACTIVE", "->b") ~= false then
		hold = AFTER_MISSION_S
		return false
	end
	return not menu
		and call("STREAMING::IS_PLAYER_SWITCH_IN_PROGRESS", "->b") == false
		and call("CAMERA::IS_SCREEN_FADED_OUT", "->b") == false
		and call("CAMERA::IS_GAMEPLAY_CAM_RENDERING", "->b") == true
		and call("ENTITY::IS_ENTITY_DEAD", "h->b", ped) == false
		and call("PED::IS_PED_IN_ANY_VEHICLE", "h,b,b,b->b", ped, false, false, false) == false
end

local function wealth(): number?
	local cash = call("VISE::_ADD_CASH", "u32,i64->i64", 0x96F2DE61, 0) -- adds nothing: only reads
	local bank = call("VISE::_GET_BANK_BALANCE", "u32->i64", 0)
	if type(cash) == "number" and type(bank) == "number" and cash >= 0 and bank >= 0 then
		return cash + bank
	end
	return nil
end

-- vi_body reads the stages from the storage file.
local shown: { [string]: any } = {}
local function show_pubic()
	for _, lead in LEADS do
		local s = states[lead.key]
		local stage = if set.pubic_on and s then s.pubic else nil
		if shown[lead.key] ~= (stage or -1) then
			shown[lead.key] = stage or -1
			store("pubic_" .. lead.key, stage)
		end
	end
end

local function first_look(lead: Lead, w: Worn): State
	local s: State = {
		len = 4, days = 0.0, kind = set.natural[lead.key], hair = w.hair, extra = w.extra, pubic = w.pubic, pubic_days = 0.0, was = 0,
	}
	local len, kinds = HG.known(lead, w.hair, w.extra, s.len)
	if len then
		s.len = len
		if kinds ~= "" and not string.find(kinds, s.kind, 1, true) then
			s.kind = string.sub(kinds, 1, 1)
		end
	end
	log(string.format("%s starts with %s: length %d, grows %s, pubic hair stage %d", lead.name, name_of(lead, w.hair, w.extra), s.len, s.kind, s.pubic))
	return s
end

local function sync(): boolean
	local ok, g, payload, why = pcall(HG.hooks.save_get or function(n)
		return (vise :: any).gameui.save_get(n)
	end, NAME)
	if not ok or type(g) ~= "number" then
		if not told then
			told = true
			log("VISE cannot read the story save: nothing grows")
		end
		return false
	end
	if g ~= gen then
		drop_change()
		HG.forget_test()
		gen = g
		states, clock_at = HG.decode(payload)
		written = payload or ""
		calm, hold, other, other_s, tries, given_up, menu_used, money = 0.0, AFTER_LOAD_S, 0, 0.0, 0, 0, false, nil
		fresh, last = true, nil
		flush()
		load_settings()
		if why == "not_read" then
			log("this save's hair could not be read")
		else
			log(if next(states) then "save: " .. (payload :: string) else "this save holds no hair growth yet")
		end
	end
	return true
end

local function keep()
	local payload = HG.encode()
	if payload == written or next(states) == nil then
		return
	end
	written = payload
	pcall(HG.hooks.save_set or function(n, g, p)
		return (vise :: any).gameui.save_set(n, g, p)
	end, NAME, gen, payload)
end

local function pass_time()
	local now = clock()
	if not now then
		return
	end
	local days = if clock_at then now - clock_at else 0.0
	clock_at = now
	if days > 0.0 then
		for _, lead in LEADS do
			local s = states[lead.key]
			if s then
				HG.grow(lead, s, days)
				grow_pubic(lead, s, days)
			end
		end
	end
end

-- ============================================================================
-- A growth cycle to look at, without waiting for the days
-- ============================================================================
-- It has a length and a style of its own and goes the same way as real growth: HG.grow, then `look` puts it on. What is
-- kept in the save is not touched, so the hair of before comes back by itself, also after a load in the middle of it.
local SHOW_S = 3 -- looks for each style
local STUCK_S = 45 -- looks without getting on
type Test = { lead: Lead, s: State, worn: number, seen: number, stuck: number, steps: number, worked: number, told: boolean }
local test: Test? = nil
local wanted: Lead? = nil -- asked for in the menu, which still has to close
local ending: { lead: Lead, text: string }? = nil -- the hair of before still has to come back
local ending_s = 0

local function say(text: string)
	log("test: " .. text)
	if HG.say then
		pcall(HG.say, "Hair growth test: " .. text)
	end
end

local function end_test(text: string)
	local t = test
	test, wanted = nil, nil
	if not t then
		return
	end
	drop_change()
	local s = states[t.lead.key]
	if s and t.worn ~= 0 and t.worn ~= s.hair then
		s.was = t.worn
	end
	ending, ending_s = { lead = t.lead, text = text }, 0
	other, other_s, tries, given_up = 0, 0.0, 0, 0
end

local function begin_test(lead: Lead, s: State, w: Worn)
	wanted = nil
	local kind = set.natural[lead.key]
	for len = 1, LONGEST[lead.table] do
		local list = HG.cell(lead, kind, len)
		if #list > 0 then
			local first = list[random(#list)]
			if w.hair == s.hair then
				HG.old_form[style_key(w.hair, w.extra)] = w.form
			end
			test = {
				lead = lead, worn = w.hair, seen = 0, stuck = 0, steps = 1, worked = 0, told = false,
				s = {
					len = len, days = 0.0, kind = kind, hair = first[2], extra = first[3], pubic = s.pubic, pubic_days = 0.0,
					was = if first[2] == w.hair then 0 else w.hair,
				},
			}
			ending = nil
			other, other_s, tries, given_up = 0, 0.0, 0, 0
			say(string.format("%s, from the shortest cut to full length. Stay on foot.", lead.name))
			return
		end
	end
	say("there are no styles in the list of the natural type")
end

-- After each look: on to the next length once this one was to be seen.
local function run_test()
	local t = test
	if not t then
		if ending then
			ending_s += 1
			if ending_s > STUCK_S then
				ending = nil -- it was told in the log why the hair does not come back
			end
		end
		return
	end
	if menu then
		end_test("stopped, the menu was opened.")
		return
	end
	t.stuck += 1
	local on = t.worn == t.s.hair
	if on or given_up == t.s.hair then
		if not t.told then
			t.told = true
			t.worked += if on then 1 else 0
			local name = name_of(t.lead, t.s.hair, t.s.extra)
			say(string.format("length %d, %s%s", t.s.len, name, if on then "" else " did not go on"))
		end
		t.seen += 1
		if t.seen < SHOW_S then
			return
		end
		if t.s.len >= LONGEST[t.lead.table] then
			end_test(string.format("%d of %d styles worked. The old hair is back.", t.worked, t.steps))
			return
		end
		local was, len = t.s.hair, t.s.len
		local growing = set.on
		set.on = true
		HG.grow(t.lead, t.s, set.days)
		set.on = growing
		t.seen, t.stuck = 0, 0
		if t.s.hair ~= was then
			t.steps += 1
			t.told = false
		elseif t.s.len == len then
			end_test("it did not grow. The old hair is back.")
		else
			say(string.format("length %d has no other style, the hair stays", t.s.len))
		end
	elseif t.stuck > STUCK_S then
		end_test("stopped, the hair could not be changed for a while. The old hair is back.")
	end
end

function HG.ask_test(lead: Lead)
	wanted = lead
end

local function look()
	local ped, lead = played()
	if not lead then
		calm = 0.0
		return
	end
	if lead ~= last then
		fresh = fresh and last == nil
		last = lead
		if test then
			end_test("stopped, another character is played.")
		end
		calm, other, other_s, tries, given_up, menu_used, money = 0.0, 0, 0.0, 0, 0, false, nil
	end
	if hold > 0.0 then
		hold -= LOOK_S
	end
	if not normal(ped) then
		calm, other_s = 0.0, 0.0
		return
	end
	calm += LOOK_S
	if calm < CALM_S or hold > 0.0 then
		return
	end
	local w = look_at(ped)
	if not w or w.hair == 0 then
		return
	end
	local s = states[lead.key]
	if not s then
		states[lead.key] = first_look(lead, w)
		fresh = false
		return
	end
	if wanted == lead and not test then
		begin_test(lead, s, w)
	end
	if test then
		test.worn = w.hair
		s = test.s
	end
	if w.hair == s.hair then
		s.extra, s.was, fresh = w.extra, 0, false
		other, other_s, tries, given_up, menu_used, money = 0, 0.0, 0, 0, false, wealth()
		if ending and not test and ending.lead == lead then
			say(ending.text)
			ending = nil
		end
		return
	end
	-- Under a hat or mask the hair has another form. It is changed once that is off.
	if w.form ~= BASE and w.form ~= TIED and w.form ~= form_of(w.hair, w.extra) then
		return
	end
	if w.hair ~= other then
		other, other_s = w.hair, 0.0
		return
	end
	other_s += LOOK_S
	if other_s < (if test then 1.0 else STILL_S) then
		return
	end
	-- Another style is on. Either ours still has to go on: it has grown, or something put an older one back without
	-- storing it. Or the player chose this one: then it is in the stored looks as well, or came from RaceMenu.
	local ours = s.was == w.hair or (fresh and not menu_used)
	if not ours and s.was == 0 and not menu_used then
		local list = looks_list(lead.who)
		local stored_look = if list then read(list) else nil
		ours = stored_look ~= nil and stored_look.hair == s.hair
	end
	if ours then
		if given_up == s.hair then
			return
		end
		if tries_for ~= s.hair then
			tries, tries_for = 0, s.hair
		end
		if tries >= TRIES then
			given_up = s.hair
			log(string.format("%s: %s does not stay on after %d tries, left as is", lead.name, name_of(lead, s.hair, s.extra), TRIES))
			return
		end
		tries += 1
		other_s = 0.0
		start_change(ped, lead, s.hair, s.extra)
		return
	end
	if test then
		test.worn = 0 -- that one is the player's
		end_test("stopped, another hairstyle was put on.")
		return
	end
	local where = "mirror" -- free of charge: at home
	if menu_used then
		where = "editor"
	else
		local now = wealth()
		if now == nil or money == nil or now < money then
			where = "barber"
		end
	end
	HG.chosen(lead, s, w.hair, w.extra, where)
end

-- ============================================================================
-- The settings page in RaceMenu
-- ============================================================================
-- One page for each of them; the menu shows the one it is open for. What counts for both is on both pages.
local TYPES = { "S", "W", "C" }
local TYPE_NAMES = { "Straight", "Wavy", "Curly" }
local STAGES = { "Shaved", "Light", "Natural", "Full" }

type Sheet = {
	lead: Lead,
	page: any,
	rows: { [string]: any }, -- by what they are for
	seen: string, -- the texts and stage last sent
	lists: { { row: any, kind: string, len: number } }, -- the styles of each length
	links: { [string]: any }, -- the rows that lead to them, by type
	stages: number, -- how many stages are offered: hair can only be trimmed down
	before: { natural: string, kind: string, pubic: number, pubic_days: number }?, -- as the menu found it
}
local sheets: { Sheet } = {}

local function days_text(left: number): string
	return if left < 1.0 then string.format("%d game hours", math.max(1, math.ceil(left * 24.0))) else string.format("%.1f game days", left)
end

local function put(row: any, value: any)
	if row.value ~= value then
		row:set(value)
	end
end

-- What the menu calls a style: the item it is sold as, or "ITEM:VARIANT".
local function menu_key(key: string): string
	local s, own = by_key[key], set.extra[key]
	if s then
		return string.format("%08X", if s[8] ~= 0 then s[8] else s[2])
	end
	return if own then own.key else string.sub(key, 1, 8)
end

local function count_text(n: number): string
	return if n == 0 then "None" elseif n == 1 then "1 style" else n .. " styles"
end

-- How many styles each list has, and with `all` which.
local function show_lists(sheet: Sheet, all: boolean)
	local seen: { [string]: { [string]: boolean } } = {}
	local count: { [string]: number } = {}
	for _, one in sheet.lists do
		local keys = HG.keys(sheet.lead, one.kind, one.len)
		local own = seen[one.kind] or {}
		seen[one.kind] = own
		for _, key in keys do
			if not own[key] then
				own[key] = true
				count[one.kind] = (count[one.kind] or 0) + 1
			end
		end
		if all then
			local only: { string } = {}
			for i, key in keys do
				only[i] = menu_key(key)
			end
			one.row:update({ only = only, text = count_text(#keys) })
		else
			one.row:update({ text = count_text(#keys) })
		end
	end
	for kind, row in sheet.links do
		row:update({ text = count_text(count[kind] or 0) })
	end
end

-- The player put a style into a list in the menu, or took it out.
function HG.picked(lead: Lead, kind: string, len: number, style: any, on: boolean)
	local hair, form, extra = 0, BASE, 0
	for _, piece in style.pieces do
		if piece.slot == HAIR then
			hair, form = piece.item, piece.variant
		elseif piece.slot == BAND then
			extra = piece.item
		end
	end
	if hair == 0 then
		log("no hair in " .. tostring(style.name) .. ", left out")
		return
	end
	local s = states[lead.key]
	local unknown = s ~= nil and s.hair == hair and HG.known(lead, hair, extra, len) == nil
	HG.edit(lead, kind, len, style_key(hair, extra), on, { name = tostring(style.name), key = style.key, form = form })
	-- The hair worn now had a length that was only guessed. Now the player has said it.
	if s and unknown and on then
		s.len, s.kind = len, if len <= 2 then set.natural[lead.key] else kind
		log(string.format("%s: the length of %s is %d now", lead.name, tostring(style.name), len))
	end
end

-- Brings the pages up to what is so now. Setting a row does not call its function.
local function show_settings()
	if lists_new then
		lists_new = false
		for _, sheet in sheets do
			show_lists(sheet, true)
		end
	end
	for _, sheet in sheets do
		local lead, rows = sheet.lead, sheet.rows
		local s = states[lead.key]
		put(rows.on, set.on)
		put(rows.days, set.days)
		put(rows.natural, table.find(TYPES, set.natural[lead.key]) or 1)
		put(rows.pubic_on, set.pubic_on)
		put(rows.pubic_days, set.pubic_days)

		local long = LONGEST[lead.table]
		local length, kind, next_text = "Not known yet", "Not known yet", "Play as " .. lead.name .. " for a moment"
		if s then
			length = string.format("%d of %d", s.len, long)
			kind = TYPE_NAMES[table.find(TYPES, s.kind) or 1]
			next_text = if not set.on then "Growing is off" elseif s.len >= long then "Fully grown"
				else "In " .. days_text(math.max(0.0, set.days - s.days))
		end
		-- The stages on offer stay the same while the menu is open, so that trimming can be undone.
		if s and not (menu and sheet.before) and sheet.stages ~= s.pubic + 1 then
			sheet.stages = s.pubic + 1
			rows.pubic:update({ options = table.move(STAGES, 1, sheet.stages, 1, {}), value = sheet.stages })
		end
		local off = s == nil or not set.pubic_on
		local seen = table.concat({ length, kind, next_text, tostring(off) }, "|")
		if seen ~= sheet.seen then
			sheet.seen = seen
			rows.length:set(if s then s.len else 1, length)
			rows.kind:set(kind)
			rows.next:set(next_text)
			rows.pubic:update({ off = off })
		end
		if s then
			put(rows.pubic, math.min(s.pubic + 1, sheet.stages))
		end
	end
end

local function before(sheet: Sheet): any
	local s = states[sheet.lead.key]
	local b = sheet.before or {
		natural = set.natural[sheet.lead.key], kind = if s then s.kind else "S",
		pubic = if s then s.pubic else 0, pubic_days = if s then s.pubic_days else 0.0,
	}
	sheet.before = b
	return b
end

local function set_natural(sheet: Sheet, kind: string)
	local b, s = before(sheet), states[sheet.lead.key]
	set.natural[sheet.lead.key] = kind
	store_later("natural_" .. sheet.lead.key, kind)
	-- Hair that was styled to another type goes on growing in that one, until it is cut down to a buzz cut.
	if s then
		s.kind = if s.len <= 2 or b.kind == b.natural then kind else b.kind
	end
end

local function trim(sheet: Sheet, stage: number)
	local b, s = before(sheet), states[sheet.lead.key]
	if s and stage >= 0 and stage < sheet.stages then
		s.pubic = stage
		s.pubic_days = if stage == b.pubic then b.pubic_days else 0.0
	end
end

local function add_sheet(RaceMenu: any, lead: Lead)
	local page = RaceMenu.page({
		mod = "hair_growth", page = lead.key, title = NAME, lead = lead.name, shot = "face", into = "Hair",
		note = "Hair grows with the game's clock. Each new length brings a random loose style of the type it grows in.",
	})
	local rows: { [string]: any } = {}
	local sheet: Sheet = { lead = lead, page = page, rows = rows, lists = {}, links = {}, seen = "", stages = #STAGES, before = nil }
	local function id(name: string): string
		return name .. "_" .. lead.key
	end
	local function setting(key: string): (any) -> ()
		return function(value: any)
			(set :: any)[key] = value
			store_later(key, value)
			show_settings()
		end
	end

	page:group("Head hair")
	rows.on = page:switch(id("on"), { name = "Hair grows", base = true, value = set.on, hint = "For Lucia and Jason." }, setting("on"))
	rows.days = page:slider(id("days"), {
		name = "Days for one length", min = 0.5, max = 60, step = 0.5, decimals = 1, unit = " days", base = DAYS, value = set.days,
		hint = "Game days until the hair is one length longer. For Lucia and Jason.",
	}, setting("days"))
	rows.natural = page:list(id("natural"), {
		name = "Natural type", options = TYPE_NAMES, base = 1, value = table.find(TYPES, set.natural[lead.key]) or 1,
		hint = "What the hair grows into after a buzz cut, and until it is styled to another type.",
	}, function(value: any)
		set_natural(sheet, TYPES[value] or "S")
		show_settings()
	end)
	rows.length = page:bar(id("length"), { name = "Length now", min = 0, max = LONGEST[lead.table], decimals = 0, value = 1 })
	rows.kind = page:text(id("kind"), { name = "Grows as" })
	rows.next = page:text(id("next"), { name = "Next length" })
	page:button(id("test"), {
		name = "Test a growth cycle",
		hint = "Closes the menu and grows the hair from the shortest cut to full length in about a minute. Then the old hair comes back.",
	}, function()
		HG.ask_test(lead)
		RaceMenu.close(true)
	end)

	page:group("Pubic hair")
	rows.pubic_on = page:switch(id("pubic_on"), { name = "Pubic hair grows", base = true, value = set.pubic_on, hint = "For Lucia and Jason." }, setting("pubic_on"))
	rows.pubic_days = page:slider(id("pubic_days"), {
		name = "Days for one stage", min = 0.5, max = 60, step = 0.5, decimals = 1, unit = " days", base = PUBIC_DAYS, value = set.pubic_days,
		hint = "Game days from shaved to light, to natural, to full. For Lucia and Jason.",
	}, setting("pubic_days"))
	rows.pubic = page:list(id("pubic"), {
		name = "Trim or shave", options = STAGES, value = #STAGES, off = true, shot = "hips",
		hint = "How it is now. It can only be made shorter here.",
	}, function(value: any)
		trim(sheet, value - 1)
		show_settings()
	end)

	-- Pages below this one and lists of hair came with RaceMenu 0.20.0.
	local below = {}
	if page.link and page.hair then
		page:group("Styles")
		for i, kind in TYPES do
			local sub = RaceMenu.page({
				mod = "hair_growth", page = lead.key .. "_" .. kind, title = TYPE_NAMES[i], lead = lead.name, shot = "face", under = page,
				note = "What the hair can grow into at each length. With no style at a length it keeps the one before.",
			})
			sheet.links[kind] = page:link(id("styles_" .. kind), { name = TYPE_NAMES[i], to = sub, hint = "The styles of each length." })
			for len = 1, LONGEST[lead.table] do
				local row = sub:hair(id("styles_" .. kind .. len), {
					name = "Length " .. len, only = {}, add = "Add more", hint = "Look at the styles, take them out or add more.",
				}, function(style: any, on: any)
					HG.picked(lead, kind, len, style, on == true)
					show_lists(sheet, false)
				end)
				table.insert(sheet.lists, { row = row, kind = kind, len = len })
			end
			table.insert(below, sub)
		end
		show_lists(sheet, true)
	end
	page:show()
	for _, sub in below do
		sub:show()
	end
	table.insert(sheets, sheet)
end

function HG.add_pages(RaceMenu: any)
	HG.say = RaceMenu.say
	for _, lead in LEADS do
		add_sheet(RaceMenu, lead)
	end
	RaceMenu.on("opened", function(_: any)
		for _, sheet in sheets do
			sheet.before = nil
		end
		show_settings()
		for _, sheet in sheets do
			before(sheet)
		end
	end)
	RaceMenu.on("closed", function(_: any)
		flush()
		for _, sheet in sheets do
			sheet.before = nil
		end
		show_settings()
	end)
end

function HG.forget_test()
	test, wanted, ending = nil, nil, nil
end

function HG.tick(step: number)
	if next(unsaved) then
		unsaved_s += step
		if unsaved_s >= FLUSH_S then
			flush()
		end
	end
	if not sync() then
		return
	end
	if change then
		local ped, lead = played()
		if lead and lead.who == change.lead.who then
			finish_change(change, ped, step)
		else
			drop_change()
		end
		return
	end
	wait -= step
	if wait > 0.0 then
		return
	end
	wait = LOOK_S
	pass_time()
	look()
	run_test()
	show_pubic()
	keep()
	show_settings()
end

function HG.on_menu(payload: any)
	if type(payload) ~= "table" or type(payload.t) ~= "string" or (tonumber(payload.i) or 1) ~= 1 then
		return
	end
	local text = "\n" .. payload.t
	menu = string.find(text, "\nopen\t1", 1, true) ~= nil or string.find(text, "\nmode\toutfit", 1, true) ~= nil
	menu_used = menu_used or menu
end

-- The same from RaceMenu 0.19.0 on, which says it in words of its own.
function HG.on_opened(open: boolean)
	menu = open
	menu_used = menu_used or open
end

HG.reload = load_settings
HG.write = write_settings
HG.states = function(): { [string]: State }
	return states
end

if not HG.hooks.native and vise and vise.events and vise.on_tick then
	vise.events.on("racemenu.state", function(payload: any)
		HG.on_menu(payload)
	end)
	vise.events.on("racemenu.opened", function(_: any)
		HG.on_opened(true)
	end)
	vise.events.on("racemenu.closed", function(_: any)
		HG.on_opened(false)
	end)
	load_settings()
	-- RaceMenu brings this library. Without it the hair grows all the same; VISE loads this script again when it comes.
	local found, library = pcall(function(): any
		return require("racemenu") :: any
	end)
	if found and type(library) == "table" and library.page then
		local ok, err = pcall(HG.add_pages, library)
		if not ok then
			log("no settings page: " .. string.sub(tostring(err), 1, 200))
		end
	else
		log("no settings page: RaceMenu 0.19.0 or newer is not here")
	end
	local first = true
	vise.on_tick(function(dt: number)
		if not vise.native.available() then
			return
		end
		-- VISE drops a tick that fails until the script is loaded again.
		local ok, err = pcall(function()
			if first then
				first = false
				load_settings()
				write_settings()
			end
			HG.tick(if dt > 0.0 and dt < 0.25 then dt else 1.0 / 60.0)
		end)
		if not ok and not warned.tick then
			warned.tick = true
			log("error: " .. string.sub(tostring(err), 1, 200))
		end
	end)
	vise.on_unload(function(_: string)
		flush()
		drop_change()
	end)
	log("version " .. VERSION .. " loaded, " .. #STYLES .. " styles")
end

return HG
