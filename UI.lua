local _, CE = ...

CE.UI = {}
local UI = CE.UI
local Core = CE.Core

local COLORS = {
    bg      = { 0.043, 0.055, 0.086, 0.96 },
    panel   = { 0.075, 0.098, 0.145, 0.96 },
    panelHi = { 0.115, 0.145, 0.215, 0.98 },
    border  = { 0.145, 0.190, 0.275, 1.00 },
    gold    = { 0.940, 0.760, 0.240, 1.00 }, -- Imperial Census Gold
    indigo  = { 0.480, 0.560, 0.980, 1.00 }, -- Royal Bureau Indigo
    ally    = { 0.260, 0.620, 0.980, 1.00 },
    horde   = { 0.940, 0.340, 0.340, 1.00 },
    emerald = { 0.200, 0.850, 0.560, 1.00 },
    amber   = { 0.961, 0.620, 0.043, 1.00 },
    text    = { 0.900, 0.925, 0.965, 1.00 },
    muted   = { 0.540, 0.615, 0.715, 1.00 },
}

local BACKDROP_SOLID = {
    bgFile = "Interface\\Buttons\\WHITE8X8",
    edgeFile = "Interface\\Buttons\\WHITE8X8",
    edgeSize = 1,
}

local function styleBox(f, bg, border)
    if not f or not f.SetBackdrop then return end
    if not f._ceBackdropSet then
        f:SetBackdrop(BACKDROP_SOLID)
        f._ceBackdropSet = true
    end
    bg = bg or COLORS.bg
    border = border or COLORS.border
    local br, bgc, bb, ba = bg[1], bg[2], bg[3], bg[4] or 0.96
    local er, eg, eb, ea = border[1], border[2], border[3], border[4] or 1
    if f._ceBgR ~= br or f._ceBgG ~= bgc or f._ceBgB ~= bb or f._ceBgA ~= ba then
        f:SetBackdropColor(br, bgc, bb, ba)
        f._ceBgR, f._ceBgG, f._ceBgB, f._ceBgA = br, bgc, bb, ba
    end
    if f._ceEdR ~= er or f._ceEdG ~= eg or f._ceEdB ~= eb or f._ceEdA ~= ea then
        f:SetBackdropBorderColor(er, eg, eb, ea)
        f._ceEdR, f._ceEdG, f._ceEdB, f._ceEdA = er, eg, eb, ea
    end
end

local function onBtnEnter(self)
    self:SetBackdropBorderColor(COLORS.gold[1], COLORS.gold[2], COLORS.gold[3], 0.95)
end

local function onBtnLeave(self)
    local bc = self._active and COLORS.gold or COLORS.border
    self:SetBackdropBorderColor(bc[1], bc[2], bc[3], 1)
end

local function makeButton(parent, label, w, h, onClick)
    local b = CreateFrame("Button", nil, parent, "BackdropTemplate")
    b:SetSize(w, h)
    styleBox(b, COLORS.panel, COLORS.border)
    local fs = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    fs:SetPoint("CENTER", 0, 0)
    fs:SetFont(STANDARD_TEXT_FONT, 9, "")
    fs:SetTextColor(COLORS.text[1], COLORS.text[2], COLORS.text[3], 1)
    fs:SetText(label)
    b._label = fs
    b._active = false
    function b:SetActive(active)
        self._active = active and true or false
        if self._active then
            styleBox(self, COLORS.panelHi, COLORS.gold)
            self._label:SetTextColor(COLORS.gold[1], COLORS.gold[2], COLORS.gold[3], 1)
        else
            styleBox(self, COLORS.panel, COLORS.border)
            self._label:SetTextColor(COLORS.text[1], COLORS.text[2], COLORS.text[3], 1)
        end
    end
    b:SetScript("OnEnter", onBtnEnter)
    b:SetScript("OnLeave", onBtnLeave)
    if onClick then b:SetScript("OnClick", onClick) end
    return b
end

local function hideTooltip()
    GameTooltip:Hide()
end

-- Header buttons with an optional icon + hover tooltip (gear, ALL ON, MINIMAL). Static handlers.
local GEAR_IDLE  = { 0.86, 0.79, 0.58, 1 } -- imperial gold/silver
local GEAR_HOVER = { 1.00, 0.84, 0.28, 1 } -- bright gold

local function onTipBtnEnter(self)
    onBtnEnter(self)
    if self._icon then self._icon:SetVertexColor(GEAR_HOVER[1], GEAR_HOVER[2], GEAR_HOVER[3], GEAR_HOVER[4]) end
    if self._tipTitle then
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOMLEFT")
        GameTooltip:AddLine(self._tipTitle, COLORS.gold[1], COLORS.gold[2], COLORS.gold[3])
        if self._tipBody then
            GameTooltip:AddLine(self._tipBody, 0.85, 0.90, 0.95, true)
        end
        GameTooltip:Show()
    end
end

local function onTipBtnLeave(self)
    onBtnLeave(self)
    if self._icon then self._icon:SetVertexColor(GEAR_IDLE[1], GEAR_IDLE[2], GEAR_IDLE[3], GEAR_IDLE[4]) end
    GameTooltip:Hide()
end

local function onGearClick()
    if UI.ToggleBreakers then UI.ToggleBreakers() end
end

local function onTipsBtnClick()
    if CE.settings then Core.ToggleBreaker("showTooltips") end -- persists + syncs Breaker Panel row
end

-- =========================================================================
-- 1. CIRCULAR MINIMAP RING BUTTON ("CEN" UNDERNEATH AM, VIG & CHR)
-- =========================================================================
local minimapBtn = nil

local function positionMinimapBtn(btn, angleDeg)
    if not btn or not Minimap then return end
    local rad = math.rad(angleDeg or 202)
    local r = ((Minimap:GetWidth() or 140) * 0.5) + 6
    local x = math.cos(rad) * r
    local y = math.sin(rad) * r
    btn:ClearAllPoints()
    btn:SetPoint("CENTER", Minimap, "CENTER", x, y)
end

