-- World map pins, placed through HereBeDragons-Pins (the library Questie, TomTom and the gatherers
-- use). Each book's pin is given to the library once, at its zone point; the library puts it on
-- whatever map is shown: its zone, a parent zone, the continent and the world map, as the show flag
-- below allows. Map addons that take over the world map (OpenMap's stitched map) know the library's
-- pins and place them themselves: the neighbouring zones' books, every zoom level, and in a fight.
-- Missing books by default, found-not-delivered ones as an option.
-- Pin size = the mapPinSize option (percent).
-- Click = waypoint, shift-click = the book's journal page.
local _, ns = ...
local L = ns.L

local TEMPLATE = "LibrarianBookPinTemplate"
local BORDER = {
    missing = { 1, 0.31, 0.31 },
    found = { 1, 0.82, 0 },
    delivered = { 0.25, 1, 0.25 },
}
local FOCUS_TIME = 10

local HBDPins = LibStub and LibStub("HereBeDragons-Pins-2.0", true)
-- Show flags (HereBeDragons-Pins' globals, with their values in case of an older copy):
-- SHOW_PARENT = its zone and the zones around it (cities on their zone); SHOW_WORLD = also the
-- continent and the world map
local SHOW_PARENT = HBD_PINS_WORLDMAP_SHOW_PARENT or 1
local SHOW_WORLD = HBD_PINS_WORLDMAP_SHOW_WORLD or 3

local pool = {}     -- every pin frame made, reused
local used = 0

-- The map layer the pins go on. The library's default (PIN_FRAME_LEVEL_AREA_POI) is under
-- OpenMap's stitched art, so out of a fight the pins sat hidden behind the map (in a fight
-- OpenMap's own view lifts every library icon, so they showed only then). With OpenMap, its
-- icon layer (over all of its art); without it, the library's default.
local OPENMAP_LEVEL = "PIN_FRAME_LEVEL_OPENMAP_ICONS"
local function pinLevel()
    local fl = WorldMapFrame and WorldMapFrame.GetPinFrameLevelsManager and WorldMapFrame:GetPinFrameLevelsManager()
    if not fl or not fl.GetValidFrameLevel then return nil end
    local ok, level = pcall(fl.GetValidFrameLevel, fl, OPENMAP_LEVEL)
    if ok and type(level) == "number" then return OPENMAP_LEVEL end
end
local placedLevel           -- the layer the pins were last handed over with (nil = not yet)

-- ---------------------------------------------------------------------------------------
-- Pin

local PinMixin = {}

function PinMixin:OnLoad()
    self:RegisterForClicks("LeftButtonUp")
    self:SetScript("OnEnter", self.OnMouseEnter)
    self:SetScript("OnLeave", self.OnMouseLeave)
    self:SetScript("OnClick", self.OnClick)
    self:Hide()
end

-- Right-click goes through to the map (zoom out). SetPassThroughButtons is protected in combat
-- for addon frames, so it is set once, out of combat.
function PinMixin:PassRightClick()
    if self.passThroughSet or InCombatLockdown() or not self.SetPassThroughButtons then return end
    pcall(self.SetPassThroughButtons, self, "RightButton")
    self.passThroughSet = true
end

function PinMixin:Setup(book, spot, status, focused)
    self.book, self.spot, self.status = book, spot, status
    -- The book's map point on the icon itself (uiMapID, x and y in percent, as Questie's icons carry
    -- it): OpenMap's view in a fight places an icon from this when it has it, and otherwise from the
    -- library's world yards, which it converts only roughly (books turned up in the wrong zone).
    self.UiMapID, self.x, self.y = spot.map, spot.x, spot.y
    self.Icon:SetTexture(C_Item.GetItemIconByID(book.item) or ns.ICON)
    self.Icon:SetDesaturated(status ~= ns.MISSING)
    local c = BORDER[status]
    self.Border:SetVertexColor(c[1], c[2], c[3])
    self.Glow:SetShown(focused)
    local scale = (ns.db.mapPinSize or 100) / 100
    local size = math.floor((focused and 28 or 22) * scale + 0.5)
    self:SetSize(size, size)
    self.Glow:SetSize(46 * scale, 46 * scale)
    self:PassRightClick()
end

function PinMixin:OnMouseEnter()
    local b, s = self.book, self.spot
    if not b then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:AddLine(ns:BookName(b))
    GameTooltip:AddLine(ns:StatusText(self.status), 1, 1, 1)
    GameTooltip:AddLine(("%s  %.1f, %.1f"):format(ns:ZoneName(s.map), s.x, s.y), 1, 1, 1)
    local where = ns:WhereText(s)
    if where then GameTooltip:AddLine(where, 0.8, 0.8, 0.8) end
    if s.note then GameTooltip:AddLine(ns:DataText(s.note), 0.8, 0.8, 0.8, true) end
    GameTooltip:AddLine(b.trainer and L["Turn in: mage trainer"] or L["Turn in: librarian"], 0.6, 0.6, 0.6)
    GameTooltip:AddLine(L["Click: waypoint   Shift-click: journal"], 0.5, 0.5, 0.5)
    GameTooltip:Show()
end

function PinMixin:OnMouseLeave()
    GameTooltip:Hide()
end

function PinMixin:OnClick(button)
    if button ~= "LeftButton" or not self.book then return end
    if IsShiftKeyDown() then
        ns:OpenBook(self.book, self.spot)
    else
        ns:SetWaypoint(self.book, self.spot)
        ns:Print(L["waypoint set: %s"]:format(ns:BookName(self.book)))
    end
end

-- (the template's OnLoad mixes this in: no global mixin name)
ns.PinMixin = PinMixin

local function nextPin()
    used = used + 1
    local pin = pool[used]
    if not pin then
        pin = CreateFrame("Button", nil, UIParent, TEMPLATE)
        pool[used] = pin
    end
    return pin
end

-- ---------------------------------------------------------------------------------------
-- Which books get a pin

local function focused(book, spot)
    local f = ns.focus
    return f and f.book == book and f.spot == spot and (GetTime() - f.time) < FOCUS_TIME
end

local function shouldPin(book, spot)
    if focused(book, spot) then return true end
    if not ns.db.mapPins then return false end
    local s = ns:Status(book)
    return s == ns.MISSING or (s == ns.FOUND and ns.db.mapPinsFound)
end

-- Every pin handed to the library again (a book's status, an option or the focus changed).
-- "Show on continent maps" off: zone maps only (and the zones around, on a stitched map);
-- a focused book (Show on map) always shows on the continent too.
function ns:RefreshMapPins()
    if not HBDPins or not ns.db then return end
    HBDPins:RemoveAllWorldMapIcons(ns)
    for i = 1, used do
        pool[i].book, pool[i].spot = nil, nil
    end
    used = 0
    local level = pinLevel()
    placedLevel = level or "default"
    for mapID, entries in pairs(ns.byZone) do
        if ns.Zones[mapID] then
            for _, e in ipairs(entries) do
                if shouldPin(e.book, e.spot) then
                    local isFocused = focused(e.book, e.spot)
                    local pin = nextPin()
                    pin:Setup(e.book, e.spot, (ns:Status(e.book)), isFocused)
                    local flag = (ns.db.mapPinsContinent or isFocused) and SHOW_WORLD or SHOW_PARENT
                    HBDPins:AddWorldMapIconMap(ns, pin, e.spot.map, e.spot.x / 100, e.spot.y / 100, flag, level)
                end
            end
        end
    end
end

ns:On("LOADED", function()
    if not HBDPins then return end
    -- (book icons from the item cache, which may not be filled at load: placed once logged in)
    ns:RegisterEvent("PLAYER_LOGIN", ns.RefreshMapPins)
    -- OpenMap may set up its map layers after the pins were first placed: placed again as the map
    -- opens, once the layer they should be on has changed
    if WorldMapFrame then
        WorldMapFrame:HookScript("OnShow", function()
            if placedLevel and placedLevel ~= (pinLevel() or "default") then ns:RefreshMapPins() end
        end)
    end
end)
ns:On("STATUS", ns.RefreshMapPins)
ns:On("SETTING", ns.RefreshMapPins)
ns:On("FOCUS", function(book, spot)
    ns.focus = { book = book, spot = spot, time = GetTime() }
    -- OpenWorldMap can land on the previously viewed zone for a moment; set it again.
    C_Timer.After(0.1, function()
        if WorldMapFrame and WorldMapFrame:IsShown() and WorldMapFrame:GetMapID() ~= spot.map then
            WorldMapFrame:SetMapID(spot.map)
        end
        ns:RefreshMapPins()
    end)
    C_Timer.After(FOCUS_TIME + 0.1, ns.RefreshMapPins)
end)
