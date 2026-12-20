-- Turns the generated tables into records the interface can query, and judges each spot
-- against the character's skill.
local ADDON, ns = ...

-- ---------------------------------------------------------------------------------------------
-- creatures
-- ---------------------------------------------------------------------------------------------
ns.creatures = {}
for creatureID, entry in pairs(ns.Creatures) do
	local level = entry[3] > 0 and entry[3] or nil
	ns.creatures[creatureID] = {
		id = creatureID,
		name = entry[1],
		low = entry[2],
		high = entry[3],
		model = entry[4] > 0 and entry[4] or nil,
		family = entry[5] ~= "" and entry[5] or nil,
		flags = entry[6],
		level = level, -- the highest level decides both the skill needed and the leather
		required = level and ns.RequiredSkill(level) or nil,
		tier = level and ns.TierForLevel(level) or nil,
	}
end
ns.Creatures = nil -- the raw table is not needed again

local clientNames = {} -- creatureID -> the name the client gave it
local unanswered = {} -- creatureID -> when it was last asked for and the client had no name
local ASK_AGAIN = 2 -- seconds before a creature the client had no name for is asked for again

-- The name the client gives a creature, in the character's own language. Nothing where the client
-- has no such answer yet: it learns a creature the first time it is asked, so a creature it has
-- no name for is asked for again, and a name is kept once it is given.
function ns.ClientCreatureName(creatureID)
	local name = clientNames[creatureID]
	if name then
		return name
	end
	local now = GetTime and GetTime() or 0
	local asked = unanswered[creatureID]
	if asked and now - asked < ASK_AGAIN then
		return nil
	end
	unanswered[creatureID] = now
	local info = C_CreatureInfo and C_CreatureInfo.GetCreatureInfo and C_CreatureInfo.GetCreatureInfo(creatureID)
	name = type(info) == "table" and type(info.name) == "string" and info.name ~= "" and info.name or nil
	if name then
		clientNames[creatureID] = name
		unanswered[creatureID] = nil
	end
	return name
end

-- The name of a creature as the character reads it: as the client showed it when it was
-- discovered, as the client names it now, as the tables have it for this language, or as the
-- data has it in English.
function ns.CreatureName(creature)
	return creature.localName or ns.ClientCreatureName(creature.id)
		or (ns.CreatureNames and ns.CreatureNames[ns.Locale] or {})[creature.id] or creature.name
end

-- ---------------------------------------------------------------------------------------------
-- zones and spots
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

-- Adds a spot that is not in the generated data, such as a creature the player skinned.
function ns.AddSpot(mapID, x, y, creatureID, count)
	local zone = ns.zones[mapID]
	if not zone then
		local names = ns.ZoneNames[mapID]
		zone = { mapID = mapID, name = names and names.enUS or tostring(mapID), spots = {} }
		ns.zones[mapID] = zone
		ns.zoneIDs[#ns.zoneIDs + 1] = mapID
	end
	local spot = { mapID = mapID, x = x, y = y, count = count or 1, ids = { creatureID }, discovered = true }
	zone.spots[#zone.spots + 1] = spot
	return spot
end

-- ---------------------------------------------------------------------------------------------
-- skill checks
-- ---------------------------------------------------------------------------------------------
-- "ok" when the character can skin the creature, "locked" when more skill is needed and
-- "unknown" when either the creature's level or the character's skill is unavailable.
function ns.CreatureStatus(creature, skill)
	if not creature.required or not skill then
		return "unknown"
	end
	return skill >= creature.required and "ok" or "locked"
end

-- A creature's level as shown to the player, for example "5", "5-6" or "?".
function ns.LevelText(creature)
	local L = ns.L
	if not creature.level then
		return L.levelUnknown
	end
	if creature.low ~= creature.high then
		return L.levelRange:format(creature.low, creature.high)
	end
	return tostring(creature.high)
end

-- Whether the character can skin `creature`, coloured, with how likely a skill-up is.
function ns.StatusText(creature, skill)
	local L, C = ns.L, ns.C
	local status = ns.CreatureStatus(creature, skill)
	if status == "ok" then
		return C.good .. L.canSkin .. "|r  ·  " .. C.dim .. L.skillUp[ns.SkillUp(creature.required, skill)] .. "|r"
	elseif status == "locked" then
		return C.bad .. L.needSkill:format(creature.required - skill) .. "|r"
	end
	return C.dim .. (creature.level and L.noSkill or L.levelUnknown) .. "|r"
end

-- The creature ID encoded in a unit GUID, or nil for players, other unit kinds, and a GUID the
-- client keeps secret (see ns.Readable).
function ns.CreatureIDFromGUID(guid)
	if not ns.Readable(guid) then
		return nil
	end
	local id = guid and guid:match("^Creature%-%d+%-%d+%-%d+%-%d+%-(%d+)")
	return id and tonumber(id) or nil
end

local STATUS_RANK = { ok = 1, unknown = 2, locked = 3 }

local function CompareRows(a, b)
	local rankA, rankB = STATUS_RANK[a.status], STATUS_RANK[b.status]
	if rankA ~= rankB then
		return rankA < rankB
	end
	local requiredA, requiredB = a.creature.required or 0, b.creature.required or 0
	if requiredA ~= requiredB then
		-- locked creatures list the closest to reach first; the others list the best first
		if rankA == 3 then
			return requiredA < requiredB
		end
		return requiredA > requiredB
	end
	return a.creature.name < b.creature.name
end

-- Reads the character's skill and works out, for every spot, which creatures can be skinned,
-- which leather that is and whether the spot should be shown under the current filter.
-- A spot is judged creature by creature: one beast above the skill never hides the rest.
function ns.EvaluateSpots()
	local skill = ns.GetSkinningSkill()
	local showAll = ns.db.filter == "all"
	ns.skill = skill
	for _, zone in pairs(ns.zones) do
		for _, spot in ipairs(zone.spots) do
			local rows, skinnable, locked, best, hardest = {}, 0, 0, nil, nil
			for _, creatureID in ipairs(spot.ids) do
				local creature = ns.creatures[creatureID]
				if creature then
					local status = ns.CreatureStatus(creature, skill)
					rows[#rows + 1] = { creature = creature, status = status }
					if creature.required and (not hardest or creature.required > hardest.required) then
						hardest = creature
					end
					if status == "ok" then
						skinnable = skinnable + 1
						if not best or creature.required > best.required then
							best = creature
						end
					elseif status == "locked" then
						locked = locked + 1
					else
						skinnable = skinnable + 1
					end
				end
			end
			table.sort(rows, CompareRows)
			spot.rows = rows
			spot.skinnable = skinnable
			spot.locked = locked
			spot.best = best
			if best then
				spot.ring = best.tier
			elseif not skill and hardest then
				-- Skinning not learned: the ring is still the leather the area gives, for when it is.
				spot.ring = hardest.tier
			else
				spot.ring = skinnable > 0 and "unknown" or "locked"
			end
			spot.shown = showAll or skinnable > 0
		end
	end
end
