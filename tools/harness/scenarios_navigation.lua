local S, ns = WOW_STUB, NS
local W = S.world
for id, names in pairs(ns.ZoneNames) do
    W.names[id] = names.enUS
    S.AddZone(id)
end
W.player.skill = 150
_G[ADDON .. "DB"] = { minimap = false, announce = "false", zoomedOut = 0 }
S.Fire("ADDON_LOADED", ADDON)
S.loggedIn = true
if ns.creatures then
    PelteriaPorZonaDB = { discoveries = {
        corrupt = {id = 999998, name = "Sample", levels = "10", mapID = 1411, x = -1, y = 0.1},
        notRecord = true,
    } }
end
S.Fire("PLAYER_LOGIN")
TEST("invalid legacy entries do not interrupt startup or get imported", function()
    EQUAL(ns.db.discoveries.corrupt, nil, "bad legacy data skipped")
    EQUAL(ns.skill, 150, "login completed")
end)
local zone, spot
for _, id in ipairs(ns.zoneIDs) do
    local candidates = ns.RouteCandidates(ns.zones[id], "skill")
    if #candidates >= 4 then
        zone, spot = id, candidates[1]
        break
    end
end
assert(spot)
local function away()
    S.Zone(zone, spot.x + 0.05, spot.y)
end
local function arrive()
    S.Zone(zone, spot.x, spot.y)
    S.Tick(0.6)
end

TEST("invalid switches recover their defaults and valid false is preserved", function()
    EQUAL(ns.db.minimap, false, "minimap stays off")
    EQUAL(ns.db.announce, ns.defaults.announce, "announce")
    EQUAL(ns.db.zoomedOut, ns.defaults.zoomedOut, "zoomedOut")
end)

TEST("route resumes after a round trip through the same map", function()
    away()
    C_Map.OpenWorldMap(zone)
    S.Tick(0.1)
    ns.SetRouteMode("skill")
    local old = assert(ns.route)
    WorldMapFrame:Hide()
    S.Tick(0.6)
    S.Zone(zone, old.stops[1].x, old.stops[1].y)
    WorldMapFrame:Show()
    S.Tick(1, 4)
    local resumed = ns.route and ns.route.stops[1] ~= old.stops[1]
    ns.SetRouteMode("off")
    WorldMapFrame:Hide()
    S.Tick(0.1)
    CHECK(resumed, "reopened route still points to a stop underfoot")
    EQUAL(ns.viewedMapID, nil, "closed map released")
end)

TEST("duplicate skill events reuse evaluated rows", function()
    local rows = spot.rows
    S.Fire("SKILL_LINES_CHANGED")
    S.Fire("CHAT_MSG_SKILL")
    CHECK(spot.rows == rows, "unchanged skill rebuilt every row")
end)

TEST("real skill changes and unlearning still refresh spots", function()
    local rows = spot.rows
    W.player.bonus = 5
    S.Fire("SKILL_LINES_CHANGED")
    EQUAL(ns.skill, 155, "bonus")
    CHECK(spot.rows ~= rows, "rows refreshed")
    W.player.skill = nil
    S.Fire("SKILL_LINES_CHANGED")
    EQUAL(ns.skill, nil, "unlearned")
    W.player.skill, W.player.bonus = 150, 0
    S.Fire("CHAT_MSG_SKILL")
    EQUAL(ns.skill, 150, "learned")
end)

TEST("arriving before the first timer tick clears a distant marker", function()
    away()
    CHECK(ns.SetWaypoint(spot), "placed")
    arrive()
    EQUAL(W.waypoint, nil, "arrived")
end)

TEST("unreadable replacement waypoint is never cleared", function()
    away()
    CHECK(ns.SetWaypoint(spot), "placed")
    S.Tick(0.6)
    local replacement = { mapID = zone, x = 0.72, y = 0.33 }
    W.waypoint = replacement
    local read = C_Map.GetUserWaypoint
    C_Map.GetUserWaypoint = function() return { position = {} } end
    arrive()
    C_Map.GetUserWaypoint = read
    S.Tick(0.6)
    CHECK(W.waypoint == replacement and W.tracking, "player's marker and tracking preserved")
    EQUAL(ns.db.waypoint, nil, "ownership dropped once readable")
end)

TEST("a temporarily unreadable marker waits for confirmation", function()
    away()
    CHECK(ns.SetWaypoint(spot), "placed")
    S.Tick(0.6)
    local read = C_Map.GetUserWaypoint
    C_Map.GetUserWaypoint = nil
    arrive()
    local kept = W.waypoint and ns.db.waypoint
    C_Map.GetUserWaypoint = read
    S.Tick(0.6)
    CHECK(kept, "removed while unreadable")
    EQUAL(W.waypoint, nil, "confirmed marker cleared on arrival")
end)


TEST("waypoints and routes use yards on a rectangular map", function()
    S.Zone(zone, 0.5, 0.5)
    local east = {mapID = zone, x = 0.6, y = 0.5, shown = true}
    local north = {mapID = zone, x = 0.5, y = 0.38, shown = true}
    local list = {east, north}
    local spots, mark, chosen = ns.zones[zone].spots, ns.SetWaypoint
    ns.zones[zone].spots = list
    ns.SetWaypoint = function(target) chosen = target return true end
    ns.WaypointToNearest()
    ns.SetWaypoint, ns.zones[zone].spots = mark, spots
    EQUAL(chosen, north, "360 yards north beats 400 yards east")
    EQUAL(ns.OrderRoute(list, 0.5, 0.5, 1)[1], north, "same distance rule for route")
end)

