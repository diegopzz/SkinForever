-- Routes: a line on the zone map through the patches worth visiting, to raise the skill or for
-- one kind of node. The planner itself is Skin Forever's to the letter, which its own scenarios
-- test against nearest-first; here it is checked that it is wired in, and what is the gathering
-- add-ons' own.
local W, ns = WOW_STUB.world, NS
local L = ns.L

local function same(x1, y1, x2, y2)
	return math.abs(x1 - x2) < 0.00001 and math.abs(y1 - y2) < 0.00001
end

local function length(x, y, route)
	local total = 0
	for _, stop in ipairs(route) do
		total = total + ((stop.x - x) ^ 2 + (stop.y - y) ^ 2) ^ 0.5
		x, y = stop.x, stop.y
	end
	return total
end

local function nearestFirst(stops, x, y)
	local remaining, route = {}, {}
	for index = 1, #stops do
		remaining[index] = stops[index]
	end
	while #remaining > 0 do
		local best, bestDistance = 1, math.huge
		for index = 1, #remaining do
			local distance = ((remaining[index].x - x) ^ 2 + (remaining[index].y - y) ^ 2) ^ 0.5
			if distance < bestDistance then
				best, bestDistance = index, distance
			end
		end
		local stop = table.remove(remaining, best)
		route[#route + 1] = stop
		x, y = stop.x, stop.y
	end
	return route
end

-- The route's lines that are on screen, as legs in zone coordinates. Each end of a line is tied
-- to a frame the map library keeps at the line's place, so the end is read from where the
-- library has that frame.
local function drawnLegs()
	local legs, outlines = {}, 0
	for _, line in ipairs(WOW_STUB.frames) do
		if line.kind == "Line" and line:IsVisible() and line.startPoint and line.endPoint then
			if line.thickness == 2 then
				local x1, y1 = WOW_STUB.Placed(line.startPoint[2])
				local x2, y2 = WOW_STUB.Placed(line.endPoint[2])
				CHECK(x1 and x2, "both ends of the line are frames the library has on the map")
				legs[#legs + 1] = { x1 = x1, y1 = y1, x2 = x2, y2 = y2 }
			else
				outlines = outlines + 1
			end
		end
	end
	return legs, outlines
end

-- The route's inner lines, in the order its legs were drawn: two pixels thick, where the dark
-- outline under each is five.
local function innerLines()
	local found = {}
	for _, line in ipairs(WOW_STUB.frames) do
		if line.kind == "Line" and line.thickness == 2 and line.startPoint and line.endPoint then
			found[#found + 1] = line
		end
	end
	return found
end

-- Whether an end of a line is tied to a frame the map library keeps at (x, y) of `mapID`: to the
-- centre of that frame, with no offset, as the client takes a line's end.
local function tiedTo(at, mapID, x, y)
	local knot = at[2]
	if at[1] ~= "CENTER" or at[3] ~= 0 or at[4] ~= 0 then
		return false
	end
	local data = knot and ns.Pins.worldmapPins[knot]
	if not (data and data.uiMapID == mapID) then
		return false
	end
	local px, py = WOW_STUB.Placed(knot)
	return px ~= nil and same(px, py, x, y)
end

-- True when the legs form one unbroken path from (x, y) through every stop, in some order.
local function isOnePath(legs, x, y, stops)
	local left, used = {}, {}
	for index, stop in ipairs(stops) do
		left[index] = stop
	end
	for _ = 1, #legs do
		local found = false
		for index, leg in ipairs(legs) do
			if not used[index] and same(leg.x1, leg.y1, x, y) then
				local ends, endsAt = false, nil
				for position, stop in ipairs(left) do
					if same(leg.x2, leg.y2, stop.x, stop.y) then
						ends, endsAt = true, position
					end
				end
				CHECK(ends, "the leg ends at a stop of the route")
				if ends then
					table.remove(left, endsAt)
				end
				used[index] = true
				x, y, found = leg.x2, leg.y2, true
				break
			end
		end
		if not found then
			return false
		end
	end
	return #left == 0
end

-- A zone with at least `least` patches shown whose best node the character can gather: one to
-- draw a route in.
local function routeZone(least)
	for _, mapID in ipairs(ns.zoneIDs) do
		local count = 0
		for _, spot in ipairs(ns.zones[mapID].spots) do
			if spot.shown and spot.best then
				count = count + 1
			end
		end
		if count >= least then
			return mapID
		end
	end
end
ROUTE_ZONE = routeZone

TEST("the planner's route is never longer than nearest-first, and visits every stop", function()
	local stops = { { x = 0.05, y = 0.8 }, { x = 0.1, y = 0.3 }, { x = 0.25, y = 0.15 }, { x = 0.35, y = 0.7 }, { x = 0.95, y = 0.25 } }
	local startX, startY = 0, 0.5
	local route = ns.OrderRoute(stops, startX, startY, 8)
	EQUAL(#route, 5, "every stop is visited")
	CHECK(length(startX, startY, route) <= length(startX, startY, nearestFirst(stops, startX, startY)), "never longer than nearest-first")
	EQUAL(#ns.OrderRoute(stops, startX, startY, 2), 2, "a stop limit is honoured")
	EQUAL(#ns.OrderRoute({}, startX, startY, 8), 0, "no stops, no route")
end)

TEST("a skill route is drawn as one line from the character through the hardest patches it can gather", function()
	local before = SKILL(100)
	local zone = routeZone(12)
	CHECK(zone ~= nil, "a zone with patches to route through")
	WOW_STUB.Zone(zone, 0.4, 0.6)
	OPEN_MAP(zone)
	WOW_STUB.Slash("route skill")
	local route = ns.route
	CHECK(route ~= nil, "a route exists in this zone")
	CHECK(route ~= nil and #route.stops >= 2 and #route.stops <= ns.db.routeStops, "two stops at least, the stop limit at most")
	CHECK(route ~= nil and same(route.startX, route.startY, 0.4, 0.6), "it begins where the character stands")
	EQUAL(route and route.mode, "skill", "in skill mode")
	EQUAL(route and route.mapID, zone, "for the zone on screen")
	for _, stop in ipairs(route.stops or {}) do
		CHECK(stop.shown and stop.best ~= nil, "every stop holds a node the character can gather")
		CHECK(stop.best.required <= 100, "the node it goes for is within the skill")
	end
	-- The best candidates are the patches whose hardest gatherable node takes most skill: the
	-- first stop of the route is never below the last in what it teaches.
	local candidates = ns.RouteCandidates(ns.zones[zone], "skill")
	CHECK(#candidates >= 2 and candidates[1].best.required >= candidates[#candidates].best.required, "the patches that teach most come first")
	EQUAL(OPTION_CONTROL("routeMode"):Text(), L.options.routeSkill, "the settings page's dropdown shows the mode")
	WOW_STUB.Tick(0.1)
	local legs, outlines = drawnLegs()
	EQUAL(#legs, #route.stops, "one leg per stop")
	EQUAL(outlines, #route.stops, "each leg has its dark outline")
	CHECK(isOnePath(legs, 0.4, 0.6, route.stops), "the legs join up from the character to every stop")
	CHECK(SAID(#WOW_STUB.chat - 1)[1] == L.chat.routeSkill, "confirmed in chat")
	SKILL(before)
end)

TEST("each line of the route runs from one frame the map library keeps at a place of the route to the next, cut off at the window's edge", function()
	local zone, route = WorldMapFrame:GetMapID(), ns.route
	CHECK(route ~= nil and #route.stops >= 2, "a route with two patches at least")
	local lines = innerLines()
	EQUAL(#lines, #route.stops, "one line per patch")
	local x, y = route.startX, route.startY
	for index, line in ipairs(lines) do
		local stop = route.stops[index]
		CHECK(tiedTo(line.startPoint, zone, x, y), "line " .. index .. " sets out from " .. x .. ", " .. y)
		CHECK(tiedTo(line.endPoint, zone, stop.x, stop.y), "line " .. index .. " ends at patch " .. index)
		x, y = stop.x, stop.y
	end
	-- The ring of the start is a texture, anchored as any region is: on the frame the first line
	-- sets out from, at its centre.
	local overlay = lines[1].parent
	local ring, at = overlay.regions[1], overlay.regions[1].points[1]
	CHECK(ring.kind == "Texture" and at and at[1] == "CENTER" and at[2] == lines[1].startPoint[2] and (at[4] or 0) == 0 and (at[5] or 0) == 0,
		"the ring of the start is on its frame")
	-- On a frame the size of the map's window that cuts off at its own edges what lies under it,
	-- past them: a line to a place out of view ends at the edge, as the client's own pins do.
	local window = overlay.parent
	EQUAL(window.allPoints, WorldMapFrame.ScrollContainer, "as large as the map's window")
	EQUAL(window.clipsChildren, true, "cutting its children off at its edges")
	EQUAL(overlay.allPoints, window, "the lines' frame fills it")

	-- The library lets go of the frame of the last patch: the line to it is not drawn, the rest
	-- are; a knot the library has let go of is nowhere.
	local last = lines[#lines].endPoint[2]
	for index = #WorldMapFrame.pins, 1, -1 do
		if WorldMapFrame.pins[index].icon == last then
			WorldMapFrame:RemovePin(WorldMapFrame.pins[index])
		end
	end
	CHECK(not last:IsShown(), "the library hid the frame")
	WOW_STUB.Tick(0.1)
	CHECK(not lines[#lines]:IsShown(), "the line to it is not drawn")
	CHECK(lines[1]:IsShown(), "the others still are")
	-- On any change of the map the library sets every icon again: the line is back with it.
	WorldMapFrame:RefreshProviders()
	WOW_STUB.Tick(0.1)
	CHECK(lines[#lines]:IsShown(), "the line is back")
end)

TEST("switching the route off removes the line; a kind route follows the best kind there is", function()
	WOW_STUB.Slash("route off")
	EQUAL(ns.route, nil, "no route")
	EQUAL(#drawnLegs(), 0, "and no line left on the map")
	EQUAL(SAID(#WOW_STUB.chat - 1)[1], L.chat.routeOff, "said in chat")
	local zone = ROUTE_ZONE(12)
	local expected = ns.RouteKind(ns.zones[zone])
	CHECK(expected ~= nil, "a best kind in the zone")
	WOW_STUB.Slash("ruta tipo")
	local route = ns.route
	CHECK(route ~= nil and route.mode == "kind", "kind mode, also by its Spanish name")
	EQUAL(route and route.kind, expected, "with the kind chosen automatically")
	EQUAL(OPTION_CONTROL("routeMode"):Text(), L.profession.routeKind, "the settings page's dropdown shows the mode")
	EQUAL(OPTION_CONTROL("routeKind"):Text(), L.options.kindAuto, "and the kind's dropdown shows the automatic choice")
	EQUAL(ns.db.routeKind, "auto", "still on automatic")
	CHECK(SAID(#WOW_STUB.chat - 1)[1] == L.chat.routeKind:format(ns.NodeName(ns.nodes[expected])), "confirmed in chat, naming the kind")

	-- The kind is chosen on the page as the command chooses it, and the chat says the same.
	local elsewhere = nil
	for kindID, node in pairs(ns.nodes) do
		if #ns.RouteCandidates(ns.zones[zone], "kind", kindID) == 0 then
			elsewhere = kindID
		end
	end
	CHECK(elsewhere ~= nil, "a kind this zone has no patch of")
	SET_OPTION("routeKind", tostring(elsewhere))
	EQUAL(ns.db.routeKind, elsewhere, "the page writes the setting")
	EQUAL(OPTION_CONTROL("routeKind"):Text(), ns.NodeName(ns.nodes[elsewhere]) .. "  (" .. ns.nodes[elsewhere].required .. ")", "and its dropdown shows it")
	EQUAL(ns.route, nil, "no route for a kind the zone has not")
	CHECK(SAID(#WOW_STUB.chat - 1)[1] == L.routeNone, "said in chat, as the command says it")
	SET_OPTION("routeKind", "auto")
	EQUAL(ns.db.routeKind, "auto", "and back")
	CHECK(ns.route ~= nil and ns.route.kind == expected, "the automatic route is back")
end)

TEST("a kind route can go for any one kind of node the zone has", function()
	local before = SKILL(300)
	EQUAL(ns.db.routeMode, "kind", "in kind mode")
	local checked = 0
	for _, node in ipairs(EVERY_KIND()) do
		local found = nil
		for _, mapID in ipairs(ns.zoneIDs) do
			if #ns.RouteCandidates(ns.zones[mapID], "kind", node.id) > 0 then
				found = mapID
				break
			end
		end
		if found and node.required <= 300 then
			OPEN_MAP(found)
			WOW_STUB.Slash("kind " .. ns.NodeName(node))
			CHECK(ns.route ~= nil and ns.route.kind == node.id, "the route goes for " .. node.name)
			for _, stop in ipairs(ns.route.stops or {}) do
				local has = false
				for _, entry in ipairs(stop.rows) do
					if entry.status == "ok" and entry.node.id == node.id then
						has = true
					end
				end
				CHECK(has, "each stop holds that kind of node")
			end
			checked = checked + 1
		end
	end
	CHECK(checked >= 10, "many kinds were routed")
	WOW_STUB.Slash("route off")
	SKILL(before)
end)

-- The character with a skill of 100, standing in a zone of twelve patches to route through,
-- with its map open and a skill route drawn: the zone, the route, and the skill there was before.
local function skillRoute()
	local before = SKILL(100)
	local zone = ROUTE_ZONE(12)
	CHECK(zone ~= nil, "a zone with twelve patches to route through")
	WOW_STUB.Zone(zone, 0.4, 0.6)
	OPEN_MAP(zone)
	WOW_STUB.Slash("route skill")
	local route = ns.route
	CHECK(route ~= nil and #route.stops >= 3, "a route of three patches at least")
	return zone, route, before
end

-- Whether `spot` lies farther than a reached patch from (x, y).
local function beyond(spot, x, y)
	local dx, dy = spot.x - x, spot.y - y
	return dx * dx + dy * dy > 0.012 * 0.012
end

-- A place of the zone to walk to where no patch of the route is reached on the way.
local function walkTo(stops)
	local choices = { { 0.45, 0.55 }, { 0.35, 0.65 }, { 0.6, 0.4 }, { 0.3, 0.3 }, { 0.7, 0.75 } }
	for _, place in ipairs(choices) do
		local clear = true
		for _, stop in ipairs(stops) do
			if not beyond(stop, place[1], place[2]) then
				clear = false
			end
		end
		if clear then
			return place[1], place[2]
		end
	end
	error("nowhere of the zone lies clear of the route")
end

TEST("the line sets out from where the character stands now; walking on leaves the order of the patches", function()
	local zone, planned, before = skillRoute()
	local x, y = walkTo(planned.stops)
	-- Walking on with the map open: before, the line stayed where the route had been planned.
	WOW_STUB.Zone(zone, x, y)
	WOW_STUB.Tick(0.1)
	CHECK(ns.route == planned, "the route is not planned again")
	WOW_STUB.Tick(0.6, 2)
	local legs = drawnLegs()
	CHECK(isOnePath(legs, x, y, ns.route.stops), "the line begins where the character is now")
	for index, stop in ipairs(planned.stops) do
		EQUAL(ns.route.stops[index], stop, "patch " .. index .. " is the same, in the same place")
	end
	WOW_STUB.Slash("route off")
	SKILL(before)
end)

TEST("a patch the character reaches leaves the route, and the rest keep their order", function()
	local zone, planned, before = skillRoute()
	local first = planned.stops[1]
	local rest = {}
	for index = 2, #planned.stops do
		if beyond(planned.stops[index], first.x, first.y) then
			rest[#rest + 1] = planned.stops[index]
		end
	end
	CHECK(#rest >= 1, "another patch lies farther on")
	-- The character comes to the middle of the first patch.
	WOW_STUB.Zone(zone, first.x, first.y)
	WOW_STUB.Tick(0.6, 2)
	local after = ns.route
	CHECK(after ~= nil and after ~= planned, "the route is made again")
	for index, stop in ipairs(rest) do
		if index <= ns.db.routeStops then
			EQUAL(after.stops[index], stop, "the patch that was " .. index + 1 .. " is now " .. index)
		end
	end
	for _, stop in ipairs(after.stops) do
		CHECK(stop ~= first and not ns.SpotReached(stop), "no stop is a patch the character stands in")
	end
	CHECK(same(after.startX, after.startY, first.x, first.y), "planned again from where the character stands")
	local open = 0
	for _, spot in ipairs(ns.RouteCandidates(ns.zones[zone], "skill")) do
		if beyond(spot, first.x, first.y) then
			open = open + 1
		end
	end
	EQUAL(#after.stops, math.min(ns.db.routeStops, open), "as long as the stop limit, with new patches added for the one left behind")
	WOW_STUB.Tick(0.1)
	CHECK(isOnePath(drawnLegs(), first.x, first.y, after.stops), "and the line begins there")
	WOW_STUB.Slash("route off")
	SKILL(before)
end)

TEST("a skill point, or another setting changed, does not make the line jump", function()
	local _, planned, before = skillRoute()
	local kept = {}
	for index, stop in ipairs(planned.stops) do
		kept[stop] = index
	end
	SKILL(101)
	local after = ns.route
	CHECK(after ~= nil and after ~= planned, "the route is made again")
	local last = 0
	for _, stop in ipairs(after.stops) do
		if kept[stop] then
			CHECK(kept[stop] > last, "patch " .. kept[stop] .. " keeps its place after " .. last)
			last = kept[stop]
		end
	end
	CHECK(last > 0, "most of the route is the one that was drawn")
	SET_OPTION("minimap", false)
	SET_OPTION("minimap", true)
	local again, order = ns.route, {}
	for index, stop in ipairs(again.stops) do
		order[stop] = index
	end
	last = 0
	for _, stop in ipairs(after.stops) do
		if order[stop] then
			CHECK(order[stop] > last, "a setting changed: patch " .. order[stop] .. " keeps its place")
			last = order[stop]
		end
	end
	WOW_STUB.Slash("route off")
	SKILL(before)
end)

TEST("the route command plans the route again from where the character stands", function()
	local zone = skillRoute()
	-- Far from where it was planned, the order stays until the character asks for a new one.
	WOW_STUB.Zone(zone, 0.8, 0.2)
	WOW_STUB.Slash("route skill")
	local anew = ns.route
	CHECK(anew ~= nil, "a route")
	CHECK(same(anew.startX, anew.startY, 0.8, 0.2), "planned from where the character stands")
	local expected = ns.OrderRoute(ns.RouteCandidates(ns.zones[zone], "skill"), 0.8, 0.2, ns.db.routeStops)
	EQUAL(#anew.stops, #expected, "as many patches as the planner orders")
	for index, stop in ipairs(expected) do
		EQUAL(anew.stops[index], stop, "patch " .. index .. " as the planner orders them")
	end
	WOW_STUB.Slash("route off")
end)

TEST("the route does not lead into the patch the character stands in", function()
	local before = SKILL(100)
	local zone = ROUTE_ZONE(12)
	local standing = ns.RouteCandidates(ns.zones[zone], "skill")[1]
	WOW_STUB.Zone(zone, standing.x, standing.y)
	OPEN_MAP(zone)
	WOW_STUB.Slash("route skill")
	CHECK(ns.route ~= nil and #ns.route.stops >= 1, "a route")
	for _, stop in ipairs(ns.route.stops) do
		CHECK(stop ~= standing and not ns.SpotReached(stop), "no stop is the patch the character stands in")
	end
	CHECK(same(ns.route.startX, ns.route.startY, standing.x, standing.y), "planned from where the character stands")
	WOW_STUB.Slash("route off")
	SKILL(before)
end)

TEST("in a capital the map stays put, and the route outside is drawn when that zone's map opens", function()
	local before = SKILL(100)
	local capital, exit = nil, nil
	for id, entry in pairs(ns.CapitalExits) do
		if ns.zones[entry[1]] and #ns.zones[entry[1]].spots > 10 then
			capital, exit = id, entry
		end
	end
	CHECK(capital ~= nil, "a capital opens onto a zone with patches")
	WOW_STUB.Zone(capital, 0.5, 0.5)
	OPEN_MAP(capital)
	WOW_STUB.Slash("route skill")
	EQUAL(WorldMapFrame:GetMapID(), capital, "the map did not jump to another zone")
	EQUAL(ns.route, nil, "there is no route inside the city")
	-- The zone outside opens as any zone does, from a link in chat; then its route is drawn.
	CHECK(ns.OpenZone(exit[1]), "the zone outside opens")
	EQUAL(WorldMapFrame:GetMapID(), exit[1], "the zone outside")
	WOW_STUB.Tick(0.1)
	CHECK(ns.route ~= nil, "the route of that zone is drawn")
	CHECK(ns.route ~= nil and same(ns.route.startX, ns.route.startY, exit[2], exit[3]), "beginning at the city's gate")
	WOW_STUB.Slash("route off")
	SKILL(before)
end)

TEST("with the icons switched off, nothing is on the minimap and no route is drawn, and the commands say why", function()
	local before = SKILL(100)
	local zone = routeZone(12)
	CHECK(zone ~= nil, "a zone with a route in it")
	WOW_STUB.Zone(zone, 0.4, 0.6)
	OPEN_MAP(zone)
	SET_OPTION("minimap", true)
	WOW_STUB.Slash("route skill")
	CHECK(ns.route ~= nil, "a route with the icons on")
	CHECK(#drawnLegs() > 0, "and its line on the map")
	local onMinimap = 0
	for _ in pairs(ns.Pins.minimapPins) do
		onMinimap = onMinimap + 1
	end
	CHECK(onMinimap > 0, "and the zone's icons on the minimap")

	-- The icons' own switch, as the command and the settings page set it. Before, the minimap
	-- kept its icons and the route its line, whatever this switch said.
	WOW_STUB.Slash("map")
	CHECK(not ns.db.mapIcons, "the icons are off")
	EQUAL(SAID(#WOW_STUB.chat - 1)[1], L.chat.mapHidden, "said in chat")
	EQUAL(next(ns.Pins.minimapPins), nil, "nothing is left on the minimap")
	EQUAL(ns.route, nil, "no route")
	EQUAL(#drawnLegs(), 0, "and no line")
	local left = 0
	for icon in pairs(ns.Pins.worldmapPins) do
		left = left + 1
	end
	EQUAL(left, 0, "nothing of the add-on's, icons or the route's, is left with the map library")

	-- Asked for again, each says why nothing is drawn.
	WOW_STUB.Slash("route skill")
	EQUAL(ns.db.routeMode, "skill", "the route is switched on")
	EQUAL(ns.route, nil, "and nothing is drawn")
	EQUAL(SAID(#WOW_STUB.chat - 1)[1], L.chat.routeUnseen, "said: the icons are off")
	WOW_STUB.Slash("ruta tipo")
	CHECK(ns.db.routeMode == "kind", "a kind route is switched on")
	EQUAL(SAID(#WOW_STUB.chat - 1)[1], L.chat.routeUnseen, "it says the same")
	WOW_STUB.Slash("kind")
	EQUAL(ns.db.routeKind, "auto", "a kind is chosen")
	EQUAL(SAID(#WOW_STUB.chat - 1)[1], L.chat.routeUnseen, "and choosing one says the same")
	WOW_STUB.Slash("minimap")
	CHECK(not ns.db.minimap, "the minimap's own switch is off")
	WOW_STUB.Slash("minimap")
	CHECK(ns.db.minimap, "and on again")
	EQUAL(SAID(#WOW_STUB.chat - 1)[1], L.chat.minimapUnseen, "said: nothing is on the minimap while the icons are off")

	-- The icons back, and with them the minimap's icons and the route its mode asks for.
	WOW_STUB.Slash("map")
	CHECK(ns.db.mapIcons, "the icons are on")
	EQUAL(SAID(#WOW_STUB.chat - 1)[1], L.chat.mapShown, "said in chat")
	onMinimap = 0
	for _ in pairs(ns.Pins.minimapPins) do
		onMinimap = onMinimap + 1
	end
	CHECK(onMinimap > 0, "the icons are on the minimap again")
	CHECK(ns.route ~= nil and ns.route.mode == "kind", "the route is drawn again, as its mode was left")
	CHECK(#drawnLegs() > 0, "its line on the map")
	WOW_STUB.Slash("route off")
	SKILL(before)
end)
