-- Razers of Azeroth by DinX: bar layouts. A suggested layout for Blizzard's
-- action bars (4 bars of 12: the main bar and the three extra bars you see),
-- written to the action slots so it works whatever draws them (Blizzard,
-- ElvUI, Bartender4) and the Naga bar (slots 37-48) gets its share.
--   * the spells you know (highest rank), plus the macros and items already on
--     your bars, ranked: rotation first (Casters of Azeroth's rotation when it
--     is loaded, else a small table per class and spec), then in groups
--     (shocks, heals, cooldowns, totems per element, weapon buffs, utility,
--     out of combat), the most used on the easiest keys (main bar 1-6, the
--     Naga plate keys, main bar 7-12), the rest further away;
--   * locked slots keep what is on them;
--   * named layouts per character with a spec tag; spells are stored by ID
--     and name, so a rank learned later is used when you load;
--   * a new spell gets a suggested slot; it is placed only on your click.
-- Setting up the interface only: nothing here casts, targets, moves, chats or
-- trades. Actions change only out of combat, on a click (one click = one apply).
-- The panel and the new-spell note are in LayoutsUI.lua.
local _, ns = ...
local NoA = ns.NoA
local L = NoA.L

local B = NoA:NewModule("Layouts")

---------------------------------------------------------------------------
-- Safe calls: a failed or hidden ("secret") value counts as nothing
---------------------------------------------------------------------------
local function secret(v) return NoA.IsSecret and NoA.IsSecret(v) end
local function try(fn, ...)
	if type(fn) ~= "function" then return end
	local ok, a, b, c, d, e = pcall(fn, ...)
	if not ok then return end
	if secret(a) then a = nil end
	if secret(b) then b = nil end
	if secret(c) then c = nil end
	if secret(d) then d = nil end
	if secret(e) then e = nil end
	return a, b, c, d, e
end
B.Try = try

local function spellName(id)
	if type(id) ~= "number" then return end
	local n = C_Spell and try(C_Spell.GetSpellName, id)
	if not n and GetSpellInfo then n = try(GetSpellInfo, id) end
	return type(n) == "string" and n ~= "" and n or nil
end
B.SpellName = spellName

local function itemName(id)
	local n = C_Item and try(C_Item.GetItemNameByID, id)
	if not n and GetItemInfo then n = try(GetItemInfo, id) end
	return type(n) == "string" and n ~= "" and n or nil
end

---------------------------------------------------------------------------
-- Data: groups, their order (most used first) and what belongs in them
---------------------------------------------------------------------------
-- "rotation" is not a group of its own spells: rotation spells are taken out
-- of their group and go first, in rotation order
B.grouporder = { "rotation", "shock", "heal", "cooldown", "fire", "earth", "water", "air", "buff", "utility", "other", "items", "ooc" }
B.grouplabel = {
	rotation = "Rotation", shock = "Shocks", heal = "Heals", cooldown = "Cooldowns",
	fire = "Fire totems", earth = "Earth totems", water = "Water totems", air = "Air totems",
	buff = "Weapon buffs and shields", utility = "Utility and CC", other = "Other",
	items = "Items", ooc = "Out of combat",
}

local function set(group, list, into)
	for _, n in ipairs(list) do into[n] = group end
end
B.groupof = {}
do
	local g = B.groupof
	set("shock", { "Earth Shock", "Flame Shock", "Frost Shock" }, g)
	set("fire", { "Searing Totem", "Fire Nova Totem", "Magma Totem", "Flametongue Totem", "Frost Resistance Totem",
		"Totem of Wrath", "Fire Elemental Totem", "Call of the Elements" }, g)
	set("earth", { "Earthbind Totem", "Stoneskin Totem", "Stoneclaw Totem", "Strength of Earth Totem", "Tremor Totem",
		"Earth Elemental Totem" }, g)
	set("water", { "Healing Stream Totem", "Mana Spring Totem", "Poison Cleansing Totem", "Disease Cleansing Totem",
		"Fire Resistance Totem", "Mana Tide Totem", "Cleansing Totem" }, g)
	set("air", { "Grounding Totem", "Windfury Totem", "Grace of Air Totem", "Nature Resistance Totem", "Windwall Totem",
		"Tranquil Air Totem", "Wrath of Air Totem", "Sentry Totem" }, g)
	set("buff", { "Rockbiter Weapon", "Flametongue Weapon", "Frostbrand Weapon", "Windfury Weapon", "Earthliving Weapon",
		"Lightning Shield", "Water Shield" }, g)
	set("heal", { "Healing Wave", "Lesser Healing Wave", "Chain Heal", "Riptide", "Earth Shield", "Cure Poison",
		"Cure Disease", "Cleanse Spirit", "Healing Touch", "Rejuvenation", "Regrowth", "Lesser Heal", "Heal",
		"Greater Heal", "Flash Heal", "Renew", "Holy Light", "Flash of Light", "Cleanse", "Purify", "Remove Curse",
		"Remove Lesser Curse", "Abolish Poison", "Dispel Magic", "Health Funnel" }, g)
	set("cooldown", { "Elemental Mastery", "Nature's Swiftness", "Shamanistic Rage", "Feral Spirit", "Bloodlust", "Heroism",
		"Blood Fury", "Berserking", "Stoneform", "Will of the Forsaken", "Escape Artist", "Gift of the Naaru",
		"Arcane Torrent", "Every Man for Himself", "Perception", "Arcane Power", "Presence of Mind", "Icy Veins",
		"Evocation", "Inner Focus", "Power Infusion", "Innervate", "Barkskin" }, g)
	set("utility", { "Purge", "Wind Shear", "Hex", "Bind Elemental", "War Stomp", "Counterspell", "Polymorph",
		"Fear", "Psychic Scream", "Hibernate", "Entangling Roots", "Hammer of Justice", "Shadowmeld" }, g)
	set("ooc", { "Ghost Wolf", "Astral Recall", "Far Sight", "Water Walking", "Water Breathing", "Ancestral Spirit",
		"Resurrection", "Redemption", "Rebirth", "Revive", "Travel Form", "Aquatic Form", "Teleport: Stormwind",
		"Teleport: Ironforge", "Teleport: Darnassus", "Teleport: Orgrimmar", "Teleport: Undercity",
		"Teleport: Thunder Bluff", "Conjure Food", "Conjure Water", "Summon Felsteed", "Summon Warhorse",
		"First Aid", "Cooking", "Fishing", "Alchemy", "Blacksmithing", "Enchanting", "Engineering", "Leatherworking",
		"Tailoring", "Jewelcrafting", "Inscription", "Smelting", "Mining", "Herbalism", "Skinning", "Disenchant",
		"Find Herbs", "Find Minerals", "Find Treasure", "Basic Campfire", "Prospecting", "Milling", "Survey" }, g)
