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

TEST("a line is cropped to the part of the zone on screen", function()
	-- The zone is the square from (0, 0) to (1, 1).
	local function cropped(ax, ay, bx, by, cx, cy, dx, dy)
		local x1, y1, x2, y2 = ns.ClipSegment(ax, ay, bx, by, 0, 1, 0, 1)
		CHECK(x1 ~= nil, "the line meets the zone")
		CHECK(math.abs(x1 - cx) < 0.000001 and math.abs(y1 - cy) < 0.000001, "start " .. x1 .. "," .. y1)
		CHECK(math.abs(x2 - dx) < 0.000001 and math.abs(y2 - dy) < 0.000001, "end " .. x2 .. "," .. y2)
	end
	cropped(0.2, 0.2, 0.8, 0.8, 0.2, 0.2, 0.8, 0.8)
	cropped(0.5, 0.5, 1.5, 1, 0.5, 0.5, 1, 0.75)
	cropped(-0.5, 0.5, 1.5, 1.5, 0, 0.75, 0.5, 1)
	cropped(-1, 0.3, 2, 0.3, 0, 0.3, 1, 0.3)
	cropped(0.3, -1, 0.6, 2, 0.4, 0, 0.5, 1)
	EQUAL(ns.ClipSegment(2, 2, 3, 3, 0, 1, 0, 1), nil, "entirely outside: nothing to draw")
	EQUAL(ns.ClipSegment(-2, 0.5, -1, 0.5, 0, 1, 0, 1), nil, "beside the zone: nothing to draw")
	EQUAL(ns.ClipSegment(1.2, 0.2, 1.4, 0.3, 0, 1, 0, 1), nil, "outside on the right: nothing to draw")
end)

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

-- The route's lines that are on screen, as legs in zone coordinates.
local function drawnLegs()
	local scroll, canvas = WorldMapFrame.ScrollContainer, WorldMapFrame:GetCanvas()
	local right, bottom = scroll:GetWidth() / canvas:GetWidth(), scroll:GetHeight() / canvas:GetHeight()
	local legs, outlines = {}, 0
	for _, line in ipairs(WOW_STUB.frames) do
		if line.kind == "Line" and line:IsVisible() and line.startPoint and line.endPoint then
			local width, height = line.parent:GetWidth(), line.parent:GetHeight()
			local function toZone(px, py)
				return px / width * right, -py / height * bottom
			end
			if line.thickness == 2 then
				local x1, y1 = toZone(line.startPoint[2], line.startPoint[3])
				local x2, y2 = toZone(line.endPoint[2], line.endPoint[3])
				legs[#legs + 1] = { x1 = x1, y1 = y1, x2 = x2, y2 = y2 }
			else
				outlines = outlines + 1
			end
		end
	end
	return legs, outlines
end

local function same(x1, y1, x2, y2)
	return math.abs(x1 - x2) < 0.00001 and math.abs(y1 - y2) < 0.00001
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
