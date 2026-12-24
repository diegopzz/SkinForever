-- After a reload or a logout: the client still has the marker this add-on put, and the saved
-- settings say which one it was.
local W, ns = WOW_STUB.world, NS

-- The maps of the data, as a scenario's login names them; then a zone with a patch in it.
local function place()
	for id, names in pairs(ns.ZoneNames) do
		W.names[id] = names.enUS
		WOW_STUB.AddZone(id)
	end
	for mapID, zone in pairs(ns.zones) do
		if #zone.spots > 0 then
			return mapID, zone.spots[1]
		end
	end
end

-- Logs in with the saved settings `saved` and the client's marker `marker` as they are.
local function login(zone, saved, marker)
	_G[ADDON .. "DB"] = saved
	W.waypoint, W.tracking, W.player.mapID = marker, true, zone
	WOW_STUB.loggedIn = true
	WOW_STUB.Fire("ADDON_LOADED", ADDON)
	WOW_STUB.Fire("PLAYER_LOGIN")
end

TEST("a marker that is not the one saved is left alone: the player's own now", function()
	local zone, spot = place()
	local own = { mapID = zone, x = spot.x + 0.05, y = spot.y }
	login(zone, { waypoint = { mapID = zone, x = spot.x, y = spot.y } }, own)
	EQUAL(ns.db.waypoint, nil, "nothing of this add-on's is remembered")
	WOW_STUB.Zone(zone, own.x + 0.002, own.y)
	WOW_STUB.Tick(0.6, 2)
	WOW_STUB.Tick(0.6, 2)
	CHECK(W.waypoint ~= nil, "standing on it, the marker is left")
	EQUAL(W.tracking, true, "followed as it was")
end)

TEST("a marker left from before a reload is watched again, and goes away on arrival", function()
	local zone, spot = place()
	local mine = { mapID = zone, x = spot.x, y = spot.y }
	login(zone, { waypoint = mine }, { mapID = zone, x = spot.x, y = spot.y })
	CHECK(ns.db.waypoint ~= nil, "known again as this add-on's")
	WOW_STUB.Zone(zone, spot.x + 0.05, spot.y)
	WOW_STUB.Tick(0.6, 2)
	CHECK(W.waypoint ~= nil, "far from it, the marker stays")
	WOW_STUB.Zone(zone, spot.x + 0.002, spot.y)
	WOW_STUB.Tick(0.6, 2)
	EQUAL(W.waypoint, nil, "arrived at, it is taken away")
	EQUAL(W.tracking, false, "and nothing is followed")
	EQUAL(ns.db.waypoint, nil, "and forgotten")
end)

TEST("a saved marker that is corrupt is dropped, without a word of error", function()
	local zone, spot = place()
	login(zone, { waypoint = "somewhere" }, nil)
	EQUAL(ns.db.waypoint, nil, "not kept")
	login(zone, { waypoint = { mapID = zone } }, nil)
	EQUAL(ns.db.waypoint, nil, "nor one without its place")
	EQUAL(#ns.db.errors, 0, "without an error")
end)
