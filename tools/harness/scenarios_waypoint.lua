-- The client's waypoint marker: the arrow follows it, it goes away on arrival, and one that is
-- no longer this add-on's is left alone.
local W, ns = WOW_STUB.world, NS

local PREFIX = ns.C.accent .. ns.L.title .. ":|r "
local ARRIVED = 20 -- in yards: as the add-on counts it

local function same(x1, y1, x2, y2)
	return math.abs(x1 - x2) < 0.000001 and math.abs(y1 - y2) < 0.000001
end

-- The yards between two places of a zone, as the client counts them for the stub's zones.
local function yards(mapID, x1, y1, x2, y2)
	local width, height = C_Map.GetMapWorldSize(mapID)
	return (((x2 - x1) * width) ^ 2 + ((y2 - y1) * height) ^ 2) ^ 0.5
end

local function place()
	local zone = ns.zoneIDs[1]
	for _, spot in ipairs(ns.zones[zone].spots) do
		if spot.shown then
			return zone, spot
		end
	end
end

-- Where the character stands in the zone, at a place of it.
local function stand(zone, x, y)
	WOW_STUB.Zone(zone, x, y)
end

-- One look at the way to the marker, as the add-on takes it twice a second.
local function look()
	WOW_STUB.Tick(0.6, 2)
end