end

-- rotation spells per class and spec when Casters of Azeroth is not there to
-- ask (first = most used); class and spec in lower case
B.rotations = {
	shaman = {
		enhancement = { "Stormstrike", "Primal Strike", "Lava Lash", "Flame Shock", "Earth Shock", "Lightning Bolt",
			"Chain Lightning", "Searing Totem", "Magma Totem", "Fire Nova", "Feral Spirit", "Shamanistic Rage", "Wind Shear" },
		elemental = { "Lightning Bolt", "Flame Shock", "Lava Burst", "Earth Shock", "Chain Lightning", "Elemental Mastery",
			"Thunderstorm", "Searing Totem", "Fire Nova", "Wind Shear" },
		restoration = { "Healing Wave", "Lesser Healing Wave", "Chain Heal", "Riptide", "Earth Shield",
			"Healing Stream Totem", "Mana Spring Totem", "Nature's Swiftness", "Lightning Bolt", "Flame Shock", "Earth Shock" },
	},
}
-- the spec a class levels as when no talents are spent
B.defaultspec = { shaman = "enhancement" }
-- healer specs: the table's heals come before what Casters' rotation says solo
B.healers = { restoration = true, holy = true, discipline = true }

local HEARTHSTONE = 6948
B.HEARTHSTONE = HEARTHSTONE

---------------------------------------------------------------------------
-- Entries: { kind = "spell"|"item"|"macro"|"other", id, name }
---------------------------------------------------------------------------
-- one key per thing: a spell by name (every rank is the same spell)
function B.Key(e)
	if type(e) ~= "table" then return "" end
	if e.kind == "spell" then return "spell:" .. tostring(e.name or e.id) end
	if e.kind == "macro" then return "macro:" .. tostring(e.name or e.id) end
	return tostring(e.kind) .. ":" .. tostring(e.id)
end
local key = B.Key

function B.Same(a, b) return key(a) == key(b) end

-- the group of an entry (rotation is decided elsewhere)
function B:GroupOf(e)
	if type(e) ~= "table" then return "other" end
	if e.group then return e.group end
	if e.kind == "item" then
		if e.id == HEARTHSTONE then return "ooc" end
		local _, _, _, _, _, classID, subID = try(C_Item and C_Item.GetItemInfoInstant or GetItemInfoInstant, e.id)
		if classID == 0 and subID == 5 then return "ooc" end -- food and drink
		return "items"
	end
	if e.mount then return "ooc" end
	local g = e.name and self.groupof[e.name]
	if g then return g end
	if type(e.name) == "string" then
		if e.name:find(" Totem$") then return "fire" end
		if e.name:find(" Weapon$") then return "buff" end
	end
	return "other"
end

---------------------------------------------------------------------------
-- Spellbook: name -> the highest rank you know
---------------------------------------------------------------------------
local function rankOf(sub)
	return type(sub) == "string" and tonumber(sub:match("(%d+)")) or 0
end

