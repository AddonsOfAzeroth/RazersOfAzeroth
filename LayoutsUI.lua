-- Razers of Azeroth by DinX: the bar layout panel (/razer bars) and the
-- new-spell note. The panel shows the 4 bars (48 slots) with the proposed
-- icons; a blue border is a change, a small icon in the corner is what is
-- there now, a yellow border a locked slot. Drag (or click two slots) to swap,
-- right-click to lock. Nothing changes until you click Apply, out of combat.
-- Plain (insecure) frames only: no protected frame is a child of these windows.
local _, ns = ...
local NoA = ns.NoA
local L = NoA.L
local S = NoA.Style
local B = NoA.Layouts

local CELL, GAP, ROWH = 36, 4, 62
local LIST_ROWS = 9

---------------------------------------------------------------------------
-- Icons and names of entries
---------------------------------------------------------------------------
local try = B.Try

function B.Icon(e, slot)
	if type(e) ~= "table" then return end
	local t
	if e.kind == "spell" then
		t = C_Spell and try(C_Spell.GetSpellTexture, e.id)
		if not t and GetSpellTexture then t = try(GetSpellTexture, e.id) end
	elseif e.kind == "item" then
		t = C_Item and try(C_Item.GetItemIconByID, e.id)
		if not t and GetItemIcon then t = try(GetItemIcon, e.id) end
	elseif e.kind == "macro" then
		local _, ic = try(GetMacroInfo, e.name or e.id)
		t = ic
	end
	if not t and e.kind == "other" and slot and GetActionTexture then t = try(GetActionTexture, slot) end
	return t
end

function B.Name(e)
	if type(e) ~= "table" then return L["empty slot"] end
	if e.kind == "other" then return L["kept as it is"] end
	return e.name or tostring(e.id)
end

local function hide(fr) if fr then fr:Hide() end end
local function combat() return InCombatLockdown() and true or false end

