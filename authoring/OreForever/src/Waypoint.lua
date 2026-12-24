-- The client's own waypoint marker: put on a patch, followed by the arrow, and taken away again
-- when the character gets there.
local ADDON, ns = ...

local L = ns.L

-- This close to the marker, in yards, the character has arrived.
local ARRIVE = 20
-- How often the way to the marker is measured, in seconds.
local CHECK_EVERY = 0.5
-- Two markers this close on a map are the same one.
local SAME = 0.0001

local watcher = CreateFrame("Frame")
watcher:Hide()
-- The marker this add-on put last, { mapID, x, y }, or nil. The settings keep it too, so that
-- after a reload or a logout it is still known as this add-on's.
local ours
-- Whether the character has stood farther than ARRIVE from it since it was put. A marker put
-- where the character is already stays: nothing was travelled to reach it.
local beenFar = false
local waited = 0

-- The marker the client has now: its map and its place there, false when the client will not
-- say, and nothing when there is none.
local function Current()
	if not (C_Map and C_Map.GetUserWaypoint) then
		return false
	end
	local point = C_Map.GetUserWaypoint()
	if issecretvalue and issecretvalue(point) then
		return false
	end
	if not point then
		return nil
	end
	if (issecretvalue and issecretvalue(point.position)) or not point.position then
		return false
	end
	local position = point.position
	local x, y
	if position.GetXY then
		x, y = position:GetXY()
	else
		x, y = position.x, position.y
	end
	if issecretvalue and (issecretvalue(point.uiMapID) or issecretvalue(x) or issecretvalue(y)) then
		return false
	end
	if type(point.uiMapID) ~= "number" or type(x) ~= "number" or type(y) ~= "number" then
		return false
	end
	return point.uiMapID, x, y
end

-- Whether the client's marker is still `marker`, one this add-on put. One the player put over
-- it is the player's own from then on, and is never taken away.
local function StillOurs(marker)
	local mapID, x, y = Current()
	if mapID == false then
		-- Unknown ownership. Keep watching, but never clear an unverified marker.
		return nil
	end
	return mapID ~= nil and mapID == marker.mapID and math.abs(x - marker.x) < SAME and math.abs(y - marker.y) < SAME
end

-- Where a point of a map is in the world, as the client counts it: its continent and two numbers
-- in yards, or nothing.
local function WorldOf(mapID, x, y)
	if not (C_Map and C_Map.GetWorldPosFromMapPos and CreateVector2D) then
		return nil
	end
	local continent, position = C_Map.GetWorldPosFromMapPos(mapID, CreateVector2D(x, y))
	local wx, wy = ns.SplitPosition(position)
	if continent and wx and wy then
		return continent, wx, wy
	end
end

-- The yards between the character and (x, y) of `mapID`, or nothing when the client cannot say,
-- as for another continent.
local function YardsTo(mapID, x, y)
	local here = C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")
	local px, py = ns.SplitPosition(here and C_Map.GetPlayerMapPosition and C_Map.GetPlayerMapPosition(here, "player"))
	local hc, hx, hy
	if px then
		hc, hx, hy = WorldOf(here, px, py)
	end
	local tc, tx, ty = WorldOf(mapID, x, y)
	if hc and tc and hc == tc then
		return ((hx - tx) ^ 2 + (hy - ty) ^ 2) ^ 0.5
	end
end

-- Prefer a destination outside the arrival radius. If everything is underfoot,
-- keep the closest one. Older clients may only support point-to-point conversions.
function ns.NearestShown(zone, x, y)
	local width, height = ns.ZoneSize(zone.mapID)
	local near, far, bestNear, bestFar = nil, nil, math.huge, math.huge
	for _, spot in ipairs(zone.spots) do
		if spot.shown then
			local dx, dy = spot.x - x, spot.y - y
			local distance, reached
			if width then
				distance = (dx * width) ^ 2 + (dy * height) ^ 2
				reached = distance <= ARRIVE * ARRIVE
			else
				local yards = YardsTo(spot.mapID, spot.x, spot.y)
				distance = dx * dx + dy * dy
				reached = yards and yards <= ARRIVE
			end
			if reached then
				if distance < bestNear then
					near, bestNear = spot, distance
				end
			elseif distance < bestFar then
				far, bestFar = spot, distance
			end
		end
	end
	return far or near
