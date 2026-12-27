-- The world map: icons per zone, the tooltip, the details window, waypoints and filters.
local W, ns = WOW_STUB.world, NS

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

function OPEN_MAP(mapID)
	WorldMapFrame:Show()
	WorldMapFrame:SetMapID(mapID)
	WOW_STUB.Tick(0.5, 5)
end

-- The first zone that has both shown and hidden spots under the current filter.
local function mixedZone()
	for _, mapID in ipairs(ns.zoneIDs) do
		local shown, total = COUNTS(mapID)
		if shown > 3 and shown < total then
			return mapID
		end
	end
end

TEST("opening a zone's map shows exactly the spots that pass the filter", function()
	W.player.skill = 100
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
	local zone = mixedZone()
	CHECK(zone ~= nil, "a zone with both kinds of spot exists")
	OPEN_MAP(zone)
	local icons = WOW_STUB.MapIcons()
	local shown, total = COUNTS(zone)
	EQUAL(#icons, shown, "one icon per shown spot")
	CHECK(shown < total, "the rest are filtered out")
	for _, icon in ipairs(icons) do
		EQUAL(icon.spot.mapID, zone, "every icon belongs to the zone on screen")
		CHECK(icon.spot.shown, "and passed the filter")
		CHECK(icon:IsVisible(), "and is visible")
	end
end)

TEST("icons are ringed in the colour of the leather that can be skinned", function()
	W.player.skill = 400 -- above everything: the world dragons need 310
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
	local best, bestTiers = nil, 0
	for _, mapID in ipairs(ns.zoneIDs) do
		local tiers = {}
		for _, spot in ipairs(ns.zones[mapID].spots) do
			tiers[spot.ring] = true
		end
		local count = 0
		for _ in pairs(tiers) do count = count + 1 end
		if count > bestTiers then best, bestTiers = mapID, count end
	end
	OPEN_MAP(best)
	local colours = {}
	for _, icon in ipairs(WOW_STUB.MapIcons()) do
		local expected = ns.TIER_COLORS[icon.spot.ring]
		local r, g, b = icon.ring:GetVertexColor()
		EQUAL(r, expected[1], "ring red")
		EQUAL(g, expected[2], "ring green")
		EQUAL(b, expected[3], "ring blue")
		colours[icon.spot.ring] = true
	end
	local distinct = 0
	for _ in pairs(colours) do distinct = distinct + 1 end
	EQUAL(distinct, bestTiers, "each leather tier on screen has its own colour")
	CHECK(distinct >= 3, "the zone shows at least three tiers")
end)

TEST("changing zone swaps the icons and reuses the same frames", function()
	OPEN_MAP(ns.zoneIDs[1])
	local icons = #WOW_STUB.MapIcons()
	-- The first visit to a zone with more spots than any opened before grows the pool, once.
	OPEN_MAP(ns.zoneIDs[5])
	local frames = #WOW_STUB.frames
	for _ = 1, 6 do
		OPEN_MAP(ns.zoneIDs[1])
		OPEN_MAP(ns.zoneIDs[5])
	end
	OPEN_MAP(ns.zoneIDs[1])
	EQUAL(#WOW_STUB.frames, frames, "icons come from a pool; none are created again")
	EQUAL(#WOW_STUB.MapIcons(), icons, "the same number of icons is back")
	for _, icon in ipairs(WOW_STUB.MapIcons()) do
		EQUAL(icon.spot.mapID, ns.zoneIDs[1], "no icon of the other zone is left behind")
		CHECK(icon:IsVisible(), "and one taken back from the pool is shown again")
	end
	WorldMapFrame:Hide()
	WOW_STUB.Tick(0.1)
	-- The last zone's icons stay registered, which makes reopening on it instant.
	for _, icon in ipairs(WOW_STUB.MapIcons()) do
		CHECK(not icon:IsVisible(), "no icon is visible while the map is closed")
	end
end)

TEST("hovering an icon fills the tooltip with its creatures", function()
	local zone, chosen = nil, nil
	for _, mapID in ipairs(ns.zoneIDs) do
		for _, spot in ipairs(ns.zones[mapID].spots) do
			if spot.shown and #spot.rows >= 3 then
				zone, chosen = mapID, spot
			end
		end
		if chosen then break end
	end
	OPEN_MAP(zone)
	local icon
	for _, candidate in ipairs(WOW_STUB.MapIcons()) do
		if candidate.spot == chosen then icon = candidate end
	end
	CHECK(icon ~= nil, "the spot has an icon")
	WOW_STUB.Run(icon, "OnEnter")
	CHECK(GameTooltip:IsOwned(icon), "the tooltip belongs to the icon")
	EQUAL(GameTooltip.lines[1][1], ns.ZoneDisplayName(zone), "titled with the zone's name")
	EQUAL(GameTooltip.lines[1][1], W.names[zone], "the name the client shows")
	local text = {}
	for _, line in ipairs(GameTooltip.lines) do text[#text + 1] = line[1] end
	text = table.concat(text, "\n")
	for index = 1, math.min(3, #chosen.rows) do
		CHECK(text:find(ns.CreatureName(chosen.rows[index].creature), 1, true), "creature " .. index .. " is listed")
	end
	CHECK(text:find(ns.L.skill, 1, true), "the skill needed is listed")
	CHECK(text:find(ns.L.leather[chosen.best.tier], 1, true), "the leather is listed")
	CHECK(text:find(ns.L.spotHint, 1, true), "the click hints are listed")
	EQUAL(icon:GetScale(), 1.2, "the icon grows while hovered")
	WOW_STUB.Run(icon, "OnLeave")
	CHECK(not GameTooltip:IsShown(), "the tooltip closes on leave")
	EQUAL(icon:GetScale(), 1, "the icon shrinks back")
end)

TEST("left-click opens the details window; clicking the same icon again closes it", function()
	local zone, chosen = nil, nil
	for _, mapID in ipairs(ns.zoneIDs) do
		for _, spot in ipairs(ns.zones[mapID].spots) do
			if spot.shown and #spot.rows >= 10 then zone, chosen = mapID, spot end
		end
		if chosen then break end
	end
	OPEN_MAP(zone)
	local icon
	for _, candidate in ipairs(WOW_STUB.MapIcons()) do
		if candidate.spot == chosen then icon = candidate end
	end
	WOW_STUB.Run(icon, "OnClick", "LeftButton")
	local window = _G.SkinForeverDetails
	CHECK(window:IsShown(), "the window opens")
	EQUAL(window.title:GetText(), ns.ZoneDisplayName(zone), "titled with the zone")
	local visible = math.min(3, #chosen.rows)
	for index = 1, visible do
		CHECK(window.rows[index]:IsShown(), "row " .. index .. " shown")
		local name = window.rows[index].name:GetText()
		CHECK(name:find(ns.CreatureName(chosen.rows[index].creature), 1, true), "row " .. index .. " names its creature")
	end
	EQUAL(#window.rows, visible, "only the rows on screen are built, each with a 3D model")
	CHECK(window.expandButton:GetText() == ns.L.showAll:format(#chosen.rows), "the button offers the rest")
	CHECK(#chosen.rows > 5, "this spot has more creatures than the window shows at once")
	WOW_STUB.Run(window.expandButton, "OnClick")
	EQUAL(#window.rows, #chosen.rows, "expanding builds a row for every creature")
	for index = 1, #chosen.rows do
		CHECK(window.rows[index]:IsShown(), "row " .. index .. " is built and shown")
		CHECK(window.rows[index].name:GetText():find(ns.CreatureName(chosen.rows[index].creature), 1, true), "row " .. index .. " names its creature")
		CHECK(window.rows[index].model:IsShown() ~= window.rows[index].fallback:IsShown(), "row " .. index .. " shows its model or the fallback icon")
	end
	EQUAL(window.rowContainer:GetHeight(), #chosen.rows * 82, "the rows stack to their full height")
	EQUAL(window:GetHeight(), 178 + 5 * 82, "the window itself shows five rows at a time")
	EQUAL(window.scrollFrame.scrollChild, window.rowContainer, "the rows sit inside the scroll frame")
	CHECK(window.expandButton:GetText() == ns.L.showLess, "the button now offers less")
	WOW_STUB.Run(window.expandButton, "OnClick")
	for index = 4, #window.rows do
		CHECK(not window.rows[index]:IsShown(), "collapsing hides row " .. index)
	end
	WOW_STUB.Run(icon, "OnClick", "LeftButton")
	CHECK(not window:IsShown(), "a second click closes it")
end)

TEST("right-click puts the client's waypoint on that spot, followed by its arrow", function()
	local zone = mixedZone() or ns.zoneIDs[1]
	OPEN_MAP(zone)
	local icon = WOW_STUB.MapIcons()[1]
	W.waypoint, W.tracking = nil, false
	WOW_STUB.Run(icon, "OnClick", "RightButton")
	CHECK(W.waypoint ~= nil, "a waypoint was set")
	EQUAL(W.waypoint.mapID, zone, "on this zone")
	EQUAL(W.waypoint.x, icon.spot.x, "at the spot's x")
	EQUAL(W.waypoint.y, icon.spot.y, "at the spot's y")
	EQUAL(W.tracking, true, "and the game is asked to follow it")
	CHECK(WOW_STUB.chat[#WOW_STUB.chat]:find(ns.L.waypointSet:match("^%S+"), 1, true), "confirmed in chat")
	W.waypoint, W.tracking = nil, false
	WOW_STUB.Tick(0.6, 2)
end)

TEST("the 'all' filter shows every spot and dims those above the skill", function()
	W.player.skill = 100
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
	local zone = mixedZone()
	local default, total = COUNTS(zone)
	WOW_STUB.Slash("filter all")
	OPEN_MAP(zone)
	local shown = COUNTS(zone)
	EQUAL(shown, total, "the setting now shows every spot")
	EQUAL(total, #WOW_STUB.MapIcons(), "every spot has an icon")
	CHECK(default < total, "more than with the default filter")
	for _, icon in ipairs(WOW_STUB.MapIcons()) do
		if icon.spot.ring == "locked" then
			EQUAL(icon:GetAlpha(), 0.55, "a spot entirely above the skill is dimmed")
		else
			EQUAL(icon:GetAlpha(), 1, "the others are not")
		end
	end
	WOW_STUB.Slash("filtro disponibles")
	OPEN_MAP(zone)
	EQUAL(#WOW_STUB.MapIcons(), default, "the Spanish command restores the default filter")
end)

TEST("icon size and opacity apply to the icons already on screen", function()
	OPEN_MAP(ns.zoneIDs[1])
	local icon = WOW_STUB.MapIcons()[1]
	EQUAL(icon.icon:GetWidth(), 14, "as they come: a 14-pixel marker")
	EQUAL(icon.ring:GetWidth(), 20, "in a 20-pixel ring")
	EQUAL(icon.ringShadow:GetWidth(), 22, "with a dark rim a pixel wide round it")
	EQUAL(icon:GetWidth(), 20, "and nothing beyond the ring to take the mouse")
	ns.db.iconScale, ns.db.iconAlpha = 1.5, 0.4
	ns.RefreshPinAppearance()
	EQUAL(icon.icon:GetWidth(), 21, "at 150% the marker is 21 pixels")
	EQUAL(icon.ring:GetWidth(), 30, "the ring grows with it")
	EQUAL(icon:GetWidth(), 30, "and so does the area that takes the mouse")
	EQUAL(icon:GetAlpha(), 0.4, "opacity applied")
	ns.db.iconScale = 0.65
	ns.RefreshPinAppearance()
	EQUAL(icon.icon:GetWidth(), 9, "at the least, 65%, a 9-pixel marker")
	EQUAL(icon.ring:GetWidth(), 13, "in a 13-pixel ring")
	ns.db.iconScale = 2.3
	ns.RefreshPinAppearance()
	EQUAL(icon.icon:GetWidth(), 32, "and at the most, 230%, 32 pixels: the largest there was")
	EQUAL(icon.ring:GetWidth(), 46, "in the 46-pixel ring that went with it")
	ns.db.iconScale = 1.4
	ns.RefreshPinAppearance()
	EQUAL(icon.icon:GetWidth(), 20, "at 140% the 20-pixel marker that was the default up to 2.5.0")
	EQUAL(icon.ring:GetWidth(), 29, "in its 29-pixel ring")
	ns.db.iconScale, ns.db.iconAlpha = 1, 1
	ns.RefreshPinAppearance()
	EQUAL(icon.icon:GetWidth(), 14, "back to the normal size: a 14-pixel marker")
	EQUAL(icon.ring:GetWidth(), 20, "in a 20-pixel ring")
end)

TEST("the switches turn the icons off and on", function()
	WOW_STUB.Slash("hide")
	OPEN_MAP(ns.zoneIDs[1])
	EQUAL(#WOW_STUB.MapIcons(), 0, "hidden")
	CHECK(not ns.db.enabled, "recorded as hidden")
	WOW_STUB.Slash("mostrar")
	OPEN_MAP(ns.zoneIDs[1])
	CHECK(#WOW_STUB.MapIcons() > 0, "shown again")
	WOW_STUB.Slash("map")
	OPEN_MAP(ns.zoneIDs[1])
	EQUAL(#WOW_STUB.MapIcons(), 0, "the map-only switch hides them")
	WOW_STUB.Slash("mapa")
	OPEN_MAP(ns.zoneIDs[1])
	CHECK(#WOW_STUB.MapIcons() > 0, "and shows them")
end)

TEST("every icon sits at its spot's own coordinates", function()
	local HBD = LibStub("HereBeDragons-2.0")
	W.player.skill = 400 -- above everything: the world dragons need 310
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
	local checked = 0
	for _, mapID in ipairs(ns.zoneIDs) do
		OPEN_MAP(mapID)
		local pins, placed = {}, 0
		for _, pin in ipairs(WorldMapFrame.pins) do
			if pin.icon and pin.icon.spot then
				pins[pin.icon.spot] = pin
				placed = placed + 1
			end
		end
		EQUAL(placed, #ns.zones[mapID].spots, "every spot of the zone has a pin")
		for _, spot in ipairs(ns.zones[mapID].spots) do
			local pin = pins[spot]
			if pin then
				local data = ns.Pins.worldmapPins[pin.icon]
				local x, y = HBD:GetZoneCoordinatesFromWorldInstance(data.x, data.y, data.instanceID, mapID)
				CHECK(math.abs(x - spot.x) < 0.00001 and math.abs(y - spot.y) < 0.00001, "the stored world position maps back to the spot")
				CHECK(math.abs(pin.nx - spot.x) < 0.00001 and math.abs(pin.ny - spot.y) < 0.00001, "the pin is placed at the spot")
				EQUAL(data.uiMapID, mapID, "registered for this zone")
				EQUAL(data.instanceID, W.zones[mapID].instance, "on this zone's continent")
				checked = checked + 1
			end
		end
	end
	EQUAL(checked, 1923, "all spots were placed")
end)

TEST("every icon wears the game's own icon of Skinning, on the map and on the minimap", function()
	local face, inset = ns.PinFace()
	EQUAL(face, C_Spell.GetSpellTexture(8613), "the icon the client gives Skinning")
	EQUAL(inset, 0.07, "cut to take off the border of an icon of the client's")
	local cut = table.concat({ inset, 1 - inset, inset, 1 - inset }, ",")
	local mapID = ns.zoneIDs[1]
	W.player.skill = 400
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
	OPEN_MAP(mapID)
	local seen = 0
	for _, pin in ipairs(WorldMapFrame.pins) do
		if pin.icon and pin.icon.spot then
			seen = seen + 1
			EQUAL(pin.icon.icon:GetTexture(), face, "the face is Skinning's own icon")
			EQUAL(table.concat(pin.icon.icon.texCoord, ","), cut, "cut to its margin")
		end
	end
	CHECK(seen > 1, "icons on the map")
	-- The minimap's icons wear the same face.
	ns.db.minimap = true
	WOW_STUB.Zone(mapID, 0.5, 0.5)
	seen = 0
	for icon, data in pairs(ns.Pins.minimapPins) do
		if data.uiMapID == mapID then
			seen = seen + 1
			EQUAL(icon.icon:GetTexture(), face, "on the minimap too")
			EQUAL(table.concat(icon.icon.texCoord, ","), cut, "cut to the same margin")
		end
	end
	CHECK(seen > 0, "icons on the minimap")
	ns.db.minimap = false
	-- Where the client names none, the add-on's marker stands in, at its own margin.
	local named = C_Spell.GetSpellTexture
	C_Spell.GetSpellTexture = function() return nil end
	local marker, markerInset = ns.PinFace()
	C_Spell.GetSpellTexture = named
	EQUAL(marker, "Interface\\AddOns\\SkinForever\\assets\\skinning-marker.tga", "the marker where the client names none")
	EQUAL(markerInset, 0.06, "at its own margin")
end)

TEST("a zone the client files as an orphan map, such as Alterac Valley, is kept", function()
	EQUAL(W.zones[1459].mapType, Enum.UIMapType.Orphan, "the stand-in files it as the Forever client does")
	EQUAL(ns.ResolveZone(1459), 1459, "recognised by the name the client shows for it")
	CHECK(ns.zones[1459] ~= nil and #ns.zones[1459].spots > 0, "its spots are on the map")
	OPEN_MAP(1459)
	CHECK(#WOW_STUB.MapIcons() > 0, "and have icons")
end)
