-- The world map: icons per zone, the tooltip, the details window, waypoints and filters.
local W, ns = WOW_STUB.world, NS
local ADDON = WOW_STUB.addon

-- The face an icon of `spot` wears, worked out from the data: the client's icon of the item that
-- stands for the first kind of the patch that has one; the add-on's marker where no kind of it
-- has. Says as well whether the face is a herb's own.
local function faceOf(spot)
	for _, row in ipairs(spot.rows or {}) do
		local item = ns.KindItem and ns.KindItem[row.node.id]
		if item then
			return C_Item.GetItemIconByID(item), true
		end
	end
	return ns.MARKER, false
end

local function texCoords(texture)
	return table.concat(texture.texCoord, ",")
end

-- The margin an icon's texture is cut to, as the share of its side cut off on every side: the
-- client's icons have a border of their own, the add-on's marker has not.
local MARGIN = { [true] = 0.07, [false] = 0.06 }

local function marginOf(isOwn)
	local inset = MARGIN[isOwn]
	return table.concat({ inset, 1 - inset, inset, 1 - inset }, ",")
end

TEST("opening a zone's map shows exactly the patches that pass the filter", function()
	W.player.skill = 100
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
	local zone = MIXED_ZONE()
	CHECK(zone ~= nil, "a zone with both kinds of patch exists")
	OPEN_MAP(zone)
	local icons = WOW_STUB.MapIcons()
	local shown, total = COUNTS(zone)
	EQUAL(#icons, shown, "one icon per shown patch")
	CHECK(shown < total, "the rest are filtered out")
	for _, icon in ipairs(icons) do
		EQUAL(icon.spot.mapID, zone, "every icon belongs to the zone on screen")
		CHECK(icon.spot.shown, "and passed the filter")
		CHECK(icon:IsVisible(), "and is visible")
	end
end)

TEST("icons are ringed in the colour of the band of skill that can be gathered", function()
	W.player.skill = 400 -- above everything
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
	local best, bestBands = nil, 0
	for _, mapID in ipairs(ns.zoneIDs) do
		local bands = {}
		for _, spot in ipairs(ns.zones[mapID].spots) do
			bands[spot.ring] = true
		end
		local count = 0
		for _ in pairs(bands) do count = count + 1 end
		if count > bestBands then best, bestBands = mapID, count end
	end
	OPEN_MAP(best)
	local colours = {}
	for _, icon in ipairs(WOW_STUB.MapIcons()) do
		local expected = ns.BAND_COLORS[icon.spot.ring]
		local r, g, b = icon.ring:GetVertexColor()
		EQUAL(r, expected[1], "ring red")
		EQUAL(g, expected[2], "ring green")
		EQUAL(b, expected[3], "ring blue")
		colours[icon.spot.ring] = true
	end
	local distinct = 0
	for _ in pairs(colours) do distinct = distinct + 1 end
	EQUAL(distinct, bestBands, "each band on screen has its own colour")
	CHECK(distinct >= 3, "the zone shows at least three bands")
end)

TEST("each icon wears the herb's own icon, the client's, in the ring of its band", function()
	W.player.skill = 400
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
	-- Worked out from the data by hand, over every patch: how many have a herb's icon to wear.
	local own, recorded = 0, 0
	for _, mapID in ipairs(ns.zoneIDs) do
		for _, spot in ipairs(ns.zones[mapID].spots) do
			if (faceOf(spot)) then
				own = own + 1
			end
			recorded = recorded + 1
		end
	end
	CHECK(own > recorded * 0.9, "of the data's " .. recorded .. " patches, most wear a herb's own icon: " .. own)
	-- On two zones one after the other, so that an icon taken back from the first zone's pool for the
	-- second changes its face with its patch.
	for _, mapID in ipairs({ ns.zoneIDs[1], ns.zoneIDs[2] }) do
		OPEN_MAP(mapID)
		local icons, faces = WOW_STUB.MapIcons(), 0
		CHECK(#icons > 1, "icons on the map")
		for _, icon in ipairs(icons) do
			local texture, isOwn = faceOf(icon.spot)
			EQUAL(icon.icon:GetTexture(), texture, "the face is the herb's the patch gives first, as the client draws it")
			EQUAL(texCoords(icon.icon), marginOf(isOwn), "cut to its margin")
			if isOwn then
				faces = faces + 1
				CHECK(texture ~= ns.MARKER and texture:find("Icons", 1, true), "the client's icon, not the add-on's marker")
			end
		end
		CHECK(faces > 0, "a herb's own icon is on the map")
		EQUAL(icons[1].ring:GetTexture(), ns.RING, "in the add-on's ring")
	end
	-- A kind nothing is on record yet of what gathering gives wears the icon of a kind of the like,
	-- as the data says; one the data names no kind for wears the add-on's marker.
	local alike, bare, dressed = nil, nil, nil
	for kindID, node in pairs(ns.nodes) do
		if not ns.Loot[kindID] then
			if ns.KindItem[kindID] then
				alike = node
			else
				bare = node
			end
		elseif not dressed then
			dressed = node
		end
	end
	CHECK(alike ~= nil, "the data has a kind with nothing on record yet, and a kind of the like whose icon stands for it")
	EQUAL(ns.NodeIcon(alike), C_Item.GetItemIconByID(ns.KindItem[alike.id]), "so it wears that kind's icon, the client's")
	local texture, isOwn = ns.SpotIcon({ rows = { { node = alike } } })
	EQUAL(isOwn, true, "and it counts as a herb's own on the map")
	if bare then
		EQUAL(ns.NodeIcon(bare), nil, "a kind the data names no item for: the client is asked for nothing")
		texture, isOwn = ns.SpotIcon({ rows = { { node = bare } } })
		EQUAL(texture, ns.MARKER, "so its patch wears the marker")
		EQUAL(isOwn, false, "which is not a herb's own")
	end
	-- Where the first kind of a patch has no icon, the next stands for it.
	texture, isOwn = ns.SpotIcon({ rows = { { node = bare or alike }, { node = dressed or alike } } })
	if bare and dressed then
		EQUAL(texture, C_Item.GetItemIconByID(ns.KindItem[dressed.id]), "the marker is worn only where no kind of the patch has an icon")
	end
	-- An icon the client has told once is kept, and not asked for again.
	local asked, answer = 0, C_Item.GetItemIconByID
	C_Item.GetItemIconByID = function(id)
		asked = asked + 1
		return answer(id)
	end
	for _ = 1, 100 do
		ns.NodeIcon(dressed)
	end
	local told = asked
	for _ = 1, 100 do
		ns.NodeIcon(dressed)
	end
	C_Item.GetItemIconByID = answer
	CHECK(told <= 1, "asked for an icon at most once in a hundred looks, not " .. told)
	EQUAL(asked, told, "and not once more in another hundred")
end)

TEST("changing zone swaps the icons and reuses the same frames", function()
	OPEN_MAP(ns.zoneIDs[1])
	local icons = #WOW_STUB.MapIcons()
	-- The first visit to a zone with more patches than any opened before grows the pool, once.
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

TEST("hovering an icon fills the tooltip with its kinds of node", function()
	W.player.skill = 160
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
	local zone, chosen = nil, nil
	for _, mapID in ipairs(ns.zoneIDs) do
		for _, spot in ipairs(ns.zones[mapID].spots) do
			if spot.shown and #spot.rows >= 2 and spot.best then
				zone, chosen = mapID, spot
			end
		end
		if chosen then break end
	end
	CHECK(chosen ~= nil, "a patch with two kinds of node exists")
	OPEN_MAP(zone)
	local icon = ICON_OF(chosen)
	CHECK(icon ~= nil, "the patch has an icon")
	WOW_STUB.Run(icon, "OnEnter")
	CHECK(GameTooltip:IsOwned(icon), "the tooltip belongs to the icon")
	EQUAL(GameTooltip.lines[1][1], ns.ZoneDisplayName(zone), "titled with the zone's name")
	EQUAL(GameTooltip.lines[1][1], W.names[zone], "the name the client shows")
	local text = {}
	for _, line in ipairs(GameTooltip.lines) do text[#text + 1] = line[1] .. " " .. (line[2] or "") end
	text = table.concat(text, "\n")
	for index = 1, math.min(3, #chosen.rows) do
		local node = chosen.rows[index].node
		CHECK(text:find(ns.NodeName(node), 1, true), "node " .. index .. " is listed")
		if node.required then
			CHECK(text:find("Herbalism " .. node.required, 1, true) or text:find("Mining " .. node.required, 1, true), "with the skill it takes")
			if ns.Loot[node.id] then
				CHECK(text:find(ns.ItemName(ns.Loot[node.id][1][1]), 1, true), "and the first thing it gives")
			else
				CHECK(text:find(ns.L.noLoot, 1, true), "and that nothing is on record of what it gives")
			end
		end
	end
	CHECK(text:find(ns.L.spotHint, 1, true), "the click hints are listed")
	EQUAL(icon:GetScale(), 1.2, "the icon grows while hovered")
	WOW_STUB.Run(icon, "OnLeave")
	CHECK(not GameTooltip:IsShown(), "the tooltip closes on leave")
	EQUAL(icon:GetScale(), 1, "the icon shrinks back")
end)

TEST("a kind nothing is on record yet of what gathering gives is on the map, and says so", function()
	local before = SKILL(400) -- above everything: every patch of those kinds is shown
	local bare = UNRECORDED()
	CHECK(#bare > 0, "the data has kinds nothing is on record of what gathering gives")
	for _, node in ipairs(bare) do
		local zone, spot = HOME(node)
		CHECK(zone ~= nil, node.name .. " has a patch in some zone")
		EQUAL(ns.LootText(node, 3), ns.L.noLoot, "and its gathering is said to be nothing on record")
		if zone then
			OPEN_MAP(zone)
			local icon = ICON_OF(spot)
			CHECK(icon ~= nil and icon:IsVisible(), node.name .. " has its icon")
			if icon then
				WOW_STUB.Run(icon, "OnEnter")
				local text = {}
				for _, line in ipairs(GameTooltip.lines) do text[#text + 1] = line[1] .. " " .. (line[2] or "") end
				text = table.concat(text, "\n")
				CHECK(text:find(ns.NodeName(node), 1, true), "the tooltip names it")
				CHECK(text:find(ns.L.noLoot, 1, true), "and says nothing is on record of what it gives")
				-- The window builds its rows three at a time, hardest first: the kind is looked for among them.
				WOW_STUB.Run(icon, "OnClick", "LeftButton")
				local window = _G[ADDON .. "Details"]
				local listed = false
				for index = 1, math.min(3, #spot.rows) do
					listed = listed or spot.rows[index].node.id == node.id
				end
				if listed then
					local said = false
					for _, row in ipairs(window.rows) do
						if row:IsShown() and row.node.id == node.id then
							said = row.gives:GetText():find(ns.L.noLoot, 1, true) ~= nil
						end
					end
					CHECK(said, "and its row in the details window says so")
				end
				WOW_STUB.Run(icon, "OnLeave")
				WOW_STUB.Escape()
			end
		end
		-- It is looked up by its name as any node is.
		WorldMapFrame:Hide()
		local from = #WOW_STUB.chat
		WOW_STUB.Slash("where " .. ns.NodeName(node))
		local lines = SAID(from)
		CHECK(#lines >= 2, "where " .. node.name .. " answers with where it lives")
		CHECK(lines[1] ~= ns.L.find.none:format(ns.NodeName(node)), "and not with the line that says nothing is called so")
		WorldMapFrame:Hide()
	end
	EQUAL(#ns.db.errors, 0, "with nothing going wrong")
	SKILL(before)
end)

TEST("left-click opens the details window; clicking the same icon again closes it", function()
	local zone, chosen = nil, nil
	for _, mapID in ipairs(ns.zoneIDs) do
		for _, spot in ipairs(ns.zones[mapID].spots) do
			if spot.shown and #spot.rows >= 2 then zone, chosen = mapID, spot end
		end
		if chosen then break end
	end
	OPEN_MAP(zone)
	local icon = ICON_OF(chosen)
	-- Rows are built as patches need them, and stay built for the next patch.
	local built = #(_G[ADDON .. "Details"] and _G[ADDON .. "Details"].rows or {})
	WOW_STUB.Run(icon, "OnClick", "LeftButton")
	local window = _G[ADDON .. "Details"]
	CHECK(window ~= nil and window:IsShown(), "the window opens")
	EQUAL(window.title:GetText(), ns.ZoneDisplayName(zone), "titled with the zone")
	local shown = 0
	for _, row in ipairs(window.rows) do
		if row:IsShown() then
			shown = shown + 1
		end
	end
	EQUAL(shown, math.min(3, #chosen.rows), "only the rows on screen are shown")
	for index = 1, #chosen.rows do
		CHECK(window.rows[index]:IsShown(), "row " .. index .. " shown")
		local name = window.rows[index].name:GetText()
		CHECK(name:find(ns.NodeName(chosen.rows[index].node), 1, true), "row " .. index .. " names its node")
		CHECK(window.rows[index].icon:GetTexture() ~= nil, "row " .. index .. " has an icon")
		CHECK(window.rows[index].gives:GetText():find(ns.L.gives, 1, true), "row " .. index .. " says what it gives")
	end
	EQUAL(#window.rows, math.max(built, math.min(3, #chosen.rows)), "only the rows on screen are built")
	EQUAL(window.rowContainer:GetHeight(), #chosen.rows * 72, "the rows stack to their full height")
	EQUAL(window.scrollFrame.scrollChild, window.rowContainer, "the rows sit inside the scroll frame")
	WOW_STUB.Run(icon, "OnClick", "LeftButton")
	CHECK(not window:IsShown(), "a second click closes it")
end)

TEST("Escape closes the details window", function()
	local zone = HOME(NODES()[1])
	OPEN_MAP(zone)
	local icon = WOW_STUB.MapIcons()[1]
	WOW_STUB.Run(icon, "OnClick", "LeftButton")
	local window = _G[ADDON .. "Details"]
	CHECK(window:IsShown(), "open")
	WOW_STUB.Escape()
	CHECK(not window:IsShown(), "closed by Escape")
end)

TEST("right-click puts the client's waypoint on that patch, followed by its arrow", function()
	local zone = MIXED_ZONE() or ns.zoneIDs[1]
	OPEN_MAP(zone)
	local icon = WOW_STUB.MapIcons()[1]
	W.waypoint, W.tracking = nil, false
	local before = #WOW_STUB.chat
	WOW_STUB.Run(icon, "OnClick", "RightButton")
	CHECK(W.waypoint ~= nil, "a waypoint was set")
	EQUAL(W.waypoint.mapID, zone, "on this zone")
	EQUAL(W.waypoint.x, icon.spot.x, "at the patch's x")
	EQUAL(W.waypoint.y, icon.spot.y, "at the patch's y")
	EQUAL(W.tracking, true, "and the game is asked to follow it")
	CHECK(WOW_STUB.chat[#WOW_STUB.chat]:find(ns.L.waypointSet:match("^%S+"), 1, true), "confirmed in chat")
	EQUAL(#WOW_STUB.chat, before + 1, "with one line")
	W.waypoint, W.tracking = nil, false
	WOW_STUB.Tick(0.6, 2)
end)

TEST("the 'all' filter shows every patch and dims those above the skill", function()
	W.player.skill = 100
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
	local zone = MIXED_ZONE()
	local default, total = COUNTS(zone)
	WOW_STUB.Slash("filter all")
	OPEN_MAP(zone)
	local shown = COUNTS(zone)
	EQUAL(shown, total, "the setting now shows every patch")
	EQUAL(total, #WOW_STUB.MapIcons(), "every patch has an icon")
	CHECK(default < total, "more than with the default filter")
	local dimmed = 0
	for _, icon in ipairs(WOW_STUB.MapIcons()) do
		if icon.spot.ring == "locked" then
			dimmed = dimmed + 1
			EQUAL(icon:GetAlpha(), 0.55, "a patch entirely above the skill is dimmed")
		else
			EQUAL(icon:GetAlpha(), 1, "the others are not")
		end
	end
	CHECK(dimmed > 0, "the zone has patches above the skill")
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
	EQUAL(icon.icon:GetWidth(), 21, "at 150% the icon is 21 pixels")
	EQUAL(icon.ring:GetWidth(), 30, "the ring grows with it")
	EQUAL(icon.icon:GetTexture(), (faceOf(icon.spot)), "and the face is still the herb's own")
	EQUAL(icon.ring:GetTexture(), ns.RING, "in the add-on's ring")
	EQUAL(icon:GetAlpha(), 0.4, "opacity applied")
	ns.db.iconScale = 2.3
	ns.RefreshPinAppearance()
	EQUAL(icon.icon:GetWidth(), 32, "and at the most, 230%, 32 pixels: the largest there was")
	ns.db.iconScale, ns.db.iconAlpha = 1, 1
	ns.RefreshPinAppearance()
	EQUAL(icon.icon:GetWidth(), 14, "back to the normal size: a 14-pixel marker")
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

TEST("every icon sits at its patch's own coordinates", function()
	local HBD = LibStub("HereBeDragons-2.0")
	W.player.skill = 400 -- above everything
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
	local checked, all = 0, 0
	for _, mapID in ipairs(ns.zoneIDs) do
		OPEN_MAP(mapID)
		local pins, placed = {}, 0
		for _, pin in ipairs(WorldMapFrame.pins) do
			if pin.icon and pin.icon.spot then
				pins[pin.icon.spot] = pin
				placed = placed + 1
			end
		end
		EQUAL(placed, #ns.zones[mapID].spots, "every patch of the zone has a pin")
		for _, spot in ipairs(ns.zones[mapID].spots) do
			all = all + 1
			local pin = pins[spot]
			if pin then
				local data = ns.Pins.worldmapPins[pin.icon]
				local x, y = HBD:GetZoneCoordinatesFromWorldInstance(data.x, data.y, data.instanceID, mapID)
				CHECK(math.abs(x - spot.x) < 0.00001 and math.abs(y - spot.y) < 0.00001, "the stored world position maps back to the patch")
				CHECK(math.abs(pin.nx - spot.x) < 0.00001 and math.abs(pin.ny - spot.y) < 0.00001, "the pin is placed at the patch")
				EQUAL(data.uiMapID, mapID, "registered for this zone")
				checked = checked + 1
			end
		end
	end
	EQUAL(checked, all, "all patches were placed")
end)

TEST("the minimap shows the patches of the zone the character is in", function()
	W.player.skill = 300
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
	local zone = ns.zoneIDs[1]
	WOW_STUB.Zone(zone, 0.4, 0.6)
	local pins = 0
	for _, frame in ipairs(WOW_STUB.frames) do
		if frame.spot and frame.parent == Minimap then
			pins = pins + 1
			EQUAL(frame.spot.mapID, zone, "each minimap icon belongs to the zone")
			local texture, isOwn = faceOf(frame.spot)
			EQUAL(frame.icon:GetTexture(), texture, "wearing the herb's own icon, as on the map")
			EQUAL(texCoords(frame.icon), marginOf(isOwn), "cut to its margin, as on the map")
		end
	end
	local shown = select(1, COUNTS(zone))
	EQUAL(pins, shown, "one icon for each patch within the skill")
	ns.db.minimap = false
	ns.ApplySettings()
	for _, frame in ipairs(WOW_STUB.frames) do
		if frame.parent == Minimap then
			CHECK(not frame:IsShown() or not frame.spot, "no minimap icon is shown while switched off")
		end
	end
	ns.db.minimap = true
	ns.ApplySettings()
end)