end

-- Asks the game to follow the marker it has, or to stop following it. Followed, the arrow at the
-- top of the screen leads there and counts the yards down.
local function Follow(on)
	local track = C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint
	if track then
		track(on)
	end
end

-- Forgets the marker: there is none of this add-on's left to watch.
local function Forget()
	ours = nil
	if ns.db then
		ns.db.waypoint = nil
	end
end

-- Takes the marker away, as the game does when the player clicks a marker of their own.
local function Remove()
	if C_Map.ClearUserWaypoint then
		C_Map.ClearUserWaypoint()
	end
	Follow(false)
end

-- Watches `marker` until the character gets there.
local function Watch(marker)
	-- A short trip can finish before the first half-second check.
	local yards = YardsTo(marker.mapID, marker.x, marker.y)
	ours, beenFar, waited = marker, yards ~= nil and yards > ARRIVE, 0
	if ns.db then
		ns.db.waypoint = marker
	end
	watcher:Show()
end

ns.Script(watcher, "OnUpdate", function(_, elapsed)
	waited = waited + elapsed
	if waited < CHECK_EVERY then
		return
	end
	waited = 0
	local owned = StillOurs(ours)
	if owned == nil then
		return
	end
	if not owned then
		Forget()
		watcher:Hide()
		return
	end
	-- On a flight the character passes over places without reaching them.
	if UnitOnTaxi and UnitOnTaxi("player") then
		return
	end
	local yards = YardsTo(ours.mapID, ours.x, ours.y)
	if not yards then
		return
	end
	if yards > ARRIVE then
		beenFar = true
	elseif beenFar then
		-- In a fight the client does not let add-ons move its map: it waits for the fight's end.
		if InCombatLockdown and InCombatLockdown() then
			return
		end
		Forget()
		watcher:Hide()
		Remove()
		ns.Print(L.waypointArrived)
	end
end)

-- ---------------------------------------------------------------------------------------------
-- the marker
-- ---------------------------------------------------------------------------------------------
-- Puts the client's own waypoint marker on a patch, when the client offers that to add-ons, and
-- has the arrow follow it.
function ns.SetWaypoint(spot)
	if not (C_Map and C_Map.SetUserWaypoint and UiMapPoint and UiMapPoint.CreateFromCoordinates) then
		ns.Print(L.waypointUnavailable)
		return false
	end
	if C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(spot.mapID, spot.x, spot.y)) == false then
		ns.Print(L.waypointUnavailable)
		return false
	end
	-- A marker an add-on puts is not followed on its own. The arrow then stays on whatever it
	-- followed, a quest most often, or goes from one quest to another as the character moves, and
	-- the marker leads nowhere. So the game is asked to follow it, as it is when the player
	-- clicks a marker of their own.
	Follow(true)
	Watch({ mapID = spot.mapID, x = spot.x, y = spot.y })
	local names = ns.SpotKinds(spot)
	local name = names[1] or ns.ZoneDisplayName(spot.mapID)
	ns.Print(L.waypointSet:format(name, spot.x * 100 + 0.5, spot.y * 100 + 0.5))
	return true
end

-- After a reload or a logout the client still has the marker this add-on put, unless the
-- character had arrived: it is watched again. Any other is left alone.
ns.On("PLAYER_LOGIN", function()
	local saved = type(ns.db) == "table" and type(ns.db.waypoint) == "table" and ns.db.waypoint
	if saved and type(saved.mapID) == "number" and saved.mapID > 0 and saved.mapID % 1 == 0
		and type(saved.x) == "number" and saved.x >= 0 and saved.x <= 1
		and type(saved.y) == "number" and saved.y >= 0 and saved.y <= 1
		and StillOurs(saved) ~= false then
		Watch(saved)
	else
		Forget()
	end
end)
