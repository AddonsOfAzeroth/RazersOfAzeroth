-- Razers of Azeroth by DinX: the Corsair G-key bar. A bar shaped like the
-- G-keys of a Corsair keyboard (G1-G18, three wide): three series of six
-- (G1-G6, G7-G12, G13-G18), each sending 1 2 3 4 5 6 with a modifier of its
-- own. Set the keys in iCUE; pick the modifiers here:
--   G1-G6:   Ctrl + Shift + 1-6
--   G7-G12:  Alt + Ctrl + Shift + 1-6
--   G13-G18: Alt + Shift + 1-6
-- The same keys as the Tartarus may be used: then use one of the two bars.
-- The bar itself is a keypad (Keypad.lua).
local _, ns = ...
local NoA = ns.NoA
local L = NoA.L

local G = NoA:NewKeypad({
	name = "Corsair",
	key = "corsair",
	frame = "RazersOfAzerothCorsair",
	label = "Corsair G-key bar", -- translated when the bar is built
	point = { "BOTTOMLEFT", UIParent, "BOTTOMLEFT", 40, 240 },
	BLOCKS = 3,
	COUNT = 6,
	ROWS = { { 1, 2, 3 }, { 4, 5, 6 } },
	BASE = { "1", "2", "3", "4", "5", "6" },
	minWidth = 116,
})

-- the modifiers you can pick for a series, in the order of the list
G.MODS = { "CTRL-SHIFT-", "ALT-CTRL-SHIFT-", "ALT-SHIFT-", "ALT-CTRL-", "CTRL-", "ALT-", "SHIFT-" }
G.DEFAULT_MODS = { "CTRL-SHIFT-", "ALT-CTRL-SHIFT-", "ALT-SHIFT-" }

local VALID = {}
for _, m in ipairs(G.MODS) do VALID[m] = true end

function G.Defaults(t)
	if type(t.mods) ~= "table" then t.mods = {} end
	for s = 1, 3 do
		if not VALID[t.mods[s]] then t.mods[s] = G.DEFAULT_MODS[s] end
	end
end

-- "ALT-CTRL-SHIFT-" -> "Alt+Ctrl+Shift"
function G.ModText(mod)
	local t = {}
	for part in (mod or ""):gmatch("(%u+)%-") do
		t[#t + 1] = part == "CTRL" and "Ctrl" or part == "ALT" and "Alt" or part == "SHIFT" and "Shift" or part
	end
	return table.concat(t, "+")
end

-- the G-number of button i in series s: series 2, button 1 -> 7
function G.Number(s, i) return (s - 1) * 6 + i end

function G:Mod(layer) return self.Cfg().mods[layer] end
function G:BlockOn() return true end
function G:Title(layer)
	return ("G%d-G%d: %s + 1-6"):format(G.Number(layer, 1), G.Number(layer, 6), G.ModText(self:Mod(layer)))
end
function G:Label(layer, i) return "G" .. G.Number(layer, i) end
function G:Name(layer, i) return "Corsair G" .. G.Number(layer, i) end
function G:Hint(layer, i) return "G" .. G.Number(layer, i) end

-- the modifier choices for the settings: { value, label }
function G.ModChoices()
	local out = {}
	for _, m in ipairs(G.MODS) do out[#out + 1] = { m, G.ModText(m) } end
	return out
end

-- a key both this bar and the Tartarus want (only one gets it): the first one, or nil
function G:Clash()
	local Tt = NoA.Tartarus
	if not (Tt and self.Cfg().enabled and Tt.Cfg().enabled) then return end
	for _, tl in ipairs(Tt:Layers()) do
		for ti = 1, Tt.COUNT do
			local k = Tt:Key(tl, ti)
			for s = 1, 3 do
				for i = 1, self.COUNT do
					if self:Key(s, i) == k then return k end
				end
			end
		end
	end
end
