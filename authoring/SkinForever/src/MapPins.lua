-- Icons on the world map: one per skinning spot, each wearing the game's own icon of Skinning,
-- ringed in the colour of the leather it gives.
-- Zoomed out to a continent or to the world, the same spots appear as small dots of that colour.
local ADDON, ns = ...

local L, C = ns.L, ns.C

ns.Pins = LibStub and LibStub("HereBeDragons-Pins-2.0", true)

local WORLD_MAP_ID = 947
-- Where the map library may show an icon: on its own zone only, on the continent above it as
-- well, or on the world map too.
local SHOW_CONTINENT = HBD_PINS_WORLDMAP_SHOW_CONTINENT or 2
local SHOW_WORLD = HBD_PINS_WORLDMAP_SHOW_WORLD or 3

-- Only what is on screen owns anything, so a session never holds more than one view's worth.
local active, pool = {}, {} -- the icons of a single zone
local dots, dotPool = {}, {} -- the dots of a continent or of the world map
local RING = "Interface\\AddOns\\" .. ADDON .. "\\assets\\tier-ring.tga"
local DOT = "Interface\\AddOns\\" .. ADDON .. "\\assets\\tier-dot.tga"
local DOT_SIZE = { continent = 12, world = 9 }
local RING_SCALE = 1.45 -- the ring around a zone icon, as a multiple of the marker's size
local TOOLTIP_ROWS = 8

