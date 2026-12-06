local frames = {}
local methods = {}
local mt = { __index = function(_, key)
    if key:sub(1, 1) == "_" then return nil end
    return methods[key] or function() end
end }

function CreateFrame(_, name)
    local frame = setmetatable({ scripts = {}, shown = true, name = name }, mt)
    frames[#frames + 1] = frame
    return frame
end
function methods:SetScript(event, fn) self.scripts[event] = fn end
function methods:CreateFontString() return CreateFrame("FontString") end
function methods:CreateTexture() return CreateFrame("Texture") end
function methods:SetText(text) self.text = text end
function methods:GetText() return rawget(self, "text") end
function methods:SetSize(w, h) self.width, self.height = w, h end
function methods:SetHeight(h) self.height = h end
function methods:GetWidth() return rawget(self, "width") or 200 end
function methods:GetStringWidth() return 100 end
function methods:SetShown(shown) self.shown = shown end
function methods:Show() self.shown = true end
function methods:Hide() self.shown = false end
function methods:IsShown() return self.shown end

UIParent = CreateFrame("Frame")
UISpecialFrames = {}
SlashCmdList = {}
STANDARD_TEXT_FONT = "test"
time = function() return 100000 end
local currentZone = "Town"
GetRealZoneText = function() return currentZone end
local ticker
C_Timer = { NewTicker = function(_, fn)
    ticker = { callback = fn, Cancel = function(self) self.cancelled = true end }
    return ticker
end }
tinsert = table.insert

local CE = {}
assert(loadfile("Core.lua"))("CensusAndExcise", CE)
assert(loadfile("UI.lua"))("CensusAndExcise", CE)
CE.Core.InitDB()

local function citizen(timestamp, race, class, faction, zones)
    return {
        lastSeen = timestamp, raceFile = race, raceLoc = race, classFile = class,
        faction = faction or "Alliance", lastZone = "Town", zones = zones or { Town = 1 },
    }
end
local db = CE.db.citizens
for i = 1, 502 do
    db[string.format("person%03d", i)] = citizen(1000 - i, "Human", "MAGE")
end
db.person001 = citizen(999, "Dwarf", "WARRIOR", "Horde", { Other = 1 })
db.person500.lastSeen = 500
db.person501.lastSeen = 500
db.person501.raceFile, db.person501.raceLoc, db.person501.classFile = "Gnome", "Gnome", "ROGUE"
db.person002.raceFile, db.person002.raceLoc = "Other", "Unknown"
db.person003.classFile = "INVALID"
db.person004.raceFile, db.person004.raceLoc = "Skyborne", "Windshaper Skyborne"
db.untimed = citizen(nil, "Human", "MAGE")
db.badtime = citizen(-1, "Human", "MAGE")
db.infinite = citizen(math.huge, "Human", "MAGE")

local result = CE.Core.CompareRecentCitizens("ALL", "ALL")
assert(result.recent.total == 500 and result.earlier.total == 2)
assert(result.recent.classified == 498 and result.earlier.classified == 2)
assert(result.unordered == 3 and result.cutoffTied)
local gnome, custom
for _, h in ipairs(result.highlights) do
    if h.label == "Gnome Rogue" then gnome = h end
    if h.label == "Skyborne Mage" then custom = h end
end
assert(gnome and gnome.recent == 0 and gnome.earlier == 1 and gnome.points == -50)
assert(custom and custom.recent == 1 and custom.earlier == 0)

result = CE.Core.CompareRecentCitizens("Alliance", "Town")
assert(result.recent.total == 499 and result.earlier.total == 2)
assert(CE.Core.ComputeDemographics("Alliance", "Town").total == 504)
result = CE.Core.CompareRecentCitizens("Horde", "Other")
assert(result.recent.total == 1 and result.earlier.total == 0 and #result.highlights == 0)
result = CE.Core.CompareRecentCitizens("Alliance", "Missing")
assert(result.recent.total == 0 and result.earlier.total == 0)

db.person501.lastSeen = 499
result = CE.Core.CompareRecentCitizens("ALL", "ALL")
assert(not result.cutoffTied)
for i = 501, 502 do db[string.format("person%03d", i)] = nil end
result = CE.Core.CompareRecentCitizens("ALL", "ALL")
assert(result.recent.total == 500 and result.earlier.total == 0 and #result.highlights == 0)

CE.UI.OpenTab("DEMO")
local function button(label)
    for _, frame in ipairs(frames) do
        if type(frame._label) == "table" and frame._label.text == label then return frame end
    end
    error("missing button: " .. label)
end
local main
for _, frame in ipairs(frames) do if frame.name == "CensusAndExciseFrame" then main = frame end end
assert(main and main.height == 520)
button("L500").scripts.OnClick()
assert(main.height == 656)
local unavailable = false
for _, frame in ipairs(frames) do
    if type(frame.text) == "string" and frame.text:find("Comparison unavailable", 1, true) then unavailable = true end
end
assert(unavailable)
db.older = citizen(1, "Gnome", "ROGUE")
CE.UI.Refresh()
local percentagePoints, samples = false, false
for _, frame in ipairs(frames) do
    local text = rawget(frame, "text")
    if type(text) == "string" then
        if text:find("percentage points", 1, true) then percentagePoints = true end
        if text:find("earlier 1 (1 known) - small earlier sample", 1, true) then samples = true end
    end
end
assert(percentagePoints and samples)
button("CITIZENS").scripts.OnClick()
assert(main.height == 520)
button("DEMOGRAPHICS").scripts.OnClick()
assert(main.height == 656)
button("L500").scripts.OnClick()
assert(main.height == 520)
db.zoneone = citizen(99999, "Human", "MAGE", "Alliance")
db.zonetwo = citizen(99999, "Orc", "WARRIOR", "Horde")
button("ZONE 24H").scripts.OnClick()
assert(main.height == 656)
local foundSample, foundSplit, foundCaveat = false, false, false
for _, frame in ipairs(frames) do
    local text = rawget(frame, "text")
    if type(text) == "string" then
        if text:find("2 distinct stored characters recorded", 1, true) then foundSample = true end
        if text:find("Alliance: 1    Horde: 1    Unknown faction: 0", 1, true) then foundSplit = true end
        if text:find("not players currently present", 1, true) then foundCaveat = true end
    end
end
assert(foundSample and foundSplit and foundCaveat)
button("HORDE").scripts.OnClick()
foundSplit = false
for _, frame in ipairs(frames) do
    local text = rawget(frame, "text")
    if type(text) == "string" and text:find("Alliance: 1    Horde: 1", 1, true) then foundSplit = true end
end
assert(foundSplit)
currentZone = "Elsewhere"
CE.Notify("ZONE_CHANGED")
local foundZone, empty = false, false
for _, frame in ipairs(frames) do
    local text = rawget(frame, "text")
    if type(text) == "string" then
        if text:find("HOURS: Elsewhere", 1, true) then foundZone = true end
        if text:find("0 distinct stored characters recorded", 1, true) then empty = true end
    end
end
assert(foundZone and empty)
currentZone = nil
ticker.callback()
local unavailableZone = false
for _, frame in ipairs(frames) do
    local text = rawget(frame, "text")
    if type(text) == "string" and text:find("zone or clock unavailable", 1, true) then unavailableZone = true end
end
assert(unavailableZone)
button("L500").scripts.OnClick()
assert(main.height == 656)
assert(ticker.cancelled)
button("L500").scripts.OnClick()
assert(main.height == 520)
print("recent comparison tests passed")
