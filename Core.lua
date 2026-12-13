-- Razers of Azeroth by DinX: Razer support for the "of Azeroth" family (it was
-- Nagas of Azeroth). The Naga (12, 6 or 2 button side plate: Naga.lua) and the
-- Tartarus (19 keys and a Hypershift layer: Tartarus.lua), each with its own bar,
-- so both can be used at once; a test screen, the key map and its export.
-- The saved variables keep their old names (NagasOfAzerothDB, NagasOfAzerothCharDB). Your own key
-- presses only: one press is one cast, the add-on never casts by itself.
local ADDON, ns = ...

local NoA = CreateFrame("Frame", "NagasOfAzerothCore")
ns.NoA = NoA
_G.RazersOfAzeroth = NoA
_G.NagasOfAzeroth = NoA -- the old name: Casters and Healers look for it

NoA.version = (C_AddOns and C_AddOns.GetAddOnMetadata or GetAddOnMetadata)(ADDON, "Version") or "?"
NoA.modules = {}

local accountDefaults = {
	language = "auto",   -- "auto" follows Casters of Azeroth, else the game
	font = "roboto",
	fontOutline = false,
	uiScale = 1,         -- used when Casters of Azeroth is not loaded
}
local charDefaults = {
	plate = "none",      -- "none", "12" (3 wide x 4 high), "6" (2 x 3) or "2" (mouse 4 above 5)
	keyset = "standard", -- which keys the Synapse buttons send: "standard" (1..9, 0, -, =), "numpad" or "learned"
	learned = {},        -- the learn mode's keys per plate: learned["6"] = { [1] = "NUMPAD1", ... } (Synapse button number -> key)
	shiftLayer = "auto", -- the Shift page: "auto" (off with numpad keys, NumLock eats Shift), true or false
	bar = true,          -- a bar laid out like the plate, with the plate's keys bound to it
	layers = true,       -- Shift, Ctrl and Alt switch the bar to pages 2, 3 and 4
	rotationKey = true,  -- the Naga key of the spell Casters' rotation helper suggests, and its button glows
	blockPaging = true,  -- Shift + a plate key does not switch Blizzard's action bar page
	syncHealers = true,  -- Healers of Azeroth's hover keys use the same plate
	locked = true,       -- the bar can be dragged when unlocked (follows Casters when it is loaded)
	points = {},
	-- map = { ... }     -- the Naga map for the website (Map.lua), rewritten out of combat
}

local function merge(dst, src)
	for k, v in pairs(src) do
		if type(v) == "table" then
			if type(dst[k]) ~= "table" then dst[k] = {} end
			merge(dst[k], v)
		elseif dst[k] == nil then
			dst[k] = v
		end
	end
end

function NoA:Print(...)
	print("|cff69ccf0Razers of Azeroth|r:", ...)
end

local handlers = {}
function NoA:On(event, fn)
	if not handlers[event] then
		handlers[event] = {}
		local ok = pcall(self.RegisterEvent, self, event)
		if not ok then handlers[event] = nil return end
	end
	table.insert(handlers[event], fn)
end

NoA:SetScript("OnEvent", function(_, event, ...)
	local list = handlers[event]
	if list then
		for i = 1, #list do list[i](event, ...) end
	end
end)

