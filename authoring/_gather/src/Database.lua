-- Turns the generated tables into records the interface can query, and judges each patch
-- against the character's skill.
local ADDON, ns = ...

-- ---------------------------------------------------------------------------------------------
-- kinds of node
-- ---------------------------------------------------------------------------------------------
-- A kind of node is one thing that can be gathered, a herb or a vein, named as the game names it
-- when the mouse is over it. The game's objects of one kind share a name and a skill.
ns.nodes = {}
for kindID, entry in pairs(ns.Nodes) do
	ns.nodes[kindID] = {
		id = kindID,
		name = entry[1],
		required = entry[2], -- the skill gathering it takes
		band = ns.BandFor(entry[2]),
	}
end
ns.Nodes = nil -- the raw table is not needed again

-- The name of a node as the character reads it: as the client showed it when it was found by
-- the mouse, as the tables have it for this language, or as the data has it in English.
function ns.NodeName(node)
	return node.localName or (ns.NodeNames and ns.NodeNames[ns.Locale] or {})[node.id] or node.name
end

-- The kind of node a tooltip's line names, as the client names it in the character's language or
-- as the game's tables name it in English. Built once for the character's language.
local byName = {}
local NEAREST = { esMX = "esES" }
local function LearnName(name, node)
	local key = ns.Fold(name)
	if key ~= "" and byName[key] == nil then
		byName[key] = node
	end
end
local function IndexNames()
	for _, node in pairs(ns.nodes) do
		LearnName(node.name, node)
	end
	for _, locale in ipairs({ ns.Locale, NEAREST[ns.Locale] }) do
		local names = locale and ns.NodeNames and ns.NodeNames[locale] or nil
		for kindID, name in pairs(names or {}) do
			if ns.nodes[kindID] then
				LearnName(name, ns.nodes[kindID])
			end
		end
	end
end
-- Built once the strings are in: Start() calls it (see Main.lua), since it folds names as
-- Loot.lua does.
ns.IndexNodeNames = IndexNames

-- The node whose name, as a tooltip shows it, is `text`; nothing where no kind is called so.
function ns.NodeByText(text)
	if issecretvalue and issecretvalue(text) then
		return nil
	end
	return type(text) == "string" and byName[ns.Fold(text)] or nil
end