---------------------------------------------------------------------------
-- The panel
---------------------------------------------------------------------------
function B:CreatePanel()
	local f = S:Window("RazersOfAzerothLayouts", 780, 470)
	f.cells, f.rows = {}, {}
	for r = 1, 4 do
		local label = S:Font(f, 11)
		label:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -36 - (r - 1) * ROWH)
		label:SetTextColor(unpack(S.colors.muted))
		f.rows[r] = label
		for i = 1, 12 do
			local c = CreateFrame("Button", nil, f, "BackdropTemplate")
			c:SetSize(CELL, CELL)
			c:SetPoint("TOPLEFT", f, "TOPLEFT", 12 + (i - 1) * (CELL + GAP), -50 - (r - 1) * ROWH)
			S:Backdrop(c, 1)
			c.icon = c:CreateTexture(nil, "ARTWORK")
			c.icon:SetPoint("TOPLEFT", 1, -1)
			c.icon:SetPoint("BOTTOMRIGHT", -1, 1)
			c.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
			c.now = c:CreateTexture(nil, "OVERLAY")
			c.now:SetSize(15, 15)
			c.now:SetPoint("BOTTOMRIGHT", c, "BOTTOMRIGHT", 3, -3)
			c.mark = S:Font(c, 10)
			c.mark:SetPoint("TOPLEFT", 2, -2)
			c.key = S:Font(c, 9)
			c.key:SetPoint("TOPRIGHT", -2, -2)
			c.row, c.index = r, i
			c:RegisterForClicks("LeftButtonUp", "RightButtonUp")
			c:RegisterForDrag("LeftButton")
			c:SetScript("OnClick", function(btn, button) B:CellClick(btn, button) end)
			c:SetScript("OnDragStart", function(btn) B.dragFrom = btn.slot end)
			c:SetScript("OnDragStop", function() B:DragStop() end)
			c:SetScript("OnEnter", function(btn) B:CellTip(btn) end)
			c:SetScript("OnLeave", function() GameTooltip:Hide() end)
			f.cells[#f.cells + 1] = c
		end
	end
	local y = -50 - 4 * ROWH + 8
	f.legend = S:Font(f, 10)
	f.legend:SetPoint("TOPLEFT", f, "TOPLEFT", 12, y)
	f.legend:SetWidth(480)
	f.legend:SetJustifyH("LEFT")
	f.legend:SetTextColor(unpack(S.colors.muted))
	f.legend:SetText(L["Blue border: changes. Small icon: what is there now. Yellow: locked (keeps what is there). Drag or click two slots to swap; right-click locks a slot."])
	f.status = S:Font(f, 11)
	f.status:SetPoint("TOPLEFT", f.legend, "BOTTOMLEFT", 0, -8)
	f.status:SetWidth(480)
	f.status:SetJustifyH("LEFT")
	f.suggestBtn = S:Button(f, L["Suggest"], 110, function() B:ShowSuggestion() end)
	f.suggestBtn:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 12, 12)
	f.applyBtn = S:Button(f, L["Apply"], 110, function() B:ApplyView() end)
	f.applyBtn:SetPoint("LEFT", f.suggestBtn, "RIGHT", 8, 0)
	f.undoBtn = S:Button(f, L["Undo last apply"], 140, function() B:Undo() end)
	f.undoBtn:SetPoint("LEFT", f.applyBtn, "RIGHT", 8, 0)

	-- saved layouts (right column)
	local x = 520
	local h = S:Font(f, 12)
	h:SetPoint("TOPLEFT", f, "TOPLEFT", x, -36)
	h:SetTextColor(unpack(S.colors.accent))
	h:SetText(L["Saved layouts"])
	local eb = CreateFrame("EditBox", "RazersOfAzerothLayoutName", f, "InputBoxTemplate")
	eb:SetSize(240, 20)
	eb:SetPoint("TOPLEFT", f, "TOPLEFT", x + 6, -54)
	eb:SetAutoFocus(false)
	eb:SetMaxLetters(40)
	eb:SetScript("OnEscapePressed", function(box) box:ClearFocus() end)
	eb:SetScript("OnEnterPressed", function(box) box:ClearFocus() end)
	f.nameBox = eb
	f.saveBtn = S:Button(f, L["Save my bars"], 120, function() B:SaveView() end)
	f.saveBtn:SetPoint("TOPLEFT", f, "TOPLEFT", x, -80)
	f.renameBtn = S:Button(f, L["Rename"], 116, function() B:RenameView() end)
	f.renameBtn:SetPoint("LEFT", f.saveBtn, "RIGHT", 6, 0)
	f.list = {}
	for i = 1, LIST_ROWS do
		local row = CreateFrame("Button", nil, f, "BackdropTemplate")
		row:SetSize(242, 20)
		row:SetPoint("TOPLEFT", f, "TOPLEFT", x, -108 - (i - 1) * 22)
		S:Backdrop(row, 0.6)
		row.text = S:Font(row, 11)
		row.text:SetPoint("LEFT", 6, 0)
		row.text:SetPoint("RIGHT", -6, 0)
		row.text:SetJustifyH("LEFT")
		row:SetScript("OnClick", function(btn) B:SelectLayout(btn.layout) end)
		f.list[i] = row
	end
	f.loadBtn = S:Button(f, L["Load"], 116, function() B:LoadView() end)
	f.loadBtn:SetPoint("TOPLEFT", f, "TOPLEFT", x, -108 - LIST_ROWS * 22 - 4)
	f.deleteBtn = S:Button(f, L["Delete"], 120, function() B:DeleteView() end)
	f.deleteBtn:SetPoint("LEFT", f.loadBtn, "RIGHT", 6, 0)
	f.listNote = S:Font(f, 10)
	f.listNote:SetPoint("TOPLEFT", f.loadBtn, "BOTTOMLEFT", 0, -6)
	f.listNote:SetWidth(242)
	f.listNote:SetJustifyH("LEFT")
	f.listNote:SetTextColor(unpack(S.colors.muted))
	f.listNote:SetText(L["Load shows a layout here first (higher ranks you learned since are used); Apply puts it on your bars."])
	f:SetScript("OnHide", function() B.selected = nil B.dragFrom = nil end)
	self.frame = f