function NoA:NewModule(name)
	local m = { name = name }
	self.modules[#self.modules + 1] = m
	self[name] = m
	return m
end

local callbacks = {}
function NoA:Listen(msg, fn)
	callbacks[msg] = callbacks[msg] or {}
	table.insert(callbacks[msg], fn)
end
function NoA:Fire(msg, ...)
	for _, fn in ipairs(callbacks[msg] or {}) do fn(...) end
end

local issecret = issecretvalue or function() return false end
NoA.IsSecret = issecret

-- Run fn now, or as soon as combat ends (secure frames can't change in combat).
local afterCombat = {}
function NoA:OutOfCombat(key, fn)
	if not InCombatLockdown() then fn() else afterCombat[key] = fn end
end
NoA:On("PLAYER_REGEN_ENABLED", function()
	for k, fn in pairs(afterCombat) do
		afterCombat[k] = nil
		fn()
	end
end)

---------------------------------------------------------------------------
-- The other add-ons of the family (all optional)
---------------------------------------------------------------------------
function NoA:Casters()
	local c = _G.CastersOfAzeroth or _G.CasterKit
	if type(c) == "table" and type(c.char) == "table" then return c end
end

-- Healers of Azeroth and its Bindings module, when it is loaded and ready
function NoA:Healers()
	local h = _G.HealersOfAzeroth
	if type(h) ~= "table" or type(h.char) ~= "table" then return end
	local B = h.Bindings
	if type(B) ~= "table" or type(B.Plate) ~= "function" or type(B.SetPlate) ~= "function" then return end
	return h, B
end

function NoA:FramesLocked()
	local c = self:Casters()
	if c and type(c.char.bars) == "table" then return c.char.bars.locked ~= false end
	return self.char.locked ~= false
end

function NoA:SetFramesLocked(locked)
	self.char.locked = locked
	local c = self:Casters()
	if c and type(c.char.bars) == "table" then
		c.char.bars.locked = locked
		if c.Fire then c:Fire("SETTINGS", "bars") end
	end
	self:Fire("SETTINGS", "bars")
end

-- choose a Naga side plate: "none", "12", "6" or "2" (the bar follows out of combat)
function NoA:SetPlate(plate)
	if not (self.Naga and self.Naga.PLATES[plate]) and plate ~= "none" then return end
	self.char.plate = plate
	self:Fire("SETTINGS", "naga")
end

-- choose the keys the Synapse buttons send: "standard", "numpad" or "learned"
-- (the Shift page goes back to automatic: off with numpad keys)
function NoA:SetKeyset(keyset)
	if keyset ~= "standard" and keyset ~= "numpad" and keyset ~= "learned" then return end
	self.char.keyset = keyset
	self.char.shiftLayer = "auto"
	self:Fire("SETTINGS", "naga")
end

---------------------------------------------------------------------------
-- Public API for the family (Casters' rotation hint)
---------------------------------------------------------------------------
-- "7" or "Shift 7" for a spell on the Naga bar, plus its button and page; nil when it is not there
function NoA:KeyFor(name)
	if self.Naga then return self.Naga:KeyFor(name) end
end

-- glow the Naga button that holds this spell (nil: no glow); returns its key text
function NoA:Glow(name)
	if self.Naga then return self.Naga:Suggest(name) end
end

---------------------------------------------------------------------------
-- Startup
---------------------------------------------------------------------------
-- the plate and bar settings Casters of Azeroth kept before (once, for a new character)
local function migrate(char)
	local old = type(CasterKitCharDB) == "table" and CasterKitCharDB.naga
	if type(old) ~= "table" then return end
	for _, k in ipairs({ "plate", "bar", "layers", "rotationKey" }) do
		if old[k] ~= nil then char[k] = old[k] end
	end
	local pts = type(CasterKitCharDB.points) == "table" and CasterKitCharDB.points.naga
	if type(pts) == "table" then
		char.points = char.points or {}
		char.points.bar = pts
	end
end

NoA:On("ADDON_LOADED", function(_, name)
	if name ~= ADDON then return end
	local fresh = type(NagasOfAzerothCharDB) ~= "table"
	NagasOfAzerothDB = type(NagasOfAzerothDB) == "table" and NagasOfAzerothDB or {}
	NagasOfAzerothCharDB = type(NagasOfAzerothCharDB) == "table" and NagasOfAzerothCharDB or {}
	if fresh then migrate(NagasOfAzerothCharDB) end
	merge(NagasOfAzerothDB, accountDefaults)
	merge(NagasOfAzerothCharDB, charDefaults)
	NoA.db = NagasOfAzerothDB
	NoA.char = NagasOfAzerothCharDB
	NoA.charDefaults = charDefaults
	local c = NoA:Casters()
	NoA.Style:LoadFont(c and c.db or NoA.db)
	for _, m in ipairs(NoA.modules) do
		if m.OnInit then pcall(m.OnInit, m) end
	end
end)

NoA:On("PLAYER_LOGIN", function()
	for _, m in ipairs(NoA.modules) do
		if m.OnEnable then
			local ok, err = pcall(m.OnEnable, m)
			if not ok then NoA:Print("|cffff5555" .. m.name .. ":|r " .. tostring(err)) end
		end
	end
	local c = NoA:Casters()
	if c and c.Listen then
		c:Listen("SETTINGS", function(group)
			if group == "bars" and NoA.Style then NoA.Style:UpdateMovers() end
		end)
	end
	if NoA.Style then NoA.Style:UpdateMovers() end
end)

---------------------------------------------------------------------------
-- Slash commands: /razer, and the old /naga and /noa (Casters forwards /coa naga here)
---------------------------------------------------------------------------
SLASH_NAGASOFAZEROTH1 = "/razer"
SLASH_NAGASOFAZEROTH2 = "/razers"
SLASH_NAGASOFAZEROTH3 = "/naga"
SLASH_NAGASOFAZEROTH4 = "/noa"
SLASH_NAGASOFAZEROTH5 = "/nagasofazeroth"
SlashCmdList.NAGASOFAZEROTH = function(msg)
	msg = (msg or ""):lower():match("^%s*(.-)%s*$")
	local L = NoA.L
	if msg == "" or msg == "config" or msg == "settings" then
		NoA:OpenSettings()
	elseif msg == "map" or msg == "kaart" then
		NoA.Map:Toggle()
	elseif msg == "test" then
		NoA.Naga:ToggleTest()
	elseif msg == "bars" or msg == "layout" or msg == "layouts" or msg == "balken" then
		NoA.Layouts:Open()
	elseif msg == "bars undo" or msg == "balken undo" or msg == "undo" then
		NoA.Layouts:Undo()
	elseif msg == "lock" or msg == "unlock" then
		NoA:SetFramesLocked(msg == "lock")
		NoA:Print(msg == "lock" and L["Frames locked."] or L["Frames unlocked: drag the Razer bar, type /razer lock when done."])
	else
		NoA:Print(L["/razer: settings. /razer map: the key map. /razer test: the test screen. /razer bars: bar layouts (/razer bars undo). /razer unlock: move the bar."])
	end
end

do
	local f = CreateFrame("Frame")
	f:RegisterEvent("ADDON_ACTION_BLOCKED")
	f:RegisterEvent("ADDON_ACTION_FORBIDDEN")
	f:SetScript("OnEvent", function(_, _, addon, func)
		if addon ~= ADDON then return end
		C_Timer.After(3, function() NoA:Print("|cffff5555blocked:|r " .. tostring(func)) end)
	end)
end

---------------------------------------------------------------------------
-- Without Casters of Azeroth: one lock for all Addons of Azeroth.
-- /azeroth unlock (or the unlock of any one of them) frees every frame to
-- drag; /azeroth lock fixes them again. Not saved: locked after a reload.
-- With Casters of Azeroth its own lock is used, as before.
---------------------------------------------------------------------------
do
	local A = NoA
	local m = _G.AddonsOfAzerothMovers
	if type(m) ~= "table" then
		m = { locked = true, list = {} }
		_G.AddonsOfAzerothMovers = m
	end
	local function casters()
		local c = _G.CastersOfAzeroth or _G.CasterKit
		if type(c) == "table" and type(c.char) == "table" and type(c.char.bars) == "table" then return c end
	end
	function m.Set(locked)
		m.locked = locked and true or false
		local c = casters()
		if c then
			c.char.bars.locked = m.locked
			if c.Fire then pcall(c.Fire, c, "SETTINGS", "bars") end
		end
		for _, fn in ipairs(m.list) do pcall(fn) end
	end
	m.list[#m.list + 1] = function()
		if A.Fire then A:Fire("SETTINGS", "bars") end
		if A.Style and A.Style.UpdateMovers then A.Style:UpdateMovers() end
	end
	local ownLocked, ownSet = A.FramesLocked, A.SetFramesLocked
	function A:FramesLocked()
		local locked = ownLocked(self)
		if casters() then return locked end
		return locked and m.locked
	end
	if ownSet then
		function A:SetFramesLocked(locked)
			ownSet(self, locked)
			if not casters() and m.locked ~= (locked and true or false) then m.Set(locked) end
		end
	end
	SLASH_ADDONSOFAZEROTHMOVERS1 = "/azeroth"
	SlashCmdList.ADDONSOFAZEROTHMOVERS = function(msg)
		msg = (msg or ""):lower():match("^%s*(.-)%s*$")
		local nl = GetLocale and GetLocale() == "nlNL"
		if msg == "unlock" or msg == "lock" then
			if InCombatLockdown and InCombatLockdown() then
				return print("Addons of Azeroth: " .. (nl and "niet in gevecht." or "not in combat."))
			end
			m.Set(msg == "lock")
			if msg == "lock" then
				print("Addons of Azeroth: " .. (nl and "frames vast." or "frames locked."))
			else
				print("Addons of Azeroth: " .. (nl and "frames los: sleep ze waar je wilt, /azeroth lock als je klaar bent." or "frames unlocked: drag them where you like, /azeroth lock when done."))
			end
		else
			print("Addons of Azeroth: /azeroth unlock, /azeroth lock")
		end
	end
end
