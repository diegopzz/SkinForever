-- Remembers beasts the player skinned that the generated data does not place on the map.
local ADDON, ns = ...

local L = ns.L
local CELL, NEAR = 32, 0.08
-- The beast being skinned, read when the cast starts: by the time the cast ends the corpse
-- may already be gone, and the target may since have changed to something else entirely.
local casting, lastTarget

local function ReadUnit(unit)
	-- Where the client keeps the unit's identity secret (see ns.Readable), nothing is read.
	if not ns.UnitKnown(unit) then
		return nil
	end
	local id = ns.CreatureIDFromGUID(UnitGUID and UnitGUID(unit))
	local name = UnitName and UnitName(unit)
	if not ns.Readable(name) then
		name = nil
	end
	local level = UnitLevel and UnitLevel(unit)
	if not (id and name and level and level > 0) then
		return nil
	end
	return { id = id, name = name, level = level }
end

ns.On("PLAYER_TARGET_CHANGED", function()
	lastTarget = ReadUnit("target")
end)

ns.On("UNIT_SPELLCAST_START", function(_, unit, _, spellID)
	if unit == "player" and ns.IsSkinningSpell(spellID) then
		casting = ReadUnit("target")
	end
end)

local function ForgetCast(_, unit, _, spellID)
	if unit == "player" and ns.IsSkinningSpell(spellID) then
		casting = nil
	end
end
ns.On("UNIT_SPELLCAST_INTERRUPTED", ForgetCast)
ns.On("UNIT_SPELLCAST_FAILED", ForgetCast)

ns.On("UNIT_SPELLCAST_SUCCEEDED", function(_, unit, _, spellID)
	if unit ~= "player" or not ns.IsSkinningSpell(spellID) then
		return
	end
	local info = casting or ReadUnit("target") or lastTarget
	casting = nil
	ns.SaveDiscovery(info)
end)

-- True when a known spot of this creature already covers the position.
function ns.HasSpotNearby(mapID, creatureID, x, y)
	local zone = ns.zones[mapID]
	for _, spot in ipairs(zone and zone.spots or {}) do
		local dx, dy = spot.x - x, spot.y - y
		if dx * dx + dy * dy <= NEAR * NEAR then
			for _, id in ipairs(spot.ids) do
				if id == creatureID then
					return true
				end
			end
		end
	end
	return false
end

-- An invalid saved find must not break login or put a pin outside the map.
local function OnMap(x, y)
	return type(x) == "number" and x >= 0 and x <= 1 and type(y) == "number" and y >= 0 and y <= 1
end

function ns.ValidDiscovery(record)
	return type(record) == "table" and type(record.id) == "number" and record.id > 0 and record.id % 1 == 0
		and type(record.mapID) == "number" and record.mapID > 0 and record.mapID % 1 == 0
		and OnMap(record.x, record.y)
		and type(record.level) == "number" and record.level > 0 and record.level % 1 == 0
		and type(record.name) == "string" and record.name ~= ""
end

-- Puts a saved discovery on the map as a spot of its own.
function ns.RegisterDiscovery(record)
	local creature = ns.creatures[record.id]
	if not creature then
		creature = {
			id = record.id, name = record.name, low = record.level, high = record.level, flags = 0,
			discovered = true,
		}
		creature.level = record.level
		creature.required = ns.RequiredSkill(record.level)
		creature.tier = ns.TierForLevel(record.level)
		ns.creatures[record.id] = creature
	end
	-- The name the client showed when the creature was skinned, in the player's own language.
	creature.localName = record.name
	ns.AddSpot(record.mapID, record.x, record.y, record.id, 1)
	return creature
end

-- Saves a skinned creature as a discovery when no known spot explains where it was found.
function ns.SaveDiscovery(info)
	if not info then
		return false
	end
	local mapID = C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")
	local position = mapID and C_Map.GetPlayerMapPosition and C_Map.GetPlayerMapPosition(mapID, "player")
	local x, y = ns.SplitPosition(position)
	if not OnMap(x, y) then
		return false
	end
	-- The player stands within a few yards of the corpse, so one cell of this size per find
	-- is enough: skinning a herd there will not save a spot for every single animal.
	local key = info.id .. ":" .. mapID .. ":" .. math.floor(x * CELL) .. ":" .. math.floor(y * CELL)
	if ns.db.discoveries[key] or ns.HasSpotNearby(mapID, info.id, x, y) then
		return false
	end
	local record = {
		key = key, id = info.id, name = info.name, level = info.level,
		mapID = mapID, x = x, y = y, at = time(),
	}
	ns.db.discoveries[key] = record
	ns.RegisterDiscovery(record)
	ns.EvaluateSpots()
	ns.SendMessage("SpotsChanged")
	ns.Print(L.discovered:format(info.name, info.level, ns.ZoneDisplayName(mapID)))
	return true
end

-- Saves the targeted beast by hand, for a creature that is not being skinned right now.
function ns.DiscoverFromTarget()
	local info = ReadUnit("target")
	if not info then
		ns.Print(L.discoverNothing)
	elseif not ns.SaveDiscovery(info) then
		ns.Print(L.discoverKnown)
	end
end

-- Puts the saved discoveries back on the map. Run once the zones are resolved.
function ns.LoadDiscoveries()
	local count = 0
	for _, record in pairs(ns.db.discoveries) do
		if ns.ValidDiscovery(record) then
			ns.RegisterDiscovery(record)
			count = count + 1
		end
	end
	return count
end