end

-- the proposal on screen: view = { bars, current, proposal, left, note }
function B:SetView(view)
	self.view = view
	self.selected = nil
	if self.frame and self.frame:IsShown() then self:Paint() end
end

function B:ShowSuggestion()
	local sug = self:Suggest()
	local src = sug.fromCasters and L["rotation from Casters of Azeroth"] or L["rotation from the built-in table"]
	sug.note = (sug.specName ~= "" and (sug.specName .. ", ") or "") .. src
	self:SetView(sug)
end

function B:Open()
	if not self.frame then self:CreatePanel() end
	self.frame:Show()
	if self.frame.nameBox and (self.frame.nameBox:GetText() or "") == "" then
		local _, specName = self:Spec()
		self.frame.nameBox:SetText(specName or "")
	end
	self:ShowSuggestion()
	self:Paint()
end

function B:Toggle()
	if self.frame and self.frame:IsShown() then self.frame:Hide() else self:Open() end
end

local function hex(col)
	local function b(v) return math.floor(v * 255 + 0.5) end
	return ("|cff%02x%02x%02x"):format(b(col[1]), b(col[2]), b(col[3]))
end

function B:Paint()
	local f, v = self.frame, self.view
	if not (f and v) then return end
	local locks = self:Cfg().locks
	local _, specName = self:Spec()
	f.title:SetText(L["Bar layouts"] .. (specName ~= "" and ("  |cff999999" .. specName .. "|r") or ""))
	local order = v.bars.order
	local changes = 0
	for r = 1, 4 do
		local page = v.bars.pages[r]
		local naga = page == 4 and #v.bars.naga > 0
		f.rows[r]:SetText(page and (L[self.pagename[page]] .. " (" .. ((page - 1) * 12 + 1) .. "-" .. (page * 12) .. ")"
			.. (naga and (", " .. L["Naga plate keys"]) or "")) or "")
	end
	local tierOf = {}
	for _, s in ipairs(order) do tierOf[s.slot] = s.tier end
	for _, c in ipairs(f.cells) do
		local page = v.bars.pages[c.row]
		local slot = page and (page - 1) * 12 + c.index
		c.slot = slot
		if slot then
			local have, want = v.current[slot], v.proposal[slot]
			c.icon:SetTexture(B.Icon(want, slot))
			c.icon:SetShown(want ~= nil)
			local changed = not B.Same(have, want)
			c.changed = changed
			c.locked = locks[slot] and true or false
			c.now:SetTexture(changed and B.Icon(have, slot) or nil)
			c.now:SetShown(changed and have ~= nil)
			if changed then changes = changes + 1 end
			-- easy keys: 1 main bar 1-6, 2 Naga keys, 3 main bar 7-12
			local t = tierOf[slot]
			c.key:SetText(t == 2 and "N" or "")
			c.mark:SetText(c.locked and (hex(S.colors.hint) .. "L|r") or "")
			local col = (self.selected == slot and S.colors.text) or (c.locked and S.colors.hint) or (changed and S.colors.accent) or nil
			if col then c:SetBackdropBorderColor(col[1], col[2], col[3], 1) else c:SetBackdropBorderColor(0, 0, 0, 1) end
			c:Show()
		else
			c:Hide()
		end
	end
	local lines = {}
	if v.note then lines[#lines + 1] = v.note end
	lines[#lines + 1] = changes == 0 and L["No changes: your bars already look like this."] or L["%d slots change."]:format(changes)
	if v.left and #v.left > 0 then
		local names = {}
		for i = 1, math.min(5, #v.left) do names[#names + 1] = B.Name(v.left[i]) end
		lines[#lines + 1] = L["No room for %d: %s"]:format(#v.left, table.concat(names, ", ") .. (#v.left > 5 and ", ..." or ""))
	end
	if v.missing and #v.missing > 0 then
		local names = {}
		for i = 1, math.min(5, #v.missing) do names[#names + 1] = B.Name(v.missing[i]) end
		lines[#lines + 1] = L["Not known any more (left empty): %s"]:format(table.concat(names, ", "))
	end
	if combat() then lines[#lines + 1] = hex(S.colors.warn) .. L["In combat: nothing changes until the fight ends."] .. "|r" end
	f.status:SetText(table.concat(lines, "\n"))
	f.applyBtn.text:SetTextColor(unpack((combat() or changes == 0) and S.colors.muted or S.colors.text))
	f.undoBtn.text:SetTextColor(unpack((combat() or not self:LastBefore()) and S.colors.muted or S.colors.text))
	self:PaintList()
end

function B:CellTip(c)
	local v = self.view
	if not (v and c.slot) then return end
	GameTooltip:SetOwner(c, "ANCHOR_TOP")
	GameTooltip:AddLine(self:SlotLabel(c.slot, v.bars), 0.41, 0.8, 0.94)
	GameTooltip:AddLine(L["New: %s"]:format(B.Name(v.proposal[c.slot])), 1, 1, 1)
	local want = v.proposal[c.slot]
	if type(want) == "table" and want.group and B.grouplabel[want.group] then
		GameTooltip:AddLine(L["Group: %s"]:format(L[B.grouplabel[want.group]]), 0.6, 0.65, 0.71)
	end
	GameTooltip:AddLine(L["Now: %s"]:format(B.Name(v.current[c.slot])), 0.6, 0.65, 0.71)
	if c.locked then GameTooltip:AddLine(L["Locked: keeps what is there."], 1, 0.82, 0.25) end
	GameTooltip:AddLine(L["Drag or click to swap. Right-click: lock."], 0.6, 0.65, 0.71, true)
	GameTooltip:Show()
end

function B:CellClick(c, button)
	local v = self.view
	if not (v and c.slot) then return end
	if button == "RightButton" then
		B.ToggleLock(v.proposal, v.current, self:Cfg().locks, c.slot)
		self.selected = nil
	elseif self.selected and self.selected ~= c.slot then
		B.Swap(v.proposal, self:Cfg().locks, self.selected, c.slot)
		self.selected = nil
	elseif self.selected == c.slot then
		self.selected = nil
	else
		self.selected = c.slot
	end
	self:Paint()
end

function B:DragStop()
	local from = self.dragFrom
	self.dragFrom = nil
	local v, f = self.view, self.frame
	if not (from and v and f) then return end
	for _, c in ipairs(f.cells) do
		if c.slot and c:IsShown() and c:IsMouseOver() then
			if c.slot ~= from then B.Swap(v.proposal, self:Cfg().locks, from, c.slot) end
			break
		end
	end
	self.selected = nil
	self:Paint()
end

---------------------------------------------------------------------------
-- Apply and undo: one click = one apply, out of combat
---------------------------------------------------------------------------
function B:Report(placed, failed, why)
	if placed == nil then
		NoA:Print(why == "combat" and L["Not in combat: try again after the fight."] or L["Your client cannot place actions."])
		return
	end
	if why == "aborted" then
		NoA:Print(L["A fight started: stopped after %d slots. Undo puts your bars back."]:format(placed))
	elseif placed == 0 and failed == 0 then
		NoA:Print(L["No changes: your bars already look like this."])
	else
		NoA:Print(L["Bars set: %d slots changed. Undo: /razer bars undo."]:format(placed)
			.. (failed > 0 and (" " .. L["%d could not be placed."]:format(failed)) or ""))
	end
end

function B:ApplyView()
	local v = self.view
	if not v then return end
	if combat() then self:Report(nil, nil, "combat") return end
	local placed, failed, why = self:Apply(v.proposal, v.bars.order, "panel")
	self:Report(placed, failed, why)
	v.current = self:Snapshot(v.bars.order)
	self:Paint()
end

-- put the newest "Before" back (that apply saves a "Before" too: undo again = redo)
function B:Undo()
	if combat() then self:Report(nil, nil, "combat") return end
	local lay = self:LastBefore()
	if not lay then NoA:Print(L["Nothing to undo."]) return end
	local bars = self:Bars()
	local wanted = self:LoadSlots(lay)
	local placed, failed, why = self:Apply(wanted, bars.order, "undo")
	self:Report(placed, failed, why)
	if self.view then
		self.view.current = self:Snapshot(self.view.bars.order)
		if self.frame and self.frame:IsShown() then self:Paint() end
	end
end

---------------------------------------------------------------------------
-- Saved layouts
---------------------------------------------------------------------------
function B:LayoutText(lay)
	local tag = lay.specName and lay.specName ~= "" and (" |cff999999[" .. lay.specName .. "]|r") or ""
	return (lay.before and "|cff999999" or "") .. (lay.name or "?") .. (lay.before and "|r" or "") .. tag
end

function B:PaintList()
	local f = self.frame
	if not f then return end
	local saved = self:Cfg().saved
	if self.selected_layout and not self:Find(self.selected_layout) then self.selected_layout = nil end
	for i, row in ipairs(f.list) do
		local lay = saved[i]
		row.layout = lay
		if lay then
			row.text:SetText(self:LayoutText(lay))
			local sel = lay == self.selected_layout
			local a = S.colors.accent
			if sel then row:SetBackdropBorderColor(a[1], a[2], a[3], 1) else row:SetBackdropBorderColor(0, 0, 0, 1) end
			row:Show()
		else
			row:Hide()
		end
	end
	f.deleteBtn.text:SetText(self.confirmDelete and L["Sure? Click again"] or L["Delete"])
end

function B:SelectLayout(lay)
	self.selected_layout = lay
	self.confirmDelete = nil
	if lay and self.frame then self.frame.nameBox:SetText(lay.name or "") end
	self:PaintList()
end

function B:SaveView()
	local f = self.frame
	local name = f and f.nameBox:GetText() or ""
	name = name:match("^%s*(.-)%s*$")
	local _, specName = self:Spec()
	if name == "" then name = (specName ~= "" and specName or L["Layout"]) .. " " .. (date and date("%d/%m %H:%M") or "") end
	local lay = self:Save(name, self:Snapshot())
	self.selected_layout = lay
	NoA:Print(L["Saved: %s."]:format(name))
	self:PaintList()
end

function B:RenameView()
	local lay = self.selected_layout
	if not lay then NoA:Print(L["Pick a layout in the list first."]) return end
	if self:Rename(lay, self.frame.nameBox:GetText()) then self:PaintList() end
end

function B:DeleteView()
	local lay = self.selected_layout
	if not lay then NoA:Print(L["Pick a layout in the list first."]) return end
	if not self.confirmDelete then
		self.confirmDelete = true
		self:PaintList()
		if C_Timer and C_Timer.NewTimer then
			C_Timer.NewTimer(4, function() self.confirmDelete = nil self:PaintList() end)
		end
		return
	end
	self.confirmDelete = nil
	self:Delete(lay)
	self.selected_layout = nil
	self:PaintList()
end

-- a saved layout in the preview (ranks as known now); locked slots stay as they are
function B:LoadView()
	local lay = self.selected_layout
	if not lay then NoA:Print(L["Pick a layout in the list first."]) return end
	local bars = self:Bars()
	local current = self:Snapshot(bars.order)
	local proposal, missing = self:LoadSlots(lay)
	local locks = self:Cfg().locks
	for _, s in ipairs(bars.order) do
		local have = current[s.slot]
		if locks[s.slot] or (type(have) == "table" and have.kind == "other") then proposal[s.slot] = have end
	end
	self:SetView({ bars = bars, current = current, proposal = proposal, missing = missing, left = {},
		note = L["Layout: %s"]:format(lay.name or "?") })
end

---------------------------------------------------------------------------
-- New spell: a small note with a suggested slot; placed only on your click
---------------------------------------------------------------------------
function B:CreateNote()
	local n = CreateFrame("Frame", "RazersOfAzerothNewSpell", UIParent, "BackdropTemplate")
	n:SetSize(340, 62)
	n:SetPoint("TOP", UIParent, "TOP", 0, -140)
	n:SetFrameStrata("MEDIUM")
	S:Backdrop(n, 0.9)
	S:Scaled(n)
	n:Hide()
	n.icon = n:CreateTexture(nil, "ARTWORK")
	n.icon:SetSize(36, 36)
	n.icon:SetPoint("TOPLEFT", 8, -8)
	n.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
	n.text = S:Font(n, 11)
	n.text:SetPoint("TOPLEFT", n.icon, "TOPRIGHT", 8, 0)
	n.text:SetPoint("RIGHT", n, "RIGHT", -8, 0)
	n.text:SetJustifyH("LEFT")
	n.placeBtn = S:Button(n, L["Place it"], 90, function() B:PlaceNote() end)
	n.placeBtn:SetPoint("BOTTOMLEFT", n.icon, "BOTTOMRIGHT", 8, -12)
	n.laterBtn = S:Button(n, L["Not now"], 90, function() B:NextNote() end)
	n.laterBtn:SetPoint("LEFT", n.placeBtn, "RIGHT", 6, 0)
	n.panelBtn = S:Button(n, L["Layouts"], 90, function() B:NextNote() B:Open() end)
	n.panelBtn:SetPoint("LEFT", n.laterBtn, "RIGHT", 6, 0)
	self.note = n
end

-- called by Layouts.lua for each new spell: e (entry), slot (nil: no free slot)
function B:Notify(e, slot, bars)
	self.notes = self.notes or {}
	self.notes[#self.notes + 1] = { e = e, slot = slot, label = slot and self:SlotLabel(slot, bars) or nil }
	self:ShowNote()
end

function B:ShowNote()
	local item = self.notes and self.notes[1]
	if not item then hide(self.note) return end
	if combat() then return end -- after the fight
	if not self.note then self:CreateNote() end
	local n = self.note
	n.icon:SetTexture(B.Icon(item.e))
	if item.slot then
		n.text:SetText(L["New spell: %s. Suggested place: %s."]:format(B.Name(item.e), item.label or "?"))
		n.placeBtn:Show()
	else
		n.text:SetText(L["New spell: %s. No free slot on your bars: open the layouts to make room."]:format(B.Name(item.e)))
		n.placeBtn:Hide()
	end
	n:Show()
end

function B:NextNote()
	if self.notes then table.remove(self.notes, 1) end
	self:ShowNote()
end

function B:PlaceNote()
	local item = self.notes and self.notes[1]
	if not item then return end
	if combat() then self:Report(nil, nil, "combat") return end
	local ok, why = self:PlaceOne(item.e, item.slot)
	if ok then
		NoA:Print(L["%s placed on %s."]:format(B.Name(item.e), item.label or "?"))
	elseif why == "taken" then
		NoA:Print(L["That slot is not empty any more: open the layouts (/razer bars)."])
	else
		NoA:Print(L["%d could not be placed."]:format(1))
	end
	self:NextNote()
	if self.view then
		self.view.current = self:Snapshot(self.view.bars.order)
		if self.frame and self.frame:IsShown() then self:Paint() end
	end
end

-- combat starts (true) or ends: the note waits, the panel says so
function B:OnCombat(on)
	if on then
		hide(self.note)
	else
		self:ShowNote()
	end
	if self.frame and self.frame:IsShown() then self:Paint() end
end
