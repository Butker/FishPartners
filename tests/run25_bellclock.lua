-- 2.2.0 bell-opened sessions: the clock starts at the first combat entry
dofile(TESTS .. "/mock.lua")
local inCombat = false
UnitAffectingCombat = function() return inCombat end
local ns = {}
local toc = io.open(ADDON_ROOT .. "/FishPartners.toc"):read("a")
for line in toc:gmatch("[^\r\n]+") do if not line:match("^##") and line:match("%.lua$") then
  assert(loadfile(ADDON_ROOT .. "/" .. line:gsub("\\", "/")))("FishPartners", ns) end end
fire("PLAYER_LOGIN"); advance(25)
local function check(name, cond) print((cond and "PASS " or "FAIL ") .. name) end
local S = ns.Session
local function coin(a) ns:Fire("LEDGER_ENTRY", { k = "LOOT", a = a, c = ns.CharKey(), t = time() }) end

-- armed, out of combat
S:Start({ waitForCombat = true }); advance(100)
check("armed: elapsed 0", S:Elapsed() == 0 and ns.cdb.session.waiting)
coin(500)
check("pre-pull coin counts", ns.cdb.session.coin == 500)
fire("PLAYER_REGEN_DISABLED"); advance(30)
check("combat starts clock", not ns.cdb.session.waiting and S:Elapsed() >= 29 and ns.cdb.session.clockStart ~= nil)
S:Discard()

-- pause while armed
S:Start({ waitForCombat = true }); S:TogglePause()
fire("PLAYER_REGEN_DISABLED"); advance(10)
check("paused: combat ignored", ns.cdb.session.waiting and S:Elapsed() == 0)
S:TogglePause(); advance(10)
check("resumed: still waiting", ns.cdb.session.waiting and S:Elapsed() == 0)
fire("PLAYER_REGEN_DISABLED"); advance(20)
check("next combat starts clock", S:Elapsed() >= 19)
S:Discard()

-- reload / logout while armed
S:Start({ waitForCombat = true }); fire("PLAYER_LOGOUT"); advance(5)
check("logout keeps armed, elapsed 0", ns.cdb.session.waiting and S:Elapsed() == 0)
S:Discard()

-- stop with loot / empty
S:Start({ waitForCombat = true }); coin(900); local n = #ns.cdb.archive; S:Stop()
check("stop with coin books dur 0", #ns.cdb.archive == n + 1 and ns.cdb.archive[1].dur == 0 and ns.cdb.archive[1].coin == 900)
S:Start({ waitForCombat = true }); n = #ns.cdb.archive; S:Stop()
check("stop empty discards", #ns.cdb.archive == n and ns.cdb.session == nil)

-- in combat at click, and manual start
inCombat = true
S:Start({ waitForCombat = true }); advance(10)
check("in combat: runs at once", not ns.cdb.session.waiting and S:Elapsed() >= 9)
S:Discard(); inCombat = false
S:Start(); advance(10)
check("manual start: instant clock", not ns.cdb.session.waiting and S:Elapsed() >= 9)
S:Discard()
print("errors:", #ns.errors)
print("OK25")
