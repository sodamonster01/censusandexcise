local ADDON_NAME, CE = ...

CE.ADDON_NAME = ADDON_NAME
CE.VERSION = "0.5.0"
CE.Core = {}
local Core = CE.Core

CE.listeners = {}

function CE.Subscribe(fn)
    if type(fn) == "function" then
        table.insert(CE.listeners, fn)
    end
end

function CE.Notify(event, ...)
    for _, fn in ipairs(CE.listeners) do
        local ok, err = pcall(fn, event, ...)
        if not ok and geterrorhandler then
            geterrorhandler()(err)
        end
    end
end

-- =========================================================================
-- CONSTANTS & CLASS/RACE METADATA
-- =========================================================================
CE.CLASS_ORDER = {
    "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID",
}

CE.CLASS_META = {
    WARRIOR = { label = "Warrior", short = "War",  r = 0.78, g = 0.61, b = 0.43, hex = "|cffc79c6e" },
    PALADIN = { label = "Paladin", short = "Pal",  r = 0.96, g = 0.55, b = 0.73, hex = "|cfff58cba" },
    HUNTER  = { label = "Hunter",  short = "Hunt", r = 0.67, g = 0.83, b = 0.45, hex = "|cffabd473" },
    ROGUE   = { label = "Rogue",   short = "Rog",  r = 1.00, g = 0.96, b = 0.41, hex = "|cfffff569" },
    PRIEST  = { label = "Priest",  short = "Pri",  r = 0.95, g = 0.95, b = 0.98, hex = "|cffffffff" },
    SHAMAN  = { label = "Shaman",  short = "Sham", r = 0.00, g = 0.44, b = 0.87, hex = "|cff0070de" },
    MAGE    = { label = "Mage",    short = "Mage", r = 0.41, g = 0.80, b = 0.94, hex = "|cff69ccf0" },
    WARLOCK = { label = "Warlock", short = "Lock", r = 0.58, g = 0.51, b = 0.79, hex = "|cff9482c9" },
    DRUID   = { label = "Druid",   short = "Dru",  r = 1.00, g = 0.49, b = 0.04, hex = "|cffff7d0a" },
}

CE.RACE_ORDER = {
    "Human", "NightElf", "Dwarf", "Gnome", "Orc", "Scourge", "Tauren", "Troll",
}

CE.RACE_META = {
    Human    = { label = "Human",     fac = "Alliance", r = 0.45, g = 0.72, b = 0.98 },
    NightElf = { label = "Night Elf", fac = "Alliance", r = 0.68, g = 0.52, b = 0.96 },
    Dwarf    = { label = "Dwarf",     fac = "Alliance", r = 0.88, g = 0.68, b = 0.34 },
    Gnome    = { label = "Gnome",     fac = "Alliance", r = 0.32, g = 0.86, b = 0.78 },
    Orc      = { label = "Orc",       fac = "Horde",    r = 0.42, g = 0.78, b = 0.38 },
    Scourge  = { label = "Undead",    fac = "Horde",    r = 0.72, g = 0.56, b = 0.86 },
    Tauren   = { label = "Tauren",    fac = "Horde",    r = 0.84, g = 0.56, b = 0.36 },
    Troll    = { label = "Troll",     fac = "Horde",    r = 0.24, g = 0.74, b = 0.76 },
}

CE.LEVEL_BRACKETS = {
    { key = "1-9",   label = "1-9",   lo = 1,  hi = 9  },
    { key = "10-19", label = "10-19", lo = 10, hi = 19 },
    { key = "20-29", label = "20-29", lo = 20, hi = 29 },
    { key = "30-39", label = "30-39", lo = 30, hi = 39 },
    { key = "40-49", label = "40-49", lo = 40, hi = 49 },
    { key = "50-59", label = "50-59", lo = 50, hi = 59 },
    { key = "60",    label = "60",    lo = 60, hi = 99 },
}

-- =========================================================================
-- BREAKER PANEL REGISTRY (every module toggle; all default ON)
-- Reuses existing keys showMinimap / showTooltips; adds trackWorld,
-- trackBattlegrounds, trackGrowth, trackGuilds.
-- =========================================================================
CE.BREAKER_GROUPS = {
    { id = "DISPLAY", label = "INTERFACE & DISPLAY" },
    { id = "DATA",    label = "DATA COLLECTION" },
}

CE.BREAKERS = {
    {
        key = "showMinimap", group = "DISPLAY", name = "Minimap Icon", cmd = "/census minimap",
        desc = "Shows the circular gold CEN button on the minimap ring. Left-click opens the registry, right-click opens Citizens, drag to move it.",
        off = "Hides the CEN minimap button immediately. The dashboard stays reachable with /census.",
    },
    {
        key = "showTooltips", group = "DISPLAY", name = "Unit Tooltip Footnotes", cmd = "/census tips", default = true,
        desc = "Adds a 'Census & Excise: Seen Nx' line to player unit tooltips (encounter count, observed level growth, first zone met). Out of combat only.",
        off = "No footnote is added to any tooltip. Same switch as the TIPS: ON/OFF header button.",
    },
    {
        key = "shiftOnlyTooltips", group = "DISPLAY", name = "Shift-Only Tooltips", cmd = "/census shifttips", default = false,
        desc = "When ON, Census keeps player tooltips completely vanilla unless you are holding Shift (requires Unit Tooltip Footnotes ON).",
        off = "Tooltip footnotes show normally on every player mouseover whenever Unit Tooltip Footnotes is ON.",
    },
    {
        key = "loginBanner", group = "DISPLAY", name = "Login Chat Banner", cmd = "/census banner", default = false,
        desc = "Prints a startup summary line (version and citizen count) in chat when logging in or reloading.",
        off = "Silent login with zero chat messages on login or /reload (default).",
    },
    {
        key = "trackWorld", group = "DATA", name = "Passive World Scanning", cmd = "/census scan",
        desc = "Records players you organically cross paths with in the open world: target, target-of-target, mouseover, nameplates and party/raid members (light 4s sweep). Never uses /who or the combat log.",
        off = "Pauses ALL open-world collection: no new citizens, sightings, zones or level updates from targets, mouseovers, nameplates or your group. Existing records are kept.",
    },
    {
        key = "trackBattlegrounds", group = "DATA", name = "Battleground Clipboard", cmd = "/census bgscan",
        desc = "Inside battlegrounds, reads the scoreboard to record both teams, and asks the server for fresh scores every 45s (RequestBattlefieldScoreData).",
        off = "Scoreboard updates are ignored and the 45s score-request ticker is cancelled immediately.",
    },
    {
        key = "trackGrowth", group = "DATA", name = "Level Growth Tracking", cmd = "/census growth",
        desc = "When a known citizen is seen at a higher level, credits it as growth (first level -> current level) and stamps the level-up time. Feeds the GROWTH sort, green L->L tags and 'grew' tooltip notes.",
        off = "Levels still refresh for demographics, but new level-ups are NOT credited as growth (the baseline moves with the citizen). Growth recorded earlier is kept.",
    },
    {
        key = "trackGuilds", group = "DATA", name = "Guild Charter Tracking", cmd = "/census guildtrack",
        desc = "Records each scanned citizen's guild and updates it when they change guilds. Feeds the Guild Charters tab and the guilded % stats.",
        off = "Guild names are not recorded for new citizens or updated for known ones. Existing charters stay as they are.",
    },
}

CE.BREAKER_BY_KEY = {}
for _, b in ipairs(CE.BREAKERS) do CE.BREAKER_BY_KEY[b.key] = b end

-- MINIMAL preset: silent passive world cataloging only
CE.BREAKER_MINIMAL = {
    showMinimap = true,
    showTooltips = false,
    shiftOnlyTooltips = false,
    loginBanner = false,
    trackWorld = true,
    trackBattlegrounds = false,
    trackGrowth = true,
    trackGuilds = true,
}

-- =========================================================================
-- SAFE WOW: FOREVER 1.60.1 (12.x ENGINE) HELPERS
-- =========================================================================
function Core.IsSecret(v)
    return issecretvalue and issecretvalue(v)
end

-- Respects each breaker's declared factory default when unset
function Core.IsBreakerOn(key)
    local s = CE.settings
    local v = s and s[key]
    if v == nil then
        local b = CE.BREAKER_BY_KEY[key]
        return (not b) or (b.default ~= false)
    end
    return v == true
end
local breakerOn = Core.IsBreakerOn

