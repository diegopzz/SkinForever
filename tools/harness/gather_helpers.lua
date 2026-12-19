-- What the gathering scenarios share: a log-in, access to the add-on's data, and the stands
-- for reading what it said and for changing its settings. No test of its own; it is loaded
-- before the scenarios of every session.
local W, ns = WOW_STUB.world, NS

-- Logs the character in: the fake client is told the name of every zone the data has, as a
-- real one knows them from the start, and the add-on starts.
local function login()
	for id, names in pairs(ns.ZoneNames) do
		W.names[id] = names[WOW_STUB.locale or "enUS"] or names.enUS
		WOW_STUB.AddZone(id)
	end
	WOW_STUB.loggedIn = true
	return WOW_STUB.Fire("PLAYER_LOGIN")
end
LOGIN = login

local function everySpot(visit)
	for _, zone in pairs(ns.zones) do
		for _, spot in ipairs(zone.spots) do
			visit(spot, zone)
		end
	end
end
EVERY_SPOT = everySpot

-- The kinds of node the add-on knows, the ones that take the least skill first.
local function bySkill(list)
	table.sort(list, function(a, b)
		if a.required ~= b.required then
			return a.required < b.required
		end
		return a.name < b.name
	end)
	return list
end

-- The kinds of node that something is on record of what gathering gives.
local function nodesBySkill()
	local list = {}
	for _, node in pairs(ns.nodes) do
		if ns.Loot and ns.Loot[node.id] then
			list[#list + 1] = node
		end
	end
	return bySkill(list)
end
NODES = nodesBySkill

-- The kinds nothing is on record yet of what gathering gives: the game's newest nodes.
local function unrecorded()
	local list = {}
	for _, node in pairs(ns.nodes) do
		if not (ns.Loot and ns.Loot[node.id]) then
			list[#list + 1] = node
		end
	end
	return bySkill(list)
end
UNRECORDED = unrecorded

-- Every kind of node the add-on knows, the easiest first.
local function everyKind()
	local list = unrecorded()
	for _, node in ipairs(nodesBySkill()) do
		list[#list + 1] = node
	end
	return bySkill(list)
end
EVERY_KIND = everyKind

-- The easiest kind of node that is found in at least `least` zones, once the add-on has started.
local function commonNode(least)
	for _, node in ipairs(nodesBySkill()) do
		local found = ns.FindNodes(node.name)
		if found and #found >= least then
			return node
		end
	end
end
COMMON_NODE = commonNode

-- The easiest kind of node that has a patch in the zone `mapID`.
local function nodeIn(mapID)
	for _, node in ipairs(nodesBySkill()) do
		for _, spot in ipairs(ns.zones[mapID].spots) do
			for _, kindID in ipairs(spot.ids) do
				if kindID == node.id then
					return node
				end
			end
		end
	end
end
NODE_IN = nodeIn

-- A zone that holds the kind of node `node`, and a patch of it there: the first by map ID.
local function home(node)
	for _, mapID in ipairs(ns.zoneIDs) do
		for _, spot in ipairs(ns.zones[mapID].spots) do
			for _, kindID in ipairs(spot.ids) do
				if kindID == node.id then
					return mapID, spot
				end
			end
		end
	end
end
HOME = home

-- How many zones hold a patch with a node of the band.
local function zonesWithBand(band)
	local zones = 0
	for _, mapID in ipairs(ns.zoneIDs) do
		local holds = false
		for _, spot in ipairs(ns.zones[mapID].spots) do
			for _, kindID in ipairs(spot.ids) do
				holds = holds or ns.nodes[kindID].band == band
			end
		end
		if holds then
			zones = zones + 1
		end
	end
	return zones
end
ZONES_WITH_BAND = zonesWithBand

-- The first zone that has both shown and hidden patches under the current filter.
local function mixedZone()
	for _, mapID in ipairs(ns.zoneIDs) do
		local shown, total = COUNTS(mapID)
		if shown > 3 and shown < total then
			return mapID
		end
	end
end
MIXED_ZONE = mixedZone

-- How many of a zone's patches are shown, and how many it has.
function COUNTS(mapID)
	local shown, total = 0, 0
	for _, spot in ipairs(ns.zones[mapID].spots) do
		total = total + 1
		if spot.shown then
			shown = shown + 1
		end
	end
	return shown, total
end
SHOWN_IN = COUNTS

function OPEN_MAP(mapID)
	WorldMapFrame:Show()
	WorldMapFrame:SetMapID(mapID)
	WOW_STUB.Tick(0.5, 5)
end

-- The icon on screen for `spot`, where the map shows its zone.
local function iconOf(spot)
	for _, icon in ipairs(WOW_STUB.MapIcons()) do
		if icon.spot == spot then
			return icon
		end
	end
end
ICON_OF = iconOf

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

-- What every line the add-on prints begins with.
SAY_PREFIX = ns.C.accent .. ns.L.title .. ":|r "

-- The lines the add-on printed since `from`, each without that beginning. Lines of the help,
-- which the client prints plain, are given as they are.
function SAID(from)
	local lines = {}
	for index = from + 1, #WOW_STUB.chat do
		local line = WOW_STUB.chat[index]
		lines[#lines + 1] = line:sub(1, #SAY_PREFIX) == SAY_PREFIX and line:sub(#SAY_PREFIX + 1) or line
	end
	return lines
end

-- Sets the character's skill in the node's profession, as the client reports a change of it, and
-- gives the one there was before.
function SKILL(value)
	local before = W.player.skill
	W.player.skill = value
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
	return before
end
