-- Razers of Azeroth by DinX: the Tartarus bar. A bar shaped like the Razer
-- Tartarus (rows 01-05, 06-10, 11-15, 16-19; the left column sits a little
-- lower, as on the keypad) and a second block for its Hypershift layer (the
-- thumb modifier, key 20). Its own keys, so it works next to a Naga at once:
--   layer 1:   Ctrl + Shift + 1 2 3 4 5 / Q W E R T / A S D F G / Z X C V
--   Hypershift: Alt + Ctrl + Shift + the same keys
-- WoW binds none of these. Each key has its own button: no page switching,
-- so a key that carries Ctrl and Shift never lands on another layer.
-- Drag a spell, item or macro onto a button; Shift-drag takes it off.
-- Your own key presses only: one press is one cast.
local _, ns = ...
local NoA = ns.NoA
local L = NoA.L
local S = NoA.Style

local T = NoA:NewModule("Tartarus")
local LBG = LibStub("LibButtonGlow-1.0", true)

local SIZE, GAP = 36, 4
local STAGGER = 10 -- the left column sits this much lower
local TITLE = 16   -- room for a block's title above it
T.ROWS = { { 1, 2, 3, 4, 5 }, { 6, 7, 8, 9, 10 }, { 11, 12, 13, 14, 15 }, { 16, 17, 18, 19 } }
T.COUNT = 19
T.BASE = { "1", "2", "3", "4", "5", "Q", "W", "E", "R", "T", "A", "S", "D", "F", "G", "Z", "X", "C", "V" }
T.LAYER_MOD = { "CTRL-SHIFT-", "ALT-CTRL-SHIFT-" } -- layer 1, Hypershift

local function cfg()
	local c = NoA.char
	if type(c.tartarus) ~= "table" then c.tartarus = {} end
	local t = c.tartarus
	if t.enabled == nil then t.enabled = false end
	if t.hyper == nil then t.hyper = true end
	if type(t.spells) ~= "table" then t.spells = {} end
	for layer = 1, 2 do if type(t.spells[layer]) ~= "table" then t.spells[layer] = {} end end
	return t
end
T.Cfg = cfg

-- the WoW key of button i on a layer: "CTRL-SHIFT-Q", "ALT-CTRL-SHIFT-Q"
function T:Key(layer, i)
	return self.LAYER_MOD[layer] .. self.BASE[i]
end

-- the layers in use: 1, and 2 when the Hypershift block is on
function T:Layers()
	return cfg().hyper and { 1, 2 } or { 1 }
end

---------------------------------------------------------------------------
-- What sits on a button: { kind = "spell"|"item"|"macro", id, name }
---------------------------------------------------------------------------
local function spellName(id)
	if C_Spell and C_Spell.GetSpellName then return C_Spell.GetSpellName(id) end
	return GetSpellInfo and (GetSpellInfo(id))
end

local function itemName(id)
	local get = C_Item and C_Item.GetItemNameByID
	local n = get and get(id)
	if not n and GetItemInfo then n = GetItemInfo(id) end
	return n
end

function T.Icon(e)
	if type(e) ~= "table" then return end
	if e.kind == "spell" then
		if C_Spell and C_Spell.GetSpellTexture then return C_Spell.GetSpellTexture(e.id) end
		return GetSpellTexture and GetSpellTexture(e.id)
	elseif e.kind == "item" then
		if C_Item and C_Item.GetItemIconByID then return C_Item.GetItemIconByID(e.id) end
		return GetItemIcon and GetItemIcon(e.id)
	elseif e.kind == "macro" then
		local _, icon = GetMacroInfo(e.name or e.id)
		return icon
	end
end

