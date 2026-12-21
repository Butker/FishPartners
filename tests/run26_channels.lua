-- 2.3.0 update channels: version compare with -preview/-beta/-rc suffix
dofile(TESTS .. "/mock.lua")
local ns = {}
local toc = io.open(ADDON_ROOT .. "/FishPartners.toc"):read("a")
for line in toc:gmatch("[^\r\n]+") do if not line:match("^##") and line:match("%.lua$") then
  assert(loadfile(ADDON_ROOT .. "/" .. line:gsub("\\", "/")))("FishPartners", ns) end end
local C = ns.Update.Compare
local function check(name, cond) print((cond and "PASS " or "FAIL ") .. name) end
check("preview < plain", C("2.3.0-preview.5", "2.3.0") == -1)
check("plain > preview", C("2.3.0", "2.3.0-preview.5") == 1)
check("preview > older stable", C("2.3.0-preview.5", "2.2.0") == 1)
check("higher preview newer", C("2.3.0-preview.10", "2.3.0-preview.9") == 1)
check("equal preview", C("2.3.0-preview.5", "2.3.0-preview.5") == 0)
check("beta/rc suffix", C("2.3.0-rc.1", "2.3.0") == -1 and C("2.3.0-beta.2", "2.3.0-beta.1") == 1)
check("plain unchanged", C("2.2.0", "2.10.0") == -1 and C("2.2", "2.2.0") == 0)
check("garbage nil", C("dev", "2.2.0") == nil)
print("OK")
