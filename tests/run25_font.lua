-- 2.1.6 font toggle: Tinos default, /fp font tnr|classic
dofile(TESTS .. "/mock.lua")
local ns = {}
local toc = io.open(ADDON_ROOT .. "/FishPartners.toc"):read("a")
for line in toc:gmatch("[^\r\n]+") do if not line:match("^##") and line:match("%.lua$") then
  assert(loadfile(ADDON_ROOT .. "/" .. line:gsub("\\", "/")))("FishPartners", ns) end end
local function check(name, cond, detail) print((cond and "PASS " or "FAIL ") .. name .. (detail and ("  [" .. detail .. "]") or "")) end
local TNR = "Interface\\AddOns\\FishPartners\\Fonts\\Tinos-Regular.ttf"
-- existing DB without a font key gets the default
FishPartnersDB = { settings = {} }
fire("PLAYER_LOGIN"); advance(25)
check("existing DB gets font=tnr", ns.db.font == "tnr", tostring(ns.db.font))
check("UI.FONT is Tinos", ns.UI.FONT == TNR, ns.UI.FONT)
check("UI.FONT_HEAD is Tinos Bold", ns.UI.FONT_HEAD:find("Tinos%-Bold%.ttf") ~= nil)
local printed = {}
local old = ns.Print; ns.Print = function(m) printed[#printed + 1] = m end
local function fp(m) SlashCmdList.FISHPARTNERS(m) end
fp("font foo")
check("invalid arg rejected", ns.db.font == "tnr" and printed[#printed]:find("Usage"), printed[#printed])
fp("font classic")
check("classic saved", ns.db.font == "classic")
check("prints reload hint", printed[#printed]:find("/reload") ~= nil)
check("no live re-skin", ns.UI.FONT == TNR)
ns.UI.ApplyFont()
check("classic paths after reload", ns.UI.FONT == "Fonts\\ARIALN.TTF" and ns.UI.FONT_HEAD == "Fonts\\FRIZQT__.TTF")
fp("font")
check("no arg shows current", printed[#printed]:find("classic") ~= nil)
fp("FONT TNR")
check("tnr saved", ns.db.font == "tnr")
ns.UI.ApplyFont()
check("tnr paths after reload", ns.UI.FONT == TNR)
check("font files ship", io.open(ADDON_ROOT .. "/Fonts/Tinos-Regular.ttf") ~= nil and io.open(ADDON_ROOT .. "/Fonts/Tinos-Bold.ttf") ~= nil and io.open(ADDON_ROOT .. "/Fonts/LICENSE-Tinos.txt") ~= nil)
print("OK")