-- what the cursor holds, as an entry (nil: nothing we can place)
function T.FromCursor()
	local kind, a, b, c = GetCursorInfo()
	if kind == "spell" then
		local id = c or (type(b) == "number" and b) or nil
		if not id and a and C_SpellBook and C_SpellBook.GetSpellBookItemInfo then
			local info = C_SpellBook.GetSpellBookItemInfo(a, Enum.SpellBookSpellBank.Player)
			id = info and info.spellID
		end
		if id then return { kind = "spell", id = id, name = spellName(id) } end
	elseif kind == "item" and a then
		return { kind = "item", id = a, name = itemName(a) }
	elseif kind == "macro" and a then
		local name = GetMacroInfo(a)
		if name then return { kind = "macro", id = a, name = name } end
	end
end

-- put an entry back on the cursor (taking it off a button)
function T.ToCursor(e)
	if type(e) ~= "table" then return end
	if e.kind == "spell" then
		if C_Spell and C_Spell.PickupSpell then C_Spell.PickupSpell(e.id) elseif PickupSpell then PickupSpell(e.id) end
	elseif e.kind == "item" then
		if C_Item and C_Item.PickupItem then C_Item.PickupItem(e.id) elseif PickupItem then PickupItem(e.id) end
	elseif e.kind == "macro" then
		PickupMacro(e.name or e.id)
	end
end

---------------------------------------------------------------------------
-- Buttons
---------------------------------------------------------------------------
local function keyLabel(layer, i)
	return T.BASE[i] -- the block's title says Ctrl+Shift or Alt+Ctrl+Shift
end

-- the key as people read it: "Ctrl Shift Q", "Alt Ctrl Shift Q"
function T:PrettyKey(layer, i)
	local Nm = NoA.Naga
	return Nm and Nm.PrettyKey and Nm.PrettyKey(self:Key(layer, i)) or self:Key(layer, i)
end

local function newButton(parent, name)
	local b = CreateFrame("Button", name, parent, "SecureActionButtonTemplate,BackdropTemplate")
	b:SetSize(SIZE, SIZE)
	b:RegisterForClicks("AnyDown")
	b:RegisterForDrag("LeftButton")
	S:Backdrop(b, 1)
	b.icon = b:CreateTexture(nil, "ARTWORK")
	b.icon:SetPoint("TOPLEFT", 1, -1)
	b.icon:SetPoint("BOTTOMRIGHT", -1, 1)
	b.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
	b.cd = CreateFrame("Cooldown", nil, b, "CooldownFrameTemplate")
	b.cd:SetAllPoints(b.icon)
	b.cd:SetDrawEdge(false)
	b.label = S:Font(b, 11)
	S:ApplyFont(b.label, 11, "OUTLINE")
	b.label:SetPoint("TOPRIGHT", -2, -3)
	b.count = S:Font(b, 11)
	S:ApplyFont(b.count, 11, "OUTLINE")
	b.count:SetPoint("BOTTOMRIGHT", -2, 2)
	return b
end

function T:Tooltip(b)
	local e = cfg().spells[b.layer][b.index]
	GameTooltip:SetOwner(b, "ANCHOR_TOP")
	if type(e) == "table" and e.kind == "spell" and GameTooltip.SetSpellByID then
		GameTooltip:SetSpellByID(e.id)
	elseif type(e) == "table" and e.kind == "item" and GameTooltip.SetItemByID then
		GameTooltip:SetItemByID(e.id)
	elseif type(e) == "table" then
		GameTooltip:AddLine(e.name or "?", 1, 1, 1)
	else
		GameTooltip:AddLine(L["Empty"], 0.6, 0.65, 0.71)
	end
	GameTooltip:AddLine(L["Tartarus %02d"]:format(b.index) .. ": " .. self:PrettyKey(b.layer, b.index), 0.4, 0.8, 1)
	GameTooltip:AddLine(L["Drag a spell, item or macro here. Shift-drag: take it off."], 0.6, 0.65, 0.71, true)
	GameTooltip:Show()
end