-- The last line the add-on said.
local function lastLine()
	return WOW_STUB.chat[#WOW_STUB.chat]
end

-- Leaves no marker, watched or followed, to the scenario that comes next.
local function forget()
	W.waypoint, W.tracking, W.inCombat, W.player.taxi = nil, false, nil, nil
	look()
end

TEST("a marker put on a spot is followed: the game is asked to follow it", function()
	local zone, spot = place()
	stand(zone, 0.5, 0.5)
	W.tracking, W.waypoint = false, nil
	CHECK(ns.SetWaypoint(spot), "the marker is put")
	CHECK(W.waypoint ~= nil, "the client has it")
	EQUAL(W.tracking, true, "and the game is asked to follow it, so the arrow leads there")
	CHECK(ns.db.waypoint ~= nil and ns.db.waypoint.mapID == zone, "kept in the settings as this add-on's")
	CHECK(lastLine():find(ns.L.waypointSet:match("^%S+"), 1, true), "confirmed in chat")

	-- Before, the arrow followed a quest; a marker put over it by hand is not followed, and a
	-- marker this add-on puts was like that: the arrow stayed with the quest.
	W.tracking = false
	WOW_STUB.Slash("waypoint")
	EQUAL(W.tracking, true, "the waypoint command's marker is followed")
	W.tracking = false
	WOW_STUB.Slash("marcador")
	EQUAL(W.tracking, true, "and the Spanish name's")
	forget()
end)

TEST("the marker goes away when the character gets there, and one line says so", function()
	local zone, spot = place()
	stand(zone, spot.x + 0.05, spot.y)
	CHECK(ns.SetWaypoint(spot), "the marker is put")
	local before = #WOW_STUB.chat
	look()
	CHECK(W.waypoint ~= nil, "two hundred yards off, the marker stays")
	EQUAL(#WOW_STUB.chat, before, "and nothing is said")
	stand(zone, spot.x + 0.002, spot.y)
	look()
	EQUAL(W.waypoint, nil, "eight yards off, the character has arrived: the marker is taken away")
	EQUAL(W.tracking, false, "and nothing is followed any more")
	EQUAL(ns.db.waypoint, nil, "and it is forgotten")
	EQUAL(lastLine(), PREFIX .. ns.L.waypointArrived, "one line says so")
end)

TEST("a marker put where the character already is stays, until the character leaves and returns", function()
	local zone, spot = place()
	stand(zone, spot.x + 0.001, spot.y)
	CHECK(ns.SetWaypoint(spot), "the marker is put")
	look()
	look()
	CHECK(W.waypoint ~= nil, "nothing was travelled to reach it: it stays")
	stand(zone, spot.x + 0.05, spot.y)
	look()
	CHECK(W.waypoint ~= nil, "gone away from it, it still shows the way back")
	stand(zone, spot.x + 0.002, spot.y)
	look()
	EQUAL(W.waypoint, nil, "back within twenty yards, it is taken away")
end)

TEST("a marker the player puts over it is the player's own: never taken away, never followed", function()
	local zone, spot = place()
	stand(zone, spot.x + 0.05, spot.y)
	CHECK(ns.SetWaypoint(spot), "the marker is put")
	-- As the map does for a click of the player's: put, and not followed.
	local own = { mapID = zone, x = spot.x, y = spot.y + 0.05 }
	C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(own.mapID, own.x, own.y))
	W.tracking = false
	look()
	CHECK(W.waypoint ~= nil and same(W.waypoint.x, W.waypoint.y, own.x, own.y), "the player's marker is where the player put it")
	EQUAL(ns.db.waypoint, nil, "and is no longer this add-on's to watch")
	stand(zone, own.x + 0.002, own.y)
	look()
	look()
	CHECK(W.waypoint ~= nil, "standing on it does not take it from the player")
	EQUAL(W.tracking, false, "nor makes the game follow it")
	forget()
end)

TEST("a marker the player takes away is forgotten", function()
	local zone, spot = place()
	CHECK(ns.SetWaypoint(spot), "the marker is put")
	CHECK(ns.db.waypoint ~= nil, "and kept")
	C_Map.ClearUserWaypoint()
	W.tracking = false
	look()
	EQUAL(W.waypoint, nil, "the client has none")
	EQUAL(ns.db.waypoint, nil, "and the add-on remembers none")
	EQUAL(#ns.db.errors, 0, "without a word of error")
end)

TEST("in a fight the marker waits for the fight's end, and passing over it on a flight is not arriving", function()
	local zone, spot = place()
	stand(zone, spot.x + 0.05, spot.y)
	CHECK(ns.SetWaypoint(spot), "the marker is put")
	look()
	W.inCombat = true
	stand(zone, spot.x + 0.002, spot.y)
	look()
	CHECK(W.waypoint ~= nil, "arrived in a fight, it stays")
	W.inCombat = nil
	look()
	EQUAL(W.waypoint, nil, "the fight over, it goes")

	W.tracking = false
	CHECK(ns.SetWaypoint(spot), "put again, with the character still there")
	W.player.taxi = true
	look()
	CHECK(W.waypoint ~= nil, "over it on a flight: nothing is arrived at")
	stand(zone, spot.x + 0.05, spot.y)
	W.player.taxi = nil
	look()
	CHECK(W.waypoint ~= nil, "landed two hundred yards off, it still shows the way")
	forget()
end)

TEST("the waypoint command passes over the area the character stands on already", function()
	local zone = ns.zoneIDs[1]
	local width = C_Map.GetMapWorldSize(zone)
	local near = 10 / width -- ten yards
	local first, shown = nil, {}
	for _, spot in ipairs(ns.zones[zone].spots) do
		if spot.shown then
			shown[#shown + 1] = spot
			first = first or spot
		end
	end
	-- Ten yards from the first area's marker: within reach of it, so it is passed over.
	stand(zone, first.x + near, first.y)
	local expected, best = nil, math.huge
	for _, spot in ipairs(shown) do
		local distance = yards(zone, spot.x, spot.y, W.player.x, W.player.y)
		if distance > ARRIVED and distance < best then
			expected, best = spot, distance
		end
	end
	CHECK(expected ~= nil, "another area lies farther than twenty yards")
	W.waypoint, W.tracking = nil, false
	local before = #WOW_STUB.chat
	WOW_STUB.Slash("waypoint")
	CHECK(W.waypoint ~= nil and same(W.waypoint.x, W.waypoint.y, expected.x, expected.y), "the marker goes to the nearest area that is not underfoot")
	EQUAL(W.tracking, true, "followed")
	EQUAL(#WOW_STUB.chat - before, 1, "one line says where")

	-- With nowhere else shown, the area underfoot is marked after all.
	if #shown == 1 then
		forget()
		return
	end
	for _, spot in ipairs(shown) do
		if spot ~= first then
			spot.shown = false
		end
	end
	W.waypoint, W.tracking = nil, false
	WOW_STUB.Slash("waypoint")
	CHECK(W.waypoint ~= nil and same(W.waypoint.x, W.waypoint.y, first.x, first.y), "alone, the area underfoot is marked after all")
	ns.EvaluateSpots()
	forget()
end)

TEST("a client that cannot follow a marker still gets it, and one that refuses it says so", function()
	local zone, spot = place()
	local super, errors = C_SuperTrack, #ns.db.errors
	-- Put back before anything is checked, so a failure leaves nothing changed.
	local seen = {}
	C_SuperTrack = nil
	W.waypoint, W.tracking = nil, false
	seen.put, seen.had = ns.SetWaypoint(spot), W.waypoint ~= nil
	C_SuperTrack = super
	CHECK(seen.put, "the marker is put")
	CHECK(seen.had, "the client has it")
	EQUAL(W.tracking, false, "nothing could be asked to follow it")
	EQUAL(#ns.db.errors, errors, "without an error")
	forget()

	local set = C_Map.SetUserWaypoint
	C_Map.SetUserWaypoint = function()
		return false
	end
	W.waypoint = nil
	seen.put, seen.had, seen.line, seen.kept = ns.SetWaypoint(spot), W.waypoint ~= nil, lastLine(), ns.db.waypoint
	C_Map.SetUserWaypoint = set
	CHECK(not seen.put, "the client refuses it")
	EQUAL(seen.had, false, "so the client has none")
	EQUAL(seen.line, PREFIX .. ns.L.waypointUnavailable, "one line says so")
	EQUAL(seen.kept, nil, "and there is nothing to watch")
	EQUAL(W.tracking, false, "nor anything followed")
	forget()
end)