local function ensureMinimapButton()
    if not Minimap then return end
    if not minimapBtn then
        local b = CreateFrame("Button", "CensusAndExciseMinimapBtn", Minimap)
        b:SetSize(30, 30)
        b:SetFrameStrata("MEDIUM")
        b:SetFrameLevel(8)
        b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        b:RegisterForDrag("LeftButton")

        local ringTex = b:CreateTexture(nil, "BACKGROUND")
        ringTex:SetSize(30, 30)
        ringTex:SetPoint("CENTER", 0, 0)
        ringTex:SetTexture("Interface\\Buttons\\WHITE8X8")
        ringTex:SetVertexColor(COLORS.gold[1], COLORS.gold[2], COLORS.gold[3], 0.95)
        if b.CreateMaskTexture then
            local ringMask = b:CreateMaskTexture()
            ringMask:SetAllPoints(ringTex)
            ringMask:SetTexture("Interface\\CHARACTERFRAME\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
            ringTex:AddMaskTexture(ringMask)
        end
        b._ring = ringTex

        local bgTex = b:CreateTexture(nil, "BORDER")
        bgTex:SetSize(26, 26)
        bgTex:SetPoint("CENTER", 0, 0)
        bgTex:SetTexture("Interface\\Buttons\\WHITE8X8")
        bgTex:SetVertexColor(0.06, 0.07, 0.13, 0.96)
        if b.CreateMaskTexture then
            local bgMask = b:CreateMaskTexture()
            bgMask:SetAllPoints(bgTex)
            bgMask:SetTexture("Interface\\CHARACTERFRAME\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
            bgTex:AddMaskTexture(bgMask)
        end

        b:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight", "ADD")

        local lbl = b:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        lbl:SetPoint("CENTER", 0, 0)
        lbl:SetFont(STANDARD_TEXT_FONT, 9, "OUTLINE")
        lbl:SetTextColor(COLORS.gold[1], COLORS.gold[2], COLORS.gold[3], 1)
        lbl:SetText("CEN")
        b._label = lbl

        b:SetScript("OnClick", function(_, button)
            if button == "RightButton" then
                UI.OpenTab("CITIZENS")
            else
                UI.Toggle()
            end
        end)

        b:SetScript("OnDragStart", function(self)
            self._dragging = true
            self:SetScript("OnUpdate", function()
                local mx, my = Minimap:GetCenter()
                local cx, cy = GetCursorPosition()
                local scale = Minimap:GetEffectiveScale() or 1
                cx, cy = cx / scale, cy / scale
                local deg = math.deg(math.atan2(cy - my, cx - mx))
                if CE.settings then CE.settings.minimapAngle = deg end
                positionMinimapBtn(self, deg)
            end)
        end)
        b:SetScript("OnDragStop", function(self)
            self._dragging = false
            self:SetScript("OnUpdate", nil)
        end)

        b:SetScript("OnEnter", function(self)
            if self._ring then self._ring:SetVertexColor(COLORS.indigo[1], COLORS.indigo[2], COLORS.indigo[3], 1) end
            local dm = Core.ComputeDemographics("ALL", "ALL")
            GameTooltip:SetOwner(self, "ANCHOR_LEFT")
            GameTooltip:AddLine("Census & Excise  |cff64748bv" .. CE.VERSION .. "|r", 0.94, 0.76, 0.24)
            GameTooltip:AddLine("\"Ahhh yes, we've been expecting you...\"", 0.58, 0.64, 0.72)
            GameTooltip:AddLine(" ")
            GameTooltip:AddDoubleLine("Citizens Recorded:", string.format("%d (%d Ally · %d Horde)", dm.total, dm.alliance, dm.horde),
                0.85, 0.90, 0.95, 0.94, 0.76, 0.24)
            if dm.levelKnown > 0 then
                GameTooltip:AddDoubleLine("Average / Median Level:", string.format("L%.1f / L%.0f", dm.avgLevel, dm.medianLevel),
                    0.85, 0.90, 0.95, 0.48, 0.56, 0.98)
            end
            if dm.topClass then
                GameTooltip:AddDoubleLine("Most Common Class:", string.format("%s (%.1f%%)", dm.topClass.label, dm.topClass.pct),
                    0.85, 0.90, 0.95, dm.topClass.r, dm.topClass.g, dm.topClass.b)
            end
            if dm.topRace then
                GameTooltip:AddDoubleLine("Most Common Race:", string.format("%s (%.1f%%)", dm.topRace.label, dm.topRace.pct),
                    0.85, 0.90, 0.95, dm.topRace.r, dm.topRace.g, dm.topRace.b)
            end
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine("Left-Click: Toggle Imperial Registry (/census)", 0.85, 0.90, 0.95)
            GameTooltip:AddLine("Right-Click: Open Familiar Faces Roster", 0.85, 0.90, 0.95)
            GameTooltip:AddLine("Drag: Move along minimap ring", 0.58, 0.64, 0.72)
            GameTooltip:Show()
        end)
        b:SetScript("OnLeave", function(self)
            if self._ring then self._ring:SetVertexColor(COLORS.gold[1], COLORS.gold[2], COLORS.gold[3], 0.95) end
            GameTooltip:Hide()
        end)
        minimapBtn = b
    end
    positionMinimapBtn(minimapBtn, (CE.settings and CE.settings.minimapAngle) or 202)
    local show = (not CE.settings) or (CE.settings.showMinimap ~= false)
    minimapBtn:SetShown(show)
end

-- =========================================================================
-- 2. STATIC HOVER HANDLERS (Zero Per-Refresh Closures!)
-- =========================================================================
local function onClassBarEnter(self)
    local d = self._barData
    if not d then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:AddLine(d.label, d.r, d.g, d.b)
    GameTooltip:AddDoubleLine("Citizens Seen:", string.format("%d (%.1f%%)", d.count, d.pct), 0.75, 0.82, 0.90, 1, 1, 1)
    if d.lvlN > 0 then
        GameTooltip:AddDoubleLine("Average Level:", string.format("L%.1f", d.avgLvl), 0.75, 0.82, 0.90, 0.94, 0.76, 0.24)
    end
    local topR, topRN = nil, 0
    for rf, n in pairs(d.races or {}) do
        if n > topRN then topR = rf; topRN = n end
    end
    if topR and topRN > 0 then
        GameTooltip:AddDoubleLine("Most Common Race:", string.format("%s (%d)", Core.GetRaceLabel(topR), topRN), 0.75, 0.82, 0.90, 0.48, 0.56, 0.98)
    end
    GameTooltip:Show()
end

local function onRaceBarEnter(self)
    local d = self._barData
    if not d then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:AddLine(d.label .. " (" .. d.fac .. ")", d.r, d.g, d.b)
    GameTooltip:AddDoubleLine("Citizens Seen:", string.format("%d (%.1f%%)", d.count, d.pct), 0.75, 0.82, 0.90, 1, 1, 1)
    if d.lvlN > 0 then
        GameTooltip:AddDoubleLine("Average Level:", string.format("L%.1f", d.avgLvl), 0.75, 0.82, 0.90, 0.94, 0.76, 0.24)
    end
    if (d.male + d.female) > 0 then
        GameTooltip:AddDoubleLine("Gender Split:", string.format("%d M · %d F", d.male, d.female), 0.75, 0.82, 0.90, 0.85, 0.90, 0.95)
    end
    GameTooltip:Show()
end

local function onBracketBarEnter(self)
    local d = self._brkData
    if not d then return end
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    GameTooltip:AddLine("Level Bracket: " .. d.label, 0.94, 0.76, 0.24)
    GameTooltip:AddDoubleLine("Citizens in Bracket:", string.format("%d (%.1f%%)", d.count, d.pct or 0), 0.75, 0.82, 0.90, 1, 1, 1)
    local topCF, topCN = nil, 0
    for cf, n in pairs(d.classes or {}) do
        if n > topCN then topCF = cf; topCN = n end
    end
    if topCF and CE.CLASS_META[topCF] then
        local cm = CE.CLASS_META[topCF]
        GameTooltip:AddDoubleLine("Top Class:", string.format("%s (%d)", cm.label, topCN), 0.75, 0.82, 0.90, cm.r, cm.g, cm.b)
    end
    GameTooltip:Show()
end

local function onGuildRowEnter(self)
    local g = self._guildData
    if not g then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    local fc = (g.faction == "Horde") and COLORS.horde or COLORS.ally
    GameTooltip:AddLine("<" .. g.guild .. ">  (" .. g.faction .. ")", fc[1], fc[2], fc[3])
    GameTooltip:AddDoubleLine("Unique Members Seen:", tostring(g.members), 0.75, 0.82, 0.90, 0.94, 0.76, 0.24)
    GameTooltip:AddDoubleLine("Total Sightings:", tostring(g.sightings), 0.75, 0.82, 0.90, 0.89, 0.92, 0.96)
    if g.lvlN > 0 then
        GameTooltip:AddDoubleLine("Average Level:", string.format("L%.1f", g.avgLvl), 0.75, 0.82, 0.90, 0.48, 0.56, 0.98)
    end
    if g.topZones and #g.topZones > 0 then
        GameTooltip:AddDoubleLine("Common Zones:", table.concat(g.topZones, ", "), 0.75, 0.82, 0.90, 0.85, 0.90, 0.95)
    end
    local roster = g.roster
    if (not roster) and g.sampleKeys and Core.GetGuildSampleRoster then
        roster = Core.GetGuildSampleRoster(g.sampleKeys)
        g.roster = roster
    end
    if roster and #roster > 0 then
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine("Recorded Members:", 0.94, 0.76, 0.24)
        for i = 1, math.min(12, #roster) do
            local m = roster[i]
            local cm = CE.CLASS_META[m.classFile]
            local lvlS = (m.level and m.level > 0) and ("L" .. m.level) or "L?"
            GameTooltip:AddDoubleLine(
                "  " .. (m.name or "?"),
                string.format("%s %s (%s)", lvlS, cm and cm.label or "?", m.raceLoc or "?"),
                0.85, 0.90, 0.95,
                cm and cm.r or 0.75, cm and cm.g or 0.82, cm and cm.b or 0.90
            )
        end
        local totalMembers = math.max(g.members or 0, #roster)
        if totalMembers > 12 then
            GameTooltip:AddLine("  ...and " .. (totalMembers - 12) .. " more", 0.58, 0.64, 0.72)
        end
    end
    GameTooltip:Show()
end

local function onCitizenRowEnter(self)
    local rec = self._citData
    if not rec then return end
    local cm = CE.CLASS_META[rec.classFile]
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:AddLine(rec.name or "Citizen", cm and cm.r or 1, cm and cm.g or 1, cm and cm.b or 1)
    local gStr = (rec.guild and rec.guild ~= "") and ("<" .. rec.guild .. ">") or "Unguilded"
    GameTooltip:AddDoubleLine("Affiliation:", gStr .. " · " .. (rec.faction or "?"), 0.75, 0.82, 0.90, 0.94, 0.76, 0.24)
    local sexStr = rec.sex == "M" and "Male" or (rec.sex == "F" and "Female" or "")
    GameTooltip:AddDoubleLine("Identity:", string.format("%s %s %s", sexStr, rec.raceLoc or "?", cm and cm.label or "?"):match("^%s*(.-)%s*$"),
        0.75, 0.82, 0.90, 0.85, 0.90, 0.95)
    local fL, cL = rec.firstLevel or 0, rec.level or 0
    local lvlLine = (fL > 0 and cL > fL)
        and string.format("L%d (watched grow from L%d, +%d!)", cL, fL, cL - fL)
        or (cL > 0 and ("L" .. cL) or "Unknown")
    GameTooltip:AddDoubleLine("Level:", lvlLine, 0.75, 0.82, 0.90, 0.20, 0.85, 0.56)
    GameTooltip:AddDoubleLine("Encounters:", string.format("%dx · first %s · last %s", rec.seenCount or 1, Core.FormatAgo(rec.firstSeen), Core.FormatAgo(rec.lastSeen)),
        0.75, 0.82, 0.90, 0.85, 0.90, 0.95)
    if type(rec.zones) == "table" then
        local zArr = {}
        for zn, n in pairs(rec.zones) do table.insert(zArr, zn .. " (" .. n .. "x)") end
        table.sort(zArr)
        if #zArr > 0 then
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine("Crossed Paths In: " .. table.concat(zArr, ", "), 0.65, 0.74, 0.84, true)
        end
    end
    GameTooltip:Show()
end

-- =========================================================================
-- 3. MAIN IMPERIAL REGISTRY WINDOW (4 Tabs, 780x520)
-- =========================================================================
local mainFrame = nil
local activeTab = "DEMO"
local factionFilter = "ALL" -- "ALL", "Alliance", "Horde"
local zoneScope = "ALL"     -- "ALL", "HERE"
local showRecentComparison = false
local showZoneRecent = false
local zoneRecentTicker = nil
local citizenSort = "FAMILIAR" -- "FAMILIAR", "RECENT", "GROWTH", "LEVEL"
local citizenSearch = ""

local function makeKPICard(parent, title, accent)
    local c = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    styleBox(c, COLORS.panel, COLORS.border)
    local t = c:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    t:SetPoint("TOPLEFT", 8, -6)
    t:SetFont(STANDARD_TEXT_FONT, 8, "OUTLINE")
    t:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 1)
    t:SetText(title)
    local v = c:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    v:SetPoint("TOPLEFT", 8, -19)
    v:SetPoint("RIGHT", -6, 0)
    v:SetJustifyH("LEFT")
    v:SetWordWrap(false)
    v:SetFont(STANDARD_TEXT_FONT, 13, "OUTLINE")
    v:SetTextColor(accent[1], accent[2], accent[3], 1)
    local s = c:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    s:SetPoint("BOTTOMLEFT", 8, 6)
    s:SetPoint("RIGHT", -6, 0)
    s:SetJustifyH("LEFT")
    s:SetWordWrap(false)
    s:SetFont(STANDARD_TEXT_FONT, 9, "")
    s:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 1)
    c._val = v
    c._sub = s
    return c
end

local function makeHorizBarRow(parent, width, height, onEnterFn)
    local r = CreateFrame("Frame", nil, parent)
    r:SetSize(width, height)
    r:EnableMouse(true)
    r:SetScript("OnEnter", onEnterFn)
    r:SetScript("OnLeave", hideTooltip)

    local lbl = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    lbl:SetPoint("LEFT", 0, 0)
    lbl:SetWidth(118)
    lbl:SetJustifyH("LEFT")
    lbl:SetWordWrap(false)
    lbl:SetFont(STANDARD_TEXT_FONT, 9, "OUTLINE")
    r._lbl = lbl

    local track = CreateFrame("Frame", nil, r, "BackdropTemplate")
    track:SetPoint("LEFT", 122, 0)
    track:SetPoint("RIGHT", -78, 0)
    track:SetHeight(height - 6)
    styleBox(track, COLORS.bg, COLORS.border)
    r._track = track

    local fill = track:CreateTexture(nil, "ARTWORK")
    fill:SetPoint("TOPLEFT", 1, -1)
    fill:SetPoint("BOTTOMLEFT", 1, 1)
    fill:SetTexture("Interface\\Buttons\\WHITE8X8")
    fill:SetWidth(1)
    r._fill = fill

    local val = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    val:SetPoint("RIGHT", 0, 0)
    val:SetWidth(74)
    val:SetJustifyH("RIGHT")
    val:SetWordWrap(false)
    val:SetFont(STANDARD_TEXT_FONT, 9, "")
    val:SetTextColor(COLORS.text[1], COLORS.text[2], COLORS.text[3], 1)
    r._val = val

    return r
end

local function buildMainFrame()
    if mainFrame then return mainFrame end
    local f = CreateFrame("Frame", "CensusAndExciseFrame", UIParent, "BackdropTemplate")
    f:SetSize(780, 520)
    local pos = (CE.settings and CE.settings.windowPos) or { point = "CENTER", x = 0, y = 20 }
    f:SetPoint(pos.point or "CENTER", UIParent, pos.point or "CENTER", pos.x or 0, pos.y or 20)
    f:SetFrameStrata("HIGH")
    f:SetToplevel(true)
    f:SetClampedToScreen(true)
    f:EnableMouse(true)
    f:SetMovable(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local pt, _, _, x, y = self:GetPoint()
        if CE.settings then
            CE.settings.windowPos = { point = pt, x = math.floor(x + 0.5), y = math.floor(y + 0.5) }
        end
    end)
    f:SetScript("OnHide", function()
        if zoneRecentTicker then
            zoneRecentTicker:Cancel()
            zoneRecentTicker = nil
        end
    end)
    styleBox(f, COLORS.bg, COLORS.gold)
    tinsert(UISpecialFrames, "CensusAndExciseFrame")

    -- Header Bar
    local hdr = CreateFrame("Frame", nil, f, "BackdropTemplate")
    hdr:SetHeight(32)
    hdr:SetPoint("TOPLEFT", 1, -1)
    hdr:SetPoint("TOPRIGHT", -1, -1)
    styleBox(hdr, COLORS.panel, COLORS.border)

    local title = hdr:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    title:SetPoint("LEFT", 12, 0)
    title:SetFont(STANDARD_TEXT_FONT, 12, "OUTLINE")
    title:SetTextColor(COLORS.gold[1], COLORS.gold[2], COLORS.gold[3], 1)
    title:SetText("CENSUS & EXCISE  |cff64748b// IMPERIAL FIELD REGISTRY  v" .. CE.VERSION .. "|r")

    local closeBtn = makeButton(hdr, "×", 22, 20, function() f:Hide() end)
    closeBtn:SetPoint("RIGHT", -6, 0)

    -- Breaker Panel gear (sits between close and TIPS, zero overlap)
    local gearBtn = makeButton(hdr, "", 22, 20, onGearClick)
    gearBtn:SetPoint("RIGHT", closeBtn, "LEFT", -4, 0)
    local gearIcon = gearBtn:CreateTexture(nil, "ARTWORK")
    gearIcon:SetSize(14, 14)
    gearIcon:SetPoint("CENTER", 0, 0)
    gearIcon:SetTexture("Interface\\Buttons\\UI-OptionsButton")
    gearIcon:SetVertexColor(GEAR_IDLE[1], GEAR_IDLE[2], GEAR_IDLE[3], GEAR_IDLE[4])
    gearBtn._icon = gearIcon
    gearBtn._tipTitle = "Breaker Panel"
    gearBtn._tipBody = "Flip any Census and Excise module ON or OFF."
    gearBtn:SetScript("OnEnter", onTipBtnEnter)
    gearBtn:SetScript("OnLeave", onTipBtnLeave)
    f._gearBtn = gearBtn

    local tipsBtn = makeButton(hdr, "TIPS: ON", 64, 20, onTipsBtnClick)
    tipsBtn:SetPoint("RIGHT", gearBtn, "LEFT", -6, 0)
    f._tipsBtn = tipsBtn

    -- Top Nav Tabs + Faction Filter
    local tabBar = CreateFrame("Frame", nil, f)
    tabBar:SetHeight(24)
    tabBar:SetPoint("TOPLEFT", 10, -40)
    tabBar:SetPoint("TOPRIGHT", -10, -40)

    local tabDefs = {
        { id = "DEMO",     label = "DEMOGRAPHICS",  w = 114 },
        { id = "GUILDS",   label = "GUILD CHARTERS", w = 118 },
        { id = "CITIZENS", label = "CITIZENS",       w = 92 },
        { id = "ZONES",    label = "ZONES",          w = 78 },
    }
    f._tabs = {}
    local prevT = nil
    for _, td in ipairs(tabDefs) do
        local tb = makeButton(tabBar, td.label, td.w, 22, function()
            activeTab = td.id
            UI.Refresh()
        end)
        if not prevT then tb:SetPoint("LEFT", 0, 0) else tb:SetPoint("LEFT", prevT, "RIGHT", 5, 0) end
        f._tabs[td.id] = tb
        prevT = tb
    end

    -- Faction filter pills on the right of the tab bar
    local facDefs = {
        { id = "Horde",    label = "HORDE",    w = 56 },
        { id = "Alliance", label = "ALLIANCE", w = 68 },
        { id = "ALL",      label = "ALL",      w = 40 },
    }
    f._facBtns = {}
    local prevF = nil
    for _, fd in ipairs(facDefs) do
        local fb = makeButton(tabBar, fd.label, fd.w, 20, function()
            factionFilter = fd.id
            UI.Refresh()
        end)
        if not prevF then fb:SetPoint("RIGHT", 0, 0) else fb:SetPoint("RIGHT", prevF, "LEFT", -4, 0) end
        f._facBtns[fd.id] = fb
        prevF = fb
    end

    -- =====================================================================
    -- TAB 1: DEMOGRAPHICS (KPIs + Class Chart + Race Chart + Level Histogram)
    -- =====================================================================
    local pDemo = CreateFrame("Frame", nil, f)
    pDemo:SetPoint("TOPLEFT", 10, -70)
    pDemo:SetPoint("BOTTOMRIGHT", -10, 10)
    f._pDemo = pDemo

    -- Scope Bar
    local scopeBar = CreateFrame("Frame", nil, pDemo, "BackdropTemplate")
    scopeBar:SetHeight(26)
    scopeBar:SetPoint("TOPLEFT", 0, 0)
    scopeBar:SetPoint("TOPRIGHT", 0, 0)
    styleBox(scopeBar, COLORS.panel, COLORS.border)

    local btnAllZ = makeButton(scopeBar, "ALL ZONES", 76, 18, function() zoneScope = "ALL"; UI.Refresh() end)
    btnAllZ:SetPoint("LEFT", 6, 0)
    local btnHereZ = makeButton(scopeBar, "THIS ZONE", 76, 18, function() zoneScope = "HERE"; UI.Refresh() end)
    btnHereZ:SetPoint("LEFT", btnAllZ, "RIGHT", 4, 0)
    pDemo._btnAllZ = btnAllZ
    pDemo._btnHereZ = btnHereZ

    local recentBtn = makeButton(scopeBar, "L500", 52, 18, function()
        showRecentComparison = not showRecentComparison
        if showRecentComparison then showZoneRecent = false end
        UI.Refresh()
    end)
    recentBtn:SetPoint("LEFT", btnHereZ, "RIGHT", 4, 0)
    pDemo._recentBtn = recentBtn

    local zoneRecentBtn = makeButton(scopeBar, "ZONE 24H", 76, 18, function()
        showZoneRecent = not showZoneRecent
        if showZoneRecent then showRecentComparison = false end
        UI.Refresh()
    end)
    zoneRecentBtn:SetPoint("LEFT", recentBtn, "RIGHT", 4, 0)
    pDemo._zoneRecentBtn = zoneRecentBtn

    local scopeLbl = scopeBar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    scopeLbl:SetPoint("LEFT", zoneRecentBtn, "RIGHT", 8, 0)
    scopeLbl:SetPoint("RIGHT", -8, 0)
    scopeLbl:SetJustifyH("RIGHT")
    scopeLbl:SetWordWrap(false)
    scopeLbl:SetFont(STANDARD_TEXT_FONT, 9, "")
    scopeLbl:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 1)
    pDemo._scopeLbl = scopeLbl

    local comparison = CreateFrame("Frame", nil, f, "BackdropTemplate")
    comparison:SetPoint("BOTTOMLEFT", 10, 10)
    comparison:SetPoint("BOTTOMRIGHT", -10, 10)
    comparison:SetHeight(126)
    styleBox(comparison, COLORS.panel, COLORS.border)
    pDemo._comparison = comparison
    local function comparisonLine(y, color)
        local line = comparison:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        line:SetPoint("TOPLEFT", 8, y)
        line:SetPoint("RIGHT", -8, 0)
        line:SetJustifyH("LEFT")
        line:SetWordWrap(false)
        line:SetFont(STANDARD_TEXT_FONT, 9, "")
        line:SetTextColor(color[1], color[2], color[3], 1)
        return line
    end
    comparison._title = comparisonLine(-6, COLORS.gold)
    comparison._title:SetText("L500: GLOBAL MOST RECENT 500 STORED CHARACTERS VS EARLIER")
    comparison._samples = comparisonLine(-22, COLORS.text)
    comparison._highlights = {}
    for i = 1, 3 do
        comparison._highlights[i] = comparisonLine(-24 - i * 16, COLORS.text)
    end
    comparison._notice = comparisonLine(-91, COLORS.muted)
    comparison._caveat = comparisonLine(-107, COLORS.muted)

    local zoneRecent = CreateFrame("Frame", nil, f, "BackdropTemplate")
    zoneRecent:SetPoint("BOTTOMLEFT", 10, 10)
    zoneRecent:SetPoint("BOTTOMRIGHT", -10, 10)
    zoneRecent:SetHeight(126)
    styleBox(zoneRecent, COLORS.panel, COLORS.border)
    pDemo._zoneRecent = zoneRecent
    local function zoneLine(y, color)
        local line = zoneRecent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        line:SetPoint("TOPLEFT", 8, y)
        line:SetPoint("RIGHT", -8, 0)
        line:SetJustifyH("LEFT")
        line:SetWordWrap(false)
        line:SetFont(STANDARD_TEXT_FONT, 9, "")
        line:SetTextColor(color[1], color[2], color[3], 1)
        return line
    end
    zoneRecent._title = zoneLine(-6, COLORS.gold)
    zoneRecent._count = zoneLine(-26, COLORS.text)
    zoneRecent._split = zoneLine(-46, COLORS.text)
    zoneRecent._missing = zoneLine(-66, COLORS.muted)
    zoneRecent._caveat = zoneLine(-86, COLORS.muted)
    zoneRecent._caveat:SetText("Recorded sightings, not players currently present or a representative population.")
    zoneRecent._scope = zoneLine(-104, COLORS.muted)
    zoneRecent._scope:SetText("Both factions, ignores chart filters. Zone is yours at capture; group/BG members may be elsewhere.")

    -- 4 KPI Cards
    pDemo._kpis = {}
    local kpiSpecs = {
        { "CITIZENS RECORDED", COLORS.gold },
        { "AVERAGE LEVEL",     COLORS.indigo },
        { "TOP CLASS",         COLORS.emerald },
        { "TOP RACE",          COLORS.ally },
    }
    local cardW = 184
    for i, ks in ipairs(kpiSpecs) do
        local c = makeKPICard(pDemo, ks[1], ks[2])
        c:SetSize(cardW, 56)
        c:SetPoint("TOPLEFT", (i - 1) * (cardW + 8), -32)
        pDemo._kpis[i] = c
    end

    -- Left Panel: CLASS DISTRIBUTION (Horizontal Bar Chart)
    local classPanel = CreateFrame("Frame", nil, pDemo, "BackdropTemplate")
    classPanel:SetPoint("TOPLEFT", 0, -96)
    classPanel:SetPoint("BOTTOMLEFT", 0, 0)
    classPanel:SetWidth(374)
    styleBox(classPanel, COLORS.panel, COLORS.border)

    local cTitle = classPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    cTitle:SetPoint("TOPLEFT", 10, -8)
    cTitle:SetFont(STANDARD_TEXT_FONT, 9, "OUTLINE")
    cTitle:SetTextColor(COLORS.gold[1], COLORS.gold[2], COLORS.gold[3], 1)
    cTitle:SetText("CLASS DISTRIBUTION (ORGANIC SIGHTINGS)")

    pDemo._classBars = {}
    for i = 1, 9 do
        local row = makeHorizBarRow(classPanel, 354, 28, onClassBarEnter)
        row:SetPoint("TOPLEFT", 10, -28 - (i - 1) * 32)
        pDemo._classBars[i] = row
    end

    -- Right Top Panel: RACE DISTRIBUTION
    local racePanel = CreateFrame("Frame", nil, pDemo, "BackdropTemplate")
    racePanel:SetPoint("TOPLEFT", classPanel, "TOPRIGHT", 10, 0)
    racePanel:SetPoint("TOPRIGHT", 0, -96)
    racePanel:SetHeight(188)
    styleBox(racePanel, COLORS.panel, COLORS.border)

    local rTitle = racePanel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    rTitle:SetPoint("TOPLEFT", 10, -8)
    rTitle:SetFont(STANDARD_TEXT_FONT, 9, "OUTLINE")
    rTitle:SetTextColor(COLORS.indigo[1], COLORS.indigo[2], COLORS.indigo[3], 1)
    rTitle:SetText("RACE DISTRIBUTION")

    pDemo._raceBars = {}
    for i = 1, 8 do
        local row = makeHorizBarRow(racePanel, 356, 18, onRaceBarEnter)
        row:SetPoint("TOPLEFT", 10, -24 - (i - 1) * 20)
        pDemo._raceBars[i] = row
    end

    -- Right Bottom Panel: LEVEL BELL-CURVE VERTICAL HISTOGRAM
    local lvlPanel = CreateFrame("Frame", nil, pDemo, "BackdropTemplate")
    lvlPanel:SetPoint("TOPLEFT", racePanel, "BOTTOMLEFT", 0, -8)
    lvlPanel:SetPoint("BOTTOMRIGHT", 0, 0)
    styleBox(lvlPanel, COLORS.panel, COLORS.border)

    local lTitle = lvlPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    lTitle:SetPoint("TOPLEFT", 10, -8)
    lTitle:SetFont(STANDARD_TEXT_FONT, 9, "OUTLINE")
    lTitle:SetTextColor(COLORS.gold[1], COLORS.gold[2], COLORS.gold[3], 1)
    lTitle:SetText("LEVEL BELL CURVE (SERVER WAVE)")

    pDemo._histCols = {}
    local colW = 44
    local gap = 6
    for i, brk in ipairs(CE.LEVEL_BRACKETS) do
        local col = CreateFrame("Frame", nil, lvlPanel)
        col:SetSize(colW, 112)
        col:SetPoint("BOTTOMLEFT", 14 + (i - 1) * (colW + gap), 10)
        col:EnableMouse(true)
        col:SetScript("OnEnter", onBracketBarEnter)
        col:SetScript("OnLeave", hideTooltip)

        local xLbl = col:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        xLbl:SetPoint("BOTTOM", 0, 0)
        xLbl:SetFont(STANDARD_TEXT_FONT, 8, "OUTLINE")
        xLbl:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 1)
        xLbl:SetText(brk.label)

        local track = CreateFrame("Frame", nil, col, "BackdropTemplate")
        track:SetPoint("BOTTOM", 0, 14)
        track:SetSize(colW - 8, 82)
        styleBox(track, COLORS.bg, COLORS.border)

        local bar = track:CreateTexture(nil, "ARTWORK")
        bar:SetPoint("BOTTOMLEFT", 1, 1)
        bar:SetPoint("BOTTOMRIGHT", -1, 1)
        bar:SetTexture("Interface\\Buttons\\WHITE8X8")
        bar:SetHeight(1)
        col._bar = bar

        local cntLbl = track:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        cntLbl:SetPoint("BOTTOM", bar, "TOP", 0, 2)
        cntLbl:SetFont(STANDARD_TEXT_FONT, 8, "OUTLINE")
        cntLbl:SetTextColor(COLORS.gold[1], COLORS.gold[2], COLORS.gold[3], 1)
        col._cnt = cntLbl

        pDemo._histCols[i] = col
    end

    -- =====================================================================
    -- TAB 2: GUILD CHARTERS (Guild Leaderboard)
    -- =====================================================================
    local pGuilds = CreateFrame("Frame", nil, f)
    pGuilds:SetPoint("TOPLEFT", 10, -70)
    pGuilds:SetPoint("BOTTOMRIGHT", -10, 10)
    f._pGuilds = pGuilds

    local gHdr = pGuilds:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    gHdr:SetPoint("TOPLEFT", 4, -2)
    gHdr:SetFont(STANDARD_TEXT_FONT, 9, "OUTLINE")
    gHdr:SetTextColor(COLORS.gold[1], COLORS.gold[2], COLORS.gold[3], 1)
    gHdr:SetText("ACTIVE GUILD CHARTERS OBSERVED IN THE WILD (HOVER FOR MEMBER ROSTER)")
    pGuilds._hdr = gHdr

    local gScroll = CreateFrame("ScrollFrame", nil, pGuilds, "UIPanelScrollFrameTemplate")
    gScroll:SetPoint("TOPLEFT", 0, -20)
    gScroll:SetPoint("BOTTOMRIGHT", -24, 0)
    if gScroll.SetClipsChildren then gScroll:SetClipsChildren(true) end
    local gContent = CreateFrame("Frame", nil, gScroll)
    gContent:SetSize(732, 1)
    gScroll:SetScrollChild(gContent)
    pGuilds._content = gContent
    pGuilds._rows = {}

    local gEmpty = pGuilds:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    gEmpty:SetPoint("CENTER", gScroll, "CENTER", 0, 0)
    gEmpty:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 1)
    gEmpty:SetText("No guilded citizens recorded yet. Walk through a town or contested zone!")
    pGuilds._empty = gEmpty

    -- =====================================================================
    -- TAB 3: CITIZENS (Searchable Registry & Familiar Faces)
    -- =====================================================================
    local pCit = CreateFrame("Frame", nil, f)
    pCit:SetPoint("TOPLEFT", 10, -70)
    pCit:SetPoint("BOTTOMRIGHT", -10, 10)
    f._pCit = pCit

    local cBar = CreateFrame("Frame", nil, pCit, "BackdropTemplate")
    cBar:SetHeight(28)
    cBar:SetPoint("TOPLEFT", 0, 0)
    cBar:SetPoint("TOPRIGHT", 0, 0)
    styleBox(cBar, COLORS.panel, COLORS.border)

    local searchBox = CreateFrame("EditBox", nil, cBar, "BackdropTemplate")
    searchBox:SetSize(230, 20)
    searchBox:SetPoint("LEFT", 6, 0)
    searchBox:SetAutoFocus(false)
    searchBox:SetFont(STANDARD_TEXT_FONT, 10, "")
    searchBox:SetTextInsets(6, 6, 0, 0)
    styleBox(searchBox, COLORS.bg, COLORS.border)
    local ph = searchBox:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    ph:SetPoint("LEFT", 6, 0)
    ph:SetFont(STANDARD_TEXT_FONT, 9, "")
    ph:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 0.8)
    ph:SetText("Search name, guild, class, zone...")
    searchBox:SetScript("OnTextChanged", function(self)
        citizenSearch = self:GetText() or ""
        ph:SetShown(citizenSearch == "")
        UI.Refresh()
    end)
    searchBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    searchBox:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)

    local sortDefs = {
        { id = "LEVEL",    label = "LEVEL",    w = 56 },
        { id = "GROWTH",   label = "GROWTH",   w = 64 },
        { id = "RECENT",   label = "RECENT",   w = 60 },
        { id = "FAMILIAR", label = "FAMILIAR", w = 68 },
    }
    pCit._sortBtns = {}
    local prevS = nil
    for _, sd in ipairs(sortDefs) do
        local sb = makeButton(cBar, sd.label, sd.w, 20, function()
            citizenSort = sd.id
            UI.Refresh()
        end)
        if not prevS then sb:SetPoint("RIGHT", -6, 0) else sb:SetPoint("RIGHT", prevS, "LEFT", -4, 0) end
        pCit._sortBtns[sd.id] = sb
        prevS = sb
    end

    local citCountLbl = cBar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    citCountLbl:SetPoint("LEFT", searchBox, "RIGHT", 10, 0)
    citCountLbl:SetFont(STANDARD_TEXT_FONT, 9, "")
    citCountLbl:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 1)
    pCit._countLbl = citCountLbl

    local citScroll = CreateFrame("ScrollFrame", nil, pCit, "UIPanelScrollFrameTemplate")
    citScroll:SetPoint("TOPLEFT", 0, -34)
    citScroll:SetPoint("BOTTOMRIGHT", -24, 0)
    if citScroll.SetClipsChildren then citScroll:SetClipsChildren(true) end
    local citContent = CreateFrame("Frame", nil, citScroll)
    citContent:SetSize(732, 1)
    citScroll:SetScrollChild(citContent)
    pCit._content = citContent
    pCit._rows = {}

    local citEmpty = pCit:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    citEmpty:SetPoint("CENTER", citScroll, "CENTER", 0, 0)
    citEmpty:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 1)
    citEmpty:SetText("No matching citizens in your Field Registry yet.")
    pCit._empty = citEmpty

    -- =====================================================================
    -- TAB 4: ZONES (Where Azeroth Lives)
    -- =====================================================================
    local pZones = CreateFrame("Frame", nil, f)
    pZones:SetPoint("TOPLEFT", 10, -70)
    pZones:SetPoint("BOTTOMRIGHT", -10, 10)
    f._pZones = pZones

    local zHdr = pZones:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    zHdr:SetPoint("TOPLEFT", 4, -2)
    zHdr:SetFont(STANDARD_TEXT_FONT, 9, "OUTLINE")
    zHdr:SetTextColor(COLORS.gold[1], COLORS.gold[2], COLORS.gold[3], 1)
    zHdr:SetText("ZONE DEMOGRAPHICS (UNIQUE CITIZENS, FACTION SPLIT & AVG LEVEL)")

    local zScroll = CreateFrame("ScrollFrame", nil, pZones, "UIPanelScrollFrameTemplate")
    zScroll:SetPoint("TOPLEFT", 0, -20)
    zScroll:SetPoint("BOTTOMRIGHT", -24, 0)
    if zScroll.SetClipsChildren then zScroll:SetClipsChildren(true) end
    local zContent = CreateFrame("Frame", nil, zScroll)
    zContent:SetSize(732, 1)
    zScroll:SetScrollChild(zContent)
    pZones._content = zContent
    pZones._rows = {}

    local zEmpty = pZones:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    zEmpty:SetPoint("CENTER", zScroll, "CENTER", 0, 0)
    zEmpty:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 1)
    zEmpty:SetText("Cross paths with players across Azeroth to map zone demographics.")
    pZones._empty = zEmpty

    f:Hide()
    mainFrame = f
    return f
