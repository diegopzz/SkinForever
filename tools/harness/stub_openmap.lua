-- OpenMap, the add-on that draws one seamless map: its public interface as other add-ons read
-- it, and the setting of their icons that it does for them. A session loads this after the
-- add-on, and only one that is about OpenMap's map: without it there is no OpenMapAPI at all.
-- The zones of the fake client lie on OpenMap's map by their world coordinates, a continent to
-- a part of the map; WOW_STUB.openMap.rects gives a zone a place of its own instead.
-- A test sets WOW_STUB.openMap.stitched, .pan (where the client's canvas begins in the window,
-- in the window's pixels), and .unreadable (the canvas has no place yet, as right after a change).
local W = WOW_STUB.world
local map = WorldMapFrame
local O = { stitched = false, pan = { x = 0, y = 0 }, rects = {}, added = {} }
WOW_STUB.openMap = O

-- Where a point of a map lies on OpenMap's map: across and down, as shares of the map.
local function ToWorld(mapID, x, y)
	local own = O.rects[mapID]
	if own then
		return own.u + x * own.width, own.v + y * own.height
	end
	if mapID == 947 then
		return x, y
	end
	local continent, position = C_Map.GetWorldPosFromMapPos(mapID, CreateVector2D(x, y))
	if not continent or not position then
		return nil
	end
	local wx, wy = position:GetXY()
	if continent == 1 then
		return (40000 - wy) / 40000, (15000 - wx) / 15000
	end
	if continent == 0 then
		return 3.5 - wy / 40000, 1 - wx / 15000
	end
	return nil
end

OpenMapAPI = { major = 1, version = 7 }

function OpenMapAPI.IsStitched()
	return O.stitched == true
end

function OpenMapAPI.WorldFromMap(mapID, x, y)
	if not (O.rects[mapID] or W.zones[mapID]) then
		return nil
	end
	return ToWorld(mapID, x, y)
end

function OpenMapAPI.MapFromWorld(mapID, u, v)
	local left, top = ToWorld(mapID, 0, 0)
	local right, bottom
	if left then
		right, bottom = ToWorld(mapID, 1, 1)
	end
	if not (left and right and right > left and bottom > top) then
		return nil
	end
	return (u - left) / (right - left), (v - top) / (bottom - top)
end

function OpenMapAPI.ArtTopLevel()
	return 0
end

-- The window of the map and the client's canvas on it, as the client reports places: in the
-- units of the interface, counted from the bottom left corner of the screen.
local scroll, canvas = map.ScrollContainer, map:GetCanvas()
function scroll:GetLeft()
	return 100
end
function scroll:GetTop()
	return 600
end
function canvas:GetLeft()
	if not O.unreadable then
		return 100 + O.pan.x
	end
end
function canvas:GetTop()
	if not O.unreadable then
		return 600 + O.pan.y
	end
end

-- Whether the pins library itself set `icon` on the map, as a pin's.
local function Placed(icon)
	for _, pin in ipairs(map.pins) do
		if pin.template == "HereBeDragonsPinsTemplate" and pin.icon == icon then
			return true
		end
	end
	return false
end

-- Whether a point of OpenMap's map lies near the view, as OpenMap asks it: the window looks on
-- the canvas, which shows the map underneath's rectangle; the view's centre and half-size on
-- the map come from those, and near is one and a half times the half-size round the centre.
local VIEW_NEAR = 1.5
local function InView(u, v)
	local rect = O.rects[map:GetMapID()]
	local width, height = scroll:GetWidth(), scroll:GetHeight()
	local su = canvas:GetWidth() / rect.width
	local sv = canvas:GetHeight() / rect.height
	local centreU, centreV = rect.u + (width / 2 - O.pan.x) / su, rect.v + (height / 2 + O.pan.y) / sv
	return math.abs(u - centreU) <= width / 2 / su * VIEW_NEAR and math.abs(v - centreV) <= height / 2 / sv * VIEW_NEAR
end

-- As OpenMap does (its Extras.lua): the library hands it every icon of the add-on's, and one
-- registered for another zone than the one viewed, that may show on a continent's map too, is set
-- where its zone lies on the map viewed, when that is within half the viewed map's size round it
-- or near the view.
for _, provider in ipairs(map.providers) do
	if type(provider.HandlePin) == "function" and not provider.openMap then
		local handle = provider.HandlePin
		provider.HandlePin = function(self, icon, data, ...)
			handle(self, icon, data, ...)
			local mapID = map:GetMapID()
			local at = O.added[icon]
			if not (O.stitched and at) or mapID == 947 or Placed(icon) then
				return
			end
			if at[1] ~= mapID and (data.worldMapShowFlag or 0) < 2 then
				return
			end
			local u, v = OpenMapAPI.WorldFromMap(at[1], at[2], at[3])
			local x, y
			if u then
				x, y = OpenMapAPI.MapFromWorld(mapID, u, v)
			end
			local near = x and (x > -0.5 and x < 1.5 and y > -0.5 and y < 1.5 or InView(u, v))
			if near then
				map:AcquirePin("HereBeDragonsPinsTemplate", icon, x, y, data.frameLevelType)
			end
		end
		provider.openMap = true
	end
end
local pins = LibStub("HereBeDragons-Pins-2.0")
local add, remove, removeAll = pins.AddWorldMapIconMap, pins.RemoveWorldMapIcon, pins.RemoveAllWorldMapIcons
pins.AddWorldMapIconMap = function(self, ref, icon, mapID, x, y, flag, level)
	O.added[icon] = { mapID, x, y, flag }
	return add(self, ref, icon, mapID, x, y, flag, level)
end
pins.RemoveWorldMapIcon = function(self, ref, icon)
	O.added[icon] = nil
	return remove(self, ref, icon)
end
pins.RemoveAllWorldMapIcons = function(self, ref)
	local kept = removeAll(self, ref)
	-- Only the icons of that owner are gone from the library: they are gone from here too.
	for icon in pairs(O.added) do
		if self.worldmapPins[icon] == nil then
			O.added[icon] = nil
		end
	end
	return kept
end

-- OpenMap's own view, as it shows the map in a fight (OpenMap's OwnView.lua): nothing of the
-- client's map may be written from OpenMap's code then, so its art and every add-on's icons are
-- moved onto a view of OpenMap's own, over the client's canvas, which is made see-through and
-- left where it is, however the view is panned or zoomed. Every icon the add-ons have is set
-- there at its world point: so many pixels right and down of the view's centre, and hidden
-- when out of view; one that asks for no map above its zone shows from a zoom of 2.5.
-- OpenMap looks at what the add-ons registered a few times a second: O.Scan is one look.
-- A test sets O.own = { on, u, v, perPx, zoom }: the view's centre on OpenMap's map, the map
-- a pixel covers there, and the zoom.
local own = { on = false, u = 0.05, v = 0.0334, perPx = 0.0001, zoom = 3 }
O.own = own
local layer = CreateFrame("Frame", nil, map.ScrollContainer)
layer:SetAllPoints(map.ScrollContainer)
layer:SetFrameLevel(9200)
O.layer = layer