TEST("the route planner tolerates a client without map dimensions", function()
    local size = C_Map.GetMapWorldSize
    C_Map.GetMapWorldSize = nil
    local ok, route = pcall(ns.OrderRoute, {spot}, 0.5, 0.5, 1)
    C_Map.GetMapWorldSize = size
    CHECK(ok and route[1] == spot, "normalised coordinates still work")
end)

TEST("next works without an open map and leaves route preferences alone", function()
    away()
    ns.db.routeMode = "skill"
    local planned = assert(ns.BuildRoute(zone))
    ns.db.routeMode = "off"
    W.waypoint = nil
    S.Slash("next")
    local first = planned.stops[1]
    CHECK(W.waypoint and W.waypoint.x == first.x and W.waypoint.y == first.y, "skill route marker")
    EQUAL(ns.db.routeMode, "off", "no persistent change")
    CHECK(not WorldMapFrame:IsVisible(), "map stays closed")
end)

TEST("siguiente follows the route on screen and skips a newly reached stop", function()
    away()
    C_Map.OpenWorldMap(zone)
    S.Tick(0.1)
    ns.SetRouteMode("skill")
    local first = assert(ns.route).stops[1]
    W.waypoint = nil
    S.Slash("siguiente")
    local initial = W.waypoint
    S.Zone(zone, first.x, first.y)
    S.Slash("next")
    local second = W.waypoint
    ns.SetRouteMode("off")
    WorldMapFrame:Hide()
    S.Tick(0.1)
    CHECK(initial and initial.x == first.x and initial.y == first.y, "first stop")
    CHECK(second and (second.x ~= first.x or second.y ~= first.y), "already reached")
end)

TEST("next preserves a player marker when no route matches", function()
    local marker = {mapID = zone, x = 0.8, y = 0.8}
    W.waypoint = marker
    local spots = ns.zones[zone].spots
    ns.zones[zone].spots = {}
    local before = #S.chat
    S.Slash("next")
    ns.zones[zone].spots = spots
    EQUAL(W.waypoint, marker, "unchanged")
    CHECK(#S.chat == before + 1 and S.chat[#S.chat]:find(ns.L.routeNone, 1, true), "reason shown")
end)

TEST("equally useful spots nearby survive the shortlist", function()
    S.Zone(zone, 0.9, 0.5)
    local sample = {mapID = zone, spots = {}}
    for i = 1, 25 do
        sample.spots[i] = {mapID = zone, x = i / 30, y = 0.5, shown = true, count = 1, best = {required = 10}}
    end
    local candidates = ns.RouteCandidates(sample, "skill")
    EQUAL(candidates[1], sample.spots[25], "start near the player, not the western edge")
end)

TEST("one position sample per plan", function()
    away()
    local get, calls = C_Map.GetPlayerMapPosition, 0
    C_Map.GetPlayerMapPosition = function(...)
        calls = calls + 1
        return get(...)
    end
    local planned = ns.BuildRoute(zone, nil, "skill")
    C_Map.GetPlayerMapPosition = get
    CHECK(planned, "route available")
    EQUAL(calls, 1, "read the player position once")
end)

TEST("a rejected waypoint gives a single accurate message", function()
    away()
    local set, before = C_Map.SetUserWaypoint, #S.chat
    C_Map.SetUserWaypoint = function() return false end
    S.Slash("waypoint")
    C_Map.SetUserWaypoint = set
    EQUAL(#S.chat, before + 1, "no misleading empty-zone message")
    CHECK(S.chat[#S.chat]:find(ns.L.waypointUnavailable, 1, true), "reason shown")
end)

TEST("invalid discoveries are skipped without losing good records", function()
    local id = spot.ids[1]
    local function record(x, y)
        return {id = id, level = 12, name = "Sample", mapID = zone, x = x, y = y}
    end
    local broken = record(0.1, 0.1)
    broken.name = {}
    ns.db.discoveries = {
        valid = record(0.25, 0.5), badName = broken, offMap = record(-0.2, 0.2),
        wrongType = record("x", 0.3), another = false,
    }
    local before = #ns.zones[zone].spots
    EQUAL(ns.LoadDiscoveries(), 1, "only valid discovery loads")
    EQUAL(#ns.zones[zone].spots, before + 1, "one new pin")
    CHECK(ns.db.discoveries.offMap, "saved data left intact")
end)

if ns.nodes then
    TEST("restricted tooltip text is ignored before name matching", function()
        local name = ns.nodes[spot.ids[1]].name
        local read = issecretvalue
        issecretvalue = function(value) return value == name end
        local found = ns.NodeByText(name)
        issecretvalue = read
        EQUAL(found, nil, "restricted tooltip")
        CHECK(ns.NodeByText(name), "ordinary tooltip still recognized")
    end)
else
    TEST("off-map player positions never create a skinning area", function()
        W.player.x, W.player.y = -0.5, 0.1
        EQUAL(ns.SaveDiscovery({id = 999998, level = 12, name = "Sample"}), false, "off-map find")
    end)
end

TEST("no new add-on errors", function()
    EQUAL(#ns.db.errors, 0, ns.db.errors[1] and ns.db.errors[1].err or "error log")
end)
