-- Razers of Azeroth by DinX: the "Razer" panel in Blizzard's settings
-- (Esc > Options > AddOns > Razer, or /razer), scrollable. When Casters of Azeroth is
-- loaded, its settings window gets a short page with a button to this panel.
local _, ns = ...
local NoA = ns.NoA
local L = NoA.L
local S = NoA.Style

local C = NoA:NewModule("Config")

---------------------------------------------------------------------------
-- A small page: Header, Note, Check, Choice, Button (refreshed on show)
---------------------------------------------------------------------------
local Page = {}
Page.__index = Page

function Page:Header(text)
	local t = S:Font(self.frame, 14)
	t:SetPoint("TOPLEFT", 16, self.y)
	t:SetText(text)
	t:SetTextColor(unpack(S.colors.accent))
	self.y = self.y - 26
	return t
end

function Page:Note(text)
	local t = S:Font(self.frame, 11)
	t:SetPoint("TOPLEFT", 16, self.y)
	t:SetWidth(430)
	t:SetJustifyH("LEFT")
	t:SetTextColor(unpack(S.colors.muted))
	t:SetText(text)
	self.y = self.y - math.max(18, (t:GetStringHeight() or 0) + 8)
	return t
end

function Page:Gap(h) self.y = self.y - (h or 8) end