end

-- =========================================================================
-- 4. TAB REFRESHERS
-- =========================================================================
local function refreshDemoTab(p)
    local curZone = Core.GetCurrentZone()
    local zFilter = (zoneScope == "HERE") and curZone or "ALL"
    p._btnAllZ:SetActive(zoneScope == "ALL")
    p._btnHereZ:SetActive(zoneScope == "HERE")
    p._recentBtn:SetActive(showRecentComparison)
    p._zoneRecentBtn:SetActive(showZoneRecent)
    p._btnHereZ._label:SetText("THIS ZONE")

    local dm = Core.ComputeDemographics(factionFilter, zFilter)
    if showRecentComparison then
        local comparison = Core.CompareRecentCitizens(factionFilter, zFilter)
        local recent, earlier = comparison.recent, comparison.earlier
        local panel = p._comparison
        panel._samples:SetText(string.format(
            "Filtered records: recent %d (%d with known race and class); earlier %d (%d known)%s",
            recent.total, recent.classified, earlier.total, earlier.classified,
            earlier.classified > 0 and earlier.classified < 30 and " - small earlier sample" or ""))
        for i, line in ipairs(panel._highlights) do
            local h = comparison.highlights[i]
            if h then
                line:SetText(string.format("%s: %.1f%% recent vs %.1f%% earlier (%+.1f percentage points)",
                    h.label, h.recentPct, h.earlierPct, h.points))
            elseif i == 1 and (recent.classified == 0 or earlier.classified == 0) then
                line:SetText("Comparison unavailable: both groups need records with known race and class.")
            else
                line:SetText("")
            end
        end
        local notice = string.format("%d records excluded globally: missing/invalid timestamp or key.", comparison.unordered)
        if comparison.cutoffTied then notice = notice .. " Cutoff timestamp tied; stored keys break the tie." end
        panel._notice:SetText(notice)
        panel._caveat:SetText("Percentages use known race/class records; sightings are not a representative realm sample.")
    end
    if showZoneRecent then
        local zone = Core.GetKnownCurrentZone()
        local panel = p._zoneRecent
        local stats = Core.GetRecentZonePopulation(zone, time())
        panel._title:SetText("CURRENT ZONE - RECORDED IN THE LAST 24 HOURS: " .. (zone or "UNKNOWN"))
        if stats then
            panel._count:SetText(string.format("%d distinct stored characters recorded in this zone (24h).", stats.total))
            panel._split:SetText(string.format("Alliance: %d    Horde: %d    Unknown faction: %d", stats.alliance, stats.horde, stats.unknown))
            panel._missing:SetText(string.format("%d records have zone history but no usable zone time; older history may be incomplete.", stats.missingTime))
        else
            panel._count:SetText("Current zone or clock unavailable; no 24-hour count is available.")
            panel._split:SetText("")
            panel._missing:SetText("Older zone history may be incomplete.")
        end
    end
    local scopeText = (zoneScope == "HERE") and ("Zone: " .. curZone) or "Scope: All Observed Zones"
    p._scopeLbl:SetText(string.format("%s  ·  %d total encounters  ·  %d%% guilded",
        scopeText, dm.totalEncounters, dm.total > 0 and math.floor((dm.guilded * 100) / dm.total + 0.5) or 0))

    local k = p._kpis
    k[1]._val:SetText(tostring(dm.total))
    k[1]._sub:SetText(string.format("|cff429ef5%d Ally|r · |cfff05757%d Horde|r", dm.alliance, dm.horde))

    if dm.levelKnown > 0 then
        k[2]._val:SetText(string.format("L%.1f", dm.avgLevel))
        k[2]._sub:SetText(string.format("Median L%.0f · Max L%d", dm.medianLevel, dm.maxLevel))
    else
        k[2]._val:SetText("--")
        k[2]._sub:SetText("Awaiting sightings")
    end

    if dm.topClass then
        k[3]._val:SetTextColor(dm.topClass.r, dm.topClass.g, dm.topClass.b, 1)
        k[3]._val:SetText(dm.topClass.label)
        k[3]._sub:SetText(string.format("%d seen (%.1f%%) · Avg L%.1f", dm.topClass.count, dm.topClass.pct, dm.topClass.avgLvl))
    else
        k[3]._val:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 1)
        k[3]._val:SetText("--")
        k[3]._sub:SetText("No sightings yet")
    end

    if dm.topRace then
        k[4]._val:SetTextColor(dm.topRace.r, dm.topRace.g, dm.topRace.b, 1)
        k[4]._val:SetText(dm.topRace.label)
        k[4]._sub:SetText(string.format("%d seen (%.1f%%) · %dM/%dF", dm.topRace.count, dm.topRace.pct, dm.male, dm.female))
    else
        k[4]._val:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 1)
        k[4]._val:SetText("--")
        k[4]._sub:SetText("No sightings yet")
    end

    -- Class Horizontal Bar Chart
    local maxC = 1
    for _, c in ipairs(dm.classes) do if c.count > maxC then maxC = c.count end end
    for i = 1, 9 do
        local row = p._classBars[i]
        local d = dm.classes[i]
        if d then
            row._barData = d
            row._lbl:SetTextColor(d.r, d.g, d.b, 1)
            row._lbl:SetText(d.label)
            local tw = math.max(10, (row._track:GetWidth() or 200) - 2)
            local fw = d.count > 0 and math.max(3, math.floor(tw * (d.count / maxC))) or 1
            row._fill:SetWidth(fw)
            row._fill:SetVertexColor(d.r, d.g, d.b, d.count > 0 and 0.85 or 0.12)
            row._val:SetText(string.format("%d  |cff94a3b8(%.0f%%)|r", d.count, d.pct))
            row:Show()
        else
            row:Hide()
        end
    end

    -- Race Horizontal Bar Chart
    local maxR = 1
    for _, r in ipairs(dm.races) do if r.count > maxR then maxR = r.count end end
    for i = 1, 8 do
        local row = p._raceBars[i]
        local d = dm.races[i]
        if d then
            row._barData = d
            row._lbl:SetTextColor(d.r, d.g, d.b, 1)
            row._lbl:SetText(d.label)
            local tw = math.max(10, (row._track:GetWidth() or 200) - 2)
            local fw = d.count > 0 and math.max(3, math.floor(tw * (d.count / maxR))) or 1
            row._fill:SetWidth(fw)
            row._fill:SetVertexColor(d.r, d.g, d.b, d.count > 0 and 0.85 or 0.12)
            row._val:SetText(string.format("%d  |cff94a3b8(%.0f%%)|r", d.count, d.pct))
            row:Show()
        else
            row:Hide()
        end
    end

    -- Level Bell-Curve Vertical Histogram
    local maxB = 1
    for _, b in ipairs(dm.brackets) do if b.count > maxB then maxB = b.count end end
    for i, col in ipairs(p._histCols) do
        local b = dm.brackets[i]
        if b then
            b.pct = dm.levelKnown > 0 and (b.count * 100 / dm.levelKnown) or 0
            col._brkData = b
            local h = b.count > 0 and math.max(4, math.floor(66 * (b.count / maxB))) or 1
            col._bar:SetHeight(h)
            if b.count > 0 then
                local isPeak = (b.count == maxB)
                local bc = isPeak and COLORS.gold or COLORS.indigo
                col._bar:SetVertexColor(bc[1], bc[2], bc[3], 0.90)
                col._cnt:SetText(tostring(b.count))
            else
                col._bar:SetVertexColor(COLORS.border[1], COLORS.border[2], COLORS.border[3], 0.25)
                col._cnt:SetText("")
            end
        end
    end