function Core.SafeCall(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b, c, d = pcall(fn, ...)
    if not ok then return nil end
    if Core.IsSecret(a) then a = nil end
    if Core.IsSecret(b) then b = nil end
    if Core.IsSecret(c) then c = nil end
    if Core.IsSecret(d) then d = nil end
    return a, b, c, d
end

function Core.GetKnownCurrentZone()
    local z = Core.SafeCall(GetRealZoneText)
    if type(z) == "string" and z ~= "" then return z end
    z = Core.SafeCall(GetZoneText)
    if type(z) == "string" and z ~= "" then return z end
end

function Core.GetCurrentZone()
    return Core.GetKnownCurrentZone() or "Azeroth"
end

function Core.NormRaceFile(raceFile, raceLoc)
    if type(raceFile) == "string" and CE.RACE_META[raceFile] then
        return raceFile
    end
    local low = type(raceLoc) == "string" and raceLoc:lower() or ""
    if low:find("night elf", 1, true) then return "NightElf" end
    if low:find("undead", 1, true) or low:find("forsaken", 1, true) then return "Scourge" end
    if low:find("human", 1, true) then return "Human" end
    if low:find("dwarf", 1, true) then return "Dwarf" end
    if low:find("gnome", 1, true) then return "Gnome" end
    if low:find("orc", 1, true) then return "Orc" end
    if low:find("tauren", 1, true) then return "Tauren" end
    if low:find("troll", 1, true) then return "Troll" end
    return (type(raceFile) == "string" and raceFile ~= "") and raceFile or "Other"
end

function Core.GetRaceLabel(raceFile, fallback)
    local rm = CE.RACE_META[raceFile]
    if rm then return rm.label end
    if type(fallback) == "string" and fallback ~= "" then return fallback end
    return tostring(raceFile or "Unknown")
end

function Core.FormatAgo(ts)
    ts = tonumber(ts) or 0
    if ts <= 0 then return "--" end
    local d = math.max(0, time() - ts)
    if d < 60 then return d .. "s ago" end
    if d < 3600 then return math.floor(d / 60) .. "m ago" end
    if d < 86400 then return math.floor(d / 3600) .. "h ago" end
    return math.floor(d / 86400) .. "d ago"
end

-- =========================================================================
-- UNLIMITED PACKED DICTIONARY STORAGE & INCREMENTAL INDEX (Schema v2)
-- Each citizen persists as ONE compact flat string (~75-95 B) in db.packed
-- using interned guild/zone/race dictionaries, plus a materialized incremental
-- index (db.index) so login/reload is O(1) and charts/tooltips never lag.
-- =========================================================================
local INDEX_VERSION = 2
local SEEN_COOLDOWN_SEC = 900 -- 15 min per-citizen in same zone before bumping seenCount
local ZONE_RECENT_SEC = 86400
local MAX_RECENT_ZONES = 32
local HOT_CACHE_MAX = 512

local CLASS_TO_ID = {}
local ID_TO_CLASS = {}
for i, cf in ipairs(CE.CLASS_ORDER) do
    CLASS_TO_ID[cf] = i
    ID_TO_CLASS[i] = cf
end

local FAC_TO_CODE = { Alliance = "A", Horde = "H", Neutral = "N" }
local CODE_TO_FAC = { A = "Alliance", H = "Horde", N = "Neutral" }

local revGuild, revZone, revRace = {}, {}, {}
local hotCache = {}
local hotOrder = {}
local hotCount = 0

local function clearHotCache()
    hotCache = {}
    hotOrder = {}
    hotCount = 0
end

local function putHotCache(key, rec)
    if not key or not rec then return end
    if not hotCache[key] then
        hotCount = hotCount + 1
        hotOrder[#hotOrder + 1] = key
        if hotCount > HOT_CACHE_MAX then
            local evictKey = table.remove(hotOrder, 1)
            if evictKey and hotCache[evictKey] then
                hotCache[evictKey] = nil
                hotCount = hotCount - 1
            end
        end
    end
    hotCache[key] = rec
end

local function sanitizeField(s)
    if type(s) ~= "string" then return "" end
    if s:find("|", 1, true) then s = s:gsub("|", "") end
    return s
end

local function rebuildDictReverseMaps(dict)
    revGuild, revZone, revRace = {}, {}, {}
    if type(dict) ~= "table" then return end
    if type(dict.guilds) == "table" then
        for i, v in ipairs(dict.guilds) do
            if type(v) == "string" and v ~= "" then revGuild[v] = i end
        end
    end
    if type(dict.zones) == "table" then
        for i, v in ipairs(dict.zones) do
            if type(v) == "string" and v ~= "" then revZone[v] = i end
        end
    end
    if type(dict.races) == "table" then
        for i, v in ipairs(dict.races) do
            if type(v) == "string" and v ~= "" then revRace[v] = i end
        end
    end
end

local function internDict(arr, rev, str)
    if type(str) ~= "string" or str == "" then return 0 end
    str = sanitizeField(str)
    if str == "" then return 0 end
    local id = rev[str]
    if id then return id end
    id = #arr + 1
    arr[id] = str
    rev[str] = id
    return id
end

local function internRace(raceFile, raceLoc)
    local dict = CE.db and CE.db.dict
    if not dict then return 0 end
    local rf = (type(raceFile) == "string" and raceFile ~= "") and sanitizeField(raceFile) or "Other"
    local stdLabel = Core.GetRaceLabel(rf, rf)
    local rl = (type(raceLoc) == "string" and raceLoc ~= "") and sanitizeField(raceLoc) or stdLabel
    local token = (rl ~= stdLabel) and (rf .. "\031" .. rl) or rf
    return internDict(dict.races, revRace, token)
end

local function decodeRace(raceID)
    local dict = CE.db and CE.db.dict
    local raw = dict and dict.races and dict.races[raceID]
    if type(raw) ~= "string" or raw == "" then
        return "Other", "Unknown"
    end
    local sep = raw:find("\031", 1, true)
    if sep then
        local rf = raw:sub(1, sep - 1)
        local rl = raw:sub(sep + 1)
        return rf, rl
    end
    return raw, Core.GetRaceLabel(raw, raw)
end

local function validRecentTimestamp(value, now)
    local ts = type(value) == "number" and value or nil
    return ts and ts > 0 and ts <= now and ts >= now - ZONE_RECENT_SEC and ts < math.huge
end

local function recordZoneSighting(rec, zone, now)
    if not validRecentTimestamp(now, now) then return false end
    local times = type(rec.zoneLastSeen) == "table" and rec.zoneLastSeen or {}
    rec.zoneLastSeen = times
    local wasRecent = zone and (validRecentTimestamp(times[zone], now)
        or (rec.lastZone == zone and rec.lastZone ~= "Azeroth" and validRecentTimestamp(rec.lastSeen, now)))

    -- Preserve the one historical zone whose timestamp is actually known before lastZone changes.
    if type(rec.lastZone) == "string" and rec.lastZone ~= "" and rec.lastZone ~= "Azeroth"
        and validRecentTimestamp(rec.lastSeen, now)
        and (not validRecentTimestamp(times[rec.lastZone], now) or times[rec.lastZone] < rec.lastSeen) then
        times[rec.lastZone] = rec.lastSeen
    end
    if zone then times[zone] = now end

    local count = 0
    for z, ts in pairs(times) do
        if type(z) ~= "string" or z == "" or not validRecentTimestamp(ts, now) then
            times[z] = nil
        else
            count = count + 1
        end
    end
    while count > MAX_RECENT_ZONES do
        local oldest, oldestTime
        for z, ts in pairs(times) do
            if z ~= zone and (not oldestTime or ts < oldestTime or (ts == oldestTime and z < oldest)) then
                oldest, oldestTime = z, ts
            end
        end
        if not oldest then break end
        times[oldest] = nil
        count = count - 1
    end
    return zone ~= nil and not wasRecent
end

-- Serialize a citizen record into ONE flat pipe-delimited string (~75-95 bytes typical)
local function packCitizen(rec)
    local dict = CE.db and CE.db.dict
    if not dict or type(rec) ~= "table" then return nil end

    local name = sanitizeField(rec.name or "")
    local cf = rec.classFile
    local cid = (type(cf) == "string" and CLASS_TO_ID[cf]) or sanitizeField(cf or "")
    local rid = internRace(rec.raceFile, rec.raceLoc)
    local fac = FAC_TO_CODE[rec.faction] or "N"
    local sex = (rec.sex == "M" or rec.sex == "F") and rec.sex or ""
    local gid = (type(rec.guild) == "string" and rec.guild ~= "") and internDict(dict.guilds, revGuild, rec.guild) or 0
    local lvl = tonumber(rec.level) or 0
    local flvl = tonumber(rec.firstLevel) or 0
    local llu = tonumber(rec.lastLevelUp) or 0
    local fz = (type(rec.firstZone) == "string" and rec.firstZone ~= "") and internDict(dict.zones, revZone, rec.firstZone) or 0
    local lz = (type(rec.lastZone) == "string" and rec.lastZone ~= "") and internDict(dict.zones, revZone, rec.lastZone) or fz
    local fs = tonumber(rec.firstSeen) or 0
    local ls = tonumber(rec.lastSeen) or fs
    local sc = tonumber(rec.seenCount) or 1

    local zStr = ""
    if type(rec.zones) == "table" then
        local zParts = {}
        local onlyDefault = true
        local nZones = 0
        for zn, cnt in pairs(rec.zones) do
            if type(zn) == "string" and zn ~= "" then
                local zid = internDict(dict.zones, revZone, zn)
                local c = tonumber(cnt) or 1
                nZones = nZones + 1
                if zid ~= lz or c ~= 1 then onlyDefault = false end
                zParts[#zParts + 1] = zid .. ":" .. tostring(c)
            end
        end
        if nZones > 0 and not (nZones == 1 and onlyDefault) then
            zStr = table.concat(zParts, ",")
        end
    end

    local zrStr = ""
    if type(rec.zoneLastSeen) == "table" then
        local zrParts = {}
        for zn, ts in pairs(rec.zoneLastSeen) do
            if type(zn) == "string" and zn ~= "" and type(ts) == "number" and ts > 0 and ts < math.huge then
                local zid = internDict(dict.zones, revZone, zn)
                zrParts[#zrParts + 1] = zid .. ":" .. tostring(ts)
            end
        end
        if #zrParts > 0 then
            zrStr = table.concat(zrParts, ",")
        end
    end

    return table.concat({
        name,
        tostring(cid),
        rid > 0 and tostring(rid) or "",
        fac,
        sex,
        gid > 0 and tostring(gid) or "",
        lvl > 0 and tostring(lvl) or "",
        (flvl > 0 and flvl ~= lvl) and tostring(flvl) or "",
        llu > 0 and tostring(llu) or "",
        fz > 0 and tostring(fz) or "",
        (lz > 0 and lz ~= fz) and tostring(lz) or "",
        fs > 0 and tostring(fs) or "",
        (ls > 0 and ls ~= fs) and tostring(ls) or "",
        sc > 1 and tostring(sc) or "",
        zStr,
        zrStr,
    }, "|")
end

local function splitPackedFields(str)
    local f = {}
    local start = 1
    for i = 1, 15 do
        local pos = str:find("|", start, true)
        if not pos then
            f[i] = str:sub(start)
            for j = i + 1, 16 do f[j] = "" end
            return f
        end
        f[i] = str:sub(start, pos - 1)
        start = pos + 1
    end
    f[16] = str:sub(start)
    return f
end

local function unpackCitizen(str)
    if type(str) ~= "string" or str == "" then return nil end
    local dict = CE.db and CE.db.dict
    if not dict then return nil end
    local f = splitPackedFields(str)

    local cidNum = tonumber(f[2])
    local classFile = (cidNum and ID_TO_CLASS[cidNum]) or (f[2] ~= "" and f[2] or nil)
    local cm = classFile and CE.CLASS_META[classFile]
    local rid = tonumber(f[3]) or 0
    local raceFile, raceLoc = decodeRace(rid)
    local fac = CODE_TO_FAC[f[4]] or "Neutral"
    local sex = (f[5] == "M" or f[5] == "F") and f[5] or nil
    local gid = tonumber(f[6]) or 0
    local guild = (gid > 0 and dict.guilds and dict.guilds[gid]) or ""
    local lvl = tonumber(f[7]) or 0
    local flvl = (f[8] ~= "" and tonumber(f[8])) or lvl
    local llu = (f[9] ~= "" and tonumber(f[9])) or nil
    local fzid = tonumber(f[10]) or 0
    local lzid = (f[11] ~= "" and tonumber(f[11])) or fzid
    local firstZone = (fzid > 0 and dict.zones and dict.zones[fzid]) or "Azeroth"
    local lastZone = (lzid > 0 and dict.zones and dict.zones[lzid]) or firstZone
    local fs = tonumber(f[12]) or 0
    local ls = (f[13] ~= "" and tonumber(f[13])) or fs
    local sc = (f[14] ~= "" and tonumber(f[14])) or 1

    local zones = {}
    if f[15] ~= "" then
        for zidS, cntS in f[15]:gmatch("(%d+):(%d+)") do
            local zn = dict.zones and dict.zones[tonumber(zidS)]
            if zn then zones[zn] = tonumber(cntS) or 1 end
        end
    else
        zones[lastZone] = 1
    end

    local zoneLastSeen = nil
    if f[16] ~= "" then
        zoneLastSeen = {}
        for zidS, tsS in f[16]:gmatch("(%d+):([%d%.]+)") do
            local zn = dict.zones and dict.zones[tonumber(zidS)]
            local ts = tonumber(tsS)
            if zn and ts then zoneLastSeen[zn] = ts end
        end
    end

    return {
        name = f[1],
        classFile = classFile,
        classLoc = (cm and cm.label) or classFile or "Unknown",
        raceFile = raceFile,
        raceLoc = raceLoc,
        faction = fac,
        sex = sex,
        guild = guild,
        level = lvl,
        firstLevel = flvl,
        lastLevelUp = llu,
        firstZone = firstZone,
        lastZone = lastZone,
        zones = zones,
        zoneLastSeen = zoneLastSeen,
        firstSeen = fs,
        lastSeen = ls,
        seenCount = sc,
    }
end

-- =========================================================================
-- MATERIALIZED INCREMENTAL INDEX (O(1) Demographics, Guilds, Zones & 24H)
-- =========================================================================
local function newFacBucket()
    return {
        total = 0,
        alliance = 0,
        horde = 0,
        guilded = 0,
        unguilded = 0,
        male = 0,
        female = 0,
        lvlSum = 0,
        lvlN = 0,
        levelHist = {},
        bracketClasses = {},
        classes = {},
        races = {},
    }
end

local function newEmptyIndex()
    return {
        ver = INDEX_VERSION,
        total = 0,
        fac = {
            ALL = newFacBucket(),
            Alliance = newFacBucket(),
            Horde = newFacBucket(),
        },
        guilds = {},
        zones = {},
        zone24h = {},
        zoneMissingTime = {},
    }
end

local function updateFacBucket(b, rec, sign)
    b.total = b.total + sign
    if rec.faction == "Alliance" then b.alliance = b.alliance + sign
    elseif rec.faction == "Horde" then b.horde = b.horde + sign end
    if type(rec.guild) == "string" and rec.guild ~= "" then
        b.guilded = b.guilded + sign
    else
        b.unguilded = b.unguilded + sign
    end
    if rec.sex == "M" then b.male = b.male + sign
    elseif rec.sex == "F" then b.female = b.female + sign end

    local lvl = tonumber(rec.level) or 0
    if lvl > 0 then
        b.lvlSum = b.lvlSum + (lvl * sign)
        b.lvlN = b.lvlN + sign
        local curH = (b.levelHist[lvl] or 0) + sign
        b.levelHist[lvl] = curH > 0 and curH or nil
        if rec.classFile then
            for bi, brk in ipairs(CE.LEVEL_BRACKETS) do
                if lvl >= brk.lo and lvl <= brk.hi then
                    local bc = b.bracketClasses[bi]
                    if not bc then bc = {}; b.bracketClasses[bi] = bc end
                    local nc = (bc[rec.classFile] or 0) + sign
                    bc[rec.classFile] = nc > 0 and nc or nil
                    break
                end
            end
        end
    end

    if rec.classFile and CE.CLASS_META[rec.classFile] then
        local cm = b.classes[rec.classFile]
        if not cm then cm = { count = 0, lvlSum = 0, lvlN = 0, races = {} }; b.classes[rec.classFile] = cm end
        cm.count = cm.count + sign
        if lvl > 0 then
            cm.lvlSum = cm.lvlSum + (lvl * sign)
            cm.lvlN = cm.lvlN + sign
        end
        if rec.raceFile then
            local nr = (cm.races[rec.raceFile] or 0) + sign
            cm.races[rec.raceFile] = nr > 0 and nr or nil
        end
    end

    local rf = Core.NormRaceFile(rec.raceFile, rec.raceLoc)
    local rm = b.races[rf]
    if not rm and sign > 0 then
        rm = {
            label = Core.GetRaceLabel(rf, rec.raceLoc),
            fac = rec.faction or "Neutral",
            count = 0,
            male = 0,
            female = 0,
            lvlSum = 0,
            lvlN = 0,
        }
        b.races[rf] = rm
    end
    if rm then
        rm.count = rm.count + sign
        if rec.sex == "M" then rm.male = rm.male + sign
        elseif rec.sex == "F" then rm.female = rm.female + sign end
        if lvl > 0 then
            rm.lvlSum = rm.lvlSum + (lvl * sign)
            rm.lvlN = rm.lvlN + sign
        end
        if rm.count <= 0 and not CE.RACE_META[rf] then
            b.races[rf] = nil
        end
    end
end

local function updateGuildSample(g, key, lvl, sign)
    if type(g.sample) ~= "table" then g.sample = {} end
    if sign < 0 then
        g.sample[key] = nil
        return
    end
    if g.sample[key] ~= nil then
        g.sample[key] = lvl
        return
    end
    local n, minKey, minLvl = 0, nil, math.huge
    for k, lv in pairs(g.sample) do
        n = n + 1
        if lv < minLvl then minLvl, minKey = lv, k end
    end
    if n < 12 then
        g.sample[key] = lvl
    elseif minKey and lvl > minLvl then
        g.sample[minKey] = nil
        g.sample[key] = lvl
    end
end

local function updateZoneFacEntry(ze, rec, cnt, sign)
    ze.citizens = ze.citizens + sign
    ze.sightings = ze.sightings + ((tonumber(cnt) or 1) * sign)
    if rec.faction == "Alliance" then ze.alliance = ze.alliance + sign
    elseif rec.faction == "Horde" then ze.horde = ze.horde + sign end
    local lvl = tonumber(rec.level) or 0
    if lvl > 0 then
        ze.lvlSum = ze.lvlSum + (lvl * sign)
        ze.lvlN = ze.lvlN + sign
    end
    if rec.classFile then
        local nc = (ze.classes[rec.classFile] or 0) + sign
        ze.classes[rec.classFile] = nc > 0 and nc or nil
    end
    if type(rec.guild) == "string" and rec.guild ~= "" then
        local ng = (ze.guilds[rec.guild] or 0) + sign
        ze.guilds[rec.guild] = ng > 0 and ng or nil
    end
end

local function applyIndexDelta(key, rec, sign)
    local idx = CE.db and CE.db.index
    if not idx or type(rec) ~= "table" then return end
    idx.total = idx.total + sign

    updateFacBucket(idx.fac.ALL, rec, sign)
    if rec.faction == "Alliance" then
        updateFacBucket(idx.fac.Alliance, rec, sign)
    elseif rec.faction == "Horde" then
        updateFacBucket(idx.fac.Horde, rec, sign)
    end

    -- Guild Charter index
    if type(rec.guild) == "string" and rec.guild ~= "" then
        local gk = rec.guild:lower()
        local g = idx.guilds[gk]
        if not g and sign > 0 then
            g = {
                guild = rec.guild,
                faction = rec.faction or "Neutral",
                members = 0,
                sightings = 0,
                lvlSum = 0,
                lvlN = 0,
                classes = {},
                zones = {},
                lastSeen = 0,
                sample = {},
            }
            idx.guilds[gk] = g
        end
        if g then
            g.members = g.members + sign
            g.sightings = g.sightings + ((tonumber(rec.seenCount) or 1) * sign)
            local lvl = tonumber(rec.level) or 0
            if lvl > 0 then
                g.lvlSum = g.lvlSum + (lvl * sign)
                g.lvlN = g.lvlN + sign
            end
            if rec.classFile then
                local nc = (g.classes[rec.classFile] or 0) + sign
                g.classes[rec.classFile] = nc > 0 and nc or nil
            end
            if rec.lastZone then
                local nz = (g.zones[rec.lastZone] or 0) + sign
                g.zones[rec.lastZone] = nz > 0 and nz or nil
            end
            local ls = tonumber(rec.lastSeen) or 0
            if sign > 0 and ls > (g.lastSeen or 0) then g.lastSeen = ls end
            updateGuildSample(g, key, lvl, sign)
            if g.members <= 0 then
                idx.guilds[gk] = nil
            end
        end
    end

    -- Zone Breakdown index
    local zones = (type(rec.zones) == "table" and next(rec.zones) ~= nil) and rec.zones or { [rec.lastZone or "Azeroth"] = 1 }
    for zn, cnt in pairs(zones) do
        if type(zn) == "string" and zn ~= "" then
            local zb = idx.zones[zn]
            if not zb and sign > 0 then
                zb = {
                    ALL = { citizens = 0, sightings = 0, alliance = 0, horde = 0, lvlSum = 0, lvlN = 0, classes = {}, guilds = {} },
                    Alliance = { citizens = 0, sightings = 0, alliance = 0, horde = 0, lvlSum = 0, lvlN = 0, classes = {}, guilds = {} },
                    Horde = { citizens = 0, sightings = 0, alliance = 0, horde = 0, lvlSum = 0, lvlN = 0, classes = {}, guilds = {} },
                }
                idx.zones[zn] = zb
            end
            if zb then
                updateZoneFacEntry(zb.ALL, rec, cnt, sign)
                if rec.faction == "Alliance" then
                    updateZoneFacEntry(zb.Alliance, rec, cnt, sign)
                elseif rec.faction == "Horde" then
                    updateZoneFacEntry(zb.Horde, rec, cnt, sign)
                end
                if zb.ALL.citizens <= 0 then
                    idx.zones[zn] = nil
                end
            end
        end
    end

    -- 24h Zone Sightings side index
    if sign > 0 then
        local now = time()
        if type(rec.zoneLastSeen) == "table" then
            for zn, ts in pairs(rec.zoneLastSeen) do
                if type(zn) == "string" and zn ~= "" and validRecentTimestamp(ts, now) then
                    local z24 = idx.zone24h[zn]
                    if not z24 then z24 = {}; idx.zone24h[zn] = z24 end
                    z24[key] = ts
                end
            end
        end
        if type(rec.lastZone) == "string" and rec.lastZone ~= "" and rec.lastZone ~= "Azeroth"
            and validRecentTimestamp(rec.lastSeen, now) then
            local z24 = idx.zone24h[rec.lastZone]
            if not z24 then z24 = {}; idx.zone24h[rec.lastZone] = z24 end
            if not z24[key] or rec.lastSeen > z24[key] then
                z24[key] = rec.lastSeen
            end
        end
    end
end

local function pruneExpiredZone24h(now)
    local idx = CE.db and CE.db.index
    if not idx or type(idx.zone24h) ~= "table" then return end
    now = now or time()
    for zn, z24 in pairs(idx.zone24h) do
        local any = false
        for k, ts in pairs(z24) do
            if not validRecentTimestamp(ts, now) then
                z24[k] = nil
            else
                any = true
            end
        end
        if not any then idx.zone24h[zn] = nil end
    end
end

function Core.RebuildIndex()
    if not CE.db then return 0 end
    local idx = newEmptyIndex()
    CE.db.index = idx
    if type(CE.db.packed) == "table" then
        for key, str in pairs(CE.db.packed) do
            local rec = unpackCitizen(str)
            if rec then
                applyIndexDelta(key, rec, 1)
            end
        end
    end
    pruneExpiredZone24h(time())
    return idx.total
end

function Core.GetCitizen(key)
    if not CE.db or type(key) ~= "string" or key == "" then return nil end
    local lk = key:lower()
    if type(CE.db.citizens) == "table" and CE.db.citizens[lk] then
        return CE.db.citizens[lk]
    end
    local cached = hotCache[lk]
    if cached then return cached end
    local packed = CE.db.packed and CE.db.packed[lk]
    if type(packed) == "string" then
        local rec = unpackCitizen(packed)
        if rec then putHotCache(lk, rec) end
        return rec
    end
    return nil
end

function Core.GetCitizenCount()
    if not CE.db then return 0 end
    local n = (CE.db.index and CE.db.index.total) or 0
    if type(CE.db.citizens) == "table" and next(CE.db.citizens) ~= nil then
        for k in pairs(CE.db.citizens) do
            if not (CE.db.packed and CE.db.packed[k]) then
                n = n + 1
            end
        end
    end
    return n
end

local function flushRawCitizensToPacked()
    if not CE.db or type(CE.db.citizens) ~= "table" or next(CE.db.citizens) == nil then return 0 end
    local migrated = 0
    for key, rec in pairs(CE.db.citizens) do
        if type(key) == "string" and key ~= "" and type(rec) == "table" then
            local lk = key:lower()
            local existing = CE.db.packed[lk]
            if existing then
                local oldRec = unpackCitizen(existing)
                if oldRec then applyIndexDelta(lk, oldRec, -1) end
            end
            local str = packCitizen(rec)
            if str then
                CE.db.packed[lk] = str
                applyIndexDelta(lk, rec, 1)
                migrated = migrated + 1
            end
        end
    end
    CE.db.citizens = {}
    clearHotCache()
    return migrated
end

local function storeCitizenRecord(key, rec, oldPackedStr, keepRawSync)
    if oldPackedStr then
        local oldRec = unpackCitizen(oldPackedStr)
        if oldRec then applyIndexDelta(key, oldRec, -1) end
    end
    local newStr = packCitizen(rec)
    if newStr then
        CE.db.packed[key] = newStr
        applyIndexDelta(key, rec, 1)
    end
    putHotCache(key, rec)
    if keepRawSync and type(CE.db.citizens) == "table" then
        CE.db.citizens[key] = rec
    end
end

function Core.InitDB()
    if type(CensusAndExciseDB) ~= "table" then CensusAndExciseDB = {} end
    local db = CensusAndExciseDB

    if type(db.settings) ~= "table" then db.settings = {} end
    local s = db.settings
    -- Breaker defaults (standard features ON; shiftOnlyTooltips & loginBanner default OFF)
    for _, b in ipairs(CE.BREAKERS) do
        if type(s[b.key]) ~= "boolean" then s[b.key] = (b.default ~= false) end
    end
    if type(s.minimapAngle) ~= "number" then s.minimapAngle = 202 end -- right underneath CHR (173), VIG (144), AM (115)
    if type(s.windowPos) ~= "table" then s.windowPos = { point = "CENTER", x = 0, y = 20 } end

    if type(db.citizens) ~= "table" then db.citizens = {} end
    if type(db.meta) ~= "table" then db.meta = { totalEncounters = 0, createdAt = time() } end
    if type(db.dict) ~= "table" then db.dict = { guilds = {}, zones = {}, races = {} } end
    if type(db.dict.guilds) ~= "table" then db.dict.guilds = {} end
    if type(db.dict.zones) ~= "table" then db.dict.zones = {} end
    if type(db.dict.races) ~= "table" then db.dict.races = {} end
    if type(db.packed) ~= "table" then db.packed = {} end

    CE.db = db
    CE.settings = s
    CE.sessionNew = 0
    CE.sessionUpdated = 0
    clearHotCache()
    rebuildDictReverseMaps(db.dict)

    if type(db.index) ~= "table" or db.index.ver ~= INDEX_VERSION then
        db.index = newEmptyIndex()
    end

    -- Migrate any legacy v1 db.citizens records into compact packed format (zero data loss)
    if next(db.citizens) ~= nil then
        flushRawCitizensToPacked()
    end

    -- Verify materialized index matches packed store count; self-heal if needed
    local packedCount = 0
    for _ in pairs(db.packed) do packedCount = packedCount + 1 end
    if db.index.ver ~= INDEX_VERSION or db.index.total ~= packedCount then
        Core.RebuildIndex()
    end

    db.schemaVersion = 2
end

-- =========================================================================
-- PASSIVE ORGANIC CITIZEN OBSERVER (Zero /who spam, Zero CLEU)
-- =========================================================================
local dirtyNotify = false
local function scheduleNotify()
    if dirtyNotify then return end
    dirtyNotify = true
    if C_Timer and C_Timer.After then
        C_Timer.After(0.5, function()
            dirtyNotify = false
            CE.Notify("CITIZENS_UPDATED")
        end)
    else
        dirtyNotify = false
        CE.Notify("CITIZENS_UPDATED")
    end
end

function Core.InspectUnit(unit)
    if not CE.db or not unit or type(unit) ~= "string" then return end
    -- BREAKER: Passive World Scanning (single choke point for target/mouseover/nameplate/group/tooltip sightings)
    if not breakerOn("trackWorld") then return end
    if not Core.SafeCall(UnitExists, unit) then return end
    if not Core.SafeCall(UnitIsPlayer, unit) then return end
    if Core.SafeCall(UnitIsUnit, unit, "player") then return end

    -- Full First + Last name on WoW: Forever 1.60.1
    local name = Core.SafeCall(GetUnitName, unit, true)
    if type(name) ~= "string" or name == "" then
        name = Core.SafeCall(UnitName, unit)
    end
    if type(name) ~= "string" or name == "" then return end
    -- Strip optional " - Realm" suffix while preserving First + Last name spaces
    name = name:gsub("%s*%-%s*[^%s]+$", "")
    if name == "" or name == "Unknown" or name == "Unknown Entity" then return end

    local classLoc, classFile = Core.SafeCall(UnitClass, unit)
    if type(classFile) ~= "string" or not CE.CLASS_META[classFile] then return end

    local raceLoc, raceFileRaw = Core.SafeCall(UnitRace, unit)
    local raceFile = Core.NormRaceFile(raceFileRaw, raceLoc)

    local fac = Core.SafeCall(UnitFactionGroup, unit)
    if fac ~= "Alliance" and fac ~= "Horde" then
        local rm = CE.RACE_META[raceFile]
        fac = (rm and rm.fac) or "Neutral"
    end

    local lvl = Core.SafeCall(UnitLevel, unit)
    local validLvl = (type(lvl) == "number" and lvl > 0) and lvl or nil

    local sex = Core.SafeCall(UnitSex, unit)
    local sexCode = (sex == 2) and "M" or ((sex == 3) and "F" or nil)

    -- BREAKER: Guild Charter Tracking (OFF = never read, record or update guild affiliation)
    local guildName = nil
    if breakerOn("trackGuilds") then
        guildName = Core.SafeCall(GetGuildInfo, unit)
        if type(guildName) ~= "string" then guildName = nil end
    end

    local knownZone = Core.GetKnownCurrentZone()
    local zone = knownZone or "Azeroth"
    local now = time()
    local key = name:lower()
    local rawExists = (type(CE.db.citizens) == "table" and CE.db.citizens[key] ~= nil)
    local oldPacked = CE.db.packed and CE.db.packed[key] or nil
    local rec = Core.GetCitizen(key)

    if not rec then
        rec = {
            name = name,
            classFile = classFile,
            classLoc = classLoc or CE.CLASS_META[classFile].label,
            raceFile = raceFile,
            raceLoc = Core.GetRaceLabel(raceFile, raceLoc),
            faction = fac,
            sex = sexCode,
            guild = guildName or "",
            level = validLvl or 0,
            firstLevel = validLvl or 0,
            firstZone = zone,
            lastZone = zone,
            zones = { [zone] = 1 },
            firstSeen = now,
            lastSeen = now,
            seenCount = 1,
        }
        recordZoneSighting(rec, knownZone, now)
        storeCitizenRecord(key, rec, nil, rawExists)
        CE.db.meta.totalEncounters = (CE.db.meta.totalEncounters or 0) + 1
        CE.sessionNew = (CE.sessionNew or 0) + 1
        scheduleNotify()
    else
        local changed = false
        rec.name = name -- keep latest capitalization
        if classFile and rec.classFile ~= classFile then rec.classFile = classFile; changed = true end
        if raceFile ~= "Other" and rec.raceFile ~= raceFile then
            rec.raceFile = raceFile
            rec.raceLoc = Core.GetRaceLabel(raceFile, raceLoc)
            changed = true
        end
        if (fac == "Alliance" or fac == "Horde") and rec.faction ~= fac then
            rec.faction = fac
            changed = true
        end
        if sexCode and not rec.sex then rec.sex = sexCode end
        if guildName ~= nil and rec.guild ~= guildName then
            rec.guild = guildName
            changed = true
        end
        if validLvl then
            local prevL = rec.level or 0
            if (rec.firstLevel or 0) <= 0 then rec.firstLevel = validLvl end
            if validLvl > prevL then
                if breakerOn("trackGrowth") then
                    rec.lastLevelUp = now
                elseif prevL > 0 then
                    -- BREAKER: Level Growth Tracking OFF -> shift the baseline by the same delta so this
                    -- level-up is not credited as growth (earlier recorded growth is preserved)
                    rec.firstLevel = math.min(validLvl, (rec.firstLevel or prevL) + (validLvl - prevL))
                end
                rec.level = validLvl
                changed = true
            elseif (rec.level or 0) <= 0 then
                rec.level = validLvl
                changed = true
            end
        end

        if recordZoneSighting(rec, knownZone, now) then changed = true end
        local zoneChanged = (rec.lastZone ~= zone)
        local cooledDown = (now - (rec.lastSeen or 0)) >= SEEN_COOLDOWN_SEC
        if zoneChanged or cooledDown then
            rec.seenCount = (rec.seenCount or 1) + 1
            rec.lastZone = zone
            if type(rec.zones) ~= "table" then rec.zones = {} end
            rec.zones[zone] = (rec.zones[zone] or 0) + 1
            CE.db.meta.totalEncounters = (CE.db.meta.totalEncounters or 0) + 1
            CE.sessionUpdated = (CE.sessionUpdated or 0) + 1
            changed = true
        end
        rec.lastSeen = now
        storeCitizenRecord(key, rec, oldPacked, rawExists)
        if changed then
            scheduleNotify()
        end
    end
end

-- Passive Battleground scoreboard capture (captures Horde/Alliance players (teammates and opponents) in live BGs)
local CLASS_BY_LABEL = {}
for cf, cm in pairs(CE.CLASS_META) do
    CLASS_BY_LABEL[cm.label:lower()] = cf
end

function Core.RecordBattlegroundRoster()
    if not CE.db or type(CE.db.packed) ~= "table" then return end
    -- BREAKER: Battleground Clipboard
    if not breakerOn("trackBattlegrounds") then return end
    if IsInInstance then
        local okI, inInst, instType = pcall(IsInInstance)
        if not okI or not inInst or instType ~= "pvp" then return end
    else
        return
    end
    local n = Core.SafeCall(GetNumBattlefieldScores) or 0
    if n <= 0 then return end

    local myFull = Core.SafeCall(GetUnitName, "player", true) or Core.SafeCall(UnitName, "player") or ""
    myFull = myFull:gsub("%s*%-%s*[^%s]+$", ""):lower()
    local knownZone = Core.GetKnownCurrentZone()
    local zone = knownZone or "Azeroth"
    local now = time()
    local anyChanged = false
    local myRealm = Core.SafeCall(GetRealmName)
    local myRealmNorm = (type(myRealm) == "string") and myRealm:gsub("%s+", ""):lower() or ""

    for i = 1, n do
        local name, faction, classToken, classLoc, raceName
        if C_PvP and C_PvP.GetScoreInfo then
            local ok, info = pcall(C_PvP.GetScoreInfo, i)
            if ok and type(info) == "table" then
                name = not Core.IsSecret(info.name) and info.name or nil
                faction = not Core.IsSecret(info.faction) and info.faction or nil
                classToken = not Core.IsSecret(info.classToken) and info.classToken or nil
                classLoc = not Core.IsSecret(info.className) and info.className or nil
                raceName = not Core.IsSecret(info.raceName) and info.raceName or nil
            end
        end
        if (not name) and GetBattlefieldScore then
            local ok, bName, _, _, _, _, bFaction, bRace, bClass, bToken = pcall(GetBattlefieldScore, i)
            if ok then
                name = not Core.IsSecret(bName) and bName or nil
                faction = not Core.IsSecret(bFaction) and bFaction or nil
                raceName = not Core.IsSecret(bRace) and bRace or nil
                classLoc = not Core.IsSecret(bClass) and bClass or nil
                classToken = not Core.IsSecret(bToken) and bToken or nil
            end
        end

        if type(name) == "string" and name ~= "" then
            local cleanName = name:gsub("%s*%-%s*[^%s]+$", "")
            local key = cleanName:lower()
            local displayName = cleanName
            -- Cross-realm: key by full "Name-Realm" so a foreign player can't overwrite a local citizen of the same name
            local sfxRealm = name:match("^[^%-]+%-%s*(.-)%s*$")
            if type(sfxRealm) == "string" and sfxRealm ~= "" and myRealmNorm ~= ""
                and sfxRealm:gsub("%s+", ""):lower() ~= myRealmNorm then
                displayName = cleanName .. "-" .. sfxRealm
                key = displayName:lower()
            end
            if cleanName ~= "" and cleanName ~= "Unknown" and key ~= myFull then
                local cf = (type(classToken) == "string" and CE.CLASS_META[classToken:upper()]) and classToken:upper()
                    or (type(classLoc) == "string" and CLASS_BY_LABEL[classLoc:lower()])
                    or nil
                if cf then
                    local fac = (faction == 0) and "Horde" or ((faction == 1) and "Alliance" or nil)
                    local raceFile = raceName and Core.NormRaceFile(raceName, raceName) or "Other"
                    if not fac then
                        local rm = CE.RACE_META[raceFile]
                        fac = (rm and rm.fac) or "Neutral"
                    end
                    local rawExists = (type(CE.db.citizens) == "table" and CE.db.citizens[key] ~= nil)
                    local oldPacked = CE.db.packed[key]
                    local rec = Core.GetCitizen(key)
                    if not rec then
                        local newRec = {
                            name = displayName,
                            classFile = cf,
                            classLoc = classLoc or CE.CLASS_META[cf].label,
                            raceFile = raceFile,
                            raceLoc = (raceFile ~= "Other" and Core.GetRaceLabel(raceFile, raceName)) or (raceName or "Unknown"),
                            faction = fac,
                            sex = nil,
                            guild = "",
                            level = 0,
                            firstLevel = 0,
                            firstZone = zone,
                            lastZone = zone,
                            zones = { [zone] = 1 },
                            firstSeen = now,
                            lastSeen = now,
                            seenCount = 1,
                        }
                        recordZoneSighting(newRec, knownZone, now)
                        storeCitizenRecord(key, newRec, nil, rawExists)
                        CE.db.meta.totalEncounters = (CE.db.meta.totalEncounters or 0) + 1
                        CE.sessionNew = (CE.sessionNew or 0) + 1
                        anyChanged = true
                    else
                        rec.name = displayName
                        if rec.classFile ~= cf then rec.classFile = cf; anyChanged = true end
                        if raceFile ~= "Other" and (rec.raceFile == "Other" or not rec.raceFile) then
                            rec.raceFile = raceFile
                            rec.raceLoc = Core.GetRaceLabel(raceFile, raceName)
                            anyChanged = true
                        end
                        if (fac == "Alliance" or fac == "Horde") and rec.faction ~= fac then
                            rec.faction = fac
                            anyChanged = true
                        end
                        if recordZoneSighting(rec, knownZone, now) then anyChanged = true end
                        local zoneChanged = (rec.lastZone ~= zone)
                        local cooledDown = (now - (rec.lastSeen or 0)) >= SEEN_COOLDOWN_SEC
                        if zoneChanged or cooledDown then
                            rec.seenCount = (rec.seenCount or 1) + 1
                            rec.lastZone = zone
                            if type(rec.zones) ~= "table" then rec.zones = {} end
                            rec.zones[zone] = (rec.zones[zone] or 0) + 1
                            CE.db.meta.totalEncounters = (CE.db.meta.totalEncounters or 0) + 1
                            CE.sessionUpdated = (CE.sessionUpdated or 0) + 1
                            anyChanged = true
                        end
                        rec.lastSeen = now
                        storeCitizenRecord(key, rec, oldPacked, rawExists)
                    end
                end
            end
        end
    end

    if anyChanged then
        scheduleNotify()
    end
end

-- =========================================================================
-- ANALYTICS & AGGREGATORS (O(1) Indexed Fast Paths + Raw Fallback)
-- =========================================================================
local function hasRawCitizens()
    return CE.db and type(CE.db.citizens) == "table" and next(CE.db.citizens) ~= nil
end

-- Unified iterator across packed store + any direct raw CE.db.citizens entries (used for filtered/zone scans)
local function forEachCitizen(fn)
    if not CE.db then return end
    local raw = type(CE.db.citizens) == "table" and CE.db.citizens or nil
    if raw and next(raw) ~= nil then
        for key, rec in pairs(raw) do
            if type(rec) == "table" then fn(key, rec) end
        end
    end
    if type(CE.db.packed) == "table" then
        for key, str in pairs(CE.db.packed) do
            if not (raw and raw[key] ~= nil) then
                local rec = hotCache[key] or unpackCitizen(str)
                if rec then fn(key, rec) end
            end
        end
    end
end

local function packedFactionCode(str)
    if type(str) ~= "string" then return "N" end
    local p = 1
    for _ = 1, 3 do
        local pos = str:find("|", p, true)
        if not pos then return "N" end
        p = pos + 1
    end
    local c = str:sub(p, p)
    return (c == "A" or c == "H") and c or "N"
end

function Core.GetRecentZonePopulation(zone, now)
    if type(zone) ~= "string" or zone == "" or type(now) ~= "number"
        or not validRecentTimestamp(now, now) then return nil end
    local out = { total = 0, alliance = 0, horde = 0, unknown = 0, missingTime = 0 }
    if not CE.db then return out end

    -- Fast O(active-in-zone) path via materialized 24h zone side index
    if not hasRawCitizens() and CE.db.index and type(CE.db.index.zone24h) == "table" then
        local z24 = CE.db.index.zone24h[zone]
        if type(z24) == "table" then
            local packed = CE.db.packed or {}
            local any = false
            for k, ts in pairs(z24) do
                if validRecentTimestamp(ts, now) and packed[k] then
                    any = true
                    out.total = out.total + 1
                    local fc = packedFactionCode(packed[k])
                    if fc == "A" then out.alliance = out.alliance + 1
                    elseif fc == "H" then out.horde = out.horde + 1
                    else out.unknown = out.unknown + 1 end
                else
                    z24[k] = nil
                end
            end
            if not any then CE.db.index.zone24h[zone] = nil end
        end
        return out
    end

    forEachCitizen(function(_, rec)
        local ts = type(rec.zoneLastSeen) == "table" and rec.zoneLastSeen[zone] or nil
        local observed = validRecentTimestamp(ts, now)
            or (zone ~= "Azeroth" and rec.lastZone == zone and validRecentTimestamp(rec.lastSeen, now))
        if observed then
            out.total = out.total + 1
            if rec.faction == "Alliance" then out.alliance = out.alliance + 1
            elseif rec.faction == "Horde" then out.horde = out.horde + 1
            else out.unknown = out.unknown + 1 end
        elseif type(rec.zones) == "table" and rec.zones[zone] ~= nil
            and (type(ts) ~= "number" or ts <= 0 or ts > now or ts ~= ts)
            and not (zone ~= "Azeroth" and rec.lastZone == zone
                and type(rec.lastSeen) == "number" and rec.lastSeen > 0 and rec.lastSeen <= now) then
            out.missingTime = out.missingTime + 1
        end
    end)
    return out
end

local function matchesDemographicFilters(rec, factionFilter, zoneFilter)
    return ((not factionFilter or factionFilter == "ALL") or rec.faction == factionFilter)
        and ((not zoneFilter or zoneFilter == "ALL") or rec.lastZone == zoneFilter
            or (type(rec.zones) == "table" and rec.zones[zoneFilter] ~= nil))
end

-- Extract lastSeen directly from packed string without allocating a full citizen table
local function packedLastSeen(str)
    if type(str) ~= "string" then return nil end
    local p = 1
    local f12, f13
    for i = 1, 13 do
        local pos = str:find("|", p, true)
        if not pos then
            if i == 12 then f12 = str:sub(p) elseif i == 13 then f13 = str:sub(p) end
            break
        end
        if i == 12 then f12 = str:sub(p, pos - 1)
        elseif i == 13 then f13 = str:sub(p, pos - 1) end
        p = pos + 1
    end
    local ls = (f13 and f13 ~= "") and tonumber(f13) or (f12 and tonumber(f12)) or nil
    return ls
end

local function packedMatchesFilters(str, facCodeWant, wantZid)
    local f = splitPackedFields(str)
    if facCodeWant and f[4] ~= facCodeWant then return false, nil end
    if wantZid then
        local fz = tonumber(f[10]) or 0
        local lz = (f[11] ~= "" and tonumber(f[11])) or fz
        if lz ~= wantZid then
            local found = false
            if f[15] ~= "" then
                for zidS in f[15]:gmatch("(%d+):%d+") do
                    if tonumber(zidS) == wantZid then found = true; break end
                end
            end
            if not found then return false, nil end
        end
    end
    return true, f
end

function Core.CompareRecentCitizens(factionFilter, zoneFilter)
    local result = {
        recent = { total = 0, classified = 0 },
        earlier = { total = 0, classified = 0 },
        unordered = 0,
        cutoffTied = false,
        highlights = {},
    }
    if not CE.db then return result end

    local raw = hasRawCitizens() and CE.db.citizens or nil
    local packed = type(CE.db.packed) == "table" and CE.db.packed or {}

    -- Fast O(N) bounded top-501 scan when using pure packed storage (avoids sorting 50k tables!)
    if not raw then
        local top = {} -- kept sorted descending (best 501 entries: { key, ts })
        local function insertTop(key, ts)
            local n = #top
            if n == 501 then
                local last = top[501]
                if ts < last.ts or (ts == last.ts and key > last.key) then return end
            end
            -- Binary insert into descending top[1..min(n,501)]
            local lo, hi = 1, n
            while lo <= hi do
                local mid = math.floor((lo + hi) / 2)
                local m = top[mid]
                if ts > m.ts or (ts == m.ts and key < m.key) then
                    hi = mid - 1
                else
                    lo = mid + 1
                end
            end
            table.insert(top, lo, { key = key, ts = ts })
            if #top > 501 then top[502] = nil end
        end

        for key, str in pairs(packed) do
            local ts = packedLastSeen(str)
            if type(key) == "string" and key ~= "" and ts and ts > 0 and ts < math.huge then
                insertTop(key, ts)
            else
                result.unordered = result.unordered + 1
            end
        end

        result.cutoffTied = (#top > 500 and top[500].ts == top[501].ts)
        local recentKeys = {}
        local lim = math.min(500, #top)
        for i = 1, lim do recentKeys[top[i].key] = true end

        local facWant = (factionFilter and factionFilter ~= "ALL") and (FAC_TO_CODE[factionFilter] or "X") or nil
        local wantZid = nil
        if zoneFilter and zoneFilter ~= "ALL" then
            wantZid = revZone[zoneFilter]
            if not wantZid then return result end
        end

        local combos = {}
        for key, str in pairs(packed) do
            local ts = packedLastSeen(str)
            if type(key) == "string" and key ~= "" and ts and ts > 0 and ts < math.huge then
                local okF, f = packedMatchesFilters(str, facWant, wantZid)
                if okF then
                    local isRecent = recentKeys[key] == true
                    local cohort = isRecent and result.recent or result.earlier
                    cohort.total = cohort.total + 1
                    local cidNum = tonumber(f[2])
                    local cf = (cidNum and ID_TO_CLASS[cidNum]) or (f[2] ~= "" and f[2] or nil)
                    local class = cf and CE.CLASS_META[cf] or nil
                    local rFile, rLoc = decodeRace(tonumber(f[3]) or 0)
                    local race = Core.NormRaceFile(rFile, rLoc)
                    local raceLower = race:lower()
                    local label = Core.GetRaceLabel(race, race)
                    if class and raceLower ~= "other" and raceLower ~= "unknown"
                        and raceLower ~= "unknown entity" and race:match("%a")
                        and type(label) == "string" and label ~= "" and label:lower() ~= "unknown" then
                        cohort.classified = cohort.classified + 1
                        local comboKey = raceLower .. "\001" .. cf
                        local combo = combos[comboKey]
                        if not combo then
                            combo = { label = label .. " " .. class.label, recent = 0, earlier = 0, key = comboKey }
                            combos[comboKey] = combo
                        end
                        if isRecent then combo.recent = combo.recent + 1 else combo.earlier = combo.earlier + 1 end
                    end
                end
            end
        end
        if result.recent.classified > 0 and result.earlier.classified > 0 then
            for _, combo in pairs(combos) do
                combo.recentPct = 100 * combo.recent / result.recent.classified
                combo.earlierPct = 100 * combo.earlier / result.earlier.classified
                combo.points = combo.recentPct - combo.earlierPct
                table.insert(result.highlights, combo)
            end
            table.sort(result.highlights, function(a, b)
                if math.abs(a.points) ~= math.abs(b.points) then return math.abs(a.points) > math.abs(b.points) end
                return a.key < b.key
            end)
        end
        return result
    end

    -- Fallback when direct raw CE.db.citizens tables are present
    local ordered = {}
    forEachCitizen(function(key, rec)
        local timestamp = tonumber(rec.lastSeen)
        if type(key) == "string" and key ~= "" and timestamp and timestamp > 0 and timestamp < math.huge then
            table.insert(ordered, { key = key, rec = rec, timestamp = timestamp })
        else
            result.unordered = result.unordered + 1
        end
    end)
    table.sort(ordered, function(a, b)
        if a.timestamp ~= b.timestamp then return a.timestamp > b.timestamp end
        return a.key < b.key
    end)
    result.cutoffTied = #ordered > 500 and ordered[500].timestamp == ordered[501].timestamp

    local combos = {}
    for i, entry in ipairs(ordered) do
        local rec = entry.rec
        if matchesDemographicFilters(rec, factionFilter, zoneFilter) then
            local recent = i <= 500
            local cohort = recent and result.recent or result.earlier
            cohort.total = cohort.total + 1
            local class = type(rec.classFile) == "string" and CE.CLASS_META[rec.classFile] or nil
            local race = Core.NormRaceFile(rec.raceFile, rec.raceLoc)
            local raceLower = race:lower()
            local label = Core.GetRaceLabel(race, race)
            if class and raceLower ~= "other" and raceLower ~= "unknown"
                and raceLower ~= "unknown entity" and race:match("%a")
                and type(label) == "string" and label ~= "" and label:lower() ~= "unknown" then
                cohort.classified = cohort.classified + 1
                local comboKey = raceLower .. "\001" .. rec.classFile
                local combo = combos[comboKey]
                if not combo then
                    combo = { label = label .. " " .. class.label, recent = 0, earlier = 0, key = comboKey }
                    combos[comboKey] = combo
                end
                if recent then combo.recent = combo.recent + 1 else combo.earlier = combo.earlier + 1 end
            end
        end
    end
    if result.recent.classified > 0 and result.earlier.classified > 0 then
        for _, combo in pairs(combos) do
            combo.recentPct = 100 * combo.recent / result.recent.classified
            combo.earlierPct = 100 * combo.earlier / result.earlier.classified
            combo.points = combo.recentPct - combo.earlierPct
            table.insert(result.highlights, combo)
        end
        table.sort(result.highlights, function(a, b)
            if math.abs(a.points) ~= math.abs(b.points) then return math.abs(a.points) > math.abs(b.points) end
            return a.key < b.key
        end)
    end
    return result
end

local function computeMedianAndMaxFromHist(hist, totalN)
    if not hist or totalN <= 0 then return 0, 0 end
    local sortedLvls = {}
    local maxL = 0
    for lvl, cnt in pairs(hist) do
        if type(lvl) == "number" and cnt and cnt > 0 then
            sortedLvls[#sortedLvls + 1] = lvl
            if lvl > maxL then maxL = lvl end
        end
    end
    table.sort(sortedLvls)
    local target1 = math.floor((totalN + 1) / 2)
    local target2 = (totalN % 2 == 1) and target1 or (target1 + 1)
    local cum, v1, v2 = 0, nil, nil
    for _, lvl in ipairs(sortedLvls) do
        cum = cum + (hist[lvl] or 0)
        if not v1 and cum >= target1 then v1 = lvl end
        if not v2 and cum >= target2 then v2 = lvl; break end
    end
    local med = (v1 and v2) and ((v1 + v2) * 0.5) or (v1 or 0)
    return med, maxL
end

function Core.ComputeDemographics(factionFilter, zoneFilter)
    local out = {
        total = 0,
        alliance = 0,
        horde = 0,
        guilded = 0,
        unguilded = 0,
        male = 0,
        female = 0,
        avgLevel = 0,
        medianLevel = 0,
        maxLevel = 0,
        levelKnown = 0,
        classes = {},
        races = {},
        brackets = {},
        topClass = nil,
        topRace = nil,
        totalEncounters = (CE.db and CE.db.meta and CE.db.meta.totalEncounters) or 0,
    }
    if not CE.db then return out end

    -- O(1) materialized-index fast path when viewing ALL zones and no raw unmigrated citizens exist
    local facKey = (factionFilter == "Alliance" or factionFilter == "Horde") and factionFilter or "ALL"
    if (not zoneFilter or zoneFilter == "ALL") and not hasRawCitizens()
        and CE.db.index and CE.db.index.fac and CE.db.index.fac[facKey] then
        local b = CE.db.index.fac[facKey]
        out.total = b.total or 0
        out.alliance = b.alliance or 0
        out.horde = b.horde or 0
        out.guilded = b.guilded or 0
        out.unguilded = b.unguilded or 0
        out.male = b.male or 0
        out.female = b.female or 0
        out.levelKnown = b.lvlN or 0
        if out.levelKnown > 0 then
            out.avgLevel = (b.lvlSum or 0) / out.levelKnown
            out.medianLevel, out.maxLevel = computeMedianAndMaxFromHist(b.levelHist, out.levelKnown)
        end

        for _, cf in ipairs(CE.CLASS_ORDER) do
            local m = CE.CLASS_META[cf]
            local src = b.classes and b.classes[cf]
            local cnt = (src and src.count) or 0
            local lvlN = (src and src.lvlN) or 0
            local lvlSum = (src and src.lvlSum) or 0
            local racesCopy = {}
            if src and src.races then
                for r, rc in pairs(src.races) do racesCopy[r] = rc end
            end
            table.insert(out.classes, {
                key = cf, label = m.label, r = m.r, g = m.g, b = m.b, hex = m.hex,
                count = cnt, lvlSum = lvlSum, lvlN = lvlN, races = racesCopy,
                pct = out.total > 0 and (cnt * 100 / out.total) or 0,
                avgLvl = lvlN > 0 and (lvlSum / lvlN) or 0,
            })
        end
        table.sort(out.classes, function(a, c)
            if a.count ~= c.count then return a.count > c.count end
            return a.label < c.label
        end)
        if out.classes[1] and out.classes[1].count > 0 then out.topClass = out.classes[1] end

        local seenRaceKeys = {}
        for _, rf in ipairs(CE.RACE_ORDER) do
            seenRaceKeys[rf] = true
            local m = CE.RACE_META[rf]
            local src = b.races and b.races[rf]
            local cnt = (src and src.count) or 0
            if (not factionFilter or factionFilter == "ALL") or (m.fac == factionFilter) or cnt > 0 then
                local lvlN = (src and src.lvlN) or 0
                local lvlSum = (src and src.lvlSum) or 0
                table.insert(out.races, {
                    key = rf, label = m.label, fac = m.fac, r = m.r, g = m.g, b = m.b,
                    count = cnt, male = (src and src.male) or 0, female = (src and src.female) or 0,
                    lvlSum = lvlSum, lvlN = lvlN,
                    pct = out.total > 0 and (cnt * 100 / out.total) or 0,
                    avgLvl = lvlN > 0 and (lvlSum / lvlN) or 0,
                })
            end
        end
        for rf, src in pairs(b.races or {}) do
            if not seenRaceKeys[rf] and (src.count or 0) > 0 then
                local isHorde = (src.fac == "Horde")
                local lvlN = src.lvlN or 0
                local lvlSum = src.lvlSum or 0
                table.insert(out.races, {
                    key = rf, label = src.label or Core.GetRaceLabel(rf, rf), fac = src.fac or "Neutral",
                    r = isHorde and 0.94 or 0.56, g = isHorde and 0.44 or 0.86, b = isHorde and 0.52 or 0.98,
                    count = src.count, male = src.male or 0, female = src.female or 0,
                    lvlSum = lvlSum, lvlN = lvlN,
                    pct = out.total > 0 and (src.count * 100 / out.total) or 0,
                    avgLvl = lvlN > 0 and (lvlSum / lvlN) or 0,
                })
            end
        end
        table.sort(out.races, function(a, c)
            if a.count ~= c.count then return a.count > c.count end
            return a.label < c.label
        end)
        if out.races[1] and out.races[1].count > 0 then out.topRace = out.races[1] end

        for i, brk in ipairs(CE.LEVEL_BRACKETS) do
            local cnt = 0
            for lvl = brk.lo, brk.hi do
                cnt = cnt + ((b.levelHist and b.levelHist[lvl]) or 0)
            end
            local clsCopy = {}
            if b.bracketClasses and b.bracketClasses[i] then
                for cf, cc in pairs(b.bracketClasses[i]) do clsCopy[cf] = cc end
            end
            out.brackets[i] = { key = brk.key, label = brk.label, lo = brk.lo, hi = brk.hi, count = cnt, classes = clsCopy }
        end
        return out
    end

    local classMap = {}
    for _, cf in ipairs(CE.CLASS_ORDER) do
        local m = CE.CLASS_META[cf]
        classMap[cf] = { key = cf, label = m.label, r = m.r, g = m.g, b = m.b, hex = m.hex, count = 0, lvlSum = 0, lvlN = 0, races = {} }
    end
    local raceMap = {}
    for _, rf in ipairs(CE.RACE_ORDER) do
        local m = CE.RACE_META[rf]
        raceMap[rf] = { key = rf, label = m.label, fac = m.fac, r = m.r, g = m.g, b = m.b, count = 0, male = 0, female = 0, lvlSum = 0, lvlN = 0 }
    end
    local brkList = {}
    for i, b in ipairs(CE.LEVEL_BRACKETS) do
        brkList[i] = { key = b.key, label = b.label, lo = b.lo, hi = b.hi, count = 0, classes = {} }
    end

    local levelHist = {}
    local lvlSum = 0

    forEachCitizen(function(_, rec)
        if matchesDemographicFilters(rec, factionFilter, zoneFilter) then
            out.total = out.total + 1
            if rec.faction == "Alliance" then out.alliance = out.alliance + 1
            elseif rec.faction == "Horde" then out.horde = out.horde + 1 end
            if type(rec.guild) == "string" and rec.guild ~= "" then out.guilded = out.guilded + 1
            else out.unguilded = out.unguilded + 1 end
            if rec.sex == "M" then out.male = out.male + 1
            elseif rec.sex == "F" then out.female = out.female + 1 end

            local lvl = tonumber(rec.level) or 0
            if lvl > 0 then
                levelHist[lvl] = (levelHist[lvl] or 0) + 1
                lvlSum = lvlSum + lvl
                out.levelKnown = out.levelKnown + 1
                if lvl > out.maxLevel then out.maxLevel = lvl end
                for _, b in ipairs(brkList) do
                    if lvl >= b.lo and lvl <= b.hi then
                        b.count = b.count + 1
                        if rec.classFile then
                            b.classes[rec.classFile] = (b.classes[rec.classFile] or 0) + 1
                        end
                        break
                    end
                end
            end

            local cm = classMap[rec.classFile]
            if cm then
                cm.count = cm.count + 1
                if lvl > 0 then cm.lvlSum = cm.lvlSum + lvl; cm.lvlN = cm.lvlN + 1 end
                if rec.raceFile then cm.races[rec.raceFile] = (cm.races[rec.raceFile] or 0) + 1 end
            end

            local rf = Core.NormRaceFile(rec.raceFile, rec.raceLoc)
            local rm = raceMap[rf]
            if not rm then
                local rLabel = Core.GetRaceLabel(rf, rec.raceLoc)
                local isHorde = (rec.faction == "Horde")
                rm = {
                    key = rf,
                    label = rLabel,
                    fac = rec.faction or "Neutral",
                    r = isHorde and 0.94 or 0.56,
                    g = isHorde and 0.44 or 0.86,
                    b = isHorde and 0.52 or 0.98,
                    count = 0,
                    male = 0,
                    female = 0,
                    lvlSum = 0,
                    lvlN = 0,
                }
                raceMap[rf] = rm
            end
            rm.count = rm.count + 1
            if rec.sex == "M" then rm.male = rm.male + 1
            elseif rec.sex == "F" then rm.female = rm.female + 1 end
            if lvl > 0 then rm.lvlSum = rm.lvlSum + lvl; rm.lvlN = rm.lvlN + 1 end
        end
    end)

    if out.levelKnown > 0 then
        out.avgLevel = lvlSum / out.levelKnown
        out.medianLevel, out.maxLevel = computeMedianAndMaxFromHist(levelHist, out.levelKnown)
    end

    for _, cf in ipairs(CE.CLASS_ORDER) do
        local cm = classMap[cf]
        cm.pct = out.total > 0 and (cm.count * 100 / out.total) or 0
        cm.avgLvl = cm.lvlN > 0 and (cm.lvlSum / cm.lvlN) or 0
        table.insert(out.classes, cm)
    end
    table.sort(out.classes, function(a, b)
        if a.count ~= b.count then return a.count > b.count end
        return a.label < b.label
    end)
    if out.classes[1] and out.classes[1].count > 0 then out.topClass = out.classes[1] end

    local seenRaceKeys = {}
    for _, rf in ipairs(CE.RACE_ORDER) do
        seenRaceKeys[rf] = true
        local rm = raceMap[rf]
        if (not factionFilter or factionFilter == "ALL") or (rm.fac == factionFilter) or rm.count > 0 then
            rm.pct = out.total > 0 and (rm.count * 100 / out.total) or 0
            rm.avgLvl = rm.lvlN > 0 and (rm.lvlSum / rm.lvlN) or 0
            table.insert(out.races, rm)
        end
    end
    for rf, rm in pairs(raceMap) do
        if not seenRaceKeys[rf] and rm.count > 0 then
            rm.pct = out.total > 0 and (rm.count * 100 / out.total) or 0
            rm.avgLvl = rm.lvlN > 0 and (rm.lvlSum / rm.lvlN) or 0
            table.insert(out.races, rm)
        end
    end
    table.sort(out.races, function(a, b)
        if a.count ~= b.count then return a.count > b.count end
        return a.label < b.label
    end)
    if out.races[1] and out.races[1].count > 0 then out.topRace = out.races[1] end

    out.brackets = brkList
    return out
end

function Core.GetGuildSampleRoster(sampleKeys)
    local roster = {}
    if type(sampleKeys) ~= "table" then return roster end
    for mk in pairs(sampleKeys) do
        local mr = Core.GetCitizen(mk)
        if mr then table.insert(roster, mr) end
    end
    table.sort(roster, function(a, b) return (a.level or 0) > (b.level or 0) end)
    return roster
end

function Core.GetGuildLeaderboard(factionFilter)
    local out = {}
    if not CE.db then return out end

    -- O(#guilds) materialized-index fast path (roster unpacked lazily on row hover!)
    if not hasRawCitizens() and CE.db.index and type(CE.db.index.guilds) == "table" then
        for _, g in pairs(CE.db.index.guilds) do
            if (g.members or 0) > 0 and ((not factionFilter or factionFilter == "ALL") or (g.faction == factionFilter)) then
                local topCF, topCN = nil, 0
                for cf, n in pairs(g.classes or {}) do
                    if n > topCN then topCF = cf; topCN = n end
                end
                local zList = {}
                for zn, n in pairs(g.zones or {}) do table.insert(zList, { z = zn, n = n }) end
                table.sort(zList, function(a, b) return a.n > b.n end)
                local topZ = {}
                for i = 1, math.min(3, #zList) do table.insert(topZ, zList[i].z) end
                table.insert(out, {
                    guild = g.guild,
                    faction = g.faction or "Neutral",
                    members = g.members,
                    sightings = g.sightings or g.members,
                    lvlSum = g.lvlSum or 0,
                    lvlN = g.lvlN or 0,
                    avgLvl = (g.lvlN or 0) > 0 and ((g.lvlSum or 0) / g.lvlN) or 0,
                    topClass = topCF,
                    topZones = topZ,
                    sampleKeys = g.sample,
                    lastSeen = g.lastSeen or 0,
                })
            end
        end
        table.sort(out, function(a, b)
            if a.members ~= b.members then return a.members > b.members end
            if a.sightings ~= b.sightings then return a.sightings > b.sightings end
            return a.guild:lower() < b.guild:lower()
        end)
        return out
    end

    local gmap = {}
    forEachCitizen(function(_, rec)
        if type(rec.guild) == "string" and rec.guild ~= "" then
            if (not factionFilter or factionFilter == "ALL") or (rec.faction == factionFilter) then
                local gk = rec.guild:lower()
                local g = gmap[gk]
                if not g then
                    g = {
                        guild = rec.guild,
                        faction = rec.faction or "Neutral",
                        members = 0,
                        sightings = 0,
                        lvlSum = 0,
                        lvlN = 0,
                        classes = {},
                        zones = {},
                        roster = {},
                        lastSeen = 0,
                    }
                    gmap[gk] = g
                end
                g.members = g.members + 1
                g.sightings = g.sightings + (tonumber(rec.seenCount) or 1)
                local lvl = tonumber(rec.level) or 0
                if lvl > 0 then g.lvlSum = g.lvlSum + lvl; g.lvlN = g.lvlN + 1 end
                if rec.classFile then g.classes[rec.classFile] = (g.classes[rec.classFile] or 0) + 1 end
                if rec.lastZone then g.zones[rec.lastZone] = (g.zones[rec.lastZone] or 0) + 1 end
                if (tonumber(rec.lastSeen) or 0) > g.lastSeen then g.lastSeen = tonumber(rec.lastSeen) or 0 end
                table.insert(g.roster, rec)
            end
        end
    end)

    for _, g in pairs(gmap) do
        g.avgLvl = g.lvlN > 0 and (g.lvlSum / g.lvlN) or 0
        local topCF, topCN = nil, 0
        for cf, n in pairs(g.classes) do
            if n > topCN then topCF = cf; topCN = n end
        end
        g.topClass = topCF
        local zList = {}
        for zn, n in pairs(g.zones) do table.insert(zList, { z = zn, n = n }) end
        table.sort(zList, function(a, b) return a.n > b.n end)
        local topZ = {}
        for i = 1, math.min(3, #zList) do table.insert(topZ, zList[i].z) end
        g.topZones = topZ
        table.sort(g.roster, function(a, b) return (a.level or 0) > (b.level or 0) end)
        table.insert(out, g)
    end
    table.sort(out, function(a, b)
        if a.members ~= b.members then return a.members > b.members end
        if a.sightings ~= b.sightings then return a.sightings > b.sightings end
        return a.guild:lower() < b.guild:lower()
    end)
    return out
end

function Core.GetCitizensList(factionFilter, searchText, sortBy, maxResults)
    local out = {}
    if not CE.db then return out, 0 end
    local q = (type(searchText) == "string") and searchText:lower():match("^%s*(.-)%s*$") or ""
    sortBy = sortBy or "FAMILIAR"

    local function betterEntry(a, b)
        if sortBy == "RECENT" then
            if a.ls ~= b.ls then return a.ls > b.ls end
        elseif sortBy == "GROWTH" then
            if a.growth ~= b.growth then return a.growth > b.growth end
            if a.sc ~= b.sc then return a.sc > b.sc end
        elseif sortBy == "LEVEL" then
            if a.lvl ~= b.lvl then return a.lvl > b.lvl end
        else -- FAMILIAR
            if a.sc ~= b.sc then return a.sc > b.sc end
            if a.ls ~= b.ls then return a.ls > b.ls end
        end
        return a.nl < b.nl
    end

    -- Bounded top-K selection over packed strings: unpacks at most maxResults winners!
    if not hasRawCitizens() and maxResults and maxResults > 0 and type(CE.db.packed) == "table" then
        local facWant = (factionFilter and factionFilter ~= "ALL") and (FAC_TO_CODE[factionFilter] or "X") or nil
        local dict = CE.db.dict or {}
        local top = {}
        local totalMatched = 0

        for key, str in pairs(CE.db.packed) do
            local f = splitPackedFields(str)
            if (not facWant) or (f[4] == facWant) then
                local passQ = (q == "")
                if not passQ then
                    local nm = f[1]:lower()
                    if nm:find(q, 1, true) then
                        passQ = true
                    else
                        local gid = tonumber(f[6]) or 0
                        local gName = (gid > 0 and dict.guilds and dict.guilds[gid]) or ""
                        local cidNum = tonumber(f[2])
                        local cf = (cidNum and ID_TO_CLASS[cidNum]) or f[2]
                        local cm = cf and CE.CLASS_META[cf]
                        local _, rLoc = decodeRace(tonumber(f[3]) or 0)
                        local fz = tonumber(f[10]) or 0
                        local lz = (f[11] ~= "" and tonumber(f[11])) or fz
                        local zName = (lz > 0 and dict.zones and dict.zones[lz]) or ""
                        local hay = (gName .. " " .. (cm and cm.label or "") .. " " .. (rLoc or "") .. " " .. zName):lower()
                        passQ = hay:find(q, 1, true) ~= nil
                    end
                end
                if passQ then
                    totalMatched = totalMatched + 1
                    local lvl = tonumber(f[7]) or 0
                    local flvl = (f[8] ~= "" and tonumber(f[8])) or lvl
                    local growth = (lvl > 0 and flvl > 0) and math.max(0, lvl - flvl) or 0
                    local fs = tonumber(f[12]) or 0
                    local ls = (f[13] ~= "" and tonumber(f[13])) or fs
                    local sc = (f[14] ~= "" and tonumber(f[14])) or 1
                    local cand = { key = key, str = str, nl = f[1]:lower(), lvl = lvl, growth = growth, ls = ls, sc = sc }
                    local n = #top
                    if n < maxResults or betterEntry(cand, top[n]) then
                        local lo, hi = 1, n
                        while lo <= hi do
                            local mid = math.floor((lo + hi) / 2)
                            if betterEntry(cand, top[mid]) then hi = mid - 1 else lo = mid + 1 end
                        end
                        table.insert(top, lo, cand)
                        if #top > maxResults then top[maxResults + 1] = nil end
                    end
                end
            end
        end

        for i = 1, #top do
            local item = top[i]
            local rec = hotCache[item.key] or unpackCitizen(item.str)
            if rec then
                out[#out + 1] = { rec = rec, growth = item.growth }
            end
        end
        return out, totalMatched
    end

    forEachCitizen(function(_, rec)
        local passFac = (not factionFilter or factionFilter == "ALL") or (rec.faction == factionFilter)
        if passFac then
            local passQ = (q == "")
            if not passQ then
                local hay = table.concat({
                    rec.name or "",
                    rec.guild or "",
                    rec.classLoc or "",
                    rec.raceLoc or "",
                    rec.lastZone or "",
                }, " "):lower()
                passQ = hay:find(q, 1, true) ~= nil
            end
            if passQ then
                local lvl = tonumber(rec.level) or 0
                local firstL = tonumber(rec.firstLevel) or lvl
                local growth = (lvl > 0 and firstL > 0) and math.max(0, lvl - firstL) or 0
                table.insert(out, { rec = rec, growth = growth })
            end
        end
    end)

    table.sort(out, function(a, b)
        local ra, rb = a.rec, b.rec
        if sortBy == "RECENT" then
            if (ra.lastSeen or 0) ~= (rb.lastSeen or 0) then return (ra.lastSeen or 0) > (rb.lastSeen or 0) end
        elseif sortBy == "GROWTH" then
            if a.growth ~= b.growth then return a.growth > b.growth end
            if (ra.seenCount or 1) ~= (rb.seenCount or 1) then return (ra.seenCount or 1) > (rb.seenCount or 1) end
        elseif sortBy == "LEVEL" then
            if (ra.level or 0) ~= (rb.level or 0) then return (ra.level or 0) > (rb.level or 0) end
        else -- FAMILIAR
            if (ra.seenCount or 1) ~= (rb.seenCount or 1) then return (ra.seenCount or 1) > (rb.seenCount or 1) end
            if (ra.lastSeen or 0) ~= (rb.lastSeen or 0) then return (ra.lastSeen or 0) > (rb.lastSeen or 0) end
        end
        return (ra.name or ""):lower() < (rb.name or ""):lower()
    end)
    local total = #out
    if maxResults and maxResults > 0 and total > maxResults then
        local trimmed = {}
        for i = 1, maxResults do trimmed[i] = out[i] end
        return trimmed, total
    end
    return out, total
end

function Core.GetZoneBreakdown(factionFilter)
    local out = {}
    if not CE.db then return out end

    -- O(#zones) materialized-index fast path
    local facKey = (factionFilter == "Alliance" or factionFilter == "Horde") and factionFilter or "ALL"
    if not hasRawCitizens() and CE.db.index and type(CE.db.index.zones) == "table" then
        for zn, zb in pairs(CE.db.index.zones) do
            local z = zb and zb[facKey]
            if z and (z.citizens or 0) > 0 then
                local topCF, topCN = nil, 0
                for cf, n in pairs(z.classes or {}) do
                    if n > topCN then topCF = cf; topCN = n end
                end
                local topG, topGN = nil, 0
                for gn, n in pairs(z.guilds or {}) do
                    if n > topGN then topG = gn; topGN = n end
                end
                table.insert(out, {
                    zone = zn,
                    citizens = z.citizens,
                    sightings = z.sightings or z.citizens,
                    alliance = z.alliance or 0,
                    horde = z.horde or 0,
                    lvlSum = z.lvlSum or 0,
                    lvlN = z.lvlN or 0,
                    avgLvl = (z.lvlN or 0) > 0 and ((z.lvlSum or 0) / z.lvlN) or 0,
                    topClass = topCF,
                    topGuild = topG,
                })
            end
        end
        table.sort(out, function(a, b)
            if a.citizens ~= b.citizens then return a.citizens > b.citizens end
            return a.sightings > b.sightings
        end)
        return out
    end

    local zmap = {}
    forEachCitizen(function(_, rec)
        if (not factionFilter or factionFilter == "ALL") or (rec.faction == factionFilter) then
            local zones = (type(rec.zones) == "table") and rec.zones or { [rec.lastZone or "Azeroth"] = 1 }
            for zn, cnt in pairs(zones) do
                if type(zn) == "string" and zn ~= "" then
                    local z = zmap[zn]
                    if not z then
                        z = { zone = zn, citizens = 0, sightings = 0, alliance = 0, horde = 0, lvlSum = 0, lvlN = 0, classes = {}, guilds = {} }
                        zmap[zn] = z
                    end
                    z.citizens = z.citizens + 1
                    z.sightings = z.sightings + (tonumber(cnt) or 1)
                    if rec.faction == "Alliance" then z.alliance = z.alliance + 1
                    elseif rec.faction == "Horde" then z.horde = z.horde + 1 end
                    local lvl = tonumber(rec.level) or 0
                    if lvl > 0 then z.lvlSum = z.lvlSum + lvl; z.lvlN = z.lvlN + 1 end
                    if rec.classFile then z.classes[rec.classFile] = (z.classes[rec.classFile] or 0) + 1 end
                    if type(rec.guild) == "string" and rec.guild ~= "" then
                        z.guilds[rec.guild] = (z.guilds[rec.guild] or 0) + 1
                    end
                end
            end
        end
    end)

    for _, z in pairs(zmap) do
        z.avgLvl = z.lvlN > 0 and (z.lvlSum / z.lvlN) or 0
        local topCF, topCN = nil, 0
        for cf, n in pairs(z.classes) do
            if n > topCN then topCF = cf; topCN = n end
        end
        z.topClass = topCF
        local topG, topGN = nil, 0
        for gn, n in pairs(z.guilds) do
            if n > topGN then topG = gn; topGN = n end
        end
        z.topGuild = topG
        table.insert(out, z)
    end
    table.sort(out, function(a, b)
        if a.citizens ~= b.citizens then return a.citizens > b.citizens end
        return a.sightings > b.sightings
    end)
    return out
end

-- =========================================================================
-- UNIT TOOLTIP FOOTNOTE (Out-of-Combat Safe, Optional Toggle)
-- =========================================================================
local function attachTooltipLine(tooltip)
    if not tooltip or not CE.db or not CE.settings or not CE.settings.showTooltips then return end
    if breakerOn("shiftOnlyTooltips") and not (IsShiftKeyDown and IsShiftKeyDown()) then return end
    if InCombatLockdown and InCombatLockdown() then return end
    local _, unit = Core.SafeCall(tooltip.GetUnit, tooltip)
    if not unit or not Core.SafeCall(UnitIsPlayer, unit) then return end
    if Core.SafeCall(UnitIsUnit, unit, "player") then return end

    Core.InspectUnit(unit)

    local name = Core.SafeCall(GetUnitName, unit, true)
    if type(name) ~= "string" or name == "" then name = Core.SafeCall(UnitName, unit) end
    if type(name) ~= "string" or name == "" then return end
    name = name:gsub("%s*%-%s*[^%s]+$", "")
    local rec = Core.GetCitizen(name:lower())
    if not rec then return end

    local seenN = rec.seenCount or 1
    local firstL = rec.firstLevel or 0
    local curL = rec.level or 0
    local growthStr = (firstL > 0 and curL > firstL) and string.format(" · grew L%d->L%d!", firstL, curL) or ""
    local firstWhere = (seenN > 1 and rec.firstZone) and (" · 1st: " .. rec.firstZone) or ""
    tooltip:AddDoubleLine(
        "Census & Excise:",
        string.format("Seen %dx%s%s", seenN, growthStr, firstWhere),
        0.92, 0.78, 0.34,
        0.85, 0.90, 0.95
    )
end

local tooltipHooked = false
local function ensureTooltipHook()
    if tooltipHooked then return end
    tooltipHooked = true
    if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType then
        pcall(TooltipDataProcessor.AddTooltipPostCall, Enum.TooltipDataType.Unit, function(tt)
            if tt == GameTooltip then attachTooltipLine(tt) end
        end)
    elseif GameTooltip and GameTooltip.HookScript then
        pcall(GameTooltip.HookScript, GameTooltip, "OnTooltipSetUnit", attachTooltipLine)
    end
end

-- =========================================================================
-- EVENT DRIVER & LIGHTWEIGHT NAMEPLATE SWEEP
-- =========================================================================
local evFrame = CreateFrame("Frame")
local function reg(ev)
    pcall(evFrame.RegisterEvent, evFrame, ev)
end
reg("ADDON_LOADED")
reg("PLAYER_ENTERING_WORLD")
reg("NAME_PLATE_UNIT_ADDED")
reg("UPDATE_MOUSEOVER_UNIT")
reg("PLAYER_TARGET_CHANGED")
reg("UNIT_TARGET")
reg("GROUP_ROSTER_UPDATE")
reg("UPDATE_BATTLEFIELD_SCORE")
reg("MODIFIER_STATE_CHANGED")
reg("ZONE_CHANGED_NEW_AREA")
reg("ZONE_CHANGED")
reg("PLAYER_LOGOUT")

local function sweepVisiblePlayers()
    if not CE.db or not breakerOn("trackWorld") then return end -- BREAKER: Passive World Scanning
    if C_NamePlate and C_NamePlate.GetNamePlates then
        local plates = Core.SafeCall(C_NamePlate.GetNamePlates)
        if type(plates) == "table" then
            for _, np in ipairs(plates) do
                local u = np and (np.namePlateUnitToken or (np.UnitFrame and np.UnitFrame.unit))
                if u then Core.InspectUnit(u) end
            end
        end
    end
    local numGrp = Core.SafeCall(GetNumGroupMembers) or 0
    if numGrp > 0 then
        local isRaid = Core.SafeCall(IsInRaid)
        local prefix = isRaid and "raid" or "party"
        local maxI = isRaid and numGrp or (numGrp - 1)
        for i = 1, math.min(40, maxI) do
            Core.InspectUnit(prefix .. i)
        end
    end
end

-- Battleground scoreboard re-request: one throttled ticker max, alive only while inside a "pvp" instance
local BG_SCORE_REQUEST_SEC = 45
local bgScoreTicker = nil

local function isInPvPInstance()
    if not IsInInstance then return false end
    local okI, inInst, instType = pcall(IsInInstance)
    return okI and inInst and instType == "pvp" or false
end

local function stopBGScoreTicker()
    if bgScoreTicker then
        pcall(bgScoreTicker.Cancel, bgScoreTicker)
        bgScoreTicker = nil
    end
end

local function requestBGScores()
    if RequestBattlefieldScoreData then pcall(RequestBattlefieldScoreData) end
end

local function onBGScoreTick()
    if isInPvPInstance() and breakerOn("trackBattlegrounds") then
        requestBGScores()
    else
        stopBGScoreTicker()
    end
end

local function updateBGScoreTicker()
    -- BREAKER: Battleground Clipboard OFF cancels the ticker immediately and skips all requests
    if not breakerOn("trackBattlegrounds") or not isInPvPInstance() then
        stopBGScoreTicker()
        return
    end
    requestBGScores()
    if not bgScoreTicker and C_Timer and C_Timer.NewTicker then
        bgScoreTicker = C_Timer.NewTicker(BG_SCORE_REQUEST_SEC, onBGScoreTick)
    end
end

-- =========================================================================
-- BREAKER ENFORCEMENT (flip -> persist in SavedVariables -> apply in-game now)
-- =========================================================================
function Core.ApplyBreakers()
    if not CE.settings then return end
    updateBGScoreTicker()                 -- starts/cancels the 45s BG score request ticker
    if breakerOn("trackWorld") then
        sweepVisiblePlayers()             -- resume collection right away instead of waiting for the 4s sweep
    end
    if breakerOn("trackBattlegrounds") then
        Core.RecordBattlegroundRoster()   -- catch up on the current scoreboard if inside a BG
    end
    CE.Notify("BREAKERS_CHANGED")         -- UI: minimap icon, TIPS header button, Breaker Panel
end

function Core.SetBreaker(key, on)
    if not CE.settings or not CE.BREAKER_BY_KEY[key] then return nil end
    CE.settings[key] = on and true or false
    Core.ApplyBreakers()
    return CE.settings[key]
end

function Core.SetBreakers(map)
    if not CE.settings or type(map) ~= "table" then return end
    for _, b in ipairs(CE.BREAKERS) do
        if map[b.key] ~= nil then CE.settings[b.key] = map[b.key] and true or false end
    end
    Core.ApplyBreakers()
end

function Core.SetAllBreakers(on)
    local map = {}
    for _, b in ipairs(CE.BREAKERS) do
        if on and b.key == "shiftOnlyTooltips" then
            map[b.key] = false -- keep Shift-Only OFF on ALL ON so tooltips remain visible
        else
            map[b.key] = on and true or false
        end
    end
    Core.SetBreakers(map)
end

function Core.ResetBreakersToDefaults()
    local map = {}
    for _, b in ipairs(CE.BREAKERS) do
        map[b.key] = (b.default ~= false)
    end
    Core.SetBreakers(map)
end

function Core.ResetPositions()
    if not CE.settings then return end
    CE.settings.windowPos = { point = "CENTER", x = 0, y = 20 }
    CE.settings.minimapAngle = 202
    CE.Notify("POSITIONS_RESET")
    print("|cffeab308[Census & Excise]|r Window & Minimap positions reset.")
end

function Core.ToggleBreaker(key)
    return Core.SetBreaker(key, not breakerOn(key))
end

evFrame:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" and arg1 == ADDON_NAME then
        Core.InitDB()
        ensureTooltipHook()
        CE.Notify("DB_READY")
        if breakerOn("loginBanner") then
            local n = Core.GetCitizenCount()
            print("|cffeab308[Census & Excise]|r v" .. CE.VERSION .. " loaded (" .. n .. " citizens recorded). Click |cffeab308CEN|r on minimap or /census.")
        end
        if C_Timer and C_Timer.NewTicker then
            C_Timer.NewTicker(4.0, sweepVisiblePlayers)
        end
    elseif event == "PLAYER_ENTERING_WORLD" then
        sweepVisiblePlayers()
        updateBGScoreTicker() -- pcall(RequestBattlefieldScoreData) now + 45s re-requests while in a BG; stops on exit
        Core.RecordBattlegroundRoster()
        CE.Notify("ZONE_CHANGED")
    elseif event == "UPDATE_BATTLEFIELD_SCORE" then
        Core.RecordBattlegroundRoster()
    elseif event == "NAME_PLATE_UNIT_ADDED" and arg1 then
        Core.InspectUnit(arg1)
    elseif event == "UPDATE_MOUSEOVER_UNIT" then
        Core.InspectUnit("mouseover")
    elseif event == "PLAYER_TARGET_CHANGED" then
        Core.InspectUnit("target")
        Core.InspectUnit("targettarget")
    elseif event == "UNIT_TARGET" and arg1 then
        Core.InspectUnit(arg1)
        Core.InspectUnit(arg1 .. "target")
    elseif event == "GROUP_ROSTER_UPDATE" then
        sweepVisiblePlayers()
    elseif event == "ZONE_CHANGED_NEW_AREA" or event == "ZONE_CHANGED" then
        CE.Notify("ZONE_CHANGED")
    elseif event == "PLAYER_LOGOUT" then
        flushRawCitizensToPacked()
        pruneExpiredZone24h(time())
    elseif event == "MODIFIER_STATE_CHANGED" then
        if arg1 ~= "LSHIFT" and arg1 ~= "RSHIFT" then return end
        if not CE.settings or not CE.settings.showTooltips or not breakerOn("shiftOnlyTooltips") then return end
        if InCombatLockdown and InCombatLockdown() then return end
        if not GameTooltip or not GameTooltip:IsShown() then return end
        if GameTooltip.IsForbidden and GameTooltip:IsForbidden() then return end
        local now = GetTime and GetTime() or 0
        if GameTooltip._amShiftRefreshT == now then return end
        local _, u = Core.SafeCall(GameTooltip.GetUnit, GameTooltip)
        if type(u) == "string" and u ~= "" and ((not UnitExists) or Core.SafeCall(UnitExists, u)) then
            GameTooltip._amShiftRefreshT = now
            if GameTooltip.SetUnit then
                pcall(GameTooltip.SetUnit, GameTooltip, u)
            elseif GameTooltip.RefreshData then
                pcall(GameTooltip.RefreshData, GameTooltip)
            end
        end
    end
end)

-- =========================================================================
-- SLASH COMMANDS (/census, /excise, /ce)
-- =========================================================================
SLASH_CENSUSANDEXCISE1 = "/census"
SLASH_CENSUSANDEXCISE2 = "/excise"
SLASH_CENSUSANDEXCISE3 = "/ce"
local SLASH_BREAKERS = {
    tips = "showTooltips", tooltips = "showTooltips",
    shifttips = "shiftOnlyTooltips",
    banner = "loginBanner",
    minimap = "showMinimap",
    scan = "trackWorld",
    bgscan = "trackBattlegrounds", bg = "trackBattlegrounds",
    growth = "trackGrowth",
    guildtrack = "trackGuilds",
}

SlashCmdList["CENSUSANDEXCISE"] = function(msg)
    local cmd, arg = (msg or ""):match("^%s*(%S*)%s*(%S*)")
    cmd = (cmd or ""):lower()
    arg = (arg or ""):lower()

    if SLASH_BREAKERS[cmd] then
        if not CE.settings then return end
        local key = SLASH_BREAKERS[cmd]
        local on
        if arg == "on" then on = Core.SetBreaker(key, true)
        elseif arg == "off" then on = Core.SetBreaker(key, false)
        else on = Core.ToggleBreaker(key) end
        print("|cffeab308[Census & Excise]|r " .. CE.BREAKER_BY_KEY[key].name .. ": " .. (on and "|cff34d399ON|r" or "|cff94a3b8OFF|r"))
    elseif cmd == "breakers" or cmd == "settings" or cmd == "options" or cmd == "config" then
        if CE.UI and CE.UI.OpenBreakers then CE.UI.OpenBreakers() end
    elseif cmd == "" or cmd == "show" or cmd == "toggle" then
        if CE.UI and CE.UI.Toggle then CE.UI.Toggle() end
    elseif cmd == "demo" or cmd == "charts" then
        if CE.UI and CE.UI.OpenTab then CE.UI.OpenTab("DEMO") end
    elseif cmd == "guilds" or cmd == "charters" then
        if CE.UI and CE.UI.OpenTab then CE.UI.OpenTab("GUILDS") end
    elseif cmd == "citizens" or cmd == "faces" or cmd == "roster" then
        if CE.UI and CE.UI.OpenTab then CE.UI.OpenTab("CITIZENS") end
    elseif cmd == "zones" then
        if CE.UI and CE.UI.OpenTab then CE.UI.OpenTab("ZONES") end
    elseif cmd == "stats" then
        local dm = Core.ComputeDemographics("ALL", "ALL")
        local tc = dm.topClass and (dm.topClass.label .. string.format(" (%.0f%%)", dm.topClass.pct)) or "--"
        local tr = dm.topRace and (dm.topRace.label .. string.format(" (%.0f%%)", dm.topRace.pct)) or "--"
        print(string.format("|cffeab308[Census & Excise]|r %d citizens recorded (%d Ally · %d Horde) · Avg L%.1f (Med L%.0f) · Top Class: %s · Top Race: %s",
            dm.total, dm.alliance, dm.horde, dm.avgLevel, dm.medianLevel, tc, tr))
    elseif cmd == "reindex" then
        flushRawCitizensToPacked()
        local n = Core.RebuildIndex()
        print(string.format("|cffeab308[Census & Excise]|r Rebuilt materialized index for %d citizens (unlimited packed v2 store).", n))
        CE.Notify("CITIZENS_UPDATED")
    elseif cmd == "reset" then
        Core.ResetPositions()
    else
        print("|cffeab308[Census & Excise]|r v" .. CE.VERSION .. " — Imperial Field Registry (Organic Sightings Only):")
        print("  /census — toggle Census & Excise dashboard")
        print("  /census charts | guilds | citizens | zones — jump to a tab")
        print("  /census stats | reindex — print summary or rebuild materialized index")
        print("  /census breakers (or settings) — open the Breaker Panel to flip any module ON/OFF")
        print("  /census tips | minimap | scan | bgscan | growth | guildtrack [on/off] — flip one breaker from chat")
        print("  /census reset — reset window & minimap positions")
    end
end
