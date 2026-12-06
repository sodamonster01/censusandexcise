local frame = { RegisterEvent = function() end, SetScript = function() end }
CreateFrame = function() return frame end
SlashCmdList = {}
local now, zone = 200000, "Town"
time = function() return now end
GetRealZoneText = function() return zone end
UnitExists = function() return true end
UnitIsPlayer = function() return true end
UnitIsUnit = function() return false end
GetUnitName = function(unit) return unit end
UnitClass = function() return "Mage", "MAGE" end
UnitRace = function() return "Human", "Human" end
UnitFactionGroup = function() return "Alliance" end
UnitLevel = function() return 30 end
UnitSex = function() return 2 end
GetGuildInfo = function() return nil end

local CE = {}
assert(loadfile("Core.lua"))("CensusAndExcise", CE)
CE.Core.InitDB()
local db = CE.db.citizens

db.legacy = { lastZone = "Town", lastSeen = now - 86400, faction = "Horde", zones = { Town = 1 } }
db.stale = { lastZone = "Town", lastSeen = now - 86401, faction = "Alliance", zones = { Town = 1 } }
db.other = { lastZone = "Elsewhere", lastSeen = now - 5, faction = "Horde", zones = { Town = 1 } }
db.unknown = { zoneLastSeen = { Town = now - 1 }, faction = "Neutral" }
db.future = { lastZone = "Town", lastSeen = now + 1, faction = "Alliance", zones = { Town = 1 } }
db.invalid = { zoneLastSeen = { Town = math.huge }, faction = "Alliance", zones = { Town = 1 } }
local result = CE.Core.GetRecentZonePopulation("Town", now)
assert(result.total == 2 and result.horde == 1 and result.unknown == 1 and result.alliance == 0)
assert(result.missingTime == 3)
assert(CE.Core.GetRecentZonePopulation(nil, now) == nil)
assert(CE.Core.GetRecentZonePopulation("Town", math.huge) == nil)

-- A newer overall sighting must not overwrite the proven prior-zone timestamp.
db.traveller = { name = "Traveller", lastZone = "Town", lastSeen = now - 10,
    faction = "Alliance", zones = { Town = 1 }, level = 30, firstLevel = 30 }
zone = "Elsewhere"
CE.Core.InspectUnit("Traveller")
assert(db.traveller.zoneLastSeen.Town == now - 10 and db.traveller.zoneLastSeen.Elsewhere == now)
assert(CE.Core.GetRecentZonePopulation("Town", now).alliance == 1)
local encounters = db.traveller.seenCount
now = now + 5
CE.Core.InspectUnit("Traveller")
assert(db.traveller.zoneLastSeen.Elsewhere == now and db.traveller.seenCount == encounters)
db.future = nil
now = now + 86401
assert(CE.Core.GetRecentZonePopulation("Town", now).total == 0)

-- Unknown zone names must not fabricate a timestamp under the fallback name.
zone = nil
CE.Core.InspectUnit("Newcomer")
local newcomer = CE.Core.GetCitizen("newcomer")
assert(newcomer and newcomer.lastZone == "Azeroth" and (not newcomer.zoneLastSeen or newcomer.zoneLastSeen.Azeroth == nil))
assert(CE.Core.GetRecentZonePopulation("Azeroth", now).total == 0)

-- Recent per-zone storage is bounded and prunes old entries as sightings occur.
for i = 1, 34 do
    zone = "Zone" .. i
    now = now + 1
    CE.Core.InspectUnit("Traveller")
end
local n = 0
for _ in pairs(db.traveller.zoneLastSeen) do n = n + 1 end
assert(n == 32 and db.traveller.zoneLastSeen.Zone34 == now)
assert(db.traveller.zoneLastSeen.Zone1 == nil)

-- Scoreboard observations participate in the same timestamp history.
IsInInstance = function() return true, "pvp" end
GetNumBattlefieldScores = function() return 1 end
GetRealmName = function() return "Realm" end
C_PvP = { GetScoreInfo = function()
    return { name = "Opponent", faction = 0, classToken = "MAGE", raceName = "Orc" }
end }
zone = "Battleground"
CE.Core.RecordBattlegroundRoster()
local opp = CE.Core.GetCitizen("opponent")
assert(opp and opp.zoneLastSeen.Battleground == now)
assert(CE.Core.GetRecentZonePopulation("Battleground", now).horde == 1)
zone = "Second BG"
now = now + 1
CE.Core.RecordBattlegroundRoster()
opp = CE.Core.GetCitizen("opponent")
assert(opp.zoneLastSeen.Battleground == now - 1)
assert(opp.zoneLastSeen["Second BG"] == now)
print("zone recent tests passed")