end

local function refreshGuildsTab(p)
    local list = Core.GetGuildLeaderboard(factionFilter)
    for _, r in ipairs(p._rows) do r:Hide() end
    p._empty:SetShown(#list == 0)
    p._hdr:SetText(string.format("ACTIVE GUILD CHARTERS OBSERVED (%d GUILDS · HOVER FOR ROSTER)", #list))

    local rowH = 30
    local maxShow = math.min(#list, 120)
    for i = 1, maxShow do
        local g = list[i]
        local r = p._rows[i]
        if not r then
            r = CreateFrame("Frame", nil, p._content, "BackdropTemplate")
            r:SetSize(732, rowH)
            r:EnableMouse(true)
            r:SetScript("OnEnter", onGuildRowEnter)
            r:SetScript("OnLeave", hideTooltip)

            r._name = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            r._name:SetPoint("LEFT", 8, 0)
            r._name:SetWidth(230)
            r._name:SetJustifyH("LEFT")
            r._name:SetWordWrap(false)
            r._name:SetFont(STANDARD_TEXT_FONT, 10, "OUTLINE")

            r._stats = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            r._stats:SetPoint("LEFT", 244, 0)
            r._stats:SetWidth(210)
            r._stats:SetJustifyH("LEFT")
            r._stats:SetWordWrap(false)
            r._stats:SetFont(STANDARD_TEXT_FONT, 9, "")

            r._zones = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            r._zones:SetPoint("LEFT", 460, 0)
            r._zones:SetPoint("RIGHT", -8, 0)
            r._zones:SetJustifyH("RIGHT")
            r._zones:SetWordWrap(false)
            r._zones:SetFont(STANDARD_TEXT_FONT, 9, "")
            r._zones:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 1)

            p._rows[i] = r
        end
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", 0, -(i - 1) * (rowH + 3))
        local fc = (g.faction == "Horde") and COLORS.horde or COLORS.ally
        styleBox(r, COLORS.panel, i <= 3 and COLORS.gold or COLORS.border)
        r._name:SetTextColor(fc[1], fc[2], fc[3], 1)
        r._name:SetText(string.format("#%d  <%s>", i, g.guild))

        local tc = g.topClass and CE.CLASS_META[g.topClass]
        local tcStr = tc and (tc.hex .. tc.short .. "|r") or "--"
        local avgStr = g.lvlN > 0 and string.format("Avg L%.0f", g.avgLvl) or "L?"
        r._stats:SetText(string.format("|cfff0c23d%d members|r · %dx seen · %s · Top: %s", g.members, g.sightings, avgStr, tcStr))
        r._zones:SetText((g.topZones and #g.topZones > 0) and table.concat(g.topZones, " · ") or "--")
        r._guildData = g
        r:Show()
    end
    p._content:SetHeight(math.max(1, maxShow * (rowH + 3)))
end

local function refreshCitizensTab(p)
    for id, btn in pairs(p._sortBtns) do
        btn:SetActive(id == citizenSort)
    end
    local list, totalMatched = Core.GetCitizensList(factionFilter, citizenSearch, citizenSort, 150)
    totalMatched = totalMatched or #list
    if totalMatched > #list then
        p._countLbl:SetText(string.format("Top %d of %d", #list, totalMatched))
    else
        p._countLbl:SetText(string.format("%d shown", #list))
    end
    for _, r in ipairs(p._rows) do r:Hide() end
    p._empty:SetShown(#list == 0)

    local rowH = 28
    local maxShow = math.min(#list, 150)
    for i = 1, maxShow do
        local entry = list[i]
        local rec = entry.rec
        local r = p._rows[i]
        if not r then
            r = CreateFrame("Frame", nil, p._content, "BackdropTemplate")
            r:SetSize(732, rowH)
            r:EnableMouse(true)
            r:SetScript("OnEnter", onCitizenRowEnter)
            r:SetScript("OnLeave", hideTooltip)

            r._name = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            r._name:SetPoint("LEFT", 8, 0)
            r._name:SetWidth(200)
            r._name:SetJustifyH("LEFT")
            r._name:SetWordWrap(false)
            r._name:SetFont(STANDARD_TEXT_FONT, 10, "OUTLINE")

            r._id = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            r._id:SetPoint("LEFT", 214, 0)
            r._id:SetWidth(190)
            r._id:SetJustifyH("LEFT")
            r._id:SetWordWrap(false)
            r._id:SetFont(STANDARD_TEXT_FONT, 9, "")

            r._guild = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            r._guild:SetPoint("LEFT", 410, 0)
            r._guild:SetWidth(160)
            r._guild:SetJustifyH("LEFT")
            r._guild:SetWordWrap(false)
            r._guild:SetFont(STANDARD_TEXT_FONT, 9, "")
            r._guild:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 1)

            r._meta = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            r._meta:SetPoint("RIGHT", -8, 0)
            r._meta:SetWidth(150)
            r._meta:SetJustifyH("RIGHT")
            r._meta:SetWordWrap(false)
            r._meta:SetFont(STANDARD_TEXT_FONT, 9, "")

            p._rows[i] = r
        end
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", 0, -(i - 1) * (rowH + 3))
        local cm = CE.CLASS_META[rec.classFile]
        local bc = (entry.growth > 0) and COLORS.emerald or (((rec.seenCount or 1) >= 3) and COLORS.gold or COLORS.border)
        styleBox(r, COLORS.panel, bc)

        r._name:SetTextColor(cm and cm.r or 0.9, cm and cm.g or 0.9, cm and cm.b or 0.9, 1)
        r._name:SetText(rec.name or "?")

        local lvlTxt = (entry.growth > 0)
            and string.format("|cff34d399L%d->L%d|r", rec.firstLevel or 0, rec.level or 0)
            or ((rec.level and rec.level > 0) and ("|cffffffffL" .. rec.level .. "|r") or "|cff64748bL?|r")
        local facDot = (rec.faction == "Horde") and "|cfff05757H|r" or "|cff429ef5A|r"
        r._id:SetText(string.format("[%s] %s · %s %s", facDot, lvlTxt, rec.raceLoc or "?", cm and cm.label or "?"))
        r._guild:SetText((rec.guild and rec.guild ~= "") and ("<" .. rec.guild .. ">") or "")
        r._meta:SetText(string.format("|cfff0c23d%dx|r · |cff94a3b8%s|r", rec.seenCount or 1, rec.lastZone or "?"))
        r._citData = rec
        r:Show()
    end
    p._content:SetHeight(math.max(1, maxShow * (rowH + 3)))
end

local function refreshZonesTab(p)
    local list = Core.GetZoneBreakdown(factionFilter)
    for _, r in ipairs(p._rows) do r:Hide() end
    p._empty:SetShown(#list == 0)

    local rowH = 34
    for i, z in ipairs(list) do
        local r = p._rows[i]
        if not r then
            r = CreateFrame("Frame", nil, p._content, "BackdropTemplate")
            r:SetSize(732, rowH)

            r._name = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            r._name:SetPoint("TOPLEFT", 8, -4)
            r._name:SetWidth(220)
            r._name:SetJustifyH("LEFT")
            r._name:SetWordWrap(false)
            r._name:SetFont(STANDARD_TEXT_FONT, 10, "OUTLINE")
            r._name:SetTextColor(COLORS.text[1], COLORS.text[2], COLORS.text[3], 1)

            r._sub = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            r._sub:SetPoint("BOTTOMLEFT", 8, 4)
            r._sub:SetWidth(420)
            r._sub:SetJustifyH("LEFT")
            r._sub:SetWordWrap(false)
            r._sub:SetFont(STANDARD_TEXT_FONT, 9, "")
            r._sub:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 1)

            local barBox = CreateFrame("Frame", nil, r, "BackdropTemplate")
            barBox:SetSize(160, 10)
            barBox:SetPoint("TOPRIGHT", -10, -7)
            styleBox(barBox, COLORS.bg, COLORS.border)
            local aTex = barBox:CreateTexture(nil, "ARTWORK")
            aTex:SetPoint("TOPLEFT", 1, -1)
            aTex:SetPoint("BOTTOMLEFT", 1, 1)
            aTex:SetTexture("Interface\\Buttons\\WHITE8X8")
            aTex:SetVertexColor(COLORS.ally[1], COLORS.ally[2], COLORS.ally[3], 0.9)
            local hTex = barBox:CreateTexture(nil, "ARTWORK")
            hTex:SetPoint("TOPLEFT", aTex, "TOPRIGHT", 0, 0)
            hTex:SetPoint("BOTTOMRIGHT", -1, 1)
            hTex:SetTexture("Interface\\Buttons\\WHITE8X8")
            hTex:SetVertexColor(COLORS.horde[1], COLORS.horde[2], COLORS.horde[3], 0.9)
            r._allyTex = aTex
            r._barW = 158

            r._facLbl = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            r._facLbl:SetPoint("BOTTOMRIGHT", -10, 4)
            r._facLbl:SetFont(STANDARD_TEXT_FONT, 8, "")

            p._rows[i] = r
        end
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", 0, -(i - 1) * (rowH + 3))
        styleBox(r, COLORS.panel, COLORS.border)
        r._name:SetText(string.format("%s  |cfff0c23d(%d citizens)|r", z.zone, z.citizens))

        local tc = z.topClass and CE.CLASS_META[z.topClass]
        local tcStr = tc and (tc.hex .. tc.label .. "|r") or "--"
        local gStr = z.topGuild and (" · Top Guild: <" .. z.topGuild .. ">") or ""
        local avgStr = z.lvlN > 0 and string.format("Avg L%.1f", z.avgLvl) or "L?"
        r._sub:SetText(string.format("%s · %dx sightings · Top Class: %s%s", avgStr, z.sightings, tcStr, gStr))

        local totFac = math.max(1, z.alliance + z.horde)
        local aw = math.max(1, math.floor(r._barW * (z.alliance / totFac)))
        if z.alliance == 0 then aw = 0 end
        r._allyTex:SetWidth(math.max(0.01, aw))
        r._facLbl:SetText(string.format("|cff429ef5%d Ally|r · |cfff05757%d Horde|r", z.alliance, z.horde))
        r:Show()
    end
    p._content:SetHeight(math.max(1, #list * (rowH + 3)))
end

function UI.Refresh()
    if not mainFrame or not mainFrame:IsShown() or not CE.db then return end
    local f = mainFrame
    local comparisonShown = activeTab == "DEMO" and showRecentComparison
    local zoneShown = activeTab == "DEMO" and showZoneRecent
    local expanded = comparisonShown or zoneShown
    f:SetHeight(expanded and 656 or 520)
    f._pDemo:ClearAllPoints()
    f._pDemo:SetPoint("TOPLEFT", 10, -70)
    f._pDemo:SetPoint("BOTTOMRIGHT", -10, expanded and 146 or 10)
    f._pDemo._comparison:SetShown(comparisonShown)
    f._pDemo._zoneRecent:SetShown(zoneShown)
    if zoneShown and not zoneRecentTicker and C_Timer and C_Timer.NewTicker then
        zoneRecentTicker = C_Timer.NewTicker(60, function() UI.Refresh() end)
    elseif not zoneShown and zoneRecentTicker then
        zoneRecentTicker:Cancel()
        zoneRecentTicker = nil
    end
    for id, btn in pairs(f._tabs) do
        btn:SetActive(id == activeTab)
    end
    for id, btn in pairs(f._facBtns) do
        btn:SetActive(id == factionFilter)
    end
    local tipsOn = CE.settings and CE.settings.showTooltips ~= false
    f._tipsBtn:SetActive(tipsOn)
    f._tipsBtn._label:SetText(tipsOn and "TIPS: ON" or "TIPS: OFF")

    f._pDemo:SetShown(activeTab == "DEMO")
    f._pGuilds:SetShown(activeTab == "GUILDS")
    f._pCit:SetShown(activeTab == "CITIZENS")
    f._pZones:SetShown(activeTab == "ZONES")

    if activeTab == "DEMO" then
        refreshDemoTab(f._pDemo)
    elseif activeTab == "GUILDS" then
        refreshGuildsTab(f._pGuilds)
    elseif activeTab == "CITIZENS" then
        refreshCitizensTab(f._pCit)
    elseif activeTab == "ZONES" then
        refreshZonesTab(f._pZones)
    end
end

function UI.Toggle()
    local f = buildMainFrame()
    if f:IsShown() then
        f:Hide()
    else
        f:Show()
        UI.Refresh()
    end
end

function UI.OpenTab(tabId)
    if tabId then activeTab = tabId end
    local f = buildMainFrame()
    f:Show()
    UI.Refresh()
end

-- =========================================================================
-- 5. BREAKER PANEL (Modular ON/OFF switch for every module, 440x390)
-- =========================================================================
local SW_ON_TRACK   = { 0.10, 0.56, 0.34, 0.95 }
local SW_ON_BORDER  = { 0.20, 0.85, 0.52, 1.00 }
local SW_OFF_TRACK  = { 0.16, 0.18, 0.22, 0.95 }
local SW_OFF_BORDER = { 0.35, 0.38, 0.44, 0.90 }
local SW_ON_THUMB   = { 0.93, 1.00, 0.95, 1.00 }
local SW_OFF_THUMB  = { 0.48, 0.52, 0.58, 1.00 }
local BP_HEADER_BG  = { 0.070, 0.082, 0.165, 0.98 } -- imperial indigo
local BP_ROW_W, BP_ROW_H, BP_ROW_GAP = 398, 32, 4

local breakerPanel = nil

local function applySwitchVisual(sw, on)
    sw._txt:ClearAllPoints()
    sw._thumb:ClearAllPoints()
    if on then
        styleBox(sw, SW_ON_TRACK, SW_ON_BORDER)
        sw._txt:SetPoint("LEFT", 7, 0)
        sw._txt:SetText("ON")
        sw._txt:SetTextColor(1, 1, 1, 1)
        sw._thumb:SetPoint("RIGHT", -3, 0)
        sw._thumb:SetVertexColor(SW_ON_THUMB[1], SW_ON_THUMB[2], SW_ON_THUMB[3], SW_ON_THUMB[4])
    else
        styleBox(sw, SW_OFF_TRACK, SW_OFF_BORDER)
        sw._txt:SetPoint("RIGHT", -7, 0)
        sw._txt:SetText("OFF")
        sw._txt:SetTextColor(0.62, 0.66, 0.72, 1)
        sw._thumb:SetPoint("LEFT", 3, 0)
        sw._thumb:SetVertexColor(SW_OFF_THUMB[1], SW_OFF_THUMB[2], SW_OFF_THUMB[3], SW_OFF_THUMB[4])
    end
end

local function showBreakerTooltip(row)
    local b = row and row._def
    if not b then return end
    local on = Core.IsBreakerOn(b.key)
    GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
    GameTooltip:AddDoubleLine(b.name, on and "[ON]" or "[OFF]",
        COLORS.gold[1], COLORS.gold[2], COLORS.gold[3],
        on and SW_ON_BORDER[1] or 0.62, on and SW_ON_BORDER[2] or 0.66, on and SW_ON_BORDER[3] or 0.72)
    GameTooltip:AddLine(b.desc, 0.85, 0.90, 0.95, true)
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine("When OFF: " .. b.off, 0.62, 0.68, 0.76, true)
    GameTooltip:AddLine(" ")
    GameTooltip:AddDoubleLine("Slash command:", b.cmd .. " [on/off]",
        COLORS.muted[1], COLORS.muted[2], COLORS.muted[3],
        COLORS.indigo[1], COLORS.indigo[2], COLORS.indigo[3])
    GameTooltip:AddLine("Click anywhere on this row to flip it.", COLORS.muted[1], COLORS.muted[2], COLORS.muted[3])
    GameTooltip:Show()
end

-- Shared by the row AND its switch (switch carries ._row); hoisted, zero per-refresh closures
local function onBreakerRowEnter(self)
    local row = self._row or self
    row:SetBackdropBorderColor(COLORS.gold[1], COLORS.gold[2], COLORS.gold[3], 0.95)
    showBreakerTooltip(row)
end

local function onBreakerRowLeave(self)
    local row = self._row or self
    row:SetBackdropBorderColor(COLORS.border[1], COLORS.border[2], COLORS.border[3], COLORS.border[4])
    GameTooltip:Hide()
end

local function onBreakerRowClick(self)
    local row = self._row or self
    local b = row._def
    if not b then return end
    local on = Core.ToggleBreaker(b.key) -- persists + enforces in-game + fires BREAKERS_CHANGED (live visuals)
    if PlaySound and SOUNDKIT then
        pcall(PlaySound, on and SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON or SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_OFF)
    end
    if GameTooltip:IsOwned(row) then showBreakerTooltip(row) end
end

local function onBreakerAllOnClick()
    Core.SetAllBreakers(true)
end

local function onBreakerDefaultsClick()
    Core.ResetBreakersToDefaults()
    print("|cffeab308[Census & Excise]|r Breaker Panel reset to factory defaults.")
end

local function onBreakerMinimalClick()
    Core.SetBreakers(CE.BREAKER_MINIMAL)
end

local function onBreakerResetPosClick()
    Core.ResetPositions()
end

local function onBreakerCloseClick()
    if breakerPanel then breakerPanel:Hide() end
end

local function buildBreakerPanel()
    if breakerPanel then return breakerPanel end
    local p = CreateFrame("Frame", "CensusAndExciseBreakerPanel", UIParent, "BackdropTemplate")
    p:SetSize(460, 448)
    p:SetPoint("CENTER", UIParent, "CENTER", 0, 30)
    p:SetFrameStrata("DIALOG")
    p:SetToplevel(true)
    p:SetClampedToScreen(true)
    p:EnableMouse(true)
    p:SetMovable(true)
    p:RegisterForDrag("LeftButton")
    p:SetScript("OnDragStart", p.StartMoving)
    p:SetScript("OnDragStop", p.StopMovingOrSizing)
    p:SetScript("OnHide", hideTooltip)
    styleBox(p, COLORS.bg, COLORS.gold)
    tinsert(UISpecialFrames, "CensusAndExciseBreakerPanel")

    -- Header
    local hdr = CreateFrame("Frame", nil, p, "BackdropTemplate")
    hdr:SetHeight(46)
    hdr:SetPoint("TOPLEFT", 1, -1)
    hdr:SetPoint("TOPRIGHT", -1, -1)
    styleBox(hdr, BP_HEADER_BG, COLORS.border)

    local title = hdr:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    title:SetPoint("TOPLEFT", 12, -10)
    title:SetFont(STANDARD_TEXT_FONT, 11, "OUTLINE")
    title:SetTextColor(COLORS.gold[1], COLORS.gold[2], COLORS.gold[3], 1)
    title:SetText("CENSUS & EXCISE |cff7a8ffa// BREAKER PANEL|r")

    local sub = hdr:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    sub:SetPoint("TOPLEFT", 12, -29)
    sub:SetFont(STANDARD_TEXT_FONT, 9, "")
    sub:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 1)
    sub:SetText("Green = ON  ·  Grey = OFF  ·  Hover any row for full description")

    local closeBtn = makeButton(hdr, "×", 22, 20, onBreakerCloseClick)
    closeBtn:SetPoint("TOPRIGHT", -7, -6)

    local minBtn = makeButton(hdr, "MINIMAL", 56, 20, onBreakerMinimalClick)
    minBtn:SetPoint("RIGHT", closeBtn, "LEFT", -4, 0)
    minBtn._tipTitle = "MINIMAL"
    minBtn._tipBody = "Silent passive world cataloging only: turns OFF unit tooltip footnotes, login banner, and the Battleground Clipboard. Keeps world scanning, level growth, guild charters and the minimap icon ON."
    minBtn:SetScript("OnEnter", onTipBtnEnter)
    minBtn:SetScript("OnLeave", onTipBtnLeave)

    local defBtn = makeButton(hdr, "DEFAULTS", 60, 20, onBreakerDefaultsClick)
    defBtn:SetPoint("RIGHT", minBtn, "LEFT", -4, 0)
    defBtn._tipTitle = "DEFAULTS"
    defBtn._tipBody = "Resets every breaker to its factory default (all standard features ON; Shift-Only Tooltips and Login Chat Banner OFF)."
    defBtn:SetScript("OnEnter", onTipBtnEnter)
    defBtn:SetScript("OnLeave", onTipBtnLeave)

    local allBtn = makeButton(hdr, "ALL ON", 48, 20, onBreakerAllOnClick)
    allBtn:SetPoint("RIGHT", defBtn, "LEFT", -4, 0)
    allBtn._tipTitle = "ALL ON"
    allBtn._tipBody = "Flips all features ON (keeps Shift-Only Tooltips OFF so footnotes remain visible without holding Shift)."
    allBtn:SetScript("OnEnter", onTipBtnEnter)
    allBtn:SetScript("OnLeave", onTipBtnLeave)

    -- Scrollable body
    local scroll = CreateFrame("ScrollFrame", nil, p, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 10, -56)
    scroll:SetPoint("BOTTOMRIGHT", -30, 30)
    if scroll.SetClipsChildren then scroll:SetClipsChildren(true) end
    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(BP_ROW_W, 1)
    scroll:SetScrollChild(content)

    p._rows = {}
    local y = 0
    for gi, grp in ipairs(CE.BREAKER_GROUPS) do
        if gi > 1 then y = y + 8 end
        local sh = content:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        sh:SetPoint("TOPLEFT", 2, -y - 4)
        sh:SetFont(STANDARD_TEXT_FONT, 9, "OUTLINE")
        sh:SetTextColor(COLORS.indigo[1], COLORS.indigo[2], COLORS.indigo[3], 1)
        sh:SetText(grp.label)
        local line = content:CreateTexture(nil, "ARTWORK")
        line:SetTexture("Interface\\Buttons\\WHITE8X8")
        line:SetVertexColor(COLORS.border[1], COLORS.border[2], COLORS.border[3], 1)
        line:SetHeight(1)
        line:SetPoint("LEFT", sh, "RIGHT", 8, 0)
        line:SetWidth(math.max(10, BP_ROW_W - (sh:GetStringWidth() or 120) - 14))
        y = y + 22

        for _, b in ipairs(CE.BREAKERS) do
            if b.group == grp.id then
                local row = CreateFrame("Button", nil, content, "BackdropTemplate")
                row:SetSize(BP_ROW_W, BP_ROW_H)
                row:SetPoint("TOPLEFT", 0, -y)
                styleBox(row, COLORS.panel, COLORS.border)
                row:RegisterForClicks("LeftButtonUp")
                row._def = b

                local accent = row:CreateTexture(nil, "ARTWORK")
                accent:SetTexture("Interface\\Buttons\\WHITE8X8")
                accent:SetPoint("TOPLEFT", 1, -1)
                accent:SetPoint("BOTTOMLEFT", 1, 1)
                accent:SetWidth(3)
                row._accent = accent

                local name = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                name:SetPoint("LEFT", 12, 0)
                name:SetJustifyH("LEFT")
                name:SetWordWrap(false)
                name:SetFont(STANDARD_TEXT_FONT, 10, "OUTLINE")
                name:SetText(b.name)
                row._name = name

                local sw = CreateFrame("Button", nil, row, "BackdropTemplate")
                sw:SetSize(54, 20)
                sw:SetPoint("RIGHT", -8, 0)
                sw:RegisterForClicks("LeftButtonUp")
                sw._row = row
                local thumbEdge = sw:CreateTexture(nil, "ARTWORK")
                thumbEdge:SetTexture("Interface\\Buttons\\WHITE8X8")
                thumbEdge:SetVertexColor(0.03, 0.04, 0.06, 0.85)
                thumbEdge:SetSize(16, 16)
                local thumb = sw:CreateTexture(nil, "OVERLAY")
                thumb:SetTexture("Interface\\Buttons\\WHITE8X8")
                thumb:SetSize(14, 14)
                thumbEdge:SetPoint("CENTER", thumb, "CENTER", 0, 0)
                sw._thumb = thumb
                local txt = sw:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                txt:SetFont(STANDARD_TEXT_FONT, 9, "OUTLINE")
                sw._txt = txt
                sw:SetScript("OnClick", onBreakerRowClick)
                sw:SetScript("OnEnter", onBreakerRowEnter)
                sw:SetScript("OnLeave", onBreakerRowLeave)
                row._sw = sw

                local cmd = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                cmd:SetPoint("RIGHT", sw, "LEFT", -10, 0)
                cmd:SetJustifyH("RIGHT")
                cmd:SetFont(STANDARD_TEXT_FONT, 8, "")
                cmd:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 0.75)
                cmd:SetText(b.cmd)

                row:SetScript("OnClick", onBreakerRowClick)
                row:SetScript("OnEnter", onBreakerRowEnter)
                row:SetScript("OnLeave", onBreakerRowLeave)

                table.insert(p._rows, row)
                y = y + BP_ROW_H + BP_ROW_GAP
            end
        end
    end
    content:SetHeight(math.max(1, y))

    local resetPosBtn = makeButton(p, "RESET POS", 68, 18, onBreakerResetPosClick)
    resetPosBtn:SetPoint("BOTTOMRIGHT", -10, 7)
    resetPosBtn._tipTitle = "Reset Positions"
    resetPosBtn._tipBody = "Resets the Imperial Registry window and CEN minimap button back to their default positions (/census reset)."
    resetPosBtn:SetScript("OnEnter", onTipBtnEnter)
    resetPosBtn:SetScript("OnLeave", onTipBtnLeave)

    local foot = p:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    foot:SetPoint("BOTTOMLEFT", 12, 11)
    foot:SetPoint("RIGHT", resetPosBtn, "LEFT", -8, 0)
    foot:SetJustifyH("LEFT")
    foot:SetWordWrap(false)
    foot:SetFont(STANDARD_TEXT_FONT, 9, "")
    foot:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 1)
    p._foot = foot

    p:Hide()
    breakerPanel = p
    return p
end

function UI.RefreshBreakers()
    local p = breakerPanel
    if not p or not p:IsShown() then return end
    local nOn = 0
    for _, row in ipairs(p._rows) do
        local on = Core.IsBreakerOn(row._def.key)
        if on then nOn = nOn + 1 end
        applySwitchVisual(row._sw, on)
        if on then
            row._name:SetTextColor(COLORS.text[1], COLORS.text[2], COLORS.text[3], 1)
            row._accent:SetVertexColor(SW_ON_BORDER[1], SW_ON_BORDER[2], SW_ON_BORDER[3], 0.90)
        else
            row._name:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 1)
            row._accent:SetVertexColor(SW_OFF_BORDER[1], SW_OFF_BORDER[2], SW_OFF_BORDER[3], 0.50)
        end
    end
    p._foot:SetText(string.format("|cff34d399%d|r of %d breakers ON  ·  saved instantly, persists across /reload", nOn, #p._rows))
end

function UI.OpenBreakers()
    if not CE.settings then return end
    local p = buildBreakerPanel()
    p:Show()
    p:Raise()
    UI.RefreshBreakers()
end

function UI.ToggleBreakers()
    local p = buildBreakerPanel()
    if p:IsShown() then
        p:Hide()
    else
        UI.OpenBreakers()
    end
end

-- =========================================================================
-- NATIVE BLIZZARD OPTIONS -> ADDONS PANEL (Esc -> Options -> AddOns)
-- =========================================================================
local optionsRegistered = false
local function registerBlizzardOptions()
    if optionsRegistered then return end
    optionsRegistered = true
    local panel = CreateFrame("Frame", "CensusAndExciseOptionsPanel")
    panel.name = "Census and Excise"

    local title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText("Census and Excise  |cff64748bv" .. tostring(CE.VERSION) .. "|r")

    local desc = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    desc:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
    desc:SetWidth(540)
    desc:SetJustifyH("LEFT")
    desc:SetText("Passive organic realm demographics observatory for World of Warcraft: Forever. Zero /who spam, zero CLEU, zero external libraries.")

    local openBtn = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    openBtn:SetSize(180, 26)
    openBtn:SetPoint("TOPLEFT", desc, "BOTTOMLEFT", 0, -18)
    openBtn:SetText("Open Imperial Registry")
    openBtn:SetScript("OnClick", function()
        if UI.Toggle then UI.Toggle() end
    end)

    local brkBtn = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    brkBtn:SetSize(170, 26)
    brkBtn:SetPoint("LEFT", openBtn, "RIGHT", 10, 0)
    brkBtn:SetText("Open Breaker Panel")
    brkBtn:SetScript("OnClick", function()
        if UI.OpenBreakers then UI.OpenBreakers() end
    end)

    local rstBtn = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    rstBtn:SetSize(170, 26)
    rstBtn:SetPoint("LEFT", brkBtn, "RIGHT", 10, 0)
    rstBtn:SetText("Reset Window Positions")
    rstBtn:SetScript("OnClick", function()
        if Core.ResetPositions then Core.ResetPositions() end
    end)

    local cmds = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    cmds:SetPoint("TOPLEFT", openBtn, "BOTTOMLEFT", 0, -18)
    cmds:SetWidth(540)
    cmds:SetJustifyH("LEFT")
    cmds:SetText("|cffeab308Slash Commands:|r  /census (window)  ·  /census breakers (settings)  ·  /census stats  ·  /census reset  ·  /census help")

    if Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory then
        local ok, cat = pcall(Settings.RegisterCanvasLayoutCategory, panel, panel.name)
        if ok and cat then pcall(Settings.RegisterAddOnCategory, cat) end
    elseif InterfaceOptions_AddCategory then
        pcall(InterfaceOptions_AddCategory, panel)
    end
end

-- =========================================================================
-- EVENT SUBSCRIPTIONS
-- =========================================================================
CE.Subscribe(function(event)
    if event == "DB_READY" then
        ensureMinimapButton()
        registerBlizzardOptions()
    elseif event == "BREAKERS_CHANGED" then
        ensureMinimapButton()                 -- Minimap Icon breaker: show/hide CEN now
        if mainFrame and mainFrame:IsShown() then
            UI.Refresh()                      -- syncs header TIPS: ON/OFF
        end
        UI.RefreshBreakers()
    elseif event == "MINIMAP_TOGGLE" then
        ensureMinimapButton()
        UI.RefreshBreakers()
    elseif event == "POSITIONS_RESET" then
        ensureMinimapButton()
        if mainFrame then
            mainFrame:ClearAllPoints()
            mainFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 20)
        end
    elseif event == "CITIZENS_UPDATED" or event == "SETTINGS_CHANGED" or event == "ZONE_CHANGED" then
        if mainFrame and mainFrame:IsShown() then
            UI.Refresh()
        end
        if event == "SETTINGS_CHANGED" then UI.RefreshBreakers() end
    end
end)
