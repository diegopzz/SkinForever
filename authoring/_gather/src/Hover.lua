-- The world under the mouse: when the tooltip names a kind of node, the add-on adds to that
-- tooltip what it knows, and remembers where the node stands when the map has none there.
local ADDON, ns = ...

local L, C = ns.L, ns.C
local CELL, NEAR = 32, 0.08 -- one cell of the map per find, and how far a known patch counts as the same place
local hooked, appended = false, false

-- The kind of node the tooltip names, or nothing. Only a tooltip the world itself owns counts: an
-- item's link in chat names the same things, and it is not a node standing anywhere.
function ns.HoveredNode(tooltip)
	if not (tooltip and tooltip.IsOwned and WorldFrame and tooltip:IsOwned(WorldFrame)) then
		return nil
	end
	local first = _G["GameTooltipTextLeft1"]
	local text = first and first.GetText and first:GetText()
	return ns.NodeByText(text), text
end

-- Adds what the add-on knows of `node` to the tooltip: the skill it takes, what gathering gives
-- and whether the character can gather it.
local function Append(tooltip, node)
	if appended then
		return
	end
	appended = true
	tooltip:AddLine(" ")
	tooltip:AddLine(C.accent .. L.title .. "|r")
	if node.required then
		tooltip:AddDoubleLine(ns.SkillName(), tostring(node.required), 1, 0.82, 0.24, 1, 1, 1)
		tooltip:AddDoubleLine(L.gives, ns.LootText(node, 3), 1, 0.82, 0.24, 1, 0.83, 0.42)
	end
	tooltip:AddLine(ns.StatusText(node, ns.skill))
end

-- What the add-on does with its tooltip standing in the world over a node: it says what it knows
-- of the node, and remembers where it stands when the setting is on.
local function Read(tooltip)
	local node, text = ns.HoveredNode(tooltip)
	if not node then
		return
	end
	Append(tooltip, node)
	if ns.db.learn then
		ns.SaveDiscovery(node, text)
	end
end

-- True when a known patch of this kind already covers the position.
function ns.HasSpotNearby(mapID, kindID, x, y)
	local zone = ns.zones[mapID]
	for _, spot in ipairs(zone and zone.spots or {}) do
		local dx, dy = spot.x - x, spot.y - y
		if dx * dx + dy * dy <= NEAR * NEAR then
			for _, id in ipairs(spot.ids) do
				if id == kindID then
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

local function ValidDiscovery(record)
	return type(record) == "table" and type(record.id) == "number" and record.id > 0 and record.id % 1 == 0
		and type(record.mapID) == "number" and record.mapID > 0 and record.mapID % 1 == 0
		and OnMap(record.x, record.y)
		and (record.name == nil or type(record.name) == "string")
end

-- Puts a saved discovery on the map as a patch of its own.
function ns.RegisterDiscovery(record)
	local node = ns.nodes[record.id]
	if not node then
		return nil
	end
	-- The name the client showed when the node was found, in the player's own language.
	node.localName = record.name
	ns.AddSpot(record.mapID, record.x, record.y, record.id, 1)
	return node
end

-- Saves a node the mouse is over as a discovery when no known patch explains where it stands.
-- The character stands within a few yards of it, so where the character stands is where it is put.
function ns.SaveDiscovery(node, asShown)
	if not node then
		return false
	end
	local mapID = C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")
	local position = mapID and C_Map.GetPlayerMapPosition and C_Map.GetPlayerMapPosition(mapID, "player")
	local x, y = ns.SplitPosition(position)
	-- Only a place on the map itself: the client's answer for one is always within the map.
	if not OnMap(x, y) then
		return false
	end
	local key = node.id .. ":" .. mapID .. ":" .. math.floor(x * CELL) .. ":" .. math.floor(y * CELL)
	if ns.db.discoveries[key] or ns.HasSpotNearby(mapID, node.id, x, y) then
		return false
	end
	local record = {
		key = key, id = node.id, name = asShown or ns.NodeName(node), mapID = mapID, x = x, y = y, at = time(),
	}
	ns.db.discoveries[key] = record
	ns.RegisterDiscovery(record)
	ns.EvaluateSpots()
	ns.SendMessage("SpotsChanged")
	ns.Print(L.discovered:format(record.name, ns.ZoneDisplayName(mapID)))
	return true
end

-- Saves the node under the mouse by hand, whether the setting to learn by the way is on or off.
function ns.SaveHovered()
	local tooltip = GameTooltip
	local node, text = ns.HoveredNode(tooltip)
	if not node then
		ns.Print(L.discoverNothing)
	elseif not ns.SaveDiscovery(node, text) then
		ns.Print(L.discoverKnown)
	end
end

-- Puts the saved discoveries back on the map. Run once the zones are resolved.
function ns.LoadDiscoveries()
	local count = 0
	for _, record in pairs(ns.db.discoveries) do
		if ValidDiscovery(record) then
			-- Saved under a map's number of an earlier client: found again as the zones are.
			local mapID = ns.ResolveZone(record.mapID)
			if mapID then
				record.mapID = mapID
				if ns.RegisterDiscovery(record) then
					count = count + 1
				end
			end
		end
	end
	return count
end

-- Hooks the game's tooltip, once.
function ns.SetupNodeTooltips()
	if hooked or not (GameTooltip and GameTooltip.HookScript) then
		return
	end
	hooked = true
	ns.Hook(GameTooltip, "OnShow", function(tooltip)
		if tooltip ~= GameTooltip or appended then
			return
		end
		Read(tooltip)
	end)
	-- The client may fill its tooltip a moment after it shows it: what the showing found nothing
	-- of is looked for again while the tooltip stands, the block being added once.
	ns.Hook(GameTooltip, "OnUpdate", function(tooltip)
		if tooltip ~= GameTooltip or appended then
			return
		end
		Read(tooltip)
	end)
	ns.Hook(GameTooltip, "OnTooltipCleared", function()
		-- The tooltip can report the same node more than once; the block is added once for each
		-- time it is shown.
		appended = false
	end)
end
