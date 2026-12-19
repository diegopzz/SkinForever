-- Routes: picks the patches worth visiting and draws a line from where the character stands to
-- them, in their order, on the zone map. The line follows the character: it sets out from where
-- the character is now, and a patch reached leaves it.
local ADDON, ns = ...

local LINE = { 0.68, 1, 0.20 }

-- This close to the middle of a patch, as a share of the map, the character has reached it. The
-- nodes of a patch all lie within 0.012 of its middle.
local REACHED = 0.012
-- How often, in seconds, the route looks whether the character has reached a patch of it.
local CHECK_EVERY = 0.5

-- ---------------------------------------------------------------------------------------------
-- planning
-- ---------------------------------------------------------------------------------------------
local function Distance(ax, ay, bx, by)
	local dx, dy = bx - ax, by - ay
	return (dx * dx + dy * dy) ^ 0.5
end

-- Orders `stops` into a short open path that begins at (startX, startY). Nearest neighbour goes
-- first; after that sections of the path are reversed, again and again, for as long as reversing
-- one shortens the whole path. That removes the crossings nearest neighbour tends to leave.
function ns.OrderRoute(stops, startX, startY, maxStops)
	local remaining = {}
	for index = 1, #stops do
		remaining[index] = stops[index]
	end
	local route, x, y = {}, startX, startY
	while #remaining > 0 and #route < maxStops do
		local bestIndex, bestDistance = 1, math.huge
		for index = 1, #remaining do
			local distance = Distance(x, y, remaining[index].x, remaining[index].y)
			if distance < bestDistance then
				bestIndex, bestDistance = index, distance
			end
		end
		local stop = table.remove(remaining, bestIndex)
		route[#route + 1] = stop
		x, y = stop.x, stop.y
	end

	local improved = true
	while improved do
		improved = false
		for first = 1, #route - 1 do
			local beforeX, beforeY = startX, startY
			if first > 1 then
				beforeX, beforeY = route[first - 1].x, route[first - 1].y
			end
			for last = first + 1, #route do
				local a, b = route[first], route[last]
				local after = route[last + 1]
				local current = Distance(beforeX, beforeY, a.x, a.y)
				local swapped = Distance(beforeX, beforeY, b.x, b.y)
				if after then
					current = current + Distance(b.x, b.y, after.x, after.y)
					swapped = swapped + Distance(a.x, a.y, after.x, after.y)
				end
				if swapped + 0.000001 < current then
					local left, right = first, last
					while left < right do
						route[left], route[right] = route[right], route[left]
						left, right = left + 1, right - 1
					end
					improved = true
				end
			end
		end
	end
	return route
end

-- The stops of `previous` that are still among `open`, in their order, and after them the
-- patches of `open` that are new to the route, the nearest to the last stop first, up to
-- `maxStops`. Nothing when none of `previous` is left: the route is then ordered anew.
local function KeepOrder(previous, open, maxStops)
	local left = {}
	for _, spot in ipairs(open) do
		left[spot] = true
	end
	local kept = {}
	for _, spot in ipairs(previous) do
		if left[spot] and #kept < maxStops then
			kept[#kept + 1] = spot
			left[spot] = nil
		end
	end
	if #kept == 0 then
		return nil
	end
	local fromX, fromY = kept[#kept].x, kept[#kept].y
	while #kept < maxStops do
		local best, bestDistance = nil, math.huge
		for _, spot in ipairs(open) do
			if left[spot] then
				local distance = Distance(fromX, fromY, spot.x, spot.y)
				if distance < bestDistance then
					best, bestDistance = spot, distance
				end
			end
		end
		if not best then
			break
		end
		left[best] = nil
		kept[#kept + 1] = best
		fromX, fromY = best.x, best.y
	end
	return kept
end

-- Whether the character stands in `spot` already. In another zone, or on another map, not.
function ns.SpotReached(spot)
	local position = spot.mapID == ns.playerMapID and C_Map.GetPlayerMapPosition and C_Map.GetPlayerMapPosition(spot.mapID, "player")
	local x, y = ns.SplitPosition(position)
	if not x then
		return false
	end
	local dx, dy = spot.x - x, spot.y - y
	return dx * dx + dy * dy <= REACHED * REACHED
end

-- The kind of node a "kind" route goes for in `zone`: the chosen kind, or with "auto" the best
-- kind the character can gather anywhere in the zone, the one that takes the most skill.
function ns.RouteKind(zone)
	local chosen = ns.db.routeKind
	if chosen ~= "auto" then
		return chosen
	end
	local best = nil
	for _, spot in ipairs(zone.spots) do
		for _, entry in ipairs(spot.rows or {}) do
			local node = entry.node
			if entry.status == "ok" and node.required and (not best or node.required > best.required) then
				best = node
			end
		end
	end
	return best and best.id or nil
end

-- The patches a route should consider in `zone`, best first. A "skill" route prefers the hardest
-- nodes the character can gather, since those are the ones most likely to raise the skill; a
-- "kind" route prefers patches with the most nodes of that kind.
function ns.RouteCandidates(zone, mode, kind)
	local candidates = {}
	for _, spot in ipairs(zone.spots) do
		if spot.shown then
			local score
			if mode == "skill" then
				score = spot.best and spot.best.required or nil
			else
				score = 0
				for _, entry in ipairs(spot.rows or {}) do
					if entry.status == "ok" and entry.node.id == kind then
						score = score + 1
					end
				end
			end
			if score and score > 0 then
				candidates[#candidates + 1] = { spot = spot, score = score }
			end
		end
	end
	table.sort(candidates, function(a, b)
		if a.score ~= b.score then
			return a.score > b.score
		end
		if a.spot.count ~= b.spot.count then
			return a.spot.count > b.spot.count
		end
		return a.spot.x < b.spot.x
	end)
	-- Only the best few are worth a detour; the rest of the zone is left out of the route.
	local shortlist = {}
	for index = 1, math.min(#candidates, math.max(ns.db.routeStops * 2, 6)) do
		shortlist[#shortlist + 1] = candidates[index].spot
	end
	return shortlist, #candidates
end

-- Where a route begins: the character's position when standing in the zone, the gate of the
-- capital the character is in when the zone is that city's outskirts, or the middle of the zone.
function ns.RouteStart(mapID)
	local playerMap = C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")
	if playerMap == mapID and C_Map.GetPlayerMapPosition then
		local position = C_Map.GetPlayerMapPosition(mapID, "player")
		local x, y = ns.SplitPosition(position)
		if x and y then
			return x, y
		end
	end
	local exit = playerMap and ns.CapitalExits[playerMap]
	if exit and exit[1] == mapID then
		return exit[2], exit[3]
	end
	return 0.5, 0.5
end

-- The route for the zone on screen, or nil when the zone has nothing for the current mode. With
-- `before`, the route drawn before in this zone, mode and kind, its patches keep their order:
-- planned again at every change of the skill, the line would jump about the map. A patch the
-- character stands in is reached, and is left out of the route unless there is no other.
function ns.BuildRoute(mapID, before)
	local mode = ns.db.routeMode
	local zone = mapID and ns.zones[mapID]
	if mode == "off" or not zone then
		return nil
	end
	local kind = mode == "kind" and ns.RouteKind(zone) or nil
	if mode == "kind" and not kind then
		return nil
	end
	local candidates, total = ns.RouteCandidates(zone, mode, kind)
	if #candidates == 0 then
		return nil
	end
	local open = {}
	for _, spot in ipairs(candidates) do
		if not ns.SpotReached(spot) then
			open[#open + 1] = spot
		end
	end
	local allReached = #open == 0
	local startX, startY = ns.RouteStart(mapID)
	local stops
	if not allReached and before and before.mapID == mapID and before.mode == mode and before.kind == kind then
		stops = KeepOrder(before.stops, open, ns.db.routeStops)
	end
	if not stops then
		stops = ns.OrderRoute(allReached and candidates or open, startX, startY, ns.db.routeStops)
	end
	return {
		mapID = mapID, mode = mode, kind = kind, total = total,
		startX = startX, startY = startY, allReached = allReached,
		stops = stops,
	}
end

-- ---------------------------------------------------------------------------------------------
-- drawing
-- ---------------------------------------------------------------------------------------------
-- The lines live on a frame the size of the scroll container, above the map's exploration art,
-- and are re-drawn in screen pixels as the map is panned or zoomed. Drawing inside the map
-- canvas instead buries them under that art and rescales them with every zoom step.
local overlay, startMarker
local lines = {}
local route, elapsed, checked
local updater = CreateFrame("Frame")

local function EnsureOverlay()
	if overlay or not WorldMapFrame then
		return overlay ~= nil
	end
	local parent = WorldMapFrame.ScrollContainer or WorldMapFrame
	if not parent.CreateLine then
		return false
	end
	overlay = CreateFrame("Frame", nil, parent)
	overlay:SetAllPoints(parent)
	overlay:SetFrameLevel((parent:GetFrameLevel() or 0) + 100)
	overlay:EnableMouse(false)
	startMarker = overlay:CreateTexture(nil, "OVERLAY")
	startMarker:SetTexture(ns.RING)
	startMarker:SetSize(14, 14)
	startMarker:Hide()
	overlay:Hide()
	return true
end

-- The part of the map on screen, in the map's own 0-1 coordinates.
local function Viewport(map)
	local scroll, canvas = map.ScrollContainer, map:GetCanvas()
	local scale = map:GetCanvasScale()
	local width, height = canvas:GetWidth(), canvas:GetHeight()
	if not scale or scale <= 0 or width <= 0 or height <= 0 then
		return nil
	end
	local left = scroll:GetHorizontalScroll() / width
	local top = scroll:GetVerticalScroll() / height
	local right = left + scroll:GetWidth() / (width * scale)
	local bottom = top + scroll:GetHeight() / (height * scale)
	return math.min(left, right), math.max(left, right), math.min(top, bottom), math.max(top, bottom)
end

-- Crops a segment to a rectangle. Returns the cropped ends, or nil when none of it is inside.
function ns.ClipSegment(x1, y1, x2, y2, left, right, top, bottom)
	local dx, dy, first, last = x2 - x1, y2 - y1, 0, 1
	local function crosses(p, q)
		if p == 0 then
			return q >= 0
		end
		local ratio = q / p
		if p < 0 then
			if ratio > last then
				return false
			end
			first = math.max(first, ratio)
		else
			if ratio < first then
				return false
			end
			last = math.min(last, ratio)
		end
		return true
	end
	local ok = crosses(-dx, x1 - left) and crosses(dx, right - x1) and crosses(-dy, y1 - top) and crosses(dy, bottom - y1)
	if not ok then
		return nil
	end
	return x1 + first * dx, y1 + first * dy, x1 + last * dx, y1 + last * dy
end

local function Draw()
	local left, right, top, bottom = Viewport(WorldMapFrame)
	if not left or right <= left or bottom <= top then
		return
	end
	local width, height = overlay:GetWidth(), overlay:GetHeight()
	local function toX(value)
		return (value - left) / (right - left) * width
	end
	local function toY(value)
		return -(value - top) / (bottom - top) * height
	end

	-- The line sets out from where the character is now, not from where the route was planned:
	-- walking on with the map open, it is not left behind.
	local startX, startY = ns.RouteStart(route.mapID)
	local count = 0
	local previousX, previousY = startX, startY
	for _, stop in ipairs(route.stops) do
		local x1, y1, x2, y2 = ns.ClipSegment(previousX, previousY, stop.x, stop.y, left, right, top, bottom)
		if x1 then
			count = count + 1
			local line = lines[count]
			if not line then
				local outer = overlay:CreateLine("BACKGROUND")
				outer:SetColorTexture(0, 0, 0, 0.78)
				outer:SetThickness(5)
				local inner = overlay:CreateLine("OVERLAY")
				inner:SetColorTexture(LINE[1], LINE[2], LINE[3], 0.95)
				inner:SetThickness(2)
				line = { outer, inner }
				lines[count] = line
			end
			for _, segment in ipairs(line) do
				segment:SetStartPoint("TOPLEFT", toX(x1), toY(y1))
				segment:SetEndPoint("TOPLEFT", toX(x2), toY(y2))
				segment:Show()
			end
		end
		previousX, previousY = stop.x, stop.y
	end
	for index = count + 1, #lines do
		for _, segment in ipairs(lines[index]) do
			segment:Hide()
		end
	end

	if startX >= left and startX <= right and startY >= top and startY <= bottom then
		startMarker:ClearAllPoints()
		startMarker:SetPoint("TOPLEFT", overlay, "TOPLEFT", toX(startX) - 7, toY(startY) - 7)
		startMarker:Show()
	else
		startMarker:Hide()
	end
end

-- Whether the character has reached a patch of the route on screen.
local function RouteReached()
	if not (route and route.mapID == ns.playerMapID) then
		return false
	end
	for _, stop in ipairs(route.stops) do
		if ns.SpotReached(stop) then
			return true
		end
	end
	return false
end

ns.Script(updater, "OnUpdate", function(self, delta)
	if not (route and overlay and WorldMapFrame and WorldMapFrame:IsVisible()) then
		self:Hide()
		return
	end
	elapsed = elapsed + delta
	if elapsed < 0.03 then
		return
	end
	-- Twice a second at most: a patch reached leaves the route, which goes on from where the
	-- character stands.
	checked, elapsed = checked + elapsed, 0
	if checked >= CHECK_EVERY then
		checked = 0
		if RouteReached() ~= route.allReached then
			ns.UpdateRoute()
			return
		end
	end
	Draw()
end)

-- Rebuilds the route for the zone on screen. Called when that zone, the skill or a route setting
-- changes, and when the character reaches a patch of it; the line itself follows every pan and
-- zoom. With `anew`, the patches are ordered again from where the character stands; without it,
-- the patches of the route drawn before keep their order.
function ns.UpdateRoute(anew)
	local before = not anew and route or nil
	route, ns.route = nil, nil
	updater:Hide()
	if overlay then
		overlay:Hide()
	end
	if ns.db.routeMode == "off" or not ns.db.enabled then
		return
	end
	route = ns.BuildRoute(ns.viewedMapID, before)
	if not route then
		return
	end
	if not EnsureOverlay() then
		route = nil
		return
	end
	ns.route = route
	overlay:Show()
	elapsed, checked = 1, 0
	updater:Show()
end

-- The name of the kind a route follows, for the chat.
local function KindName(kind)
	local node = kind and ns.nodes[kind]
	return node and ns.NodeName(node) or "?"
end

-- Switches the route mode and says in chat what is drawn now. The commands and the settings
-- page both come through here; the route is then planned anew.
function ns.SetRouteMode(mode)
	ns.db.routeMode = mode
	ns.UpdateRoute(true)
	local L = ns.L
	if mode == "off" then
		ns.Print(L.chat.routeOff)
	elseif not ns.route then
		ns.Print(L.routeNone)
	elseif mode == "skill" then
		ns.Print(L.chat.routeSkill)
	else
		ns.Print(L.chat.routeKind:format(KindName(ns.route.kind)))
	end
end

-- Chooses the kind a "kind" route follows: "auto", or the number of a kind. Says what is drawn.
function ns.SetKind(kind)
	ns.db.routeKind = kind
	if ns.db.routeMode == "kind" then
		ns.UpdateRoute()
	end
	local L = ns.L
	if ns.db.routeMode ~= "kind" then
		ns.Print(L.chat.kindChosen:format(KindName(kind)))
	elseif ns.route then
		ns.Print(L.chat.routeKind:format(KindName(ns.route.kind)))
	else
		ns.Print(L.routeNone)
	end
end

ns.OnMessage("ViewedMapChanged", function()
	ns.UpdateRoute()
end)

ns.OnMessage("SpotsChanged", function()
	if ns.db.routeMode ~= "off" then
		ns.UpdateRoute()
	end
end)

-- Another zone, another way in: the route is planned again from there.
ns.OnMessage("PlayerZoneChanged", function()
	ns.UpdateRoute(true)
end)