-- book = { byname = { [name] = { name, id, rank, passive } }, list = { in book order } }
function B:ScanBook()
	local book = { byname = {}, list = {} }
	local function add(name, id, passive, sub)
		if type(name) ~= "string" or name == "" or type(id) ~= "number" then return end
		local r = rankOf(sub)
		local cur = book.byname[name]
		if not cur then
			cur = { name = name, id = id, rank = r, passive = passive and true or false }
			book.byname[name] = cur
			book.list[#book.list + 1] = cur
		elseif r > cur.rank or (r == cur.rank and id > cur.id) then
			cur.id, cur.rank = id, r
		end
	end
	if C_SpellBook and C_SpellBook.GetNumSpellBookSkillLines then
		local bank = Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player or 0
		local spellType = Enum and Enum.SpellBookItemType and Enum.SpellBookItemType.Spell
		local lines = try(C_SpellBook.GetNumSpellBookSkillLines) or 0
		for line = 1, lines do
			local info = try(C_SpellBook.GetSpellBookSkillLineInfo, line)
			if type(info) == "table" and not info.shouldHide and type(info.itemIndexOffset) == "number" then
				for i = info.itemIndexOffset + 1, info.itemIndexOffset + (info.numSpellBookItems or 0) do
					local item = try(C_SpellBook.GetSpellBookItemInfo, i, bank)
					if type(item) == "table" and item.spellID and (spellType == nil or item.itemType == spellType) and not item.isOffSpec then
						add(item.name or spellName(item.spellID), item.spellID, item.isPassive, item.subName)
					end
				end
			end
		end
	elseif GetNumSpellTabs then
		local book_ = BOOKTYPE_SPELL or "spell"
		for tab = 1, try(GetNumSpellTabs) or 0 do
			local _, _, offset, num = try(GetSpellTabInfo, tab)
			if type(offset) == "number" and type(num) == "number" then
				for i = offset + 1, offset + num do
					local kind, id = try(GetSpellBookItemInfo, i, book_)
					if kind == "SPELL" and type(id) == "number" then
						local name, sub = try(GetSpellBookItemName, i, book_)
						add(name or spellName(id), id, try(IsPassiveSpell, i, book_), sub)
					end
				end
			end
		end
	end
	return book
end

-- a saved spell with the rank you know now: by name (a higher rank learned
-- later wins), else the ID itself when you still know it; nil: not known
function B.Resolve(e, book)
	if type(e) ~= "table" then return end
	if e.kind == "spell" then
		local name = e.name or spellName(e.id)
		local b = name and book.byname[name]
		if not b and e.id then
			local n2 = spellName(e.id) -- the name in this client's language
			b = n2 and book.byname[n2]
		end
		if b then return { kind = "spell", id = b.id, name = b.name } end
		if e.id and (try(IsPlayerSpell, e.id) or try(IsSpellKnown, e.id)) then
			return { kind = "spell", id = e.id, name = name }
		end
		return
	elseif e.kind == "macro" then
		local idx = GetMacroIndexByName and try(GetMacroIndexByName, e.name or "")
		if type(idx) == "number" and idx > 0 then return { kind = "macro", id = idx, name = e.name } end
		return
	elseif e.kind == "item" then
		return { kind = "item", id = e.id, name = e.name or itemName(e.id) }
	end
end

---------------------------------------------------------------------------
-- The bars: which pages you see, and the slots from easy to far
---------------------------------------------------------------------------
-- page -> its name (page 1 = slots 1-12, page 6 = 61-72)
B.pagename = {
	[1] = "Main bar", [2] = "Bar 2", [3] = "Right bar", [4] = "Right bar 2",
	[5] = "Bottom right bar", [6] = "Bottom left bar",
}

local BLIZZARD = { "ActionButton", "MultiBarBottomLeftButton", "MultiBarBottomRightButton", "MultiBarRightButton",
	"MultiBarLeftButton", "BT4Button", "ElvUI_Bar1Button", "ElvUI_Bar2Button", "ElvUI_Bar3Button", "ElvUI_Bar4Button",
	"ElvUI_Bar5Button", "ElvUI_Bar6Button" }

local function actionOf(btn)
	if type(btn) ~= "table" then return end
	local a
	if rawget(btn, "_state_type") == "action" then a = rawget(btn, "_state_action") end
	if type(a) ~= "number" then a = rawget(btn, "action") end
	if type(a) ~= "number" and btn.GetAttribute then a = try(btn.GetAttribute, btn, "action") end
	return type(a) == "number" and a or nil
end
B.ActionOf = actionOf

-- the pages (1-6) with a button you can see, on any bar add-on: { [page] = true }
function B:VisiblePages()
	local seen = {}
	local function add(btn)
		if type(btn) ~= "table" or not btn.IsVisible or not try(btn.IsVisible, btn) then return end
		local a = actionOf(btn)
		if a and a >= 1 and a <= 72 then seen[math.floor((a - 1) / 12) + 1] = true end
	end
	for _, prefix in ipairs(BLIZZARD) do
		for i = 1, 12 do add(_G[prefix .. i]) end
	end
	if LibStub then
		for _, lib in ipairs({ "LibActionButton-1.0", "LibActionButton-1.0-ElvUI" }) do
			local l = LibStub(lib, true)
			if type(l) == "table" and type(l.GetAllButtons) == "function" then
				local ok, all = pcall(l.GetAllButtons, l)
				if ok and type(all) == "table" then for btn in pairs(all) do add(btn) end end
			end
		end
	end
	return seen
end

-- the main bar and three more: the ones you see first, the Naga's page first
-- when the Naga bar is on, then Blizzard's usual order
function B.ChoosePages(visible, nagaOn)
	local pages, have = { 1 }, { [1] = true }
	local order = nagaOn and { 4, 6, 5, 3, 2 } or { 6, 5, 3, 4, 2 }
	for pass = 1, 2 do
		for _, p in ipairs(order) do
			if #pages < 4 and not have[p] and (pass == 2 or visible[p]) then
				pages[#pages + 1] = p
				have[p] = true
			end
		end
	end
	return pages
end

-- the slots of the 4 bars, easiest first: { slot, tier, bar (1-4), pos (1-12) }
--   tier 1: main bar 1-6; tier 2: the Naga plate keys (nagaSlots, on page 4);
--   tier 3: main bar 7-12; tier 4, 5, 6: the other bars in order
function B.SlotOrder(pages, nagaSlots)
	local out, done = {}, {}
	local barOf = {}
	for i, p in ipairs(pages) do barOf[p] = i end
	local function push(slot, tier)
		if done[slot] then return end
		local p = math.floor((slot - 1) / 12) + 1
		if not barOf[p] then return end
		done[slot] = true
		out[#out + 1] = { slot = slot, tier = tier, bar = barOf[p], pos = (slot - 1) % 12 + 1 }
	end
	for s = 1, 6 do push(s, 1) end
	for _, s in ipairs(nagaSlots or {}) do push(s, 2) end
	for s = 7, 12 do push(s, 3) end
	for i = 2, #pages do
		local first = (pages[i] - 1) * 12
		for s = first + 1, first + 12 do push(s, 2 + i) end
	end
	return out
end

-- the Naga plate's plain keys, as action slots (37 + button - 1), when the Naga bar is on
function B:NagaSlots()
	local Nm, c = NoA.Naga, NoA.char
	if not (Nm and c and c.bar and Nm.Plate) then return {} end
	local ok, plate = pcall(Nm.Plate, Nm)
	if not ok or type(plate) ~= "table" then return {} end
	local first = Nm.SLOTS and Nm.SLOTS[1] or 37
	local out = {}
	for i, k in ipairs(plate.keys or {}) do
		if k then out[#out + 1] = first + i - 1 end
	end
	return out
end

-- pages, slot order and the Naga slots as they are now
function B:Bars()
	local naga = self:NagaSlots()
	local pages = B.ChoosePages(self:VisiblePages(), #naga > 0)
	return { pages = pages, order = B.SlotOrder(pages, naga), naga = naga }
end

---------------------------------------------------------------------------
-- Reading the bars
---------------------------------------------------------------------------
function B:ReadSlot(slot)
	if not HasAction or not try(HasAction, slot) then return end
	local kind, id, sub = try(GetActionInfo, slot)
	if kind == "spell" and type(id) == "number" then
		return { kind = "spell", id = id, name = spellName(id) }
	elseif kind == "item" and id then
		return { kind = "item", id = id, name = itemName(id) }
	elseif kind == "macro" and id then
		local name = try(GetMacroInfo, id)
		if type(name) == "string" then return { kind = "macro", id = id, name = name } end
		return { kind = "other", what = "macro", id = id }
	elseif kind then
		-- a flyout, equipment set, companion, ...: we leave these where they are
		return { kind = "other", what = kind, id = id, sub = sub }
	end
end

-- slot -> entry, for the slots in order (an order list or the 4 bars)
function B:Snapshot(order)
	local out = {}
	for _, s in ipairs(order or self:Bars().order) do out[s.slot] = self:ReadSlot(s.slot) end
	return out
end

-- a copy you can save: { [slot] = { kind, id, name } } (other kinds are left out)
function B.Strip(slots)
	local out = {}
	for s, e in pairs(slots) do
		if type(e) == "table" and (e.kind == "spell" or e.kind == "item" or e.kind == "macro") then
			out[s] = { kind = e.kind, id = e.id, name = e.name }
		end
	end
	return out
end

---------------------------------------------------------------------------
-- Rotation: Casters of Azeroth's own rules, asked with a few made-up fights
---------------------------------------------------------------------------
-- the spec as a lower-case key ("enhancement") and its name
function B:Spec()
	local class = select(2, UnitClass("player"))
	class = type(class) == "string" and class:lower() or ""
	local c = NoA:Casters()
	if c and type(c.GetSpec) == "function" then
		local ok, def, k = pcall(c.GetSpec, c)
		if ok and type(k) == "string" then
			return k:lower(), type(def) == "table" and def.name or k, type(def) == "table" and def or nil
		end
	end
	-- the talent tree with the most points
	local best, most = nil, 0
	for tab = 1, 3 do
		local a, b, cc, d, e = try(GetTalentTabInfo, tab)
		local name, pts
		if type(a) == "number" then name, pts = b, e else name, pts = a, cc end
		if type(name) == "string" and type(pts) == "number" and pts > most then best, most = name, pts end
	end
	if best then return best:lower(), best end
	local d = self.defaultspec[class]
	if d then return d, d:sub(1, 1):upper() .. d:sub(2) end
	return "", ""
end

-- made-up fights to ask the rotation with (lower-case keys: plain data)
B.probes = {
	{ incombat = true, boss = true, attackers = 2 },
	{ incombat = false },
	{ incombat = true, aoe = true, nearby = 4, attackers = 4 },
	{ incombat = true, moving = true },
	{ incombat = true, low = true, kick = true },
}

local function probeCtx(book, v)
	local function known(_, n) local b = book.byname[n] return b ~= nil and not b.passive end
	local function no() return false end
	local function yes() return true end
	local function zero() return 0 end
	return {
		now = GetTime and GetTime() or 0, level = 60, inCombat = v.incombat and true or false, hostile = true,
		targetHealthPct = 1, targetIsBoss = v.boss or false, healthPct = v.low and 0.3 or 1, healthKnown = true,
		manaPct = 1, manaKnown = true, moving = v.moving or false, nearby = v.nearby or 1, attackers = v.attackers or 1,
		autoAoe = false, aoe = v.aoe or false, targetingMe = true, channeling = false, castRemaining = 0, wait = 0,
		fallTime = 0, targetCasting = v.kick and "?" or nil, targetInterruptible = v.kick or false,
		Known = known, Ready = known, CooldownRemaining = zero, Buff = no, Missing = yes, BuffRemaining = zero,
		Debuff = no, DebuffRemaining = zero, InRange = yes,
	}
end

-- the rotation's spells, most used first (only ones you know); nil without Casters
function B:ProbeRotation(def, book)
	if type(def) ~= "table" or type(def.rotation) ~= "function" then return end
	local out, seen = {}, {}
	local function add(_, name)
		local b = type(name) == "string" and book.byname[name]
		if b and not b.passive and not seen[name] then
			seen[name] = true
			out[#out + 1] = name
		end
	end
	for _, v in ipairs(self.probes) do pcall(def.rotation, probeCtx(book, v), {}, add) end
	return out
end

-- the rotation list for this character: Casters' rotation, completed with the table
function B:Rotation(book, spec, def)
	local class = select(2, UnitClass("player"))
	class = type(class) == "string" and class:lower() or ""
	local tbl = self.rotations[class] and self.rotations[class][spec] or {}
	local probed = self:ProbeRotation(def, book) or {}
	local first, second = probed, tbl
	if self.healers[spec] then first, second = tbl, probed end
	local out, seen = {}, {}
	for _, list in ipairs({ first, second }) do
		for _, n in ipairs(list) do
			local b = book.byname[n]
			if b and not b.passive and not seen[n] then
				seen[n] = true
				out[#out + 1] = n
			end
		end
	end
	return out, #probed > 0
end

---------------------------------------------------------------------------
-- The pool: everything that could go on the bars, ranked
---------------------------------------------------------------------------
-- a favourite (or the first) mount you can use, as a spell
local function mountSpell()
	local J = C_MountJournal
	if not (J and J.GetMountIDs and J.GetMountInfoByID) then return end
	local ids = try(J.GetMountIDs)
	if type(ids) ~= "table" then return end
	local first
	for _, mid in ipairs(ids) do
		local ok, name, sid, _, _, usable, _, fav, _, _, hide, collected = pcall(J.GetMountInfoByID, mid)
		if ok and collected and usable and not hide and type(sid) == "number" and not secret(name) then
			local e = { kind = "spell", id = sid, name = name, mount = true }
			if fav then return e end
			first = first or e
		end
	end
	return first
end

-- pool = list of { kind, id, name, group, rank } in order: rotation first (by
-- rotation rank), then each group in grouporder (book order inside a group)
-- book: B:ScanBook(); rotation: names; current: slot -> entry (what is on the bars now)
-- extras: more entries (hearthstone, mount)
function B:Pool(book, rotation, current, extras)
	local seen, all = {}, {}
	local function take(e)
		if type(e) ~= "table" or (e.kind ~= "spell" and e.kind ~= "item" and e.kind ~= "macro") then return end
		local k = key(e)
		if seen[k] then return end
		seen[k] = true
		all[#all + 1] = e
	end
	for _, b in ipairs(book.list) do
		if not b.passive then take({ kind = "spell", id = b.id, name = b.name }) end
	end
	-- macros and items on your bars (and spells the book does not list, e.g. a mount)
	local slots = {}
	for s in pairs(current or {}) do slots[#slots + 1] = s end
	table.sort(slots)
	for _, s in ipairs(slots) do
		local e = current[s]
		if type(e) == "table" and e.kind == "spell" and e.name and book.byname[e.name] then
			-- on the bars already: the book's entry (its best rank) is in the pool
		elseif type(e) == "table" then
			take({ kind = e.kind, id = e.id, name = e.name })
		end
	end
	for _, e in ipairs(extras or {}) do take(e) end

	local rot = {}
	for i, n in ipairs(rotation or {}) do rot[n] = i end
	local byGroup = {}
	for _, g in ipairs(self.grouporder) do byGroup[g] = {} end
	for _, e in ipairs(all) do
		local r = e.kind == "spell" and e.name and rot[e.name]
		if r then
			e.group, e.rank = "rotation", r
		else
			e.group = self:GroupOf(e)
		end
		local list = byGroup[e.group] or byGroup.other
		list[#list + 1] = e
	end
	table.sort(byGroup.rotation, function(a, b) return a.rank < b.rank end)
	local out = {}
	for _, g in ipairs(self.grouporder) do
		for _, e in ipairs(byGroup[g]) do out[#out + 1] = e end
	end
	return out
end

-- hearthstone (when you carry one) and a mount
function B:Extras()
	local out = {}
	local n = try(C_Item and C_Item.GetItemCount or GetItemCount, HEARTHSTONE)
	if type(n) == "number" and n > 0 then out[#out + 1] = { kind = "item", id = HEARTHSTONE, name = itemName(HEARTHSTONE) } end
	local m = mountSpell()
	if m then out[#out + 1] = m end
	return out
end

---------------------------------------------------------------------------
-- The plan: pool -> slots
---------------------------------------------------------------------------
-- order: B.SlotOrder(...); current: slot -> entry; locks: { [slot] = true }
-- Locked slots, and slots with something we cannot place (a flyout, an
-- equipment set), keep what is on them. The easy slots (tiers 1-3) take the
-- pool in order; on the other bars a group stays together: one that does not
-- fit in the rest of a bar starts on the next bar, when there is room for that.
-- Returns { slots = { [slot] = entry }, left = { entries that did not fit } }
function B.Plan(pool, order, current, locks)
	current, locks = current or {}, locks or {}
	local out, taken = {}, {}
	local free = {}
	for _, s in ipairs(order) do
		local have = current[s.slot]
		if locks[s.slot] or (type(have) == "table" and have.kind == "other") then
			out[s.slot] = have
			if have then taken[key(have)] = true end
		else
			free[#free + 1] = s
		end
	end
	local seq = {}
	for _, e in ipairs(pool) do
		if not taken[key(e)] then seq[#seq + 1] = e end
	end
	local left = {}
	local p = 1 -- the next free slot
	local prevGroup
	for i, e in ipairs(seq) do
		local s = free[p]
		if not s then
			left[#left + 1] = e
		else
			if s.tier >= 4 and e.group ~= prevGroup then
				-- a new group on the far bars: keep it on one bar when it fits
				local size = 0
				for j = i, #seq do if seq[j].group == e.group then size = size + 1 else break end end
				local roomHere, q = 0, p
				while free[q] and free[q].bar == s.bar do roomHere, q = roomHere + 1, q + 1 end
				local nextStart = q
				local roomNext = 0
				while free[q] and free[q].bar == (free[nextStart] and free[nextStart].bar) do roomNext, q = roomNext + 1, q + 1 end
				local stillToPlace = #seq - i + 1
				local freeAfterJump = #free - nextStart + 1
				if size > roomHere and size <= roomNext and freeAfterJump >= stillToPlace then
					p = nextStart
					s = free[p]
				end
			end
			out[s.slot] = e
			p = p + 1
			prevGroup = e.group
		end
	end
	return { slots = out, left = left }
end

-- what changes: list of { slot, have, want } (only slots in order)
function B.Diff(order, current, wanted)
	local out = {}
	for _, s in ipairs(order) do
		local have, want = current[s.slot], wanted[s.slot]
		if not B.Same(have, want) then out[#out + 1] = { slot = s.slot, have = have, want = want } end
	end
	return out
end

-- lock or unlock a slot in a proposal: a locked slot shows what is on it now;
-- the thing it showed goes where that one was in the proposal (other swaps stay)
function B.ToggleLock(proposal, current, locks, slot)
	if locks[slot] then
		locks[slot] = nil
		return false
	end
	locks[slot] = true
	local now, shown = current[slot], proposal[slot]
	if not B.Same(now, shown) then
		for s, e in pairs(proposal) do
			if s ~= slot and now and B.Same(e, now) and not locks[s] then
				proposal[s] = shown
				break
			end
		end
		proposal[slot] = now
	end
	return true
end

-- swap two slots in a proposal (not when one of them is locked)
function B.Swap(proposal, locks, a, b)
	if a == b or locks[a] or locks[b] then return false end
	proposal[a], proposal[b] = proposal[b], proposal[a]
	return true
end

---------------------------------------------------------------------------
-- Saved state (per character): NoA.char.layouts
--   locks = { [slot] = true }, saved = { { name, spec, specName, class, time, before, slots } },
--   newspells = true (suggest a place for a new spell)
---------------------------------------------------------------------------
B.MAX_BEFORE = 5

function B:Cfg()
	local c = NoA.char
	if type(c.layouts) ~= "table" then c.layouts = {} end
	local t = c.layouts
	if type(t.locks) ~= "table" then t.locks = {} end
	if type(t.saved) ~= "table" then t.saved = {} end
	if t.newspells == nil then t.newspells = true end
	return t
end

-- save slots under a name with the spec tag; returns the layout
function B:Save(name, slots, before)
	local t = self:Cfg()
	local spec, specName = self:Spec()
	local lay = { name = name, spec = spec, specName = specName, class = select(2, UnitClass("player")),
		time = time and time() or 0, before = before or nil, slots = B.Strip(slots) }
	table.insert(t.saved, 1, lay)
	-- keep the newest few "Before" layouts
	local n = 0
	for i = #t.saved, 1, -1 do
		if t.saved[i].before then
			n = n + 1
		end
	end
	for i = #t.saved, 1, -1 do
		if n <= self.MAX_BEFORE then break end
		if t.saved[i].before then
			table.remove(t.saved, i)
			n = n - 1
		end
	end
	return lay
end

function B:Find(lay)
	for i, l in ipairs(self:Cfg().saved) do if l == lay then return i end end
end

function B:Rename(lay, name)
	if type(name) ~= "string" then return false end
	name = name:match("^%s*(.-)%s*$")
	if name == "" or not self:Find(lay) then return false end
	lay.name = name
	lay.before = nil -- a renamed "Before" is kept as your own layout
	return true
end

function B:Delete(lay)
	local i = self:Find(lay)
	if i then table.remove(self:Cfg().saved, i) return true end
	return false
end

-- the newest "Before" layout (one-click undo)
function B:LastBefore()
	for _, l in ipairs(self:Cfg().saved) do if l.before then return l end end
end

-- a saved layout as a proposal, ranks as you know them now:
-- proposal (slot -> entry), missing (entries you do not know any more)
function B:LoadSlots(lay, book)
	book = book or self:ScanBook()
	local out, missing = {}, {}
	for s, e in pairs(lay.slots or {}) do
		local r = B.Resolve(e, book)
		if r then out[tonumber(s) or s] = r else missing[#missing + 1] = e end
	end
	return out, missing
end

---------------------------------------------------------------------------
-- Applying: out of combat, on a click, one slot after the other
---------------------------------------------------------------------------
local function toCursor(e)
	if e.kind == "spell" then
		if C_Spell and C_Spell.PickupSpell then return pcall(C_Spell.PickupSpell, e.id) end
		if PickupSpell then return pcall(PickupSpell, e.id) end
	elseif e.kind == "item" then
		if C_Item and C_Item.PickupItem then return pcall(C_Item.PickupItem, e.id) end
		if PickupItem then return pcall(PickupItem, e.id) end
	elseif e.kind == "macro" then
		if PickupMacro then return pcall(PickupMacro, e.name or e.id) end
	end
	return false
end

-- put the wanted entries on the slots of order; locked and "other" slots are
-- left alone. Saves the bars as "Before <time>" first. Returns placed, failed
-- and "aborted" when a fight stopped it (placed = nil, 0, reason when it did not run).
function B:Apply(wanted, order, why)
	if InCombatLockdown() then return nil, 0, "combat" end
	if not (PlaceAction and PickupAction) then return nil, 0, "api" end
	order = order or self:Bars().order
	local locks = self:Cfg().locks
	local current = self:Snapshot(order)
	local todo = 0
	for _, x in ipairs(B.Diff(order, current, wanted)) do
		if not (locks[x.slot] or (type(x.have) == "table" and x.have.kind == "other")) then todo = todo + 1 end
	end
	if todo == 0 then return 0, 0 end
	self:Save(L["Before %s"]:format(date and date("%H:%M") or "?"), current, true)
	self.abort = false
	self.applying = true
	local placed, failed = 0, 0
	try(ClearCursor)
	for _, s in ipairs(order) do
		if self.abort or InCombatLockdown() then break end
		local slot = s.slot
		local have, want = current[slot], wanted[slot]
		local fixed = locks[slot] or (type(have) == "table" and have.kind == "other")
		if not fixed and not B.Same(have, want) then
			if want then
				local ok = toCursor(want)
				if ok and GetCursorInfo and try(GetCursorInfo) then
					try(PlaceAction, slot)
					placed = placed + 1
				else
					failed = failed + 1
				end
			else
				try(PickupAction, slot) -- take it off ...
				placed = placed + 1
			end
			try(ClearCursor) -- ... and let go of what was there
		end
	end
	try(ClearCursor)
	self.applying = false
	local aborted = self.abort
	self.abort = false
	NoA:Fire("LAYOUT_APPLIED", why)
	if aborted then return placed, failed, "aborted" end
	return placed, failed
end

---------------------------------------------------------------------------
-- The suggestion for this character: proposal, plan and what goes with it
---------------------------------------------------------------------------
function B:Suggest()
	local bars = self:Bars()
	local book = self:ScanBook()
	local spec, specName, def = self:Spec()
	local rotation, fromCasters = self:Rotation(book, spec, def)
	-- what is on all your bars (the 4 used here and the rest) for macros and items
	local all = {}
	for slot = 1, 72 do all[slot] = self:ReadSlot(slot) end
	local current = {}
	for _, s in ipairs(bars.order) do current[s.slot] = all[s.slot] end
	local pool = self:Pool(book, rotation, all, self:Extras())
	local plan = B.Plan(pool, bars.order, current, self:Cfg().locks)
	return {
		bars = bars, book = book, spec = spec, specName = specName, rotation = rotation, fromCasters = fromCasters,
		current = current, proposal = plan.slots, left = plan.left,
	}
end

---------------------------------------------------------------------------
-- A new spell: where it would go (it is placed only on your click)
---------------------------------------------------------------------------
-- the best empty slot for an entry: rotation spells the easiest one, others
-- next to their group, else on the far bars (out of combat: the farthest)
function B.SpotFor(e, group, order, current, locks, groupOf)
	locks = locks or {}
	local empty = {}
	for i, s in ipairs(order) do
		if not current[s.slot] and not locks[s.slot] then empty[#empty + 1] = { s = s, i = i } end
	end
	if #empty == 0 then return end
	if group == "rotation" then return empty[1].s.slot end
	-- next to one of its group, on the same bar
	local best, dist
	for _, x in ipairs(empty) do
		for _, s in ipairs(order) do
			local have = current[s.slot]
			if have and s.bar == x.s.bar and groupOf(have) == group then
				local d = math.abs(s.pos - x.s.pos)
				if not dist or d < dist then best, dist = x.s.slot, d end
			end
		end
	end
	if best then return best end
	if group == "ooc" then return empty[#empty].s.slot end
	for _, x in ipairs(empty) do
		if x.s.tier >= 4 then return x.s.slot end
	end
	return empty[1].s.slot
end

-- names you knew before: a new name is a new spell, a known name a new rank
function B:Baseline(book)
	local out = {}
	for n in pairs(book.byname) do out[n] = true end
	return out
end

-- the spells that are new since the baseline and not on any bar: entries
-- (a new rank changes nothing: the client upgrades the spell on your bars)
function B:NewSpells(book, baseline)
	local out = {}
	if not baseline then return out end
	local onBars = {}
	for slot = 1, 180 do
		local e = self:ReadSlot(slot)
		if e and e.name then onBars[e.name] = true end
	end
	for _, b in ipairs(book.list) do
		if not baseline[b.name] and not b.passive and not onBars[b.name] then
			out[#out + 1] = { kind = "spell", id = b.id, name = b.name }
		end
	end
	return out
end

-- place one entry on one slot (the new-spell note): only out of combat, only
-- when the slot is still empty
function B:PlaceOne(e, slot)
	if InCombatLockdown() then return nil, "combat" end
	if not (PlaceAction and e and slot) then return nil, "api" end
	if self:ReadSlot(slot) then return nil, "taken" end
	try(ClearCursor)
	local ok = toCursor(e)
	if not (ok and GetCursorInfo and try(GetCursorInfo)) then try(ClearCursor) return nil, "pickup" end
	try(PlaceAction, slot)
	try(ClearCursor)
	return true
end

-- the name of a slot: "Main bar 3", "Right bar 2 (Naga 4)"
function B:SlotLabel(slot, bars)
	local page = math.floor((slot - 1) / 12) + 1
	local pos = (slot - 1) % 12 + 1
	local text = L[self.pagename[page] or "Bar"] .. " " .. pos
	for i, s in ipairs((bars and bars.naga) or {}) do
		if s == slot then
			local Nm = NoA.Naga
			local ok, plate = pcall(Nm.Plate, Nm)
			local k = ok and type(plate) == "table" and plate.keys[slot - (Nm.SLOTS and Nm.SLOTS[1] or 37) + 1]
			text = text .. " (Naga " .. (k and Nm.PrettyKey and Nm.PrettyKey(k) or tostring(i)) .. ")"
		end
	end
	return text
end

---------------------------------------------------------------------------
-- Events
---------------------------------------------------------------------------
function B:CheckNew()
	self.pendingCheck = nil
	local book = self:ScanBook()
	if not next(book.byname) then return end
	if not self.baseline then
		self.baseline = self:Baseline(book)
		return
	end
	local new = self:NewSpells(book, self.baseline)
	self.baseline = self:Baseline(book)
	-- a talent swap or a new character loads many at once: that is not "learned"
	if #new == 0 or #new > 5 or not self:Cfg().newspells then return end
	local bars = self:Bars()
	local current = self:Snapshot(bars.order)
	local spec, _, def = self:Spec()
	local rot = {}
	for i, n in ipairs(self:Rotation(book, spec, def)) do rot[n] = i end
	for _, e in ipairs(new) do
		local group = rot[e.name] and "rotation" or self:GroupOf(e)
		local slot = B.SpotFor(e, group, bars.order, current, self:Cfg().locks, function(x) return self:GroupOf(x) end)
		if slot then current[slot] = e end -- two new spells do not get the same slot
		if self.Notify then self:Notify(e, slot, bars) end
	end
end

function B:ScheduleCheck()
	if self.pendingCheck then return end
	self.pendingCheck = true
	if C_Timer and C_Timer.After then
		C_Timer.After(0.5, function() self:CheckNew() end)
	else
		self:CheckNew()
	end
end

function B:OnEnable()
	self:Cfg()
	local book = self:ScanBook()
	if next(book.byname) then self.baseline = self:Baseline(book) end
	NoA:On("LEARNED_SPELL_IN_TAB", function() self:ScheduleCheck() end)
	NoA:On("SPELLS_CHANGED", function() self:ScheduleCheck() end)
	-- a fight starts: stop an apply that is running, and change nothing until it ends
	NoA:On("PLAYER_REGEN_DISABLED", function()
		if self.applying then self.abort = true end
		if self.OnCombat then self:OnCombat(true) end
	end)
	NoA:On("PLAYER_REGEN_ENABLED", function()
		if self.OnCombat then self:OnCombat(false) end
	end)
end
