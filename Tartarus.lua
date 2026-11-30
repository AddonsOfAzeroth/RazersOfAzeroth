-- Razers of Azeroth by DinX: the Tartarus bar. A bar shaped like the Razer
-- Tartarus (rows 01-05, 06-10, 11-15, 16-19; the left column sits a little
-- lower, as on the keypad) and a second block for its Hypershift layer (the
-- thumb modifier, key 20). Its own keys, so it works next to a Naga at once:
--   layer 1:   Ctrl + Shift + 1 2 3 4 5 / Q W E R T / A S D F G / Z X C V
--   Hypershift: Alt + Ctrl + Shift + the same keys
-- WoW binds none of these. The bar itself is a keypad (Keypad.lua).
local _, ns = ...
local NoA = ns.NoA
local L = NoA.L

local T = NoA:NewKeypad({
	name = "Tartarus",
	key = "tartarus",
	frame = "RazersOfAzerothTartarus",
	label = "Tartarus bar", -- translated when the bar is built
	point = { "BOTTOMLEFT", UIParent, "BOTTOMLEFT", 320, 240 },
	BLOCKS = 2,
	COUNT = 19,
	ROWS = { { 1, 2, 3, 4, 5 }, { 6, 7, 8, 9, 10 }, { 11, 12, 13, 14, 15 }, { 16, 17, 18, 19 } },
	STAGGER = 10, -- the left column sits this much lower
	BASE = { "1", "2", "3", "4", "5", "Q", "W", "E", "R", "T", "A", "S", "D", "F", "G", "Z", "X", "C", "V" },
	LAYER_MOD = { "CTRL-SHIFT-", "ALT-CTRL-SHIFT-" }, -- layer 1, Hypershift
})

function T.Defaults(t)
	if t.hyper == nil then t.hyper = true end
end

function T:Mod(layer) return self.LAYER_MOD[layer] end
function T:BlockOn(layer) return layer == 1 or self.Cfg().hyper and true or false end
function T:Title(layer)
	return layer == 1 and L["Ctrl+Shift + key"] or L["Alt+Ctrl+Shift + key (Hypershift, key 20)"]
end
function T:Label(layer, i) return self.BASE[i] end -- the block's title says Ctrl+Shift or Alt+Ctrl+Shift
function T:Name(layer, i) return L["Tartarus %02d"]:format(i) .. (layer == 2 and " (Hypershift)" or "") end
function T:Hint(layer, i) return (layer == 2 and (L["Hyper"] .. " ") or "") .. self.BASE[i] end