-- ---------------------------------------------------------------------------------------------
-- zones and patches
-- ---------------------------------------------------------------------------------------------
-- uiMapID -> { mapID, name (English), spots = { { x, y, count, ids, ... } } }
ns.zones = {}
for mapID, list in pairs(ns.Spots) do
	local spots = {}
	for index = 1, #list do
		local entry = list[index]
		local ids = {}
		for position = 4, #entry do
			ids[#ids + 1] = entry[position]
		end
		spots[index] = { mapID = mapID, x = entry[1], y = entry[2], count = entry[3], ids = ids }
	end
	local names = ns.ZoneNames[mapID]
	ns.zones[mapID] = { mapID = mapID, name = names and names.enUS or tostring(mapID), spots = spots }
end
ns.Spots = nil

-- A map position's two values, or nothing. To write "position and position:GetXY()" instead
-- would keep only the first value: an expression joined with "and" is always a single value.
function ns.SplitPosition(position)
	if not position then
		return nil, nil
	end
	return position:GetXY()
end

-- The name the client shows for a zone, in the character's language.
function ns.ZoneDisplayName(mapID)
	local info = C_Map and C_Map.GetMapInfo and C_Map.GetMapInfo(mapID)
	local zone = ns.zones[mapID]
	return info and info.name or zone and zone.name or tostring(mapID)
end

-- Zone names as this client shows them, in its own language.
local function ClientZoneNames()
	local index = {}
	if not (C_Map and C_Map.GetMapChildrenInfo and Enum and Enum.UIMapType) then
		return index
	end
	for _, root in ipairs({ 947, 1414, 1415, 946, 13 }) do
		local children = C_Map.GetMapChildrenInfo(root, Enum.UIMapType.Zone, true)
		for _, info in ipairs(children or {}) do
			if info.name and info.mapID then
				index[info.name] = info.mapID
			end
		end
	end
	return index
end

-- The data is keyed by the map IDs of the client build it was generated from. Those are usually
-- right; if a later client renumbers a map, the zone is found again by the name it shows now.
-- Returns nil when the client has no such zone at all.
function ns.ResolveZone(mapID)
	local info = C_Map and C_Map.GetMapInfo and C_Map.GetMapInfo(mapID)
	local names = ns.ZoneNames[mapID]
	if info then
		-- The client still calls this map what it was called when the data was made: it is the
		-- same map, whatever type the client files it under. Alterac Valley, for one, is an
		-- "Orphan", not a "Zone".
		for _locale, name in pairs(names or {}) do
			if info.name == name then
				return mapID
			end
		end
		if not Enum or not Enum.UIMapType or not info.mapType or info.mapType == Enum.UIMapType.Zone then
			return mapID
		end
	end
	if not names then
		return nil
	end
	local index = ClientZoneNames()
	local order = { ns.Locale }
	for locale in pairs(names) do
		if locale ~= ns.Locale then
			order[#order + 1] = locale
		end
	end
	for _, locale in ipairs(order) do
		local found = names[locale] and index[names[locale]]
		if found then
			return found
		end
	end
	return nil
end

-- Fills ns.zoneIDs and reports the zones that could not be placed.
function ns.ResolveZones()
	local resolved, unresolved = {}, {}
	for mapID, zone in pairs(ns.zones) do
		local target = ns.ResolveZone(mapID)
		if not target then
			unresolved[#unresolved + 1] = zone.name
		else
			local into = resolved[target]
			if not into then
				into = { mapID = target, name = zone.name, spots = {} }
				resolved[target] = into
			end
			-- spots carry their map ID for tooltips and waypoints, so it is set on each one
			for _, spot in ipairs(zone.spots) do
				spot.mapID = target
				into.spots[#into.spots + 1] = spot
			end
		end
	end
	ns.zones = resolved
	ns.zoneIDs = {}
	for mapID in pairs(resolved) do
		ns.zoneIDs[#ns.zoneIDs + 1] = mapID
	end
	table.sort(ns.zoneIDs)
	table.sort(unresolved)
	return unresolved
end

-- Adds a patch that is not in the generated data, such as a node the mouse found.
function ns.AddSpot(mapID, x, y, kindID, count)
	local zone = ns.zones[mapID]
	if not zone then
		local names = ns.ZoneNames[mapID]
		zone = { mapID = mapID, name = names and names.enUS or tostring(mapID), spots = {} }
		ns.zones[mapID] = zone
		ns.zoneIDs[#ns.zoneIDs + 1] = mapID
		table.sort(ns.zoneIDs)
	end
	local spot = { mapID = mapID, x = x, y = y, count = count or 1, ids = { kindID }, discovered = true }
	zone.spots[#zone.spots + 1] = spot
	return spot
end

-- ---------------------------------------------------------------------------------------------
-- skill checks
-- ---------------------------------------------------------------------------------------------
-- "ok" when the character can gather the node, "locked" when more skill is needed and
-- "unknown" when the character's skill is unavailable.
function ns.NodeStatus(node, skill)
	if not node.required or not skill then
		return "unknown"
	end
	return skill >= node.required and "ok" or "locked"
end

-- Whether the character can gather `node`, coloured, with how likely a skill-up is.
function ns.StatusText(node, skill)
	local L, C = ns.L, ns.C
	local status = ns.NodeStatus(node, skill)
	if status == "ok" then
		return C.good .. L.profession.canGather .. "|r  ·  " .. C.dim .. L.skillUp[ns.SkillUp(node.required, skill)] .. "|r"
	elseif status == "locked" then
		return C.bad .. L.needSkill:format(node.required - skill) .. "|r"
	end
	return C.dim .. (skill and L.levelUnknown or L.noSkill) .. "|r"
end

local STATUS_RANK = { ok = 1, unknown = 2, locked = 3 }

local function CompareRows(a, b)
	local rankA, rankB = STATUS_RANK[a.status], STATUS_RANK[b.status]
	if rankA ~= rankB then
		return rankA < rankB
	end
	local requiredA, requiredB = a.node.required or 0, b.node.required or 0
	if requiredA ~= requiredB then
		-- locked nodes list the closest to reach first; the others list the best first
		if rankA == 3 then
			return requiredA < requiredB
		end
		return requiredA > requiredB
	end
	return a.node.name < b.node.name
end

-- Reads the character's skill and works out, for every patch, which nodes can be gathered and
-- whether the patch should be shown under the current filter. A patch is judged node by node:
-- one above the skill never hides the rest.
function ns.EvaluateSpots()
	local skill = ns.GetSkill()
	local showAll = ns.db.filter == "all"
	ns.skill = skill
	for _, zone in pairs(ns.zones) do
		for _, spot in ipairs(zone.spots) do
			local rows, within, locked, best, hardest = {}, 0, 0, nil, nil
			for _, kindID in ipairs(spot.ids) do
				local node = ns.nodes[kindID]
				if node then
					local status = ns.NodeStatus(node, skill)
					rows[#rows + 1] = { node = node, status = status }
					if node.required and (not hardest or node.required > hardest.required) then
						hardest = node
					end
					if status == "ok" then
						within = within + 1
						if not best or node.required > best.required then
							best = node
						end
					elseif status == "locked" then
						locked = locked + 1
					else
						within = within + 1
					end
				end
			end
			table.sort(rows, CompareRows)
			spot.rows = rows
			spot.within = within
			spot.locked = locked
			spot.best = best
			if best then
				spot.ring = best.band
			elseif not skill and hardest then
				-- The profession not learned: the ring is still the band of what grows there, for when it is.
				spot.ring = hardest.band
			else
				spot.ring = within > 0 and "unknown" or "locked"
			end
			spot.shown = showAll or within > 0
		end
	end
end
