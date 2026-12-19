-- Zoomed out: the patches as dots on the continent maps and on the world map. The fitting of the
-- world map is Skin Forever's code to the letter, which its own scenarios go through case by
-- case; here it is checked with the stand-in's map and once with the client's own rows.
local W, ns = WOW_STUB.world, NS
local ADDON = WOW_STUB.addon
local L = ns.L

-- The add-on's own dot texture, built without a backslash in this file.
local SLASH = string.char(92)
local DOT = table.concat({ "Interface", "AddOns", ADDON, "assets", "dot.tga" }, SLASH)

local function same(x1, y1, x2, y2)
	return math.abs(x1 - x2) < 0.00001 and math.abs(y1 - y2) < 0.00001
end

local function countView(view)
	local count = 0
	for _, icon in ipairs(WOW_STUB.MapIcons()) do
		if icon.view == view then
			count = count + 1
		end
	end
	return count
end

-- Whether the stand-in files a map underneath a continent.
local function under(mapID, ancestor)
	local current = mapID
	while current and W.zones[current] do
		current = W.zones[current].parent
		if current == ancestor then
			return true
		end
	end
	return false
end

-- A map in a space of its own, such as a battleground, cannot be placed on a continent's map by
-- the library, and the world map has no part for its space at all.
local function sharesSpace(mapID, instance)
	return W.zones[mapID].instance == instance
end

local function hasPartOnWorld(mapID)
	for _, row in ipairs(W.worldRows) do
		if row.instance == W.zones[mapID].instance then
			return true
		end
	end
	return false
end

local function continentOf(mapID)
	local current = mapID
	while W.zones[current].mapType ~= Enum.UIMapType.Continent do
		current = W.zones[current].parent
	end
	return current
end

-- How the map library is told about a part of the world map. It describes the part as if it
-- ran across the whole map from its edge at coordinate zero, so its size is larger than the
-- part itself and its start lies beyond the map.
local function libraryRow(row)
	local across, down = row.x1 - row.x0, row.y1 - row.y0
	return row.width / across, row.height / down, row.left + row.width * row.x0 / across, row.top + row.height * row.y0 / down
end

-- Where a patch lies on its continent's map and on the world map, worked out from the stand-in's
-- own geography and nothing of the add-on's.
local function worldOf(spot)
	local zone = W.zones[spot.mapID]
	-- the first value of a position runs along the map's y axis, the second along its x axis
	return zone.top - zone.height * spot.y, zone.left - zone.width * spot.x
end

local function onContinent(spot)
	local continent = W.zones[continentOf(spot.mapID)]
	local north, west = worldOf(spot)
	return (continent.left - west) / continent.width, (continent.top - north) / continent.height
end

local function onWorld(spot)
	local north, west = worldOf(spot)
	for _, row in ipairs(W.worldRows) do
		if row.instance == W.zones[spot.mapID].instance then
			return row.x0 + (row.left - west) / row.width * (row.x1 - row.x0),
				row.y0 + (row.top - north) / row.height * (row.y1 - row.y0)
		end
	end
	return nil
end

