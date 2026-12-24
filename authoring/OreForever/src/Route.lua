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
-- A percentage across a zone is usually farther than the same percentage up it.
-- Read dimensions once per search, outside the route planner's inner loops.
function ns.ZoneSize(mapID)
	if mapID and C_Map and C_Map.GetMapWorldSize then
		local width, height = C_Map.GetMapWorldSize(mapID)
		if width and height and width > 0 and height > 0 then
			return width, height
		end
	end
end

local function Aspect(spot)
	local width, height = ns.ZoneSize(spot and spot.mapID)
	return width and width / height or 1
end

local function Distance(aspect, ax, ay, bx, by)
	local dx, dy = (bx - ax) * aspect, by - ay
	return (dx * dx + dy * dy) ^ 0.5
end

-- Orders `stops` into a short open path that begins at (startX, startY). Nearest neighbour goes
-- first; after that sections of the path are reversed, again and again, for as long as reversing
-- one shortens the whole path. That removes the crossings nearest neighbour tends to leave.
function ns.OrderRoute(stops, startX, startY, maxStops)
	local aspect = Aspect(stops[1])
	local remaining = {}
	for index = 1, #stops do
		remaining[index] = stops[index]
	end
	local route, x, y = {}, startX, startY
	while #remaining > 0 and #route < maxStops do
		local bestIndex, bestDistance = 1, math.huge
		for index = 1, #remaining do
			local distance = Distance(aspect, x, y, remaining[index].x, remaining[index].y)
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
				local current = Distance(aspect, beforeX, beforeY, a.x, a.y)
				local swapped = Distance(aspect, beforeX, beforeY, b.x, b.y)
				if after then
					current = current + Distance(aspect, b.x, b.y, after.x, after.y)
					swapped = swapped + Distance(aspect, a.x, a.y, after.x, after.y)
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
	local aspect = Aspect(open[1])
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
				local distance = Distance(aspect, fromX, fromY, spot.x, spot.y)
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
local function ReachedAt(spot, x, y)
	if not (x and y) then
		return false
	end
	local dx, dy = spot.x - x, spot.y - y
	return dx * dx + dy * dy <= REACHED * REACHED
end

