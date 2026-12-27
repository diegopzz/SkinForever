-- Routes and minimap icons.
local W, ns = WOW_STUB.world, NS
local HBD = LibStub("HereBeDragons-2.0")

local function length(x, y, route)
	local total = 0
	for _, stop in ipairs(route) do
		total = total + ((stop.x - x) ^ 2 + (stop.y - y) ^ 2) ^ 0.5
		x, y = stop.x, stop.y
	end
	return total
end

-- Nearest neighbour, written out again here as the reference the planner must not fall behind.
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

-- Counts the places a route crosses itself. Segments that share an end do not count.
local function crossings(route, startX, startY)
	local function crosses(ax, ay, bx, by, cx, cy, dx, dy)
		local denominator = (bx - ax) * (dy - cy) - (by - ay) * (dx - cx)
		if denominator == 0 then
			return false
		end
		local t = ((cx - ax) * (dy - cy) - (cy - ay) * (dx - cx)) / denominator
		local u = ((cx - ax) * (by - ay) - (cy - ay) * (bx - ax)) / denominator
		return t > 0.000001 and t < 0.999999 and u > 0.000001 and u < 0.999999
	end
	local points = { { x = startX, y = startY } }
	for _, stop in ipairs(route) do
		points[#points + 1] = stop
	end
	local count = 0
	for index = 1, #points - 1 do
		for other = index + 2, #points - 1 do
			local a, b, c, d = points[index], points[index + 1], points[other], points[other + 1]
			if crosses(a.x, a.y, b.x, b.y, c.x, c.y, d.x, d.y) then
				count = count + 1
			end
		end
	end
	return count
end
CROSSINGS = crossings

local function stop(x, y)
	return { x = x, y = y }
end

TEST("a route starts where the character stands and is never longer than nearest-first", function()
	local startX, startY = 0, 0.5
	-- Found by a search, and checked against this very planner: nearest-first crosses itself here.
	local stops = { stop(0.05, 0.8), stop(0.1, 0.3), stop(0.25, 0.15), stop(0.35, 0.7), stop(0.95, 0.25) }
	local reference = nearestFirst(stops, startX, startY)
	EQUAL(crossings(reference, startX, startY), 1, "nearest-first alone crosses itself once on these stops")
	local route = ns.OrderRoute(stops, startX, startY, 8)
	EQUAL(#route, 5, "every stop is visited")
	CHECK(length(startX, startY, route) < length(startX, startY, reference) - 0.3, "shorter than the nearest-first order")
	EQUAL(crossings(route, startX, startY), 0, "and it does not cross itself")
	local seen = {}
	for _, s in ipairs(route) do
		seen[s] = true
	end
	for _, s in ipairs(stops) do
		CHECK(seen[s], "stops are the very tables given, none invented")
	end
	local short = ns.OrderRoute(stops, startX, startY, 2)
	EQUAL(#short, 2, "a stop limit is honoured")
	EQUAL(crossings(short, startX, startY), 0, "the short route does not cross itself either")
	EQUAL(#ns.OrderRoute({}, startX, startY, 8), 0, "no stops, no route")
end)

local function same(x1, y1, x2, y2)
	return math.abs(x1 - x2) < 0.00001 and math.abs(y1 - y2) < 0.00001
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

-- The add-on's button on the world map.
function MAP_BUTTON()
	return ns.mapButton
end

-- The control the settings page has for a setting: what it shows, and what it says to the mouse.
function OPTION_CONTROL(key)
	for _, control in ipairs(WOW_STUB.options.controls) do
		if control.variable == ns.OPTION[key] then
			return control
		end
	end
end

-- Changes a setting as its control on the page does.
function SET_OPTION(key, value)
	WOW_STUB.SetOption(ns.OPTION[key], value)
end

function SHOWN_IN(mapID)
	local count = 0
	for _, spot in ipairs(ns.zones[mapID].spots) do
		if spot.shown then
			count = count + 1
		end
	end
	return count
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

TEST("a skill route is drawn as one line from the character through its stops", function()
	W.player.skill = 100
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
	WOW_STUB.Zone(1411, 0.4, 0.6)
	OPEN_MAP(1411)
	WOW_STUB.Slash("route skill")
	local route = ns.route
	CHECK(route ~= nil, "a route exists in this zone")
	CHECK(route ~= nil and #route.stops >= 2 and #route.stops <= ns.db.routeStops, "two stops at least, the stop limit at most")
	CHECK(route ~= nil and same(route.startX, route.startY, 0.4, 0.6), "it begins where the character stands")
	CHECK(route ~= nil and route.mode == "skill", "in skill mode")
	for _, s in ipairs(route.stops or {}) do
		CHECK(s.shown and s.skinnable > 0, "every stop can be skinned")
	end
	EQUAL(OPTION_CONTROL("routeMode"):Text(), ns.L.options.routeSkill, "the settings page's dropdown shows the mode")
	WOW_STUB.Tick(0.1)
	local legs, outlines = drawnLegs()
	EQUAL(#legs, #route.stops, "one leg per stop")
	EQUAL(outlines, #route.stops, "each leg has its dark outline")
	CHECK(isOnePath(legs, 0.4, 0.6, route.stops), "the legs join up from the character to every stop")
	CHECK(WOW_STUB.chat[#WOW_STUB.chat]:find(ns.L.chat.routeSkill, 1, true), "confirmed in chat")
end)

TEST("each line of the route runs from one frame the map library keeps at a place of the route to the next, cut off at the window's edge", function()
	local zone, route = WorldMapFrame:GetMapID(), ns.route
	CHECK(route ~= nil and #route.stops >= 2, "a route with two areas at least")
	local lines = innerLines()
	EQUAL(#lines, #route.stops, "one line per area")
	local x, y = route.startX, route.startY
	for index, line in ipairs(lines) do
		local stop = route.stops[index]
		CHECK(tiedTo(line.startPoint, zone, x, y), "line " .. index .. " sets out from " .. x .. ", " .. y)
		CHECK(tiedTo(line.endPoint, zone, stop.x, stop.y), "line " .. index .. " ends at area " .. index)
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

	-- The library lets go of the frame of the last area: the line to it is not drawn, the rest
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

TEST("switching the route off removes the line; leather mode picks the best leather", function()
	WOW_STUB.Slash("route off")
	EQUAL(ns.route, nil, "no route")
	EQUAL(#drawnLegs(), 0, "and no line left on the map")
	WOW_STUB.Slash("ruta cuero")
	local route = ns.route
	CHECK(route ~= nil and route.mode == "leather", "leather mode, also by its Spanish name")
	EQUAL(route and route.tier, ns.RouteTier(ns.zones[1411]), "with the leather chosen automatically")
	EQUAL(OPTION_CONTROL("routeMode"):Text(), ns.L.options.routeLeather, "the settings page's dropdown shows the mode")
	EQUAL(OPTION_CONTROL("routeLeather"):Text(), ns.L.options.leatherAuto, "and the leather's shows the automatic choice")
	EQUAL(ns.db.routeLeather, "auto", "still on automatic")
	-- The leather is chosen on the page as the command chooses it, and the chat says the same.
	SET_OPTION("routeLeather", "rugged")
	EQUAL(ns.db.routeLeather, "rugged", "the page writes the setting")
	EQUAL(OPTION_CONTROL("routeLeather"):Text(), ns.L.leather.rugged, "and its dropdown shows it")
	CHECK(table.concat(WOW_STUB.chat, "\n", #WOW_STUB.chat):find(ns.L.routeNone, 1, true), "nothing of that leather here: said in chat, as the command says it")
	SET_OPTION("routeLeather", "auto")
	EQUAL(ns.db.routeLeather, "auto", "and back")
end)

TEST("a leather route can go for any one leather", function()
	W.player.skill = 300
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
	for _, tier in ipairs({ "light", "medium", "heavy", "thick", "rugged" }) do
		local found = nil
		for _, mapID in ipairs(ns.zoneIDs) do
			if #ns.RouteCandidates(ns.zones[mapID], "leather", tier) > 0 then
				found = mapID
				break
			end
		end
		CHECK(found ~= nil, "some zone has " .. tier .. " leather to skin")
		OPEN_MAP(found)
		WOW_STUB.Slash("leather " .. tier)
		CHECK(ns.route ~= nil and ns.route.tier == tier, "the route goes for " .. tier)
		for _, s in ipairs(ns.route.stops or {}) do
			local has = false
			for _, entry in ipairs(s.rows) do
				if entry.status == "ok" and entry.creature.tier == tier then
					has = true
				end
			end
			CHECK(has, "each stop holds creatures of that leather")
		end
	end
	EQUAL(ns.db.routeLeather, "rugged", "remembered")
end)

-- A zone with at least `least` areas worth a stop in a skill route: one to draw a route in.
local function ROUTE_ZONE(least)
	for _, mapID in ipairs(ns.zoneIDs) do
		if #ns.RouteCandidates(ns.zones[mapID], "skill") >= least then
			return mapID
		end
	end
end

-- The character with a skinning skill of 100, standing in a zone of twelve areas to route
-- through, with its map open and a skill route drawn: the zone, and the route.
local function skillRoute()
	W.player.skill = 100
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
	local zone = ROUTE_ZONE(12)
	CHECK(zone ~= nil, "a zone with twelve areas to route through")
	WOW_STUB.Zone(zone, 0.4, 0.6)
	OPEN_MAP(zone)
	WOW_STUB.Slash("route skill")
	local route = ns.route
	CHECK(route ~= nil and #route.stops >= 3, "a route of three areas at least")
	return zone, route
end

-- The areas of `stops` after the first that are not reached from `first`, in their order: what
-- is left of the route once the character stands in its first area.
local function restAfterFirst(stops, first)
	local rest = {}
	for index = 2, #stops do
		local dx, dy = stops[index].x - first.x, stops[index].y - first.y
		if dx * dx + dy * dy > 0.03 * 0.03 then
			rest[#rest + 1] = stops[index]
		end
	end
	return rest
end

-- A place of the zone to walk to where no area of the route is reached on the way.
local function walkTo(stops)
	local choices = { { 0.45, 0.55 }, { 0.35, 0.65 }, { 0.6, 0.4 }, { 0.3, 0.3 }, { 0.7, 0.75 } }
	for _, place in ipairs(choices) do
		local clear = true
		for _, stop in ipairs(stops) do
			local dx, dy = stop.x - place[1], stop.y - place[2]
			if dx * dx + dy * dy <= 0.03 * 0.03 then
				clear = false
			end
		end
		if clear then
			return place[1], place[2]
		end
	end
	error("nowhere of the zone lies clear of the route")
end

TEST("the line sets out from where the character stands now; walking on leaves the order of the areas", function()
	local zone, planned = skillRoute()
	local x, y = walkTo(planned.stops)
	-- Walking on with the map open: before, the line stayed where the route had been planned.
	WOW_STUB.Zone(zone, x, y)
	WOW_STUB.Tick(0.1)
	CHECK(ns.route == planned, "the route is not planned again")
	WOW_STUB.Tick(0.6, 2)
	local legs = drawnLegs()
	CHECK(isOnePath(legs, x, y, ns.route.stops), "the line begins where the character is now")
	for index, stop in ipairs(planned.stops) do
		EQUAL(ns.route.stops[index], stop, "area " .. index .. " is the same, in the same place")
	end
	WOW_STUB.Slash("route off")
end)

TEST("an area the character reaches leaves the route, and the rest keep their order", function()
	local zone, planned = skillRoute()
	local first = planned.stops[1]
	local rest = restAfterFirst(planned.stops, first)
	CHECK(#rest >= 1, "another area lies farther on")
	-- The character comes to the middle of the first area.
	WOW_STUB.Zone(zone, first.x, first.y)
	WOW_STUB.Tick(0.6, 2)
	local after = ns.route
	CHECK(after ~= nil and after ~= planned, "the route is made again")
	for index, stop in ipairs(rest) do
		if index <= ns.db.routeStops then
			EQUAL(after.stops[index], stop, "the area that was " .. index + 1 .. " is now " .. index)
		end
	end
	for _, stop in ipairs(after.stops) do
		CHECK(stop ~= first, "the area reached is not a stop any more")
		CHECK(not ns.SpotReached(stop), "nor is any area the character stands in")
	end
	CHECK(same(after.startX, after.startY, first.x, first.y), "planned again from where the character stands")
	local open = 0
	for _, spot in ipairs(ns.RouteCandidates(ns.zones[zone], "skill")) do
		local dx, dy = spot.x - first.x, spot.y - first.y
		if dx * dx + dy * dy > 0.03 * 0.03 then
			open = open + 1
		end
	end
	EQUAL(#after.stops, math.min(ns.db.routeStops, open), "as long as the stop limit, with new areas added for the one left behind")
	WOW_STUB.Tick(0.1)
	CHECK(isOnePath(drawnLegs(), first.x, first.y, after.stops), "and the line begins there")
	WOW_STUB.Slash("route off")
end)

TEST("a skill point, or another setting changed, does not make the line jump", function()
	local _, planned = skillRoute()
	local kept = {}
	for index, stop in ipairs(planned.stops) do
		kept[stop] = index
	end
	W.player.skill = 101
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
	local after = ns.route
	CHECK(after ~= nil and after ~= planned, "the route is made again")
	local last = 0
	for _, stop in ipairs(after.stops) do
		if kept[stop] then
			CHECK(kept[stop] > last, "area " .. kept[stop] .. " keeps its place after " .. last)
			last = kept[stop]
		end
	end
	CHECK(last > 0, "most of the route is the one that was drawn")
	SET_OPTION("minimap", false)
	SET_OPTION("minimap", true)
	local again = ns.route
	local order = {}
	for index, stop in ipairs(again.stops) do
		order[stop] = index
	end
	last = 0
	for _, stop in ipairs(after.stops) do
		if order[stop] then
			CHECK(order[stop] > last, "a setting changed: area " .. order[stop] .. " keeps its place")
			last = order[stop]
		end
	end
	W.player.skill = 100
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
	WOW_STUB.Slash("route off")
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
	EQUAL(#anew.stops, #expected, "as many areas as the planner orders")
	for index, stop in ipairs(expected) do
		EQUAL(anew.stops[index], stop, "area " .. index .. " as the planner orders them")
	end
	WOW_STUB.Slash("route off")
end)

TEST("the route does not lead into the area the character stands in", function()
	W.player.skill = 100
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
	local zone = ROUTE_ZONE(12)
	local candidates = ns.RouteCandidates(ns.zones[zone], "skill")
	local standing = candidates[1]
	WOW_STUB.Zone(zone, standing.x, standing.y)
	OPEN_MAP(zone)
	WOW_STUB.Slash("route skill")
	CHECK(ns.route ~= nil and #ns.route.stops >= 1, "a route")
	for _, stop in ipairs(ns.route.stops) do
		CHECK(stop ~= standing and not ns.SpotReached(stop), "no stop is the area the character stands in")
	end
	CHECK(same(ns.route.startX, ns.route.startY, standing.x, standing.y), "planned from where the character stands")
	WOW_STUB.Slash("route off")
end)

TEST("in a capital the map stays put, and the route outside is drawn when that zone's map opens", function()
	local capital, exit = nil, nil
	for id, e in pairs(ns.CapitalExits) do
		if e[1] == 1411 then
			capital, exit = id, e
		end
	end
	CHECK(capital ~= nil, "a capital opens onto Durotar")
	WOW_STUB.Zone(capital, 0.5, 0.5)
	WOW_STUB.Slash("route off")
	OPEN_MAP(capital)
	WOW_STUB.Slash("route skill")
	EQUAL(WorldMapFrame:GetMapID(), capital, "the map did not jump to another zone")
	EQUAL(ns.route, nil, "there is no route inside the city")
	-- The zone outside opens as any zone does, from a link in chat; then its route is drawn.
	CHECK(ns.OpenZone(1411), "the zone outside opens")
	EQUAL(WorldMapFrame:GetMapID(), 1411, "the zone outside")
	WOW_STUB.Tick(0.1)
	CHECK(ns.route ~= nil, "the route of that zone is drawn")
	CHECK(ns.route ~= nil and same(ns.route.startX, ns.route.startY, exit[2], exit[3]), "beginning at the city's gate")
	WOW_STUB.Slash("route off")
end)

TEST("a capital with areas of its own, Stormwind, shows them and keeps its route inside the city", function()
	-- Which capitals have areas follows from the tables: the pages of Wowhead's database place
	-- beasts in Stormwind, and the builder keeps what the pages place in a capital.
	local withAreas = {}
	for id in pairs(ns.CapitalExits) do
		if ns.zones[id] and #ns.zones[id].spots > 0 then
			withAreas[#withAreas + 1] = id
		end
	end
	table.sort(withAreas)
	EQUAL(table.concat(withAreas, ","), "1453,1456,1457,1458", "Stormwind, Thunder Bluff, Darnassus and Undercity; not Orgrimmar nor Ironforge")
	local capital, exit = 1453, ns.CapitalExits[1453]
	CHECK(exit ~= nil and exit[1] == 1429, "Stormwind opens onto Elwynn Forest")
	W.player.skill = 400
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
	WOW_STUB.Zone(capital, 0.1, 0.1)
	WOW_STUB.Slash("route off")
	OPEN_MAP(capital)
	EQUAL(WorldMapFrame:GetMapID(), capital, "the map stays on the city")
	local placed = 0
	for _, pin in ipairs(WorldMapFrame.pins) do
		if pin.icon and pin.icon.spot then
			placed = placed + 1
			EQUAL(pin.icon.spot.mapID, capital, "every icon belongs to the city")
		end
	end
	EQUAL(placed, #ns.zones[capital].spots, "one icon for each of the city's areas")
	CHECK(placed > 10, "the city has areas of its own: " .. placed)
	-- The route on the city's map is the city's, planned from where the character stands.
	WOW_STUB.Slash("route skill")
	CHECK(ns.route ~= nil, "a route inside the city")
	EQUAL(ns.route and ns.route.mapID, capital, "the city's")
	CHECK(same(ns.route.startX, ns.route.startY, 0.1, 0.1), "planned from where the character stands, not from a gate")
	for _, stop in ipairs(ns.route.stops) do
		EQUAL(stop.mapID, capital, "every stop is in the city")
	end
	-- So is the next stop of the closed-map command.
	WOW_STUB.Slash("siguiente")
	EQUAL(ns.db.waypoint and ns.db.waypoint.mapID, capital, "the waypoint is in the city")
	WOW_STUB.Slash("parar")
	WOW_STUB.Slash("route off")
	-- The zone outside opens as any zone does; its route begins at the city's gate, as before.
	CHECK(ns.OpenZone(1429), "the zone outside opens")
	WOW_STUB.Slash("route skill")
	CHECK(ns.route ~= nil and ns.route.mapID == 1429, "the route of that zone is drawn")
	CHECK(ns.route ~= nil and same(ns.route.startX, ns.route.startY, exit[2], exit[3]), "beginning at the city's gate")
	WOW_STUB.Slash("route off")
end)

TEST("minimap icons show the spots of the zone the character stands in", function()
	W.player.skill = 100
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
	ns.db.minimap = true
	local spot = ns.zones[1411].spots[1]
	WOW_STUB.Zone(1411, spot.x, spot.y)
	local function census(mapID)
		local mine, others = 0, 0
		for icon, data in pairs(ns.Pins.minimapPins) do
			if data.uiMapID == mapID then
				mine = mine + 1
				local x, y = HBD:GetZoneCoordinatesFromWorldInstance(data.x, data.y, data.instanceID, mapID)
				CHECK(same(x, y, icon.spot.x, icon.spot.y), "each icon is at its spot")
			else
				others = others + 1
			end
		end
		return mine, others
	end
	local mine, others = census(1411)
	EQUAL(mine, SHOWN_IN(1411), "one icon per shown spot of the zone")
	EQUAL(others, 0, "and none of any other zone")
	WOW_STUB.Tick(2.2, 3)
	local mine, near = 0, 0
	for icon, data in pairs(ns.Pins.minimapPins) do
		if data.uiMapID == 1411 then
			local dx, dy = (icon.spot.x - spot.x) * 4000, (icon.spot.y - spot.y) * 3000
			local within = (dx * dx + dy * dy) ^ 0.5 <= 210
			EQUAL(icon:IsShown(), within, "shown exactly when within reach of the minimap")
			if icon.spot == spot then
				near = near + 1
			end
		end
	end
	EQUAL(near, 1, "the spot under the character has its icon")
	local other = ns.zoneIDs[3]
	WOW_STUB.Zone(other, 0.5, 0.5)
	local mine, others = census(other)
	EQUAL(mine, SHOWN_IN(other), "after moving: the new zone's spots")
	EQUAL(others, 0, "and nothing left of the old one")
	WOW_STUB.Slash("minimapa")
	local left = 0
	for _ in pairs(ns.Pins.minimapPins) do
		left = left + 1
	end
	EQUAL(left, 0, "the command switches them off")
	CHECK(not ns.db.minimap, "and remembers it")
	WOW_STUB.Slash("minimap")
end)

TEST("with the icons switched off, nothing is on the minimap and no route is drawn, and the commands say why", function()
	local zone = ROUTE_ZONE(12)
	CHECK(zone ~= nil, "a zone with a route in it")
	WOW_STUB.Zone(zone, 0.4, 0.6)
	OPEN_MAP(zone)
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
	CHECK(WOW_STUB.chat[#WOW_STUB.chat]:find(ns.L.chat.routeUnseen, 1, true), "said: the icons are off")
	WOW_STUB.Slash("cuero")
	-- The leather's command only chooses the leather; the route's mode is the skill's still.
	CHECK(WOW_STUB.chat[#WOW_STUB.chat]:find(ns.L.chat.routeUnseen, 1, true), "choosing a leather says the same")
	WOW_STUB.Slash("minimap")
	CHECK(not ns.db.minimap, "the minimap's own switch is off")
	WOW_STUB.Slash("minimap")
	CHECK(ns.db.minimap, "and on again")
	CHECK(WOW_STUB.chat[#WOW_STUB.chat]:find(ns.L.chat.minimapUnseen, 1, true), "said: nothing is on the minimap while the icons are off")

	-- The icons back, and with them the minimap's icons and the route its mode asks for.
	WOW_STUB.Slash("map")
	CHECK(ns.db.mapIcons, "the icons are on")
	CHECK(WOW_STUB.chat[#WOW_STUB.chat]:find(ns.L.chat.mapShown, 1, true), "said in chat")
	onMinimap = 0
	for _ in pairs(ns.Pins.minimapPins) do
		onMinimap = onMinimap + 1
	end
	CHECK(onMinimap > 0, "the icons are on the minimap again")
	CHECK(ns.route ~= nil and ns.route.mode == "skill", "the route is drawn again, as its mode was left")
	CHECK(#drawnLegs() > 0, "its line on the map")
	WOW_STUB.Slash("route off")
end)