local function dots()
	local list = {}
	for _, pin in ipairs(WorldMapFrame.pins) do
		if pin.icon then
			list[#list + 1] = pin
		end
	end
	return list
end

local function isDot(icon, view, size)
	EQUAL(icon.view, view, "on screen as a dot of a " .. view .. " map")
	EQUAL(icon.dot ~= nil, true, "it is a dot")
	EQUAL(icon.dot:GetTexture(), DOT, "wearing the add-on's own dot texture")
	EQUAL(icon.dot:GetWidth(), size, "of this map's dot size")
	EQUAL(icon.ring, nil, "not the full icon")
	CHECK(icon:GetWidth() > size, "with a larger area that takes the mouse")
end

-- The patches of the zones under `continent`, shown, that lie in the continent's own space.
local function shownOn(continent)
	local expected = 0
	for _, mapID in ipairs(ns.zoneIDs) do
		if under(mapID, continent) and sharesSpace(mapID, W.zones[continent].instance) then
			expected = expected + SHOWN_IN(mapID)
		end
	end
	return expected
end

TEST("zoomed out to a continent, the patches of its zones are dots in their places", function()
	local before = SKILL(100)
	for _, continent in ipairs({ 1414, 1415 }) do
		OPEN_MAP(continent)
		EQUAL(countView("zone"), 0, "no full icons on a continent map")
		local expected = shownOn(continent)
		local placed = dots()
		CHECK(expected > 20, "the continent has many patches to show")
		EQUAL(#placed, expected, "one dot per shown patch of its zones")
		for _, pin in ipairs(placed) do
			isDot(pin.icon, "continent", 12)
			CHECK(under(pin.icon.spot.mapID, continent), "of a zone under this continent")
			CHECK(pin.icon.spot.shown, "and one that passes the filter")
			local x, y = onContinent(pin.icon.spot)
			CHECK(same(x, y, pin.nx, pin.ny), "where its zone puts it on the continent")
		end
	end
	-- A dot answers the mouse like an icon does.
	OPEN_MAP(1414)
	local pin = dots()[1]
	local icon = pin.icon
	WOW_STUB.Run(icon, "OnEnter")
	CHECK(GameTooltip:IsOwned(icon), "hovering opens the tooltip")
	EQUAL(GameTooltip.lines[1][1], ns.ZoneDisplayName(icon.spot.mapID), "named after its zone, which a continent map does not show")
	WOW_STUB.Run(icon, "OnLeave")
	W.waypoint = nil
	WOW_STUB.Run(icon, "OnClick", "RightButton")
	CHECK(W.waypoint ~= nil and W.waypoint.mapID == icon.spot.mapID and same(W.waypoint.x, W.waypoint.y, icon.spot.x, icon.spot.y),
		"right-click puts the waypoint on the patch in its own zone")
	local window = _G[ADDON .. "Details"]
	WOW_STUB.Run(icon, "OnClick", "LeftButton")
	CHECK(window:IsShown(), "left-click opens the window")
	EQUAL(window.title:GetText(), ns.ZoneDisplayName(icon.spot.mapID), "for that zone's patch")
	SKILL(before)
end)

TEST("zoomed out to the world, every patch is a dot on its own continent's part of the map", function()
	-- With every patch shown, so that the count of those left out means something.
	local before = SKILL(400)
	OPEN_MAP(947)
	local expected, apart, apartZones = 0, 0, {}
	for _, mapID in ipairs(ns.zoneIDs) do
		if hasPartOnWorld(mapID) then
			expected = expected + SHOWN_IN(mapID)
		else
			-- a battleground and an isle the client keeps apart: there is no place for them
			apart = apart + SHOWN_IN(mapID)
			apartZones[#apartZones + 1] = ns.zones[mapID].name
		end
	end
	CHECK(apart > 0, "some patches belong to spaces the world map has no part for: " .. table.concat(apartZones, ", "))
	local placed = dots()
	EQUAL(#placed, expected, "one dot for every shown patch that the world map has a place for")
	EQUAL(countView("zone"), 0, "no full icons on the world map")
	local left, right = 0, 0
	for _, pin in ipairs(placed) do
		isDot(pin.icon, "world", 9)
		local x, y = onWorld(pin.icon.spot)
		CHECK(x ~= nil, "the patch's continent has a part of the world map")
		CHECK(same(x, y, pin.nx, pin.ny), "on the part its continent occupies, where its zone puts it")
		if W.zones[pin.icon.spot.mapID].instance == 1 then
			left = left + 1
			CHECK(pin.nx < 0.5, "a patch of the western continent is on the western part")
		else
			right = right + 1
			CHECK(pin.nx > 0.5, "a patch of the eastern continent is on the eastern part")
		end
	end
	CHECK(left > 20 and right > 20, "both continents carry dots")
	CHECK(not (left == #placed), "and the two are not mixed up")

	-- What was read from the client's world map is exactly how it lays it out.
	local HBD = LibStub("HereBeDragons-2.0")
	for _, row in ipairs(W.worldRows) do
		local data = HBD.worldMapData[row.instance]
		CHECK(data ~= nil, "the library holds the part of instance " .. row.instance)
		local width, height, mapLeft, top = libraryRow(row)
		-- The line is found through sampled points, so the numbers agree to a rounding error.
		CHECK(math.abs(data[1] - width) <= math.abs(width) * 0.000000001, "its width, as if across the whole map")
		CHECK(math.abs(data[2] - height) <= math.abs(height) * 0.000000001, "its height")
		CHECK(math.abs(data[3] - mapLeft) <= math.abs(mapLeft) * 0.000000001, "and where it starts, beyond the map")
		CHECK(math.abs(data[4] - top) <= math.abs(top) * 0.000000001, "where it starts on the other axis")
	end
	SKILL(before)
end)

TEST("the dots for zoomed-out maps can be switched off from the settings page", function()
	OPEN_MAP(1414)
	CHECK(#dots() > 0, "dots on the continent map")
	SET_OPTION("zoomedOut", false)
	EQUAL(ns.db.zoomedOut, false, "the setting is off")
	EQUAL(#dots(), 0, "no dots on the continent map")
	OPEN_MAP(947)
	EQUAL(#dots(), 0, "and none on the world map")
	OPEN_MAP(ns.zoneIDs[1])
	CHECK(countView("zone") > 0, "a zone map still has its icons")
	SET_OPTION("zoomedOut", true)
	OPEN_MAP(1414)
	CHECK(#dots() > 0, "and they are back")
end)

TEST("with 'show all' on, the dots of patches above the skill are dimmed; the size setting grows the dots", function()
	local before = SKILL(100)
	WOW_STUB.Slash("filter all")
	OPEN_MAP(1415)
	local expected = 0
	for _, mapID in ipairs(ns.zoneIDs) do
		if under(mapID, 1415) and sharesSpace(mapID, W.zones[1415].instance) then
			expected = expected + #ns.zones[mapID].spots
		end
	end
	local placed = dots()
	EQUAL(#placed, expected, "a dot for every patch of the continent's zones")
	local dimmed = 0
	for _, pin in ipairs(placed) do
		if pin.icon.spot.ring == "locked" then
			dimmed = dimmed + 1
			EQUAL(pin.icon:GetAlpha(), 0.55, "a patch entirely above the skill is dimmed")
		else
			EQUAL(pin.icon:GetAlpha(), 1, "the others are not")
		end
	end
	CHECK(dimmed > 0, "the continent has patches above the skill")
	WOW_STUB.Slash("filtro disponibles")
	ns.db.iconScale = 1.5
	ns.RefreshPinAppearance()
	for _, pin in ipairs(dots()) do
		EQUAL(pin.icon.dot:GetWidth(), 18, "the size setting grows the dots")
	end
	ns.db.iconScale = 1
	ns.ApplySettings()
	SKILL(before)
end)

TEST("dots are reused from view to view, and a zone map gets its icons back", function()
	OPEN_MAP(947)
	local frames, world = #WOW_STUB.frames, #dots()
	CHECK(world > 100, "many dots on the world map")
	for _ = 1, 3 do
		OPEN_MAP(ns.zoneIDs[1])
		OPEN_MAP(1414)
		OPEN_MAP(947)
	end
	EQUAL(#WOW_STUB.frames, frames, "no frame is created again")
	EQUAL(#dots(), world, "and the same dots are back on the world map")
	OPEN_MAP(ns.zoneIDs[1])
	EQUAL(countView("zone"), SHOWN_IN(ns.zoneIDs[1]), "a zone map shows its own patches as icons")
	EQUAL(#dots() - countView("zone"), 0, "and no dot is left over")
end)

TEST("with the client's own world map, the numbers read from it are the map library's own", function()
	-- The client's two rows for its world map (UiMapAssignment, build 1.60.1.71346): which part of
	-- the map shows which continent, and where that is in the world. The stand-in's map is swapped
	-- for them, as the stand-in does not lay a world out.
	local function row(instance, x0, y0, x1, y1, left, top, width, height)
		return { instance = instance, x0 = x0, y0 = y0, x1 = x1, y1 = y1, left = left, top = top, width = width, height = height }
	end
	local real = {
		row(0, 0.5505, 0.0994, 0.8966, 0.8691, 8000, 6933.2998, 15466.7002, 22933.2998),
		row(1, 0.0399, 0.0855, 0.4083, 0.9234, 6933.2998, 12266.7002, 16533.2998, 25066.7002),
	}
	local standIn = W.worldRows
	local data = LibStub("HereBeDragons-2.0").worldMapData
	local before = { [0] = {}, [1] = {} }
	for instance in pairs(before) do
		for index = 1, 4 do
			before[instance][index] = data[instance][index]
		end
	end
	local function sample(mapX, mapY)
		local instance, position = C_Map.GetWorldPosFromMapPos(947, CreateVector2D(mapX, mapY))
		local first, second = ns.SplitPosition(position)
		if instance then
			return instance, first, second
		end
		return nil
	end
	W.worldRows = real
	CHECK(ns.FitWorldMap(sample), "the client's answer makes sense")
	-- What the map library carries for WoW Forever since its r35, from the same table of the client's.
	local expected = { [0] = { 44688.53, 29795.12, 32601.03, 9894.93 }, [1] = { 44878.66, 29916.1, 8723.96, 14824.53 } }
	for instance, numbers in pairs(expected) do
		local fitted = data[instance]
		CHECK(fitted ~= nil, "a fit for continent " .. instance)
		for index = 1, 4 do
			CHECK(math.abs(fitted[index] - numbers[index]) < 0.5, "number " .. index .. " for continent " .. instance)
		end
	end
	-- Back to the stand-in's map, and with it the library's numbers for that.
	W.worldRows = standIn
	CHECK(ns.FitWorldMap(sample), "the stand-in's map again")
	for instance in pairs(before) do
		for index = 1, 4 do
			EQUAL(data[instance][index], before[instance][index], "the numbers for the stand-in's map are back")
		end
	end
end)
