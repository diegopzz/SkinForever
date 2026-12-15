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
	-- Alterac Valley's 13 and Zephras Isle's 5.
	EQUAL(apart, 18, "eighteen spots belong to spaces the world map has no part for")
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

TEST("the dots for zoomed-out maps can be switched off from the panel", function()
	local panel = PANEL()
	OPEN_MAP(1414)
	CHECK(#dots() > 0, "dots on the continent map")
	panel.zoomedOut:SetChecked(false)
	WOW_STUB.Run(panel.zoomedOut, "OnClick")
	EQUAL(ns.db.zoomedOut, false, "the setting is off")
	EQUAL(#dots(), 0, "no dots on the continent map")
	OPEN_MAP(947)
	EQUAL(#dots(), 0, "and none on the world map")
	OPEN_MAP(ns.zoneIDs[1])
	CHECK(countView("zone") > 0, "a zone map still has its icons")
	panel.zoomedOut:SetChecked(true)
	WOW_STUB.Run(panel.zoomedOut, "OnClick")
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

TEST("the add-on's round button stands in the map's column of them, and the settings open beside it", function()
	local panel = PANEL()
	-- The map opened afresh: the settings closed, whatever the tests before left open.
	WorldMapFrame:Hide()
	OPEN_MAP(ns.zoneIDs[1])
	CHECK(panel.toggle:IsVisible(), "the button is on the map")
	CHECK(not panel:IsShown(), "and the settings are not: nothing else is on the map")

	-- A member of the stack the other add-ons' round buttons stand in, after them: the map's own
	-- pin button, one from another add-on, then this one, a button's height apart.
	local stack = LibStub("Krowi_WorldMapButtons-1.4")
	EQUAL(stack.Buttons[#stack.Buttons], panel.toggle, "the last of the stack")
	EQUAL(#stack.Buttons, 3, "after the map's pin button and another add-on's")
	local point, relativeTo, relativePoint, x, y = panel.toggle:GetPoint(1)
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
	EQUAL(panel.toggle:GetWidth(), 32, "32 pixels across")
	EQUAL(panel.toggle:GetHeight(), 32, "and down")
	local function placed(region, width, height, px, py, what)
		EQUAL(region:GetWidth(), width, what .. ": width")
		EQUAL(region:GetHeight(), height, what .. ": height")
		local _, parent, _, ox, oy = region:GetPoint(1)
		EQUAL(parent, panel.toggle, what .. ": on the button")
		EQUAL(ox, px, what .. ": from its left")
		EQUAL(oy, py, what .. ": from its top")
	end
	placed(panel.toggle.rim, 54, 54, 0, 0, "the ring")
	EQUAL(panel.toggle.rim:GetTexture(), 136430, "the ring the client draws round its tracking buttons")
	placed(panel.toggle.ground, 20, 20, 7, -6, "the dark ground")
	EQUAL(panel.toggle.ground:GetTexture(), 136467, "the minimap's own")
	placed(panel.toggle.icon, 20, 20, 7, -6, "the icon, as wide as the ring's opening")
	EQUAL(panel.toggle.icon:GetTexture(), C_Spell.GetSpellTexture(8613), "the client's own icon for Skinning")
	EQUAL(panel.toggle:GetHighlightTexture(), 136477, "and the minimap buttons' shine under the mouse")
	EQUAL(panel.toggle.highlightMode, "ADD", "added to what is drawn, as Questie's is")
	EQUAL(panel.toggle:GetFrameLevel(), 9000, "above every pin on the map")
	EQUAL(panel.toggle.clicks[1], "LeftButtonUp", "it takes a left click")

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
	loads("the button's icon", panel.toggle.icon:GetTexture())
	loads("the wolf pelt", pelt)
	loads("the settings' background", panel.backdrop.bgFile)
	loads("the settings' border", panel.backdrop.edgeFile)
	loads("the key's ring", panel.key.light.swatch:GetTexture())

	-- Hovering it says what it is and what it does, under it, as the column's other buttons do.
	WOW_STUB.Run(panel.toggle, "OnEnter")
	EQUAL(GameTooltip.anchor, "ANCHOR_NONE", "placed by hand")
	local tpoint, tto, tcorner, tdx, tdy = GameTooltip:GetPoint(1)
	EQUAL(tpoint, "TOPRIGHT", "the tooltip by its top right corner")
	EQUAL(tto, panel.toggle, "on the button")
	EQUAL(tcorner, "BOTTOMRIGHT", "by the button's lower right corner")
	EQUAL(tdx + tdy, 0, "right under it")
	EQUAL(GameTooltip.lines[1][1], ns.L.title, "named after the add-on")
	local whatItDoes = nil
	for _, line in ipairs(GameTooltip.lines) do
		if line[1] == ns.L.panel.toggle then
			whatItDoes = true
		end
	end
	CHECK(whatItDoes, "and it says what it does")
	EQUAL(GameTooltip.lines[2][1], ns.L.panel.yourSkill:format(ns.skill), "after the character's skill, and the zone before that")
	WOW_STUB.Run(panel.toggle, "OnLeave")
	EQUAL(GameTooltip:IsShown(), false, "and gone with the mouse")

	-- The settings open at the top of the map, right of the column: not dragged, not placed by hand.
	local spoint, on, corner, dx, dy = panel:GetPoint(1)
	EQUAL(spoint, "TOPLEFT", "the settings by their top left corner")
	EQUAL(on, WorldMapFrame:GetCanvasContainer(), "on the map, where the column begins")
	EQUAL(corner, "TOPLEFT", "at its top left corner")
	EQUAL(dx, 43, "right of the column: a button's width and a gap in")
	EQUAL(dy, -4, "just under the top of the map's own pin button")
	EQUAL(panel:GetNumPoints(), 1, "and anchored nowhere else")
	-- Measured in the client, in the map window as it was: the box it keeps along its bottom edge
	-- begins 389 pixels under the column's top. The settings end above it, key and all.
	CHECK(-dy + panel:GetHeight() <= 389, "the key clears what the map keeps along its bottom edge")
	EQUAL(panel:GetParent(), WorldMapFrame, "on the map")
	EQUAL(panel:GetHeight(), 368, "as tall as their switches, the find box and the key together, and no taller")
	-- The find box and its button share a row over the key, and fill its width with the margins
	-- the rest of the settings keep.
	local _, boxIn, _, boxX, boxY = panel.find:GetPoint(1)
	EQUAL(boxIn, panel, "the find box inside the settings")
	EQUAL(boxX, 11, "at the settings' left margin")
	CHECK(boxY <= -216 and boxY - panel.find:GetHeight() >= -276, "in a row between the last switch and the key's heading")
	EQUAL(panel.find:GetWidth() + panel.findButton:GetWidth() + 11 + 4 + 10, panel:GetWidth(), "the box and its button fill the row")
	EQUAL(panel.find:GetHeight(), panel.findButton:GetHeight(), "and are of a height")
	EQUAL(select(1, panel.findButton:GetPoint(1)), "TOPRIGHT", "the button at the right end of the row")
	EQUAL(select(5, panel.findButton:GetPoint(1)), boxY, "level with the box")
	-- A slider's name stands left of its slider, and its value right of it: neither over it.
	for _, pair in ipairs({ { panel.sizeSlider, ns.L.panel.iconSize, panel.sizeValue }, { panel.opacitySlider, ns.L.panel.opacity, panel.opacityValue } }) do
		local slider, name, value = pair[1], pair[2], pair[3]
		local _, _, _, sliderX, sliderY = slider:GetPoint(1)
		CHECK(sliderX >= 84 and sliderX + slider:GetWidth() <= 216, "the slider keeps to the middle of its row")
		EQUAL(select(5, value:GetPoint(1)), sliderY - 1, "its value level with it, at the right")
		local label = nil
		for _, region in ipairs(panel.regions) do
			if region.GetText and region:GetText() == name then
				label = region
			end
		end
		CHECK(label ~= nil, "the slider's name is written: " .. name)
		CHECK(label and select(5, label:GetPoint(1)) == sliderY - 1, "level with it, at the left")
		CHECK(label and 11 + label:GetStringWidth() + 4 <= sliderX, "and clear of it: " .. name)
	end
	CHECK(panel.keyTitle:GetText():find(ns.L.panel.key, 1, true), "the key has its heading")
	local entries = 0
	for tier, colour in pairs(ns.TIER_COLORS) do
		local entry = panel.key[tier]
		CHECK(entry ~= nil, "the key has an entry for " .. tier)
		local r, g, b = entry.swatch:GetVertexColor()
		EQUAL(r, colour[1], "the swatch of " .. tier .. " has the ring's colour")
		EQUAL(g, colour[2], "green of " .. tier)
		EQUAL(b, colour[3], "blue of " .. tier)
		EQUAL(entry.text:GetText(), ns.L.ringLegend[tier], "and the label for " .. tier)
		local _, parent, _, ex, ey = entry:GetPoint(1)
		EQUAL(parent, panel, "inside the settings themselves")
		CHECK(ex >= 0 and ex + entry:GetWidth() <= panel:GetWidth(), "the entry for " .. tier .. " fits the width")
		CHECK(ey <= -246 and ey - entry:GetHeight() >= -panel:GetHeight(), "the entry for " .. tier .. " sits under the switches")
		-- Measured in the client, in its small font: "Supera tu habilidad" is 94 pixels wide.
		CHECK(entry:GetWidth() - 17 >= 96, "room for the longest label")
		entries = entries + 1
	end
	EQUAL(entries, 7, "five leathers and two other rings")

	WOW_STUB.Run(panel.toggle, "OnClick")
	CHECK(panel:IsVisible(), "pressing the button opens the settings")
	CHECK(panel.toggle:IsVisible(), "and leaves the button where it is")
	CHECK(panel.toggle.locked == true, "the button stays lit while they are open")
	WOW_STUB.Run(panel.toggle, "OnClick")
	CHECK(not panel:IsShown(), "pressing it again closes them")
	CHECK(panel.toggle.locked == false, "and it goes dark again")
	WOW_STUB.Run(panel.toggle, "OnClick")
	WOW_STUB.Run(panel.close, "OnClick")
	CHECK(not panel:IsShown(), "so does the close cross of the settings")
	CHECK(panel.toggle.locked == false, "dark again by that way too")
	WOW_STUB.Run(panel.toggle, "OnClick")
	CHECK(panel:IsVisible(), "opened once more")
	panel.zoomedOut:SetChecked(false)
	WOW_STUB.Run(panel.zoomedOut, "OnClick")
	EQUAL(ns.db.zoomedOut, false, "a switch in the settings changes its setting")
	panel.zoomedOut:SetChecked(true)
	WOW_STUB.Run(panel.zoomedOut, "OnClick")
	EQUAL(ns.db.zoomedOut, true, "and back")
	WorldMapFrame:Hide()
	CHECK(not panel:IsShown(), "closing the map closes the settings")
	CHECK(panel.toggle.locked == false, "and puts the button's light out")
	OPEN_MAP(ns.zoneIDs[1])
	CHECK(panel.toggle:IsVisible() and not panel:IsShown(), "and the map coming back brings the button alone")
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