-- a drop on a button (out of combat: the button is secure)
function T:Drop(b)
	if InCombatLockdown() then return end
	local e = self.FromCursor()
	if not e then return end
	local list = cfg().spells[b.layer]
	local old = list[b.index]
	list[b.index] = e
	ClearCursor()
	if old then self.ToCursor(old) end -- the one that was there goes on the cursor, as on Blizzard's bars
	self:Apply()
end

function T:PickUp(b)
	if InCombatLockdown() or not IsShiftKeyDown() then return end
	local list = cfg().spells[b.layer]
	local e = list[b.index]
	if not e then return end
	list[b.index] = nil
	self:Apply()
	self.ToCursor(e)
end

function T:Build()
	local bar = CreateFrame("Frame", "RazersOfAzerothTartarus", UIParent)
	bar.blocks, bar.buttons = {}, { {}, {} }
	for layer = 1, 2 do
		local block = CreateFrame("Frame", nil, bar)
		block:SetSize(5 * (SIZE + GAP) - GAP, 4 * (SIZE + GAP) - GAP + STAGGER)
		block.title = S:Font(block, 11)
		block.title:SetPoint("BOTTOMLEFT", block, "TOPLEFT", 0, 3)
		block.title:SetText(layer == 1 and L["Ctrl+Shift + key"] or L["Alt+Ctrl+Shift + key (Hypershift, key 20)"])
		block.title:SetTextColor(unpack(S.colors.accent))
		for r, row in ipairs(self.ROWS) do
			for col, i in ipairs(row) do
				local b = newButton(block, ("RazersOfAzerothTartarus%d_%d"):format(layer, i))
				b.layer, b.index = layer, i
				b:SetPoint("TOPLEFT", block, "TOPLEFT", (col - 1) * (SIZE + GAP), -(r - 1) * (SIZE + GAP) - (col == 1 and STAGGER or 0))
				b.label:SetText(keyLabel(layer, i))
				b:SetScript("OnEnter", function(self) T:Tooltip(self) end)
				b:SetScript("OnLeave", GameTooltip_Hide)
				b:SetScript("OnReceiveDrag", function(self) T:Drop(self) end)
				b:SetScript("OnDragStart", function(self) T:PickUp(self) end)
				-- a click while something is on the cursor places it instead of casting
				b:SetScript("PreClick", function(self)
					if not InCombatLockdown() and GetCursorInfo() then
						self.dropping = true
						self:SetAttribute("type", nil)
					end
				end)
				b:SetScript("PostClick", function(self)
					if self.dropping then
						self.dropping = nil
						T:Drop(self)
					end
				end)
				bar.buttons[layer][i] = b
			end
		end
		bar.blocks[layer] = block
	end
	S:RegisterMover(bar, "tartarus", L["Tartarus bar"], function(fr)
		fr:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", 320, 240)
	end)
	self.owner = CreateFrame("Frame", "RazersOfAzerothTartarusKeys", UIParent) -- owns the key bindings
	self.bar = bar
end

