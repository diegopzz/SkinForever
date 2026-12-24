-- A fresh client and the real data for each profession.
local S, ns = WOW_STUB, NS
local W = S.world
for id, names in pairs(ns.ZoneNames) do
    W.names[id] = names.enUS
    S.AddZone(id)
end
W.player.skill = 200
_G[ADDON .. "DB"] = {routeStops = 4, announce = false}
S.Fire("ADDON_LOADED", ADDON)
S.loggedIn = true
S.Fire("PLAYER_LOGIN")

local zone
for _, id in ipairs(ns.zoneIDs) do
    if #ns.RouteCandidates(ns.zones[id], "skill") >= 8 then
        zone = id
        break
    end
end
assert(zone)
local function start(command)
    W.inCombat, W.player.taxi = false, false
    W.waypoint = nil
    WorldMapFrame:Hide()
    S.Tick(0.6)
    S.Zone(zone, 0.41, 0.62)
    ns.db.routeMode = "off"
    S.Slash(command or "guide")
    CHECK(W.waypoint and W.tracking, "guide placed the first marker")
end

local function arrive()
    local point = assert(W.waypoint)
    S.Zone(zone, point.x, point.y)
    S.Tick(0.6)
end

TEST("closed-map guide follows a finite route without a loop", function()
    start()
    local seen = {}
    CHECK(S.chat[#S.chat]:find("1/4", 1, true), "progress in chat")
    for i = 1, 4 do
        local point = assert(W.waypoint)
        local key = point.x .. "/" .. point.y
        CHECK(not seen[key], "never revisit a stop")
        seen[key] = true
        arrive()
    end
    EQUAL(W.waypoint, nil, "cleared at the finish")
    EQUAL(ns.db.waypoint, nil, "nothing restored after login")
    EQUAL(ns.db.routeMode, "off", "preference unchanged")
    CHECK(not W.tracking and not WorldMapFrame:IsVisible(), "finished without opening the map")
end)

TEST("the map shows the remaining stops and keeps their original numbers", function()
    start("guía")
    C_Map.OpenWorldMap(zone)
    S.Tick(0.1)
    local first = assert(ns.route).stops[1]
    EQUAL(first.x, W.waypoint.x, "map and arrow agree")
    EQUAL(#ns.route.stops, 4, "four stops")
    S.Slash("saltar")
    EQUAL(#ns.route.stops, 3, "skip drops the first stop")
    EQUAL(ns.route.stops[1].y, W.waypoint.y, "second stop")
    WorldMapFrame:Hide()
    S.Tick(0.1)
    arrive()
    C_Map.OpenWorldMap(zone)
    S.Tick(0.1)
    EQUAL(#ns.route.stops, 2, "progress survived close and reopen")
    EQUAL(ns.route.stops[1].x, W.waypoint.x, "same destination")
    CHECK(S.chat[#S.chat]:find("3/4", 1, true), "third stop")
    S.Slash("parar")
    EQUAL(W.waypoint, nil, "stopped")
    EQUAL(ns.route, nil, "temporary route removed")
end)

TEST("replacing the marker before skip or stop protects the replacement", function()
    for _, action in ipairs({"skip", "stop", "tick"}) do
        start()
        local replacement = {mapID = zone, x = 0.23, y = 0.16}
        W.waypoint = replacement
        if action ~= "tick" then S.Slash(action) end
        S.Tick(0.6)
        CHECK(W.waypoint == replacement and W.tracking, "player marker kept")
        EQUAL(ns.db.waypoint, nil, "old marker released")
    end
end)

TEST("combat and taxi flights never advance a guide", function()
    start()
    local first = W.waypoint
    W.player.taxi = true
    arrive()
    EQUAL(W.waypoint, first, "still on taxi")
    W.player.taxi, W.inCombat = false, true
    S.Tick(0.6)
    S.Slash("skip")
    EQUAL(W.waypoint, first, "still in combat")
    W.inCombat = false
    S.Tick(0.6)
    CHECK(W.waypoint and W.waypoint ~= first, "advanced after combat")
end)

TEST("stop in combat cancels immediately and clears only a verified marker later", function()
    start()
    W.inCombat = true
    S.Slash("stop")
    CHECK(W.waypoint, "no change during combat")
    W.inCombat = false
    S.Tick(0.6)
    EQUAL(W.waypoint, nil, "cancel completed")
end)

TEST("guide yields to a one-off waypoint", function()
    start()
    S.Slash("waypoint")
    local one = assert(W.waypoint)
    S.Slash("stop")
    EQUAL(W.waypoint, one, "ordinary marker stays")
    arrive()
    EQUAL(W.waypoint, nil, "ordinary arrival does not start the guide again")
end)

TEST("a different zone ends the guide", function()
    start()
    S.Zone(zone == 1411 and 1412 or 1411, 0.2, 0.2)
    S.Tick(0.6)
    EQUAL(W.waypoint, nil, "no guide points back to the previous zone")
end)

TEST("changing the route mode ends guidance", function()
    start()
    S.Slash("route skill")
    EQUAL(W.waypoint, nil, "stale guidance cleared")
    EQUAL(ns.db.routeMode, "skill", "requested mode applied")
end)

TEST("unknown ownership blocks skip until the client can confirm it", function()
    start()
    local point, get = W.waypoint, C_Map.GetUserWaypoint
    C_Map.GetUserWaypoint = nil
    S.Slash("skip")
    local kept = point == W.waypoint
    C_Map.GetUserWaypoint = get
    CHECK(kept, "nothing overwritten")
    S.Slash("skip")
    CHECK(W.waypoint and W.waypoint ~= point, "skip now works")
end)

TEST("rejected advance ends the guide cleanly", function()
    start()
    local put = C_Map.SetUserWaypoint
    C_Map.SetUserWaypoint = function() return false end
    arrive()
    C_Map.SetUserWaypoint = put
    EQUAL(W.waypoint, nil, "no stale marker")
    EQUAL(ns.db.waypoint, nil, "nothing to follow")
end)

local function numbers()
    local found = {}
    for _, obj in ipairs(S.frames) do
        if obj.kind == "FontString" and obj:IsVisible() and tonumber(obj:GetText()) and obj.points[1]
                and obj.points[1][1] == "BOTTOM" and obj.points[1][3] == "TOP" then
            found[#found + 1] = obj:GetText()
        end
    end
    table.sort(found)
    return table.concat(found, ",")
end

TEST("number labels advance, survive reopening and disappear after stop", function()
    start("guide 3")
    C_Map.OpenWorldMap(zone)
    S.Tick(0.1)
    EQUAL(numbers(), "1,2,3", "numbered map")
    S.Slash("skip")
    S.Tick(0.1)
    EQUAL(numbers(), "2,3", "numbering preserved")
    WorldMapFrame:Hide()
    S.Tick(0.1)
    C_Map.OpenWorldMap(zone)
    S.Tick(0.1)
    EQUAL(numbers(), "2,3", "still numbered")
    S.Slash("stop")
    EQUAL(numbers(), "", "no leftover labels")
    EQUAL(ns.db.routeStops, 4, "one trip does not change the default")
end)

TEST("invalid stop counts never change the active guide", function()
    start("guia 3")
    local first = W.waypoint
    for _, arg in ipairs({"0", "2", "13", "3.5", "bad"}) do
        S.Slash("guide " .. arg)
        EQUAL(W.waypoint, first, "original marker kept")
        CHECK(S.chat[#S.chat]:find(ns.L.guideUsage, 1, true), "range shown")
    end
    S.Slash("stop")
end)

TEST("a client without marker ownership checks keeps its existing marker", function()
    local read = C_Map.GetUserWaypoint
    local marker = {mapID = zone, x = 0.17, y = 0.1}
    W.waypoint = marker
    C_Map.GetUserWaypoint = nil
    S.Slash("guide")
    C_Map.GetUserWaypoint = read
    EQUAL(W.waypoint, marker, "do not start an untrackable guide")
end)

TEST("guidance can advance with zone dimensions but no world projection", function()
    local project = C_Map.GetWorldPosFromMapPos
    C_Map.GetWorldPosFromMapPos = nil
    S.Slash("guide")
    local first = W.waypoint
    if first then arrive() end
    C_Map.GetWorldPosFromMapPos = project
    CHECK(first and W.waypoint and first ~= W.waypoint, "same-zone distance fallback")
    S.Slash("stop")
end)

TEST("a mixed stop names the selected resource instead of the hardest one", function()
    S.Zone(zone, 0.41, 0.62)
    local target = ns.BuildRoute(zone, nil, "skill").stops[1]
    local plan = {mapID = zone, count = 1, stops = {target}}
    local original, expected = target.rows
    if ns.nodes then
        local other
        for id, node in pairs(ns.nodes) do
            if node.name ~= original[1].node.name and node.required and node.required < 150 then
                other = node
                break
            end
        end
        plan.mode, plan.kind = "kind", other.id
        target.rows = {original[1], {node = other, status = "ok"}}
        expected = ns.NodeName(other)
    else
        local other
        for _, creature in pairs(ns.creatures) do
            if creature.tier and creature.tier ~= target.best.tier and creature.required and creature.required < 150 then
                other = creature
                break
            end
        end
        plan.mode, plan.tier = "leather", other.tier
        target.rows = {original[1], {creature = other, status = "ok"}}
        expected = ns.CreatureName(other)
    end
    ns.SetWaypoint(target, plan, true)
    local message = S.chat[#S.chat]
    target.rows = original
    S.Slash("stop")
    CHECK(message:find(expected, 1, true), "route target in the waypoint message")
end)

TEST("a missing position does not start a trip from the centre of the map", function()
    local read = C_Map.GetPlayerMapPosition
    W.waypoint = nil
    C_Map.GetPlayerMapPosition = function() return nil end
    S.Slash("guide")
    C_Map.GetPlayerMapPosition = read
    local kept = W.waypoint == nil
    S.Slash("stop")
    CHECK(kept, "guide requires a player position")
end)

TEST("a pending clear in combat also protects a marker replaced after stopping", function()
    start()
    W.inCombat = true
    S.Slash("stop")
    local player = {mapID = zone, x = 0.22, y = 0.71}
    W.waypoint = player
    W.inCombat = false
    S.Tick(0.6)
    EQUAL(W.waypoint, player, "new owner retained")
    EQUAL(ns.db.waypoint, nil, "no stale ownership")
end)

TEST("guide stops when the skill is lost", function()
    start()
    W.player.skill = nil
    S.Fire("SKILL_LINES_CHANGED")
    EQUAL(W.waypoint, nil, "lost skill clears guidance")
    W.player.skill = 200
    S.Fire("SKILL_LINES_CHANGED")
end)

TEST("guidance has no startup or runtime errors", function()
    EQUAL(#ns.db.errors, 0, ns.db.errors[1] and ns.db.errors[1].err or "log")
end)