function O.Scan()
	if not own.on then
		return
	end
	local width, height = scroll:GetWidth(), scroll:GetHeight()
	local seen = {}
	for icon, at in pairs(O.added) do
		local u, v = OpenMapAPI.WorldFromMap(at[1], at[2], at[3])
		if u and (own.zoom >= 2.5 or (at[4] or 0) >= 2) then
			local x, y = (u - own.u) / own.perPx, (v - own.v) / own.perPx
			if x > -width / 2 - 16 and x < width / 2 + 16 and y > -height / 2 - 16 and y < height / 2 + 16 then
				icon:SetParent(layer)
				icon:ClearAllPoints()
				icon:SetPoint("CENTER", layer, "CENTER", x, -y)
				icon:Show()
				seen[icon] = true
			end
		end
	end
	for icon in pairs(O.added) do
		if not seen[icon] and icon:GetParent() == layer then
			icon:Hide()
		end
	end
end

-- OpenMap's own view up, and down again. Down, the icons are given back to the library, which
-- sets them on the client's canvas as it does on any change of the map.
function O.OwnView(on)
	if own.on == on then
		return
	end
	own.on = on
	if on then
		layer:Show()
	else
		layer:Hide()
		for icon in pairs(O.added) do
			if icon:GetParent() == layer then
				icon:Hide()
				icon:SetParent(UIParent)
				icon:ClearAllPoints()
			end
		end
		map:RefreshProviders()
	end
end