function Page:Check(label, tip, get, set)
	local b = CreateFrame("CheckButton", nil, self.frame, "UICheckButtonTemplate")
	b:SetPoint("TOPLEFT", 12, self.y)
	b:SetScript("OnClick", function(btn) set(btn:GetChecked() and true or false) C:Refresh() end)
	local t = S:Font(self.frame, 12)
	t:SetPoint("LEFT", b, "RIGHT", 4, 0)
	t:SetText(label)
	if tip then
		b:SetScript("OnEnter", function(btn)
			GameTooltip:SetOwner(btn, "ANCHOR_RIGHT")
			GameTooltip:SetText(tip, 1, 1, 1, 1, true)
			GameTooltip:Show()
		end)
		b:SetScript("OnLeave", function() GameTooltip:Hide() end)
	end
	b.refresh = function() b:SetChecked(get() and true or false) end
	self.widgets[#self.widgets + 1] = b
	self.y = self.y - 28
	return b
end

function Page:Button(label, onClick, width, x)
	local b = S:Button(self.frame, label, width, onClick)
	b:SetPoint("TOPLEFT", x or 16, self.y)
	self.y = self.y - 30
	return b
end

-- a button that steps through the options
function Page:Choice(label, opts, get, set)
	local t = S:Font(self.frame, 12)
	t:SetPoint("TOPLEFT", 16, self.y - 4)
	t:SetText(label)
	local b
	b = self:Button("", function()
		local cur, i = get(), 1
		for k, o in ipairs(opts) do if o[1] == cur then i = k end end
		set(opts[i % #opts + 1][1])
		C:Refresh()
	end, 220, 220)
	b.refresh = function()
		local cur = get()
		b.text:SetText("-")
		for _, o in ipairs(opts) do if o[1] == cur then b.text:SetText(o[2] .. "  >") end end
	end
	self.widgets[#self.widgets + 1] = b
	return b
end

---------------------------------------------------------------------------
-- The panel
---------------------------------------------------------------------------
local function opt(key)
	return function() return NoA.char[key] end,
		function(v) NoA.char[key] = v NoA:Fire("SETTINGS", "naga") end
end

local function plates()
	local Nm = NoA.Naga
	local out = {}
	for _, p in ipairs(Nm.PLATE_ORDER) do out[#out + 1] = { p, Nm.PlateName(p) } end
	return out
end

local function keysets()
	local Nm = NoA.Naga
	local out = {}
	for _, k in ipairs(Nm.KEYSET_ORDER) do out[#out + 1] = { k, Nm.KeysetName(k) } end
	return out
end

-- "learned" only when this plate was learned; else the step goes on to standard
local function setKeyset(v)
	local c = NoA.char
	if v == "learned" and not (type(c.learned) == "table" and type(c.learned[c.plate]) == "table") then v = "standard" end
	NoA:SetKeyset(v)
end

-- the plate as a small grid with its key labels
function C:BuildPicture(p)
	local holder = CreateFrame("Frame", nil, p.frame)
	holder:SetPoint("TOPLEFT", 470, -50)
	holder:SetSize(120, 160)
	holder.cells = {}
	local title = S:Font(holder, 11)
	title:SetPoint("BOTTOMLEFT", holder, "TOPLEFT", 0, 4)
	title:SetTextColor(unpack(S.colors.muted))
	holder.title = title
	self.picture = holder
end

local PIC, PGAP = 26, 3
function C:PaintPicture()
	local h = self.picture
	if not h then return end
	local Nm = NoA.Naga
	local plate = Nm:Plate()
	h.title:SetText(Nm.PlateName(NoA.char.plate) .. (plate and (", " .. Nm.KeysetName(Nm:Keyset())) or ""))
	local n = plate and #plate.keys or 0
	for i = 1, math.max(n, #h.cells) do
		local c = h.cells[i]
		if not c then
			c = CreateFrame("Frame", nil, h, "BackdropTemplate")
			c:SetSize(PIC, PIC)
			S:Backdrop(c, 1)
			c.text = S:Font(c, 11)
			c.text:SetPoint("CENTER")
			h.cells[i] = c
		end
		if i <= n then
			local row, col = Nm:Position(i, plate)
			c:ClearAllPoints()
			c:SetPoint("TOPLEFT", h, "TOPLEFT", (col - 1) * (PIC + PGAP), -(row - 1) * (PIC + PGAP))
			-- the real key labels ("Num1" for numpad keys), smaller when long
			local label = Nm.KeyText(plate.keys[i])
			S:ApplyFont(c.text, #label > 2 and 8 or 11)
			c.text:SetText(label)
			c.red = Nm:CellConflict(i)
			local w = S.colors.warn
			if c.red then c:SetBackdropBorderColor(w[1], w[2], w[3], 1) else c:SetBackdropBorderColor(0, 0, 0, 1) end
			c:Show()
		else
			c:Hide()
		end
	end
end

function C:Build(p)
	p:Header("Razer")
	p:Note(L["Pick the side plate on your Naga (the Tartarus has its own bar below). The bar, its key bindings and the pages follow at once (after combat when you are fighting)."])
	p:Choice(L["Naga side plate"], plates(), function() return NoA.char.plate end, function(v) NoA:SetPlate(v) end)
	-- which keys the Synapse buttons send: standard, numpad, or what the learn mode recorded
	p:Choice(L["Keys"], keysets(), function() return NoA.Naga:Keyset() end, setKeyset)
	p:Button(L["Learn my buttons"], function()
		if SettingsPanel and SettingsPanel:IsShown() and HideUIPanel and not InCombatLockdown() then HideUIPanel(SettingsPanel) end
		NoA.Naga:StartLearn()
	end, 160)
	p:Gap(4)
	p:Check(L["Razer bar"], L["A bar laid out like the plate: drag spells on it. The plate's keys press its buttons; a Blizzard binding of the same key waits while the Razer bar is on."], opt("bar"))
	p:Check("   " .. L["Shift, Ctrl and Alt: extra pages"], L["Set Synapse's Hypershift to send Shift, Ctrl or Alt with the same key: each gives the bar another page of spells."], opt("layers"))
	p:Check("      " .. L["Shift page"], L["Off by default with numpad keys: with NumLock on, Windows turns Shift + a numpad key into another key, so WoW never sees it."],
		function() return NoA.Naga:ShiftOn() end,
		function(v) NoA.char.shiftLayer = v NoA:Fire("SETTINGS", "naga") end)
	self.shiftNote = p:Note(L["Numpad keys: NumLock turns Shift + Num into other keys, so the Shift page is off. Use Ctrl and Alt in Hypershift."])
	p:Check(L["Razer key in the rotation hint"], L["Casters of Azeroth: when the suggested spell is on the Razer bar, its key shows big under the hint (e.g. 7 or Shift 7) and that button glows."], opt("rotationKey"))
	p:Check(L["Block bar-page switching on plate keys"], L["Blizzard binds Shift + 1 to 6 to its action bar pages. On the plate keys those go to the Razer bar's own pages, or do nothing; the rest of your keyboard keeps them."], opt("blockPaging"))
	p:Note(L["The Razer bar uses action slots 37-48 (Blizzard's Right Bar 2) and, for Shift, Ctrl and Alt, the slots of Blizzard's bars 5, 6 and 7. /razer unlock to drag it."])

	-- Razer Tartarus: its own bar and keys, next to a Naga
	local Tt = NoA.Tartarus
	local function tart(k)
		return function() return Tt.Cfg()[k] end, function(v) Tt.Cfg()[k] = v NoA:Fire("SETTINGS", "tartarus") end
	end
	p:Header("Razer Tartarus")
	p:Note(L["Its own bar shaped like the keypad (5, 5, 5 and 4 keys) with its own keys, so it works next to a Naga. Drag spells, items or macros on it; Shift-drag takes them off."])
	p:Check(L["Tartarus bar"], nil, tart("enabled"))
	p:Check("   " .. L["Hypershift block (the thumb modifier, key 20)"], L["A second block in the same shape for the Hypershift layer."], tart("hyper"))
	p:Note(L["Set these keys in Synapse: 01-05 Ctrl+Shift+1 to 5, 06-10 Ctrl+Shift+Q W E R T, 11-15 Ctrl+Shift+A S D F G, 16-19 Ctrl+Shift+Z X C V. Key 20: Hypershift, and in that layer the same keys with Alt+Ctrl+Shift. WoW uses none of these."])

	-- Corsair keyboard: the G-keys, three series of six, each with its own modifier
	local G = NoA.Corsair
	local function gset(k)
		return function() return G.Cfg()[k] end, function(v) G.Cfg()[k] = v NoA:Fire("SETTINGS", "corsair") end
	end
	p:Header("Corsair G-keys")
	p:Note(L["A bar shaped like the G-keys (G1-G18, three wide), in three series of six. Each series sends 1 to 6 with its own modifier. Drag spells, items or macros on it; Shift-drag takes them off."])
	p:Check(L["Corsair G-key bar"], nil, gset("enabled"))
	for s = 1, 3 do
		p:Choice(L["G%d-G%d: modifier"]:format(G.Number(s, 1), G.Number(s, 6)), G.ModChoices(),
			function() return G.Cfg().mods[s] end,
			function(v) G.Cfg().mods[s] = v NoA:Fire("SETTINGS", "corsair") end)
	end
	p:Note(L["Set these keys in iCUE: G1-G6 the first modifier + 1 to 6, G7-G12 the second + 1 to 6, G13-G18 the third + 1 to 6. The test screen (/razer test) shows what arrives."])
	p:Note(L["The same keys as the Tartarus? Then use one of the two bars: a key goes to one bar only."])

	-- action bar layouts (Layouts.lua): written to the action slots, whatever bar add-on draws them
	local Ly = NoA.Layouts
	p:Header(L["Action bar layouts"])
	p:Note(L["A suggested layout for your 4 action bars (the main bar and three more) and the spec you play: rotation spells on the easiest keys (main bar 1-6 and the Naga keys), the rest in groups further away. You see it first; nothing changes until you click Apply, out of combat. Save, load and undo layouts there too. Also /razer bars."])
	p:Button(L["Bar layouts"], function()
		if SettingsPanel and SettingsPanel:IsShown() and HideUIPanel and not InCombatLockdown() then HideUIPanel(SettingsPanel) end
		Ly:Open()
	end, 160)
	p:Check(L["Suggest a place for new spells"], L["When you learn a new spell (not a new rank: the client upgrades those itself), a small note suggests a free slot. It is placed only when you click."],
		function() return Ly:Cfg().newspells end,
		function(v) Ly:Cfg().newspells = v end)

	-- Healers of Azeroth: its hover keys, with the same plate when you like
	p:Header("Healers of Azeroth")
	local H, B = NoA:Healers()
	if B then
		p:Note(L["Healers of Azeroth's hover keys (mouse over a frame + a plate key) follow its own plate. Set here, saved in Healers of Azeroth."])
		p:Check(L["Same plate and keys for Healers"], L["Your plate and keys here also set Healers of Azeroth's hover plate and keys (learned keys too), and the other way round."], opt("syncHealers"))
		p:Choice(L["Healers hover plate"], plates(), function() return B:Plate() end, function(v)
			if InCombatLockdown() then NoA:Print(L["Not in combat: try again after the fight."]) return end
			B:SetPlate(v)
			if NoA.char.syncHealers and v ~= NoA.char.plate then NoA:SetPlate(v) end
		end)
		p:Check("   " .. L["Healers: also Shift, Ctrl and Alt + each plate key"], nil,
			function() return not (type(H.char.naga) == "table" and H.char.naga.mods == false) end,
			function(v)
				if InCombatLockdown() then NoA:Print(L["Not in combat: try again after the fight."]) return end
				H.char.naga = type(H.char.naga) == "table" and H.char.naga or {}
				H.char.naga.mods = v
				H:Fire("BINDINGS") -- the way Healers' own settings tell its frames (they apply out of combat)
			end)
	else
		p:Note(L["Healers of Azeroth is not loaded. With it, the plate keys also cast heals while your mouse is on a group frame."])
	end

	-- the UI scale of the Addons of Azeroth (the bars and windows here follow it)
	p:Gap(6)
	if S:ScaleFromCasters() then
		p:Note(L["UI scale (all Addons of Azeroth)"] .. ": " .. L["Set in Casters of Azeroth (General)"])
	else
		p:Choice(L["UI scale (all Addons of Azeroth)"], S:ScaleChoices(S:UIScale()), function() return S:UIScale() end,
			function(v) NoA.db.uiScale = v NoA:Fire("SETTINGS", "scale") end)
		p:Note(L["Like ElvUI's UI scale: every window and bar of our add-ons follows it."])
	end
	p:Gap(6)
	p:Button(L["Razer map"], function() NoA.Map:Open() end, 160)
	p.y = p.y + 30
	p:Button(L["Test screen"], function()
		if SettingsPanel and SettingsPanel:IsShown() and HideUIPanel and not InCombatLockdown() then HideUIPanel(SettingsPanel) end
		NoA.Naga:OpenTest()
	end, 160, 184)
	p:Note(L["Also /razer map and /razer test. The map shows every key per layer; the test screen shows which key arrives."])
	self:BuildPicture(p)
end

function C:Refresh()
	local p = self.page
	if not p then return end
	for _, w in ipairs(p.widgets) do if w.refresh then w.refresh() end end
	-- the note on Shift shows only while numpad keys keep the Shift page off
	if self.shiftNote then
		local Nm = NoA.Naga
		self.shiftNote:SetText(Nm:Plate() and Nm:HasNumpad() and not Nm:ShiftOn() and L["Numpad keys: NumLock turns Shift + Num into other keys, so the Shift page is off. Use Ctrl and Alt in Hypershift."] or "")
	end
	self:PaintPicture()
end

function C:Register()
	local panel = CreateFrame("Frame")
	panel:Hide()
	panel.name = "Razer"
	-- the page scrolls (mouse wheel or the bar on the right), so it fits on any screen
	local scroll = CreateFrame("ScrollFrame", "RazersOfAzerothSettingsScroll", panel, "UIPanelScrollFrameTemplate")
	scroll:SetPoint("TOPLEFT", 0, -4)
	scroll:SetPoint("BOTTOMRIGHT", -26, 4)
	local content = CreateFrame("Frame", nil, scroll)
	content:SetSize(660, 400)
	scroll:SetScrollChild(content)
	local p = setmetatable({ frame = content, y = -16, widgets = {} }, Page)
	self.page = p
	self:Build(p)
	content:SetHeight(math.max(400, -p.y + 24))
	self.scroll = scroll
	panel:SetScript("OnShow", function() C:Refresh() end)
	self.panel = panel
	if Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory then
		local ok, cat = pcall(Settings.RegisterCanvasLayoutCategory, panel, "Razer")
		if ok and cat then
			pcall(Settings.RegisterAddOnCategory, cat)
			self.category = cat
		end
	elseif InterfaceOptions_AddCategory then
		InterfaceOptions_AddCategory(panel)
	end
end

function NoA:OpenSettings()
	if C.category and Settings and Settings.OpenToCategory then
		local id = C.category.GetID and C.category:GetID() or C.category.ID
		Settings.OpenToCategory(id)
	elseif C.panel and InterfaceOptionsFrame_OpenToCategory then
		InterfaceOptionsFrame_OpenToCategory(C.panel)
		InterfaceOptionsFrame_OpenToCategory(C.panel)
	end
end

-- Casters of Azeroth's settings window: a short page with a button to this panel
function C:CastersPage()
	local c = NoA:Casters()
	if not c then return end
	c.configPages = type(c.configPages) == "table" and c.configPages or {}
	for _, d in ipairs(c.configPages) do if d.key == "noa" then return end end
	table.insert(c.configPages, { key = "noa", label = "Razer", group = "Razers of Azeroth", build = function(p)
		p:Header("Razer")
		p:Note(L["The Razer settings have their own panel now: Esc > Options > AddOns > Razer, or /razer."])
		p:Button(L["Open the Razer panel"], function()
			if c.Config and c.Config.frame then c.Config.frame:Hide() end
			NoA:OpenSettings()
		end, 220)
	end })
end

function C:OnEnable()
	self:Register()
	self:CastersPage()
	NoA:Listen("NAGA_CHANGED", function() if self.panel and self.panel:IsShown() then self:Refresh() end end)
	NoA:Listen("SETTINGS", function(group) if group == "naga" and self.panel and self.panel:IsShown() then self:Refresh() end end)
end