-- buttons, spells and keys: secure, so out of combat only
function T:Apply()
	if InCombatLockdown() or not self.bar then return end
	local c = cfg()
	local bar = self.bar
	local on = c.enabled and true or false
	ClearOverrideBindings(self.owner)
	self.bound = {}
	local hyper = c.hyper and true or false
	bar.blocks[2]:SetShown(hyper)
	bar.blocks[1]:ClearAllPoints()
	bar.blocks[1]:SetPoint("TOPLEFT", bar, "TOPLEFT", 0, -TITLE)
	bar.blocks[2]:ClearAllPoints()
	bar.blocks[2]:SetPoint("TOPLEFT", bar.blocks[1], "BOTTOMLEFT", 0, -TITLE - 4)
	local w, h = 5 * (SIZE + GAP) - GAP, 4 * (SIZE + GAP) - GAP + STAGGER
	bar:SetSize(math.max(w, 230), hyper and (2 * (h + TITLE) + 4) or (h + TITLE))
	for layer = 1, 2 do
		for i = 1, self.COUNT do
			local b = bar.buttons[layer][i]
			local e = c.spells[layer][i]
			if type(e) == "table" and e.kind == "spell" then
				b:SetAttribute("type", "spell")
				b:SetAttribute("spell", e.name or e.id)
			elseif type(e) == "table" and e.kind == "item" then
				b:SetAttribute("type", "item")
				b:SetAttribute("item", "item:" .. e.id)
			elseif type(e) == "table" and e.kind == "macro" then
				b:SetAttribute("type", "macro")
				b:SetAttribute("macro", e.name or e.id)
			else
				b:SetAttribute("type", nil)
			end
			b.icon:SetTexture(self.Icon(e))
			b.icon:SetShown(e ~= nil)
			if on and (layer == 1 or hyper) then
				local key = self:Key(layer, i)
				SetOverrideBindingClick(self.owner, true, key, b:GetName(), "LeftButton")
				self.bound[key] = { layer = layer, index = i }
			end
		end
	end
	bar:SetShown(on)
	local m = S.movers and S.movers.tartarus
	if m then
		m.hidden = not on
		S:ApplyPoint(m.frame, "tartarus")
	end
	S:UpdateMovers()
	self:Update()
	NoA:Fire("NAGA_CHANGED")
end

-- cooldowns and counts (hidden values are passed on, never computed with)
function T:Update()
	local bar = self.bar
	if not (bar and bar:IsShown()) then return end
	local c = cfg()
	for layer = 1, 2 do
		for i = 1, self.COUNT do
			local b = bar.buttons[layer][i]
			local e = c.spells[layer][i]
			local start, dur
			if type(e) == "table" and e.kind == "spell" and C_Spell and C_Spell.GetSpellCooldown then
				local ok, info = pcall(C_Spell.GetSpellCooldown, e.id)
				if ok and type(info) == "table" then start, dur = info.startTime, info.duration end
			elseif type(e) == "table" and e.kind == "item" and C_Container and C_Container.GetItemCooldown then
				local ok, s, d = pcall(C_Container.GetItemCooldown, e.id)
				if ok then start, dur = s, d end
			end
			if start and dur then pcall(b.cd.SetCooldown, b.cd, start, dur) elseif b.cd.Clear then b.cd:Clear() end
			local n
			if type(e) == "table" and e.kind == "item" then
				local ok, cnt = pcall(C_Item and C_Item.GetItemCount or GetItemCount, e.id)
				n = ok and cnt or nil
				if NoA.IsSecret and NoA.IsSecret(n) then n = nil end
			end
			b.count:SetText((type(n) == "number" and n > 1) and n or "")
		end
	end
end

-- Casters' rotation hint: the Tartarus key of a spell and its button (nil: not on the bar)
function T:KeyFor(name)
	local c = cfg()
	if not (name and c.enabled and self.bar and self.bar:IsShown()) then return end
	for _, layer in ipairs(self:Layers()) do
		for i = 1, self.COUNT do
			local e = c.spells[layer][i]
			if type(e) == "table" and e.name == name then
				return (layer == 2 and (L["Hyper"] .. " ") or "") .. self.BASE[i], self.bar.buttons[layer][i], layer
			end
		end
	end
end

function T:OnEnable()
	cfg()
	NoA:OutOfCombat("tartarus-build", function()
		if not self.bar then self:Build() end
		self:Apply()
	end)
	NoA:Listen("SETTINGS", function(group)
		if group == "tartarus" then NoA:OutOfCombat("tartarus-apply", function() self:Apply() end) end
	end)
	for _, ev in ipairs({ "SPELL_UPDATE_COOLDOWN", "BAG_UPDATE_COOLDOWN", "BAG_UPDATE_DELAYED" }) do
		NoA:On(ev, function() self:Update() end)
	end
end