function ns.SpotReached(spot)
	local position = spot.mapID == ns.playerMapID and C_Map.GetPlayerMapPosition and C_Map.GetPlayerMapPosition(spot.mapID, "player")
	return ReachedAt(spot, ns.SplitPosition(position))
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
function ns.RouteCandidates(zone, mode, kind, startX, startY, previous, limit)
	if not startX then
		startX, startY = ns.RouteStart(zone.mapID)
	end
	-- Keep existing stops when the score and density tie. For new stops, distance
	-- breaks the tie before the shortlist is cut, even in a very dense zone.
	local kept = {}
	for _, stop in ipairs(previous or {}) do
		kept[stop] = true
	end
	local aspect = Aspect(zone.spots[1])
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
				local dx, dy = (spot.x - startX) * aspect, spot.y - startY
				candidates[#candidates + 1] = { spot = spot, score = score, distance = dx * dx + dy * dy }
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
		if kept[a.spot] ~= kept[b.spot] then
			return kept[a.spot] == true
		end
		if a.distance ~= b.distance then
			return a.distance < b.distance
		end
		if a.spot.x ~= b.spot.x then
			return a.spot.x < b.spot.x
		end
		return a.spot.y < b.spot.y
	end)
	-- Only the best few are worth a detour; the rest of the zone is left out of the route.
	local shortlist = {}
	for index = 1, math.min(#candidates, math.max((limit or ns.db.routeStops) * 2, 6)) do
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
			return x, y, true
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
function ns.BuildRoute(mapID, before, requestedMode, limit)
	limit = limit or ns.db.routeStops
	local mode = requestedMode or ns.db.routeMode
	local zone = mapID and ns.zones[mapID]
	if mode == "off" or not zone then
		return nil
	end
	local kind = mode == "kind" and ns.RouteKind(zone) or nil
	if mode == "kind" and not kind then
		return nil
	end
	local startX, startY, here = ns.RouteStart(mapID)
	local same = before and before.mapID == mapID and before.mode == mode and before.kind == kind
	local candidates, total = ns.RouteCandidates(zone, mode, kind, startX, startY, same and before.stops, limit)
	if #candidates == 0 then
		return nil
	end
	local open = {}
	for _, spot in ipairs(candidates) do
		if not here or not ReachedAt(spot, startX, startY) then
			open[#open + 1] = spot
		end
	end
	local allReached = #open == 0
	local stops
	if not allReached and same then
		stops = KeepOrder(before.stops, open, limit)
	end
	if not stops then
		stops = ns.OrderRoute(allReached and candidates or open, startX, startY, limit)
	end
	return {
		mapID = mapID, mode = mode, kind = kind, total = total,
		startX = startX, startY = startY, here = here, allReached = allReached,
		stops = stops,
	}
end

-- ---------------------------------------------------------------------------------------------
-- drawing
-- ---------------------------------------------------------------------------------------------
-- The lines live on a frame the size of the scroll container, above the map's exploration art:
-- inside the map's canvas they would be buried under that art, and scaled with it at every zoom
-- step. Each end of a line is tied to a small empty frame, a knot, which the map library keeps
-- at the line's place just as it keeps the add-on's icons at theirs: so a line runs between the
-- places the icons are at, on the client's own map and on OpenMap's, which sets the icons its
-- own way. Placed instead from the scroll container's scroll, the lines came out of place on
-- OpenMap's map: the start ring stood a good way from the character it marks.
local window, overlay, startMarker
local lines, knots, labels = {}, {}, {}
-- The knots are the library's under a name of their own, apart from the icons.
local KNOTS = ADDON .. "Route"
-- The start is tied anew once the character has come this far, as a share of the map.
local MOVED = 0.002
local route, elapsed, checked, tiedX, tiedY
local updater = CreateFrame("Frame")

local function EnsureOverlay()
	if overlay or not WorldMapFrame or not ns.Pins then
		return overlay ~= nil
	end
	local parent = WorldMapFrame.ScrollContainer or WorldMapFrame
	if not parent.CreateLine then
		return false
	end
	-- A frame that cuts its children off at its own edges, and on it the lines: what runs past
	-- the window ends there, as the client's own pins do.
	window = CreateFrame("Frame", nil, parent)
	window:SetAllPoints(parent)
	window:SetFrameLevel((parent:GetFrameLevel() or 0) + 100)
	window:EnableMouse(false)
	if window.SetClipsChildren then
		window:SetClipsChildren(true)
	end
	overlay = CreateFrame("Frame", nil, window)
	overlay:SetAllPoints(window)
	overlay:SetFrameLevel(window:GetFrameLevel() + 1)
	overlay:EnableMouse(false)
	startMarker = overlay:CreateTexture(nil, "OVERLAY")
	startMarker:SetTexture(ns.RING)
	startMarker:SetSize(14, 14)
	startMarker:Hide()
	window:Hide()
	return true
end

-- The knot number `index`: the start's is 1, and every patch of the route has the next. Hidden
-- until the library takes it: shown is then the same as on the map.
local function Knot(index)
	local knot = knots[index]
	if not knot then
		knot = CreateFrame("Frame", nil, UIParent)
		knot:SetSize(1, 1)
		knot:Hide()
		knots[index] = knot
	end
	return knot
end

-- Takes every knot off the map.
local function Untie()
	if ns.Pins then
		ns.Pins:RemoveAllWorldMapIcons(KNOTS)
	end
end

-- The line sets out from where the character is now, not from where the route was planned:
-- walking on with the map open, it is not left behind. The start's knot is tied anew only once
-- the character has moved, and only while the library holds it, on a pin of its own: in a
-- fight OpenMap takes every add-on's icons onto a layer of its own and sets them there its own
-- way, and a knot given to the library again then went back to the client's canvas, out of
-- sight, until OpenMap's next look. A line is shown while the library holds both its ends: a
-- knot it has let go of is nowhere.
local function Follow()
	local x, y = ns.RouteStart(route.mapID)
	local knot = Knot(1)
	local holder = knot:GetParent()
	if x and holder and holder.icon == knot and (not tiedX or math.abs(x - tiedX) > MOVED or math.abs(y - tiedY) > MOVED) then
		ns.Pins:RemoveWorldMapIcon(KNOTS, knot)
		if ns.Pins:AddWorldMapIconMap(KNOTS, knot, route.mapID, x, y) then
			tiedX, tiedY = x, y
		end
	end
	local count = #route.stops
	for index, line in ipairs(lines) do
		local on = index <= count and knots[index]:IsShown() and knots[index + 1]:IsShown()
		if labels[index] then
			labels[index]:SetShown(on and route == ns.guide)
		end
		for _, segment in ipairs(line) do
			segment:SetShown(on)
		end
	end
	startMarker:SetShown(knots[1]:IsShown())
end

-- Puts a knot at every place the line starts from or goes through, the start's first, and runs
-- a line from each knot to the next. False when the library takes a knot not: none is left on
-- the map then.
local function Tie()
	Untie()
	local x, y = ns.RouteStart(route.mapID)
	local places = { { x, y } }
	for _, stop in ipairs(route.stops) do
		places[#places + 1] = { stop.x, stop.y }
	end
	for index, place in ipairs(places) do
		if not ns.Pins:AddWorldMapIconMap(KNOTS, Knot(index), route.mapID, place[1], place[2]) then
			Untie()
			return false
		end
	end
	for index = 1, #route.stops do
		if route == ns.guide then
			local label = labels[index]
			if not label then
				label = overlay:CreateFontString(nil, "OVERLAY", "GameFontNormal")
				labels[index] = label
			end
			label:ClearAllPoints()
			label:SetPoint("BOTTOM", Knot(index + 1), "TOP", 0, ns.IconSize() / 2 + 4)
			label:SetText(tostring(route.index + index - 1))
			label:SetTextColor(1, index == 1 and 0.82 or 1, index == 1 and 0.2 or 1)
		end
		local line = lines[index]
		if not line then
			local outer = overlay:CreateLine("BACKGROUND")
			outer:SetColorTexture(0, 0, 0, 0.78)
			outer:SetThickness(5)
			local inner = overlay:CreateLine("OVERLAY")
			inner:SetColorTexture(LINE[1], LINE[2], LINE[3], 0.95)
			inner:SetThickness(2)
			line = { outer, inner }
			lines[index] = line
		end
		for _, segment in ipairs(line) do
			-- A line's end is told the frame it is tied to and how far from the point of it named;
			-- it has no point of its own, as a region has with SetPoint.
			segment:SetStartPoint("CENTER", Knot(index), 0, 0)
			segment:SetEndPoint("CENTER", Knot(index + 1), 0, 0)
		end
	end
	startMarker:ClearAllPoints()
	startMarker:SetPoint("CENTER", Knot(1), "CENTER")
	tiedX, tiedY = x, y
	Follow()
	return true
end

-- Whether the character has reached a patch of the route on screen.
local function RouteReached()
	if not (route and route.mapID == ns.playerMapID) then
		return false
	end
	local x, y, here = ns.RouteStart(route.mapID)
	if not here then
		return false
	end
	for _, stop in ipairs(route.stops) do
		if ReachedAt(stop, x, y) then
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
		if route ~= ns.guide and RouteReached() ~= route.allReached then
			ns.UpdateRoute()
			return
		end
	end
	Follow()
end)

-- Rebuilds the route for the zone on screen. Called when that zone, the skill or a route setting
-- changes, and when the character reaches a patch of it. With `anew`, the patches are ordered
-- again from where the character stands; without them, the patches of the route drawn before
-- keep their order. With the icons switched off, nothing is drawn: the switch's own word is
-- that then nothing is drawn on the map.
function ns.UpdateRoute(anew)
	local before = not anew and route or nil
	route, ns.route = nil, nil
	updater:Hide()
	if window then
		window:Hide()
	end
	Untie()
	if not (ns.db.enabled and ns.db.mapIcons) then
		return
	end
	if ns.guide and ns.guide.mapID == ns.viewedMapID then
		route = ns.guide
	elseif ns.db.routeMode ~= "off" then
		route = ns.BuildRoute(ns.viewedMapID, before)
	end
	if not route then
		return
	end
	if not (EnsureOverlay() and Tie()) then
		route = nil
		return
	end
	ns.route = route
	window:Show()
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
	ns.StopGuide(true)
	ns.db.routeMode = mode
	ns.UpdateRoute(true)
	local L = ns.L
	if mode == "off" then
		ns.Print(L.chat.routeOff)
	elseif not ns.db.mapIcons then
		ns.Print(L.chat.routeUnseen)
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
	ns.StopGuide(true)
	ns.db.routeKind = kind
	if ns.db.routeMode == "kind" then
		ns.UpdateRoute()
	end
	local L = ns.L
	if ns.db.routeMode ~= "kind" then
		ns.Print(L.chat.kindChosen:format(KindName(kind)))
	elseif not ns.db.mapIcons then
		ns.Print(L.chat.routeUnseen)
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
	if ns.guide or ns.db.routeMode ~= "off" then
		ns.UpdateRoute()
	end
end)

-- Another zone, another way in: the route is planned again from there.
ns.OnMessage("PlayerZoneChanged", function()
	ns.UpdateRoute(true)
end)
