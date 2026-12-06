-- Migration, lossless round-trip, incremental index parity, and 25,000-citizen benchmark

local frame = { RegisterEvent = function() end, SetScript = function() end }
CreateFrame = function() return frame end
SlashCmdList = {}

local now = 1796570000
time = function() return now end

local curZone = "Stranglethorn Vale"
GetRealZoneText = function() return curZone end
GetZoneText = function() return curZone end

local mockUnit = {}
UnitExists = function() return true end
UnitIsPlayer = function() return true end
UnitIsUnit = function() return false end
GetUnitName = function() return mockUnit.name end
UnitName = function() return mockUnit.name end
UnitClass = function() return mockUnit.classLoc, mockUnit.classFile end
UnitRace = function() return mockUnit.raceLoc, mockUnit.raceFile end
UnitFactionGroup = function() return mockUnit.faction end
UnitLevel = function() return mockUnit.level end
UnitSex = function() return mockUnit.sex end
GetGuildInfo = function() return mockUnit.guild end

-- 1. Test legacy v1 -> v2 migration with custom Forever race + growth + multi-zone
CensusAndExciseDB = {
    schemaVersion = 1,
    meta = { totalEncounters = 12, createdAt = now - 50000 },
    citizens = {
        ["vigil andorhal"] = {
            name = "Vigil Andorhal",
            classFile = "PALADIN",
            classLoc = "Paladin",
            raceFile = "Human",
            raceLoc = "Human",
            faction = "Alliance",
            sex = "M",
            guild = "Knights of Forever",
            level = 36,
            firstLevel = 28,
            lastLevelUp = now - 3600,
            firstZone = "Stormwind City",
            lastZone = "Stranglethorn Vale",
            zones = { ["Stormwind City"] = 3, ["Stranglethorn Vale"] = 4 },
            zoneLastSeen = { ["Stranglethorn Vale"] = now - 60 },
            firstSeen = now - 40000,
            lastSeen = now - 60,
            seenCount = 7,
        },
        ["skywind"] = {
            name = "Skywind",
            classFile = "SHAMAN",
            classLoc = "Shaman",
            raceFile = "Skyborne",
            raceLoc = "Windshaper Skyborne",
            faction = "Horde",
            sex = "F",
            guild = "Sky Clan",
            level = 42,
            firstLevel = 42,
            firstZone = "Orgrimmar",
            lastZone = "Orgrimmar",
            zones = { ["Orgrimmar"] = 2 },
            zoneLastSeen = { ["Orgrimmar"] = now - 120 },
            firstSeen = now - 1000,
            lastSeen = now - 120,
            seenCount = 2,
        },
    },
}

local CE = {}
assert(loadfile("Core.lua"))("CensusAndExcise", CE)
CE.Core.InitDB()

assert(CE.db.schemaVersion == 2)
assert(next(CE.db.citizens) == nil, "Legacy db.citizens should be migrated and cleared")
assert(CE.Core.GetCitizenCount() == 2)

local v = CE.Core.GetCitizen("Vigil Andorhal")
assert(v and v.name == "Vigil Andorhal" and v.classFile == "PALADIN" and v.guild == "Knights of Forever")
assert(v.level == 36 and v.firstLevel == 28 and v.lastLevelUp == now - 3600)
assert(v.firstZone == "Stormwind City" and v.lastZone == "Stranglethorn Vale")
assert(v.zones["Stormwind City"] == 3 and v.zones["Stranglethorn Vale"] == 4)
assert(v.seenCount == 7 and v.zoneLastSeen["Stranglethorn Vale"] == now - 60)

local s = CE.Core.GetCitizen("skywind")
assert(s and s.raceFile == "Skyborne" and s.raceLoc == "Windshaper Skyborne" and s.faction == "Horde" and s.sex == "F")

-- 2. Verify live sighting mutates index incrementally with exact parity
mockUnit = {
    name = "Vigil Andorhal",
    classLoc = "Paladin", classFile = "PALADIN",
    raceLoc = "Human", raceFile = "Human",
    faction = "Alliance", level = 38, sex = 2,
    guild = "Dawn Vanguard",
}
curZone = "Tanaris"
now = now + 1000
CE.Core.InspectUnit("target")

