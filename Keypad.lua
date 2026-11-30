-- Razers of Azeroth by DinX: keypad bars. A keypad is a device with keys of its
-- own (the Razer Tartarus, the G-keys of a Corsair keyboard): a bar in the
-- device's shape, made of blocks; each block is one layer with its own keys
-- (a modifier + a base key). Every key has its own button: no page switching.
-- Drag a spell, item or macro onto a button; Shift-drag takes it off.
-- Your own key presses only: one press is one cast.
-- Tartarus.lua and Corsair.lua describe their device and call NoA:NewKeypad.
local _, ns = ...
local NoA = ns.NoA
local L = NoA.L
local S = NoA.Style

local SIZE, GAP = 36, 4
local TITLE = 16 -- room for a block's title above it

NoA.keypads = NoA.keypads or {} -- in load order: Tartarus, Corsair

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

local function icon(e)
	if type(e) ~= "table" then return end
	if e.kind == "spell" then
		if C_Spell and C_Spell.GetSpellTexture then return C_Spell.GetSpellTexture(e.id) end
		return GetSpellTexture and GetSpellTexture(e.id)
	elseif e.kind == "item" then
		if C_Item and C_Item.GetItemIconByID then return C_Item.GetItemIconByID(e.id) end
		return GetItemIcon and GetItemIcon(e.id)
	elseif e.kind == "macro" then
		local _, ic = GetMacroInfo(e.name or e.id)
		return ic
	end
end

-- what the cursor holds, as an entry (nil: nothing we can place)
local function fromCursor()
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
local function toCursor(e)
	if type(e) ~= "table" then return end
	if e.kind == "spell" then
		if C_Spell and C_Spell.PickupSpell then C_Spell.PickupSpell(e.id) elseif PickupSpell then PickupSpell(e.id) end
	elseif e.kind == "item" then
		if C_Item and C_Item.PickupItem then C_Item.PickupItem(e.id) elseif PickupItem then PickupItem(e.id) end
	elseif e.kind == "macro" then
		PickupMacro(e.name or e.id)
	end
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

