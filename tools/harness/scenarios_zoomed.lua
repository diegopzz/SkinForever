-- Zoomed out: the spots as dots on the continent maps and on the world map; the round button and the settings it opens.
local W, ns = WOW_STUB.world, NS
local HBD = LibStub("HereBeDragons-2.0")

-- The add-on's own texture paths, built without a backslash in this file.
local SLASH = string.char(92)
local DOT = table.concat({ "Interface", "AddOns", WOW_STUB.addon, "assets", "tier-dot.tga" }, SLASH)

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

-- Where a spot lies on its continent's map and on the world map, worked out from the stand-in's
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
	EQUAL(icon.dot:GetTexture(), DOT, "wearing the dot texture")
	EQUAL(icon.dot:GetWidth(), size, "of this map's dot size")
	EQUAL(icon.ring, nil, "not the full icon")
	CHECK(icon:GetWidth() > size, "with a larger area that takes the mouse")
end

TEST("zoomed out to a continent, the spots of its zones are dots in their places", function()
	W.player.skill = 100
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
	for _, continent in ipairs({ 1414, 1415 }) do
		OPEN_MAP(continent)
		EQUAL(countView("zone"), 0, "no full icons on a continent map")
		local expected = 0
		for _, mapID in ipairs(ns.zoneIDs) do
			if under(mapID, continent) and sharesSpace(mapID, W.zones[continent].instance) then
				expected = expected + SHOWN_IN(mapID)
			end
		end
		local placed = dots()
		CHECK(expected > 20, "the continent has many spots to show")
		EQUAL(#placed, expected, "one dot per shown spot of its zones")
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
	local pin, icon = dots()[1], nil
	icon = pin.icon
	WOW_STUB.Run(icon, "OnEnter")
	CHECK(GameTooltip:IsOwned(icon), "hovering opens the tooltip")
	EQUAL(GameTooltip.lines[1][1], ns.ZoneDisplayName(icon.spot.mapID), "named after its zone, which a continent map does not show")
	WOW_STUB.Run(icon, "OnLeave")
	W.waypoint = nil
	WOW_STUB.Run(icon, "OnClick", "RightButton")
	CHECK(W.waypoint and W.waypoint.mapID == icon.spot.mapID and same(W.waypoint.x, W.waypoint.y, icon.spot.x, icon.spot.y), "right-click puts the waypoint on the spot in its own zone")
	local window = _G.SkinForeverDetails
	WOW_STUB.Run(icon, "OnClick", "LeftButton")
	CHECK(window:IsShown(), "left-click opens the window")
	EQUAL(window.title:GetText(), ns.ZoneDisplayName(icon.spot.mapID), "for that zone's spot")
end)

TEST("zoomed out to the world, every spot is a dot on its own continent's part of the map", function()

	-- With every spot shown, so that the count of those left out means something. Above everything,
	-- the world dragons' 310 included.
	W.player.skill = 400
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
	OPEN_MAP(947)	local expected, apart = 0, 0
	for _, mapID in ipairs(ns.zoneIDs) do
		if hasPartOnWorld(mapID) then
			expected = expected + SHOWN_IN(mapID)
		else
			-- a battleground and an isle the client keeps apart: there is no place for them
			apart = apart + SHOWN_IN(mapID)
		end
	end
	-- Alterac Valley's and Zephras Isle's, counted from the data rather than known.
	local apartZones = 0
	for _, mapID in ipairs(ns.zoneIDs) do
		if not hasPartOnWorld(mapID) and SHOWN_IN(mapID) > 0 then
			apartZones = apartZones + 1
		end
	end
	EQUAL(apartZones, 2, "two zones, a battleground and an isle the client keeps apart, lie where the world map has no part")
	CHECK(apart > 0, "their spots belong to spaces the world map has no part for")
	CHECK(apart < expected, "and they are fewer than those the world map has a place for")
	local placed = dots()
	EQUAL(#placed, expected, "one dot for every shown spot that the world map has a place for")
	EQUAL(countView("zone"), 0, "no full icons on the world map")
	local left, right = 0, 0
	for _, pin in ipairs(placed) do
		isDot(pin.icon, "world", 9)
		local x, y = onWorld(pin.icon.spot)
		CHECK(x ~= nil, "the spot's continent has a part of the world map")
		CHECK(same(x, y, pin.nx, pin.ny), "on the part its continent occupies, where its zone puts it")
		if W.zones[pin.icon.spot.mapID].instance == 1 then
			left = left + 1
			CHECK(pin.nx < 0.5, "a spot of the western continent is on the western part")
		else
			right = right + 1
			CHECK(pin.nx > 0.5, "a spot of the eastern continent is on the eastern part")
		end
	end
	CHECK(left > 20 and right > 20, "both continents carry dots")
	CHECK(not (left == #placed), "and the two are not mixed up")
	-- Back to a character of skill 100 for the scenarios that follow.
	W.player.skill = 100
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
end)
TEST("what was read from the client's world map is exactly how it lays it out", function()
	local HBD = LibStub("HereBeDragons-2.0")
	for _, row in ipairs(W.worldRows) do
		local data = HBD.worldMapData[row.instance]
		CHECK(data ~= nil, "the library holds the part of instance " .. row.instance)
		-- The line is found through sampled points, so the numbers agree to a rounding error.
		local function close(actual, expected, what)
			CHECK(math.abs(actual - expected) <= math.abs(expected) * 0.000000001, what .. ": expected " .. expected .. ", got " .. actual)
		end
		local width, height, left, top = libraryRow(row)
		close(data[1], width, "its width, as if across the whole map")
		close(data[2], height, "its height")
		close(data[3], left, "and where it starts, beyond the map")
		close(data[4], top, "where it starts on the other axis")
	end
end)

TEST("when the client's answer about its world map makes no sense, nothing goes there", function()
	local HBD = LibStub("HereBeDragons-2.0")
	local before = {}
	for instance, data in pairs(HBD.worldMapData) do
		before[instance] = { data[1], data[2], data[3], data[4] }
	end
	local function untouched()
		for instance, saved in pairs(before) do
			local now = HBD.worldMapData[instance]
			for index = 1, 4 do
				EQUAL(now[index], saved[index], "the library's numbers for instance " .. instance .. " are as they were")
			end
		end
	end
	EQUAL(ns.FitWorldMap(function() return nil end), false, "no answer at all: no world map")
	untouched()
	-- An answer that is not a straight conversion from the map to the world.
	local crooked = function(mapX, mapY)
		if mapX < 0.5 then
			return nil
		end
		return 0, mapY * 1000 + (mapX * 100) % 7, 20000 - mapX * 20000
	end
	EQUAL(ns.FitWorldMap(crooked), false, "a crooked answer: no world map")
	untouched()
	-- One value everywhere is no line to follow.
	EQUAL(ns.FitWorldMap(function() return 0, 5, 5 end), false, "one value everywhere: no world map")
	untouched()
	-- Only a single column of the map answered.
	local strip = function(mapX)
		if math.abs(mapX - 0.3) > 0.01 then
			return nil
		end
		return 0, 14000 - mapX * 0, 119000
	end
	EQUAL(ns.FitWorldMap(strip), false, "too little to go by: no world map")
	untouched()
end)

TEST("the world map is read aright however the client reports it", function()
	local HBD = LibStub("HereBeDragons-2.0")
	local saved = {}
	for instance, data in pairs(HBD.worldMapData) do
		saved[instance] = { data[1], data[2], data[3], data[4] }
	end
	local function checkRows(label)
		for _, row in ipairs(W.worldRows) do
			local data = HBD.worldMapData[row.instance]
			local width, height, left, top = libraryRow(row)
			CHECK(data and math.abs(data[1] - width) <= width * 0.000000001 and math.abs(data[2] - height) <= height * 0.000000001
				and math.abs(data[3] - left) <= math.abs(left) * 0.000000001 and math.abs(data[4] - top) <= math.abs(top) * 0.000000001, label)
		end
	end
	-- The two values of a position reported the other way round.
	local swapped = function(mapX, mapY)
		local instance, position = C_Map.GetWorldPosFromMapPos(947, CreateVector2D(mapX, mapY))
		if not position then
			return nil
		end
		return instance, position.y, position.x
	end
	EQUAL(ns.FitWorldMap(swapped), true, "values the other way round")
	checkRows("still the exact layout")
	-- Open sea answered with the nearest edge of a continent.
	local clamped = function(mapX, mapY)
		local row = mapX < 0.48 and W.worldRows[2] or W.worldRows[1]
		local across = math.max(0, math.min(1, (mapX - row.x0) / (row.x1 - row.x0)))
		local down = math.max(0, math.min(1, (mapY - row.y0) / (row.y1 - row.y0)))
		return row.instance, row.top - row.height * down, row.left - row.width * across
	end
	EQUAL(ns.FitWorldMap(clamped), true, "open sea answered with the nearest edge")
	checkRows("again the exact layout")
	for instance, data in pairs(saved) do
		local now = HBD.worldMapData[instance]
		for index = 1, 4 do
			now[index] = data[index]
		end
	end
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

TEST("with 'show all' on, the dots of spots above the skill are dimmed; size applies to dots", function()
	-- With a Skinning of 100, every area whose beasts stand above level 20 is above the character.
	local before = W.player.skill
	W.player.skill = 100
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
	WOW_STUB.Slash("filter all")
	OPEN_MAP(1415)
	local expected = 0
	for _, mapID in ipairs(ns.zoneIDs) do
		if under(mapID, 1415) and sharesSpace(mapID, W.zones[1415].instance) then
			expected = expected + #ns.zones[mapID].spots
		end
	end
	local placed = dots()
	EQUAL(#placed, expected, "a dot for every spot of the continent's zones")
	local dimmed = 0
	for _, pin in ipairs(placed) do
		if pin.icon.spot.ring == "locked" then
			dimmed = dimmed + 1
			EQUAL(pin.icon:GetAlpha(), 0.55, "a spot entirely above the skill is dimmed")
		else
			EQUAL(pin.icon:GetAlpha(), 1, "the others are not")
		end
	end
	CHECK(dimmed > 0, "the continent has spots above the skill")
	WOW_STUB.Slash("filtro disponibles")
	ns.db.iconScale = 1.5
	ns.RefreshPinAppearance()
	for _, pin in ipairs(dots()) do
		EQUAL(pin.icon.dot:GetWidth(), 18, "the size setting grows the dots")
	end
	ns.db.iconScale = 1
	ns.ApplySettings()
	W.player.skill = before
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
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
	CHECK(countView("zone") == SHOWN_IN(ns.zoneIDs[1]), "a zone map shows its own spots as icons")
	EQUAL(#dots() - countView("zone"), 0, "and no dot is left over")
end)

TEST("the add-on's round button stands in the map's column of them, and opens the game's options", function()
	local button = MAP_BUTTON()
	-- The map opened afresh.
	WorldMapFrame:Hide()
	OPEN_MAP(ns.zoneIDs[1])
	CHECK(button:IsVisible(), "the button is on the map")

	-- A member of the stack the other add-ons' round buttons stand in, after them: the map's own
	-- pin button, one from another add-on, then this one, a button's height apart.
	local stack = LibStub("Krowi_WorldMapButtons-1.4")
	EQUAL(stack.Buttons[#stack.Buttons], button, "the last of the stack")
	EQUAL(#stack.Buttons, 3, "after the map's pin button and another add-on's")
	local point, relativeTo, relativePoint, x, y = button:GetPoint(1)
	EQUAL(point, "TOPLEFT", "by its top left corner")
	EQUAL(relativeTo, WorldMapFrame:GetCanvasContainer(), "on the map's canvas")
	EQUAL(relativePoint, "TOPLEFT", "at the map's top left corner")
	EQUAL(x, 3, "a little in from the edge")
	EQUAL(y, -64, "and under the two before it")
	-- The library has every button refresh when the map changes: this one takes that.
	local errors = #ns.db.errors
	stack.MapChanged()
	EQUAL(#ns.db.errors, errors, "without an error")

	-- Measured in the client, where the other round buttons stand beside it.
	EQUAL(button:GetWidth(), 32, "32 pixels across")
	EQUAL(button:GetHeight(), 32, "and down")
	local function placed(region, width, height, px, py, what)
		EQUAL(region:GetWidth(), width, what .. ": width")
		EQUAL(region:GetHeight(), height, what .. ": height")
		local _, parent, _, ox, oy = region:GetPoint(1)
		EQUAL(parent, button, what .. ": on the button")
		EQUAL(ox, px, what .. ": from its left")
		EQUAL(oy, py, what .. ": from its top")
	end
	placed(button.rim, 54, 54, 0, 0, "the ring")
	EQUAL(button.rim:GetTexture(), 136430, "the ring the client draws round its tracking buttons")
	placed(button.ground, 20, 20, 7, -6, "the dark ground")
	EQUAL(button.ground:GetTexture(), 136467, "the minimap's own")
	placed(button.icon, 20, 20, 7, -6, "the icon, as wide as the ring's opening")
	EQUAL(button.icon:GetTexture(), C_Spell.GetSpellTexture(8613), "the client's own icon for Skinning")
	EQUAL(button:GetHighlightTexture(), 136477, "and the minimap buttons' shine under the mouse")
	EQUAL(button.highlightMode, "ADD", "added to what is drawn, as Questie's is")
	EQUAL(button:GetFrameLevel(), 9000, "above every pin on the map")
	EQUAL(button.clicks[1], "LeftButtonUp", "it takes a left click")

	-- Where the client names no icon for the spell, the button wears a wolf pelt.
	local named = C_Spell.GetSpellTexture
	local pelt
	for _, answer in ipairs({ false, "", 136341 }) do
		C_Spell.GetSpellTexture = function() return answer or nil end
		pelt = ns.ButtonIcon()
		CHECK(pelt:find("INV_Misc_Pelt_Wolf_01", 1, true), "the pelt where the client answers " .. tostring(answer))
	end
	C_Spell.GetSpellTexture = named

	-- Everything the client is asked to draw, it is asked for by a path it can read: single
	-- separators. From 2.1.0 to 2.2.0 these were written with doubled ones, and of the settings
	-- neither background nor border came, nor the key's rings, nor the button's icon.
	local BS = string.char(92)
	local function loads(what, path)
		CHECK(type(path) == "string" and #path > 0, what .. ": a path")
		CHECK(not path:find(BS .. BS, 1, true) and not path:find("/", 1, true), what .. ": single separators, not " .. tostring(path))
	end
	loads("the button's icon", button.icon:GetTexture())
	loads("the wolf pelt", pelt)

	-- Hovering it says what it is and what it does, under it, as the column's other buttons do.
	WOW_STUB.Run(button, "OnEnter")
	EQUAL(GameTooltip.anchor, "ANCHOR_NONE", "placed by hand")
	local tpoint, tto, tcorner, tdx, tdy = GameTooltip:GetPoint(1)
	EQUAL(tpoint, "TOPRIGHT", "the tooltip by its top right corner")
	EQUAL(tto, button, "on the button")
	EQUAL(tcorner, "BOTTOMRIGHT", "by the button's lower right corner")
	EQUAL(tdx + tdy, 0, "right under it")
	EQUAL(GameTooltip.lines[1][1], ns.L.title, "named after the add-on")
	local whatItDoes = nil
	for _, line in ipairs(GameTooltip.lines) do
		if line[1] == ns.L.button.click then
			whatItDoes = true
		end
	end
	CHECK(whatItDoes, "and it says what it does")
	EQUAL(GameTooltip.lines[2][1], ns.L.button.yourSkill:format(ns.skill), "after the character's skill, and the zone before that")
	WOW_STUB.Run(button, "OnLeave")
	EQUAL(GameTooltip:IsShown(), false, "and gone with the mouse")

	-- Pressing it asks the client's options for the add-on's page, and puts nothing on the map:
	-- no panel, no legend, nothing lit.
	local asked = WOW_STUB.options.opened
	WOW_STUB.Run(button, "OnClick")
	EQUAL(WOW_STUB.options.opened, asked + 2, "pressing the button asks for the add-on's page")
	EQUAL(WOW_STUB.options.lastOpened, WOW_STUB.options.addonCategory.ID, "and for no other")
	CHECK(button:IsVisible(), "and leaves the button where it is")
	EQUAL(button.locked, nil, "with nothing lit: nothing of the add-on's is open on the map")
	local drawn = 0
	for _, frame in ipairs(WOW_STUB.frames) do
		local node = frame.parent
		while node do
			if node == WorldMapFrame then
				-- The map's own frames, the stack's buttons and the pins are all that stand on it.
				if frame.backdrop or frame.key or frame.find then
					drawn = drawn + 1
				end
				break
			end
			node = node.parent
		end
	end
	EQUAL(drawn, 0, "and nothing of the settings is drawn on the map")
	WorldMapFrame:Hide()
	OPEN_MAP(ns.zoneIDs[1])
	CHECK(button:IsVisible(), "and the map coming back brings the button")
end)

TEST("with the client's own world map, the numbers read from it are the map library's own", function()
	-- The client's two rows for its world map (UiMapAssignment, build 1.60.1.71346): which part of
	-- the map shows which continent, and where that is in the world. The stand-in's map is swapped
	-- for them, as the stand-in does not lay a world out.
	local function row(instance, x0, y0, x1, y1, left, top, width, height)
		return { instance = instance, x0 = x0, y0 = y0, x1 = x1, y1 = y1, left = left, top = top, width = width, height = height }
	end
	local real = {
	-- world value at the top and at the left of the part, and how far it falls to the bottom
	-- and to the right of it, in yards.
		row(0, 0.5505, 0.0994, 0.8966, 0.8691, 8000, 6933.2998, 15466.7002, 22933.2998),
		row(1, 0.0399, 0.0855, 0.4083, 0.9234, 6933.2998, 12266.7002, 16533.2998, 25066.7002),
	}
	local standIn = WOW_STUB.world.worldRows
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
	WOW_STUB.world.worldRows = real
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
	WOW_STUB.world.worldRows = standIn
	CHECK(ns.FitWorldMap(sample), "the stand-in's map again")
	for instance in pairs(before) do
		for index = 1, 4 do
			EQUAL(data[instance][index], before[instance][index], "the numbers for the stand-in's map are back")
		end
	end
end)