local v2 = CE.Core.GetCitizen("vigil andorhal")
assert(v2.level == 38 and v2.firstLevel == 28 and v2.guild == "Dawn Vanguard" and v2.seenCount == 8)
local dm = CE.Core.ComputeDemographics("ALL", "ALL")
assert(dm.total == 2 and dm.alliance == 1 and dm.horde == 1 and dm.medianLevel == 40 and dm.maxLevel == 42)
local guilds = CE.Core.GetGuildLeaderboard("ALL")
assert(#guilds == 2)
local gNames = {}
for _, g in ipairs(guilds) do gNames[g.guild] = g.members end
assert(gNames["Dawn Vanguard"] == 1 and gNames["Sky Clan"] == 1 and gNames["Knights of Forever"] == nil)

-- Verify RebuildIndex produces identical stats
local beforeTotal = dm.total
local beforeAvg = dm.avgLevel
CE.Core.RebuildIndex()
local dmAfter = CE.Core.ComputeDemographics("ALL", "ALL")
assert(dmAfter.total == beforeTotal and math.abs(dmAfter.avgLevel - beforeAvg) < 0.0001)
assert(dmAfter.medianLevel == 40)

-- 3. Scale & unlimited-cap test: ingest 10,000+ citizens (well past old 5,000 cap!)
local classes = CE.CLASS_ORDER
local allyRaces = { "Human", "NightElf", "Dwarf", "Gnome" }
local hordeRaces = { "Orc", "Scourge", "Tauren", "Troll" }
local zonesList = {
    "Stormwind City", "Orgrimmar", "Stranglethorn Vale", "Tanaris",
    "Barrens", "Westfall", "Arathi Highlands", "Hillsbrad Foothills",
    "Eastern Plaguelands", "Winterspring", "Silithus", "Ironforge",
}
local N = 10000
for i = 1, N do
    local isAlly = (i % 2 == 0)
    local cf = classes[(i % #classes) + 1]
    local rf = isAlly and allyRaces[(i % #allyRaces) + 1] or hordeRaces[(i % #hordeRaces) + 1]
    curZone = zonesList[(i % #zonesList) + 1]
    mockUnit = {
        name = "Citizen " .. i,
        classLoc = CE.CLASS_META[cf].label,
        classFile = cf,
        raceLoc = CE.RACE_META[rf].label,
        raceFile = rf,
        faction = isAlly and "Alliance" or "Horde",
        level = (i % 60) + 1,
        sex = (i % 2 == 0) and 2 or 3,
        guild = (i % 3 ~= 0) and ("Guild " .. ((i % 121) + 1)) or "",
    }
    now = now + 1
    CE.Core.InspectUnit("mouseover")
end

assert(CE.Core.GetCitizenCount() == N + 2, "Must retain ALL citizens with zero 5,000 cap")
assert(next(CE.db.citizens) == nil)

-- Measure packed serialized byte footprint
local totalPackedBytes = 0
local packedCount = 0
for k, str in pairs(CE.db.packed) do
    -- WoW SavedVariables format: \t\t["key"] = "val",\n
    totalPackedBytes = totalPackedBytes + #k + #str + 13
    packedCount = packedCount + 1
end
local avgBytes = totalPackedBytes / packedCount

-- Verify all query APIs return fast & accurate results at 10,002 citizens
local t0 = os.clock()
local demo = CE.Core.ComputeDemographics("ALL", "ALL")
local tDemo = (os.clock() - t0) * 1000
assert(demo.total == N + 2 and demo.alliance == (N / 2) + 1 and demo.horde == (N / 2) + 1)

t0 = os.clock()
local gList = CE.Core.GetGuildLeaderboard("ALL")
local tGuild = (os.clock() - t0) * 1000
assert(#gList >= 120)

t0 = os.clock()
local zList = CE.Core.GetZoneBreakdown("ALL")
local tZone = (os.clock() - t0) * 1000
assert(#zList >= 12)

t0 = os.clock()
local z24 = CE.Core.GetRecentZonePopulation("Stranglethorn Vale", now)
local tZ24 = (os.clock() - t0) * 1000
assert(z24 and z24.total > 500)

t0 = os.clock()
local topCit, totalMatched = CE.Core.GetCitizensList("ALL", "", "LEVEL", 150)
local tCit = (os.clock() - t0) * 1000
assert(#topCit == 150 and totalMatched == N + 2 and topCit[1].rec.level == 60)

t0 = os.clock()
local l500 = CE.Core.CompareRecentCitizens("ALL", "ALL")
local tL500 = (os.clock() - t0) * 1000
assert(l500.recent.total == 500 and l500.earlier.total == N + 2 - 500)

t0 = os.clock()
local one = CE.Core.GetCitizen("citizen 4321")
local tOne = (os.clock() - t0) * 1000
assert(one and one.name == "Citizen 4321")

print(string.format(
    "packed_index tests passed | %d citizens | avg %.1f B/citizen | Demo %.2fms | Guilds %.2fms | Zones %.2fms | Zone24h %.2fms | Top150 %.2fms | L500 %.2fms | Tooltip %.3fms",
    packedCount, avgBytes, tDemo, tGuild, tZone, tZ24, tCit, tL500, tOne
))