---------------------------------------------------------------------------
-- The keypad. def:
--   name ("Tartarus"), key ("tartarus": saved settings, SETTINGS group, mover),
--   frame (global name prefix), label (mover), point (default place),
--   BLOCKS, COUNT (buttons per block), BASE (base key of button i),
--   ROWS ({ { 1, 2, 3 }, ... }), STAGGER (left column lower), cols,
--   Defaults(c), Mod(layer), BlockOn(layer), Title(layer),
--   Label(layer, i) (on the button), Name(layer, i) ("Tartarus 04"),
--   Hint(layer, i) (the rotation hint's key text)
---------------------------------------------------------------------------
function NoA:NewKeypad(def)
	local T = NoA:NewModule(def.name)
	for k, v in pairs(def) do T[k] = v end
	T.Icon, T.FromCursor, T.ToCursor = icon, fromCursor, toCursor
	local STAGGER = def.STAGGER or 0
	local COLS = def.cols or #def.ROWS[1]

	local function cfg()
		local c = NoA.char
		if type(c[def.key]) ~= "table" then c[def.key] = {} end
		local t = c[def.key]
		if t.enabled == nil then t.enabled = false end
		if type(t.spells) ~= "table" then t.spells = {} end
		for layer = 1, def.BLOCKS do if type(t.spells[layer]) ~= "table" then t.spells[layer] = {} end end
		if T.Defaults then T.Defaults(t) end
		return t
	end
	T.Cfg = cfg

	-- the WoW key of button i on a layer: "CTRL-SHIFT-Q"
	function T:Key(layer, i)
		return self:Mod(layer) .. self.BASE[i]
	end

	-- the layers (blocks) in use
	function T:Layers()
		local out = {}
		for layer = 1, self.BLOCKS do if self:BlockOn(layer) then out[#out + 1] = layer end end
		return out
	end

	-- the key as people read it: "Ctrl Shift Q"
	function T:PrettyKey(layer, i)
		local Nm = NoA.Naga
		return Nm and Nm.PrettyKey and Nm.PrettyKey(self:Key(layer, i)) or self:Key(layer, i)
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
		GameTooltip:AddLine(self:Name(b.layer, b.index) .. ": " .. self:PrettyKey(b.layer, b.index), 0.4, 0.8, 1)
		GameTooltip:AddLine(L["Drag a spell, item or macro here. Shift-drag: take it off."], 0.6, 0.65, 0.71, true)
		GameTooltip:Show()
	end

	-- a drop on a button (out of combat: the button is secure)
	function T:Drop(b)
		if InCombatLockdown() then return end
		local e = fromCursor()
		if not e then return end
		local list = cfg().spells[b.layer]
		local old = list[b.index]
		list[b.index] = e
		ClearCursor()
		if old then toCursor(old) end -- the one that was there goes on the cursor, as on Blizzard's bars
		self:Apply()
	end

	function T:PickUp(b)
		if InCombatLockdown() or not IsShiftKeyDown() then return end
		local list = cfg().spells[b.layer]
		local e = list[b.index]
		if not e then return end
		list[b.index] = nil
		self:Apply()
		toCursor(e)
	end

	local blockW = COLS * (SIZE + GAP) - GAP
	local blockH = #def.ROWS * (SIZE + GAP) - GAP + STAGGER

	function T:Build()
		local bar = CreateFrame("Frame", def.frame, UIParent)
		bar.blocks, bar.buttons = {}, {}
		for layer = 1, self.BLOCKS do
			bar.buttons[layer] = {}
			local block = CreateFrame("Frame", nil, bar)
			block:SetSize(blockW, blockH)
			block.title = S:Font(block, 11)
			block.title:SetPoint("BOTTOMLEFT", block, "TOPLEFT", 0, 3)
			block.title:SetTextColor(unpack(S.colors.accent))
			for r, row in ipairs(self.ROWS) do
				for col, i in ipairs(row) do
					local b = newButton(block, ("%s%d_%d"):format(def.frame, layer, i))
					b.layer, b.index = layer, i
					b:SetPoint("TOPLEFT", block, "TOPLEFT", (col - 1) * (SIZE + GAP), -(r - 1) * (SIZE + GAP) - (col == 1 and STAGGER or 0))
					b:SetScript("OnEnter", function(btn) T:Tooltip(btn) end)
					b:SetScript("OnLeave", GameTooltip_Hide)
					b:SetScript("OnReceiveDrag", function(btn) T:Drop(btn) end)
					b:SetScript("OnDragStart", function(btn) T:PickUp(btn) end)
					-- a click while something is on the cursor places it instead of casting
					b:SetScript("PreClick", function(btn)
						if not InCombatLockdown() and GetCursorInfo() then
							btn.dropping = true
							btn:SetAttribute("type", nil)
						end
					end)
					b:SetScript("PostClick", function(btn)
						if btn.dropping then
							btn.dropping = nil
							T:Drop(btn)
						end
					end)
					bar.buttons[layer][i] = b
				end
			end
			bar.blocks[layer] = block
		end
		S:RegisterMover(bar, def.key, L[def.label], function(fr)
			fr:SetPoint(unpack(def.point))
		end)
		self.owner = CreateFrame("Frame", def.frame .. "Keys", UIParent) -- owns the key bindings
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
		-- the blocks in use, one under the other
		local prev, shown = nil, 0
		for layer = 1, self.BLOCKS do
			local block = bar.blocks[layer]
			local use = self:BlockOn(layer)
			block:SetShown(use)
			block.title:SetText(self:Title(layer))
			block:ClearAllPoints()
			if use then
				if prev then block:SetPoint("TOPLEFT", prev, "BOTTOMLEFT", 0, -TITLE - 4)
				else block:SetPoint("TOPLEFT", bar, "TOPLEFT", 0, -TITLE) end
				prev, shown = block, shown + 1
			else
				block:SetPoint("TOPLEFT", bar, "TOPLEFT", 0, 0)
			end
		end
		bar:SetSize(math.max(blockW, def.minWidth or 230), math.max(1, shown) * (blockH + TITLE) + math.max(0, shown - 1) * 4)
		for layer = 1, self.BLOCKS do
			local use = self:BlockOn(layer)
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
				b.label:SetText(self:Label(layer, i))
				b.icon:SetTexture(icon(e))
				b.icon:SetShown(e ~= nil)
				if on and use then
					local key = self:Key(layer, i)
					SetOverrideBindingClick(self.owner, true, key, b:GetName(), "LeftButton")
					self.bound[key] = { layer = layer, index = i }
				end
			end
		end
		bar:SetShown(on)
		local m = S.movers and S.movers[def.key]
		if m then
			m.hidden = not on
			S:ApplyPoint(m.frame, def.key)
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
		for layer = 1, self.BLOCKS do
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

	-- Casters' rotation hint: the key text of a spell and its button (nil: not on the bar)
	function T:KeyFor(name)
		local c = cfg()
		if not (name and c.enabled and self.bar and self.bar:IsShown()) then return end
		for _, layer in ipairs(self:Layers()) do
			for i = 1, self.COUNT do
				local e = c.spells[layer][i]
				if type(e) == "table" and e.name == name then
					return self:Hint(layer, i), self.bar.buttons[layer][i], layer
				end
			end
		end
	end

	-- the test screen: what a key does on this keypad (nil: not one of its keys)
	function T:Describe(full)
		local b = self.bound and self.bound[full]
		if not b then return end
		local e = cfg().spells[b.layer] and cfg().spells[b.layer][b.index]
		return self:Name(b.layer, b.index) .. ": " .. (type(e) == "table" and e.name or L["empty slot"])
	end

	function T:OnEnable()
		cfg()
		NoA:OutOfCombat(def.key .. "-build", function()
			if not self.bar then self:Build() end
			self:Apply()
		end)
		NoA:Listen("SETTINGS", function(group)
			if group == def.key then NoA:OutOfCombat(def.key .. "-apply", function() self:Apply() end) end
		end)
		for _, ev in ipairs({ "SPELL_UPDATE_COOLDOWN", "BAG_UPDATE_COOLDOWN", "BAG_UPDATE_DELAYED" }) do
			NoA:On(ev, function() self:Update() end)
		end
	end

	NoA.keypads[#NoA.keypads + 1] = T
	return T
end