-- ---------------------------------------------------------------------------------------------
-- tooltips and waypoints, shared by the icons and the dots
-- ---------------------------------------------------------------------------------------------
-- Fills the game tooltip with a spot's creatures, best first.
function ns.ShowSpotTooltip(owner, spot, anchor)
	local tooltip = GameTooltip
	local rows = spot.rows or {}
	tooltip:SetOwner(owner, anchor or "ANCHOR_RIGHT")
	tooltip:SetText(ns.ZoneDisplayName(spot.mapID), 1, 0.82, 0.24)

	local summary = {}
	if not ns.skill then
		-- Said once for the place, not for every beast in it.
		summary[#summary + 1] = C.dim .. L.noSkill .. "|r"
	end
	local skins = ns.SpotSkinText(spot)
	if skins then
		summary[#summary + 1] = C.leather .. skins .. "|r"
	elseif spot.best then
		summary[#summary + 1] = C.leather .. ns.LeatherName(spot.best.tier) .. "|r"
	end
	if spot.discovered then
		summary[#summary + 1] = L.discoveredSpot
	end
	summary[#summary + 1] = (#rows == 1 and L.creature or L.creatures):format(#rows)
	summary[#summary + 1] = L.spawns:format(spot.count)
	tooltip:AddLine(table.concat(summary, "   "), 0.82, 0.82, 0.82)

	local shown = math.min(#rows, TOOLTIP_ROWS)
	for index = 1, shown do
		local row = rows[index]
		local creature = row.creature
		local colour = row.status == "ok" and C.white or row.status == "locked" and C.bad or C.dim
		local name = ns.CreatureName(creature)
		if creature.flags % 2 >= 1 then
			name = name .. " " .. C.gold .. "[" .. L.rare .. "]"
		end
		if math.floor(creature.flags / 2) % 2 >= 1 then
			name = name .. " " .. C.gold .. "[" .. L.elite .. "]"
		end
		local detail = C.dim .. L.levelValue:format(ns.LevelText(creature))
		if creature.required then
			detail = detail .. "   " .. ns.SkillName() .. " " .. creature.required .. "|r   " .. C.leather .. ns.SkinText(creature, 2)
			if row.status == "locked" and ns.skill then
				detail = detail .. "|r   " .. C.bad .. L.needSkill:format(creature.required - ns.skill)
			end
		end
		tooltip:AddLine(colour .. name .. "|r   " .. detail .. "|r")
	end
	if #rows > shown then
		tooltip:AddLine(C.dim .. L.moreCreatures:format(#rows - shown) .. "|r")
	end
	tooltip:AddLine(" ")
	tooltip:AddLine(C.dim .. L.spotHint .. "|r")
	tooltip:Show()
end

-- Puts a line about `spot` into the chat box, to be said with Enter. The place is a link of the
-- client's own kind for places, which shows it on the map of whoever clicks it. Where the client
-- does not let an add-on open its chat box, the line is said in chat instead.
function ns.ShareSpot(spot)
	local place = ns.PlaceLink(spot.mapID, spot.x, spot.y,
		L.place:format(ns.ZoneDisplayName(spot.mapID), spot.x * 100 + 0.5, spot.y * 100 + 0.5))
	local skins = ns.SpotSkinText(spot)
	local line = skins and L.share:format(place, skins) or L.sharePlain:format(place)
	local open = C_ChatInfo and C_ChatInfo.OpenChat or ChatFrame_OpenChat
	if not open then
		ns.Print(line)
		return false
	end
	open(line)
	return true
end

-- ---------------------------------------------------------------------------------------------
-- icons and dots
-- ---------------------------------------------------------------------------------------------
local function ApplySize(pin)
	local scale = ns.db.iconScale
	if pin.view ~= "zone" then
		-- Hundreds of full icons over one continent would be a pile; a dot each stays readable.
		local size = math.max(5, math.floor(DOT_SIZE[pin.view] * scale + 0.5))
		pin.dot:SetSize(size, size)
		-- The frame is a little larger than its dot, so that a small dot stays clickable.
		local hit = size + 6
		pin:SetSize(hit, hit)
		return
	end
	local size = ns.IconSize()
	local ring = math.floor(size * RING_SCALE + 0.5)
	-- The frame is as large as the ring, so that the whole icon takes the mouse.
	pin:SetSize(ring, ring)
	pin.icon:SetSize(size, size)
	pin.ring:SetSize(ring, ring)
	pin.ringShadow:SetSize(ring + 2, ring + 2)
end

-- What an icon or a dot does while the mouse is over it, and when it is clicked.
local function WireUp(pin, hoverScale)
	ns.Script(pin, "OnEnter", function(self)
		if not self.spot then
			return
		end
		self:SetScale(hoverScale)
		ns.ShowSpotTooltip(self, self.spot, "ANCHOR_RIGHT")
	end)
	ns.Script(pin, "OnLeave", function(self)
		self:SetScale(1)
		if GameTooltip:IsOwned(self) then
			GameTooltip:Hide()
		end
	end)
	ns.Script(pin, "OnClick", function(self, button)
		if not self.spot then
			return
		end
		if button == "LeftButton" then
			ns.ShowDetails(self.spot)
		elseif button == "RightButton" and IsShiftKeyDown and IsShiftKeyDown() then
			-- With Shift held: the place, ready to be said in chat.
			ns.ShareSpot(self.spot)
		else
			ns.SetWaypoint(self.spot)
		end
	end)
end

local function NewFrame()
	local pin = CreateFrame("Button", nil, WorldMapFrame)
	pin:SetFrameStrata(WorldMapFrame:GetFrameStrata())
	pin:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	return pin
end

local function CreatePin()
	local pin = NewFrame()

	-- Three layers: a dark rim, the tinted ring for the leather tier and the game's icon of Skinning.
	pin.ringShadow = pin:CreateTexture(nil, "BORDER")
	pin.ringShadow:SetTexture(RING)
	pin.ringShadow:SetVertexColor(0, 0, 0, 0.85)
	pin.ringShadow:SetPoint("CENTER")
	pin.ring = pin:CreateTexture(nil, "ARTWORK")
	pin.ring:SetTexture(RING)
	pin.ring:SetPoint("CENTER")
	pin.icon = pin:CreateTexture(nil, "OVERLAY")
	-- The face of every icon is the game's own icon of Skinning, the one the button by the map
	-- wears; the add-on's marker where the client names none.
	local face, inset = ns.PinFace()
	pin.icon:SetTexture(face)
	pin.icon:SetTexCoord(inset, 1 - inset, inset, 1 - inset)
	pin.icon:SetPoint("CENTER")

	WireUp(pin, 1.2)
	return pin
end

-- A dot is one texture: the disc takes the colour of the tier, and its dark rim is baked in.
local function CreateDot()
	local pin = NewFrame()
	pin.dot = pin:CreateTexture(nil, "OVERLAY")
	pin.dot:SetTexture(DOT)
	pin.dot:SetPoint("CENTER")
	WireUp(pin, 1.6)
	return pin
end

local function StylePin(pin)
	local colour = ns.TIER_COLORS[pin.spot.ring] or ns.TIER_COLORS.unknown
	local texture = pin.dot or pin.ring
	texture:SetVertexColor(colour[1], colour[2], colour[3])
	-- A spot entirely above the character's skill is only on screen because "show all" is on.
	pin:SetAlpha(pin.spot.ring == "locked" and ns.db.iconAlpha * 0.55 or ns.db.iconAlpha)
end

-- Hands a set of icons back to their pool.
local function Release(taken, free)
	for index = #taken, 1, -1 do
		local pin = taken[index]
		pin.spot, pin.view = nil, nil
		pin:SetScale(1)
		pin:Hide()
		free[#free + 1] = pin
		taken[index] = nil
	end
end

-- Takes everything of the add-on's off the map. The library is asked once for all its icons:
-- asked for one, it walks the pins on the map until it finds it, and with the dots of a whole
-- continent there that is a walk of thousands for every one of thousands.
local function ReleaseAll()
	ns.Pins:RemoveAllWorldMapIcons(ADDON)
	Release(active, pool)
	Release(dots, dotPool)
end

-- Puts the spots that pass the filter on screen, as icons or as dots. `flag` tells the map
-- library which maps may show them.
local function Place(spots, taken, free, create, flag, view)
	for _, spot in ipairs(spots) do
		if spot.shown then
			local pin = free[#free]
			if pin then
				free[#free] = nil
			else
				pin = create()
			end
			pin.spot, pin.view = spot, view
			ApplySize(pin)
			StylePin(pin)
			if ns.Pins:AddWorldMapIconMap(ADDON, pin, spot.mapID, spot.x, spot.y, flag) then
				taken[#taken + 1] = pin
			else
				pin.spot, pin.view = nil, nil
				pin:Hide()
				free[#free + 1] = pin
			end
		end
	end
end

-- ---------------------------------------------------------------------------------------------
-- the world map
-- ---------------------------------------------------------------------------------------------
-- The map library places a spot on the world map with numbers it carries for other versions of
-- the game, and on this client those are wrong. The client itself, though, says for any point of
-- its world map which world coordinates that is. Asked for a grid of points, it gives the exact
-- conversion for each continent, which is handed to the library before anything goes there.
local FIT_STEPS = 16
local worldMapReady

-- The one straight line through the samples, as value = offset + slope * coordinate, or nil when
-- they are not on one.
local function Line(samples)
	local low, high = math.huge, -math.huge
	for _, point in ipairs(samples) do
		low, high = math.min(low, point[2]), math.max(high, point[2])
	end
	-- A client may answer for open sea with the nearest edge of a continent. The line is therefore
	-- taken through samples that lie strictly inside the range of values, and every sample has to
	-- lie on the line or on one of its edges.
	local first, second = nil, nil
	for _, point in ipairs(samples) do
		if point[2] > low and point[2] < high then
			if not first or point[1] < first[1] then
				first = point
			end
			if not second or point[1] > second[1] then
				second = point
			end
		end
	end
	if not (first and second and first[1] < second[1]) then
		return nil
	end
	local slope = (second[2] - first[2]) / (second[1] - first[1])
	local offset = first[2] - slope * first[1]
	-- The world map is a drawing; a thousandth of its width is as exact as it gets.
	local limit = math.abs(slope) * 0.001
	for _, point in ipairs(samples) do
		local expected = offset + slope * point[1]
		if math.abs(math.max(low, math.min(high, expected)) - point[2]) > limit then
			return nil
		end
	end
	return offset, slope
end

-- True once the library knows how this client lays out its world map; false when that cannot be
-- found, in which case nothing goes on the world map rather than dots in the wrong places.
-- `sample`, when given, stands in for the client's answer: a function of two map coordinates
-- returning an instance and the two values of a world position, or nothing at all.
function ns.FitWorldMap(sample)
	local fromClient = sample == nil
	local HBD = LibStub and LibStub("HereBeDragons-2.0")
	if fromClient then
		if worldMapReady ~= nil then
			return worldMapReady
		end
		if not (HBD and C_Map and C_Map.GetWorldPosFromMapPos and CreateVector2D) then
			worldMapReady = false
			return false
		end
		sample = function(mapX, mapY)
			local instance, position = C_Map.GetWorldPosFromMapPos(WORLD_MAP_ID, CreateVector2D(mapX, mapY))
			local first, second = ns.SplitPosition(position)
			if instance and instance >= 0 and first and second then
				return instance, first, second
			end
			return nil
		end
	end
	local collected, any = {}, false
	for row = 0, FIT_STEPS do
		for column = 0, FIT_STEPS do
			local mapX, mapY = column / FIT_STEPS, row / FIT_STEPS
			local instance, first, second = sample(mapX, mapY)
			if instance then
				local points = collected[instance]
				if not points then
					points = {}
					collected[instance] = points
				end
				points[#points + 1] = { mapX, mapY, first, second }
				any = true
			end
		end
	end

	local fitted = nil
	if any then
		-- As with every position the client gives, the second value belongs to the map's x axis and
		-- the first to its y axis. The other order is tried as well, so that a client which reports
		-- them the other way round is still placed right.
		for _, order in ipairs({ { 4, 3 }, { 3, 4 } }) do
			fitted = {}
			for instance, points in pairs(collected) do
				local across, downward = {}, {}
				for index, point in ipairs(points) do
					across[index] = { point[1], point[order[1]] }
					downward[index] = { point[2], point[order[2]] }
				end
				local left, westward = Line(across)
				local top, southward = Line(downward)
				if not (left and top) then
					fitted = nil
					break
				end
				fitted[#fitted + 1] = { instance, left, westward, top, southward }
			end
			if fitted then
				break
			end
		end
	end
	if not fitted then
		if fromClient then
			worldMapReady = false
			ns.Print(L.chat.worldMapUnavailable)
		end
		return false
	end
	for _, entry in ipairs(fitted) do
		-- The library expects { width, height, left, top } in yards, and places a spot at
		-- (left - world) / width.
		HBD.worldMapData[entry[1]] = { -entry[3], -entry[5], entry[2], entry[4] }
	end
	if fromClient then
		worldMapReady = true
	end
	return true
end

-- ---------------------------------------------------------------------------------------------
-- what is on screen
-- ---------------------------------------------------------------------------------------------
-- "zone" for the map of a single zone, "continent" for one of the continents, and "world" for
-- the world map.
local function ViewedKind(mapID)
	if mapID == WORLD_MAP_ID then
		return "world"
	end
	local info = C_Map and C_Map.GetMapInfo and C_Map.GetMapInfo(mapID)
	if info and Enum and Enum.UIMapType and info.mapType == Enum.UIMapType.Continent then
		return "continent"
	end
	return "zone"
end

-- Whether the client files `mapID` underneath `ancestor` in its tree of maps.
local function IsUnder(mapID, ancestor)
	local current = mapID
	for _ = 1, 8 do
		local info = current and C_Map.GetMapInfo(current)
		current = info and info.parentMapID or nil
		if not current or current == 0 then
			return false
		end
		if current == ancestor then
			return true
		end
	end
	return false
end

-- ---------------------------------------------------------------------------------------------
-- OpenMap's map
-- ---------------------------------------------------------------------------------------------
-- OpenMap draws one seamless map: the zones next to the one the client counts as viewed are on
-- screen with it, and that one changes as the view moves. An icon belongs to one map, so the
-- zones next to it showed none of theirs, where GatherLite, with a plug-in of its own, shows
-- all. OpenMap sets on its map the icons an add-on registers for the zones around the one
-- viewed, when they may show on a continent's map too. So, with OpenMap's map up, the zones in
-- view are registered, each at its own place, and again when the view has moved on.
local MARGIN = 0.1 -- of the view, around it: a zone is taken as it comes in, before it is seen
local ICON_FROM = 420 -- pixels: a zone at least this wide on screen has icons, a narrower one dots
local MOVED_AFTER = 0.5 -- seconds between two followings of a view on the move, however fast it goes
local rects = {} -- a zone's rectangle on OpenMap's map, { u, v, width, height }, or false
local openZones, openView, openSeen -- what was put on screen for OpenMap's map: the zones, how, and the view then

-- OpenMap's public interface, where the version this was written against is there.
local function OpenMap()
	if OpenMapAPI and OpenMapAPI.major == 1 and OpenMapAPI.IsStitched and OpenMapAPI.WorldFromMap then
		return OpenMapAPI
	end
end

-- A zone's rectangle on OpenMap's map: across and down from its corner, as shares of the map.
local function RectOn(api, mapID)
	local rect = rects[mapID]
	if rect == nil then
		local u, v = api.WorldFromMap(mapID, 0, 0)
		local right, bottom
		if u then
			right, bottom = api.WorldFromMap(mapID, 1, 1)
		end
		rect = u and v and right and bottom and right > u and bottom > v
			and { u = u, v = v, width = right - u, height = bottom - v } or false
		rects[mapID] = rect
	end
	return rect or nil
end

-- How the client's map lies in the window of the map on OpenMap's map: the rectangle of that map
-- there, where its canvas begins in the window (x, y, in the window's pixels), and how many
-- pixels a unit of OpenMap's map takes (sx, sy). Read as GatherLite's plug-in for OpenMap reads
-- it. Nothing when it cannot be read yet.
local function Geometry(api, mapID)
	local map = WorldMapFrame
	local scroll, canvas = map.ScrollContainer, map.GetCanvas and map:GetCanvas()
	local rect = mapID and RectOn(api, mapID)
	if not (scroll and canvas and rect and scroll.GetLeft and canvas.GetLeft) then
		return nil
	end
	local width, height = scroll:GetWidth(), scroll:GetHeight()
	local canvasWidth, canvasHeight = canvas:GetWidth(), canvas:GetHeight()
	local left, top = scroll:GetLeft(), scroll:GetTop()
	local x, y = canvas:GetLeft(), canvas:GetTop()
	if not (width and height and canvasWidth and canvasHeight and left and top and x and y) then
		return nil
	end
	if math.min(width, height, canvasWidth, canvasHeight) <= 0 then
		return nil
	end
	local ratio = canvas:GetEffectiveScale() / scroll:GetEffectiveScale()
	return {
		u = rect.u, v = rect.v,
		sx = canvasWidth * ratio / rect.width, sy = canvasHeight * ratio / rect.height,
		x = x * ratio - left, y = y * ratio - top, across = width, down = height,
	}
end

-- The zones of the data in view on OpenMap's map; "zone" when they are drawn as icons, or
-- "continent" when, zoomed out, as dots; and the view itself, as { left, top, width, height }
-- on that map, to know when it has moved. Nothing when OpenMap's map is not up, or where it
-- cannot say yet where the view lies.
function ns.OpenMapZones(mapID)
	local api = OpenMap()
	if not (api and api.IsStitched()) then
		return nil
	end
	local g = Geometry(api, mapID)
	if not g then
		return nil
	end
	-- Zoomed out far enough, the spots of a whole zone would be a pile of icons: dots then,
	-- where the setting asks for them, and icons still where it does not.
	local view = "zone"
	if ns.db.zoomedOut and RectOn(api, mapID).width * g.sx < ICON_FROM then
		view = "continent"
	end
	-- What of the map is in the window, and a margin around it.
	local left = g.u - (g.x + g.across * MARGIN) / g.sx
	local right = g.u + (g.across * (1 + MARGIN) - g.x) / g.sx
	local top = g.v + (g.y - g.down * MARGIN) / g.sy
	local bottom = g.v + (g.down * (1 + MARGIN) + g.y) / g.sy
	local zones = {}
	for _, zoneMapID in ipairs(ns.zoneIDs) do
		local rect = RectOn(api, zoneMapID)
		if rect and rect.u <= right and rect.u + rect.width >= left and rect.v <= bottom and rect.v + rect.height >= top then
			zones[#zones + 1] = zoneMapID
		end
	end
	return zones, view, { left = left, top = top, width = right - left, height = bottom - top }
end

-- Whether two lists are the same, in the same order.
local function SameList(a, b)
	if not (a and b and #a == #b) then
		return false
	end
	for index = 1, #a do
		if a[index] ~= b[index] then
			return false
		end
	end
	return true
end

-- Whether the view has moved on from where it was, by a tenth of its size, or was zoomed.
local function Moved(a, b)
	if not (a and b) then
		return true
	end
	return math.abs(a.left - b.left) > a.width * MARGIN or math.abs(a.top - b.top) > a.height * MARGIN
		or math.abs(a.width - b.width) > a.width * MARGIN
end

-- The zones in view change as OpenMap's map is panned, though the map the client counts as
-- viewed stays; and OpenMap sets an icon of another zone only near the view as it lay when the
-- icon was registered, so the icons of a part of a zone newly come into view are missing until
-- it is registered again. Looked at five times a second while the map is up; a view on the move
-- is followed at most twice a second, whatever the map holds.
local followed = 0 -- when a view on the move was last followed
local lookout, waited = CreateFrame("Frame"), 0
lookout:Show()
ns.Script(lookout, "OnUpdate", function(_, elapsed)
	if not (WorldMapFrame:IsVisible() and ns.viewedMapID and ns.db.enabled and ns.db.mapIcons) then
		waited = 0
		return
	end
	waited = waited + elapsed
	if waited < 0.2 then
		return
	end
	waited = 0
	local zones, view, seen = ns.OpenMapZones(ns.viewedMapID)
	-- Nothing registered for OpenMap's map and nothing to register: the map is as it should be.
	local same = SameList(zones, openZones) and view == openView
	local now = GetTime()
	local again = not same or (Moved(seen, openSeen) and now - followed >= MOVED_AFTER)
	if (zones or openZones) and again then
		ns.RefreshMapPins()
		followed = now
	end
end)

-- Puts on screen what belongs to the map now viewed: the icons of one zone, on OpenMap's map
-- of every zone in view, or the dots of a continent or of the world. Called when that map
-- changes, or when what can be skinned changes; the map library itself keeps everything
-- positioned through zooms and pans.
function ns.RefreshMapPins()
	if not ns.Pins then
		return
	end
	ReleaseAll()
	openZones, openView, openSeen = nil, nil, nil
	local mapID = ns.viewedMapID
	if not (mapID and ns.db.enabled and ns.db.mapIcons) then
		return
	end
	local kind = ViewedKind(mapID)
	local zones, view, seen = nil, nil, nil
	if kind == "zone" then
		zones, view, seen = ns.OpenMapZones(mapID)
	end
	if zones then
		-- OpenMap's map: every zone in view, the one viewed placed last, over the others.
		openZones, openView, openSeen = zones, view, seen
		local taken, free, create = active, pool, CreatePin
		if view ~= "zone" then
			taken, free, create = dots, dotPool, CreateDot
		end
		for index = #zones, 1, -1 do
			local zone = ns.zones[zones[index]]
			if zone then
				Place(zone.spots, taken, free, create, zones[index] ~= mapID and SHOW_CONTINENT or nil, view)
			end
		end
	elseif kind == "zone" then
		local zone = ns.zones[mapID]
		if zone then
			Place(zone.spots, active, pool, CreatePin, nil, "zone")
		end
	elseif ns.db.zoomedOut then
		-- On the world map the dots go only once the library knows how this client lays it out.
		if kind == "continent" or ns.FitWorldMap() then
			local flag = kind == "world" and SHOW_WORLD or SHOW_CONTINENT
			for _, zoneMapID in ipairs(ns.zoneIDs) do
				if kind == "world" or IsUnder(zoneMapID, mapID) then
					Place(ns.zones[zoneMapID].spots, dots, dotPool, CreateDot, flag, kind)
				end
			end
		end
	end
end

-- Applies the icon size and opacity settings to what is already on screen.
function ns.RefreshPinAppearance()
	for index = 1, #active do
		ApplySize(active[index])
		StylePin(active[index])
	end
	for index = 1, #dots do
		ApplySize(dots[index])
		StylePin(dots[index])
	end
	-- The minimap's icons take the opacity from this too, wherever it is called from.
	if ns.RefreshMinimapAppearance then
		ns.RefreshMinimapAppearance()
	end
end

ns.OnMessage("ViewedMapChanged", function()
	ns.RefreshMapPins()
end)

ns.OnMessage("SpotsChanged", function()
	ns.RefreshMapPins()
end)
