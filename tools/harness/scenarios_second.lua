-- A Spanish client that reports itself as Classic, on a later build that renumbered one zone and
-- dropped another.
local W, ns = WOW_STUB.world, NS

-- The Barrens is now map 2600 and goes by its Spanish name; Searing Gorge is gone.
W.names[2600] = ns.ZoneNames[1413].esES
W.zones[1413], W.zones[1427] = nil, nil
-- How many zones the data has areas in, counted before the client places them.
local named = 0
for id, names in pairs(ns.ZoneNames) do
	if ns.zones[id] then
		named = named + 1
	end
	if W.zones[id] then
		W.names[id] = names.esES
	end
end
W.zonesWithData = named
WOW_STUB.Fire("ADDON_LOADED", WOW_STUB.addon) -- as in the game: the saved settings arrive first
WOW_STUB.loggedIn = true
WOW_STUB.Fire("PLAYER_LOGIN")

local function same(x1, y1, x2, y2)
	return math.abs(x1 - x2) < 0.00001 and math.abs(y1 - y2) < 0.00001
end

TEST("the interface follows the client's language", function()
	EQUAL(ns.Locale, "esES", "the client is Spanish")
	CHECK(WOW_PROJECT_ID == WOW_PROJECT_CLASSIC, "and calls itself Classic")
	CHECK(ns.L.loaded:find("listo", 1, true), "the strings are the Spanish ones")
	CHECK(WOW_STUB.chat[1]:find("listo", 1, true), "the message at login is in Spanish")
	EQUAL(ns.L.options.route, "Ruta", "the settings page's parts are named in Spanish")
	CHECK(ns.L.leather.heavy ~= "", "the leathers are named")
end)

TEST("creatures carry their Spanish names where the data has them", function()
	local translated, english = nil, nil
	for id, creature in pairs(ns.creatures) do
		local spanish = ns.CreatureNames.esES[id]
		if spanish and spanish ~= creature.name and not translated then
			translated = creature
		end
		if not spanish and not english then
			english = creature
		end
	end
	CHECK(translated ~= nil, "some beasts have a Spanish name")
	CHECK(english ~= nil, "and others have none")
	EQUAL(ns.CreatureName(translated), ns.CreatureNames.esES[translated.id], "a beast is named in Spanish")
	EQUAL(ns.CreatureName(english), english.name, "a beast without a Spanish name keeps its English one")
	-- The same name reaches the tooltip of one of its spots.
	local spot = nil
	for _, zone in pairs(ns.zones) do
		for _, candidate in ipairs(zone.spots) do
			for _, id in ipairs(candidate.ids) do
				if id == translated.id and not spot then
					spot = candidate
				end
			end
		end
	end
	CHECK(spot ~= nil, "that beast has a spot")
	local icon = CreateFrame("Button")
	ns.ShowSpotTooltip(icon, spot)
	local text = {}
	for _, line in ipairs(GameTooltip.lines) do
		text[#text + 1] = line[1]
	end
	CHECK(table.concat(text, "\n"):find(ns.CreatureNames.esES[translated.id], 1, true), "and the tooltip shows it")
end)

TEST("zones go by the name this client shows", function()
	EQUAL(ns.ZoneDisplayName(1411), ns.ZoneNames[1411].esES, "the client's own name for the zone")
	-- Tirisfal Glades has a Spanish name of its own; Durotar is spelled the same in both.
	EQUAL(ns.ZoneDisplayName(1420), ns.ZoneNames[1420].esES, "another zone, by its Spanish name")
	CHECK(ns.ZoneNames[1420].esES ~= ns.ZoneNames[1420].enUS, "which differs from the English one")
end)

local function openMap(mapID)
	WorldMapFrame:Show()
	WorldMapFrame:SetMapID(mapID)
	WOW_STUB.Tick(0.5, 3)
end

TEST("a zone the client renumbered is found again by its name", function()
	EQUAL(ns.zones[1413], nil, "the old number is gone")
	CHECK(ns.zones[2600] ~= nil, "its spots are on the map that now carries its name")
	EQUAL(ns.zones[2600].name, "The Barrens", "the English name is kept, for messages")
	EQUAL(ns.zones[2600].mapID, 2600, "keyed by the client's current number")
	local wrong = 0
	for _, spot in ipairs(ns.zones[2600].spots) do
		if spot.mapID ~= 2600 then
			wrong = wrong + 1
		end
	end
	EQUAL(wrong, 0, "each spot carries the new number, for tooltips and waypoints")
	CHECK(#ns.zones[2600].spots > 0, "with its spots")
	W.player.skill = 300
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
	openMap(2600)
	CHECK(#WOW_STUB.MapIcons() > 0, "and they have icons there")
	EQUAL(ns.ZoneDisplayName(2600), ns.ZoneNames[1413].esES, "named as the client names it")
end)

TEST("a zone the client no longer has is reported, not guessed at", function()
	EQUAL(ns.zones[1427], nil, "Searing Gorge is not on the map")
	EQUAL(#ns.unresolvedZones, 1, "one zone could not be placed")
	EQUAL(ns.unresolvedZones[1], "Searing Gorge", "and it is named")
	local reported = false
	for _, line in ipairs(WOW_STUB.chat) do
		if line:find("Searing Gorge", 1, true) and line:find(ns.L.title, 1, true) then
			reported = true
		end
	end
	CHECK(reported, "the message at login names it")
	EQUAL(#ns.zoneIDs, W.zonesWithData - 1, "every zone of the data but the one the client no longer has is on the map")
end)

TEST("Alterac Valley is still recognised, by its Spanish name", function()
	EQUAL(W.zones[1459].mapType, Enum.UIMapType.Orphan, "still filed as an orphan")
	CHECK(ns.zones[1459] ~= nil and #ns.zones[1459].spots > 0, "and still on the map")
end)

TEST("on a client that calls itself Classic the map library still places every icon on its spot", function()
	local HBD = LibStub("HereBeDragons-2.0")
	W.player.skill = 400 -- above everything: the world dragons need 310
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
	local checked, total = 0, 0
	for _, mapID in ipairs(ns.zoneIDs) do
		openMap(mapID)
		local bySpot, count = {}, 0
		for _, pin in ipairs(WorldMapFrame.pins) do
			if pin.icon and pin.icon.spot then
				bySpot[pin.icon.spot] = pin
				count = count + 1
			end
		end
		EQUAL(count, #ns.zones[mapID].spots, "zone " .. mapID .. ": one icon per spot")
		for _, spot in ipairs(ns.zones[mapID].spots) do
			total = total + 1
			local pin = bySpot[spot]
			if pin then
				local data = ns.Pins.worldmapPins[pin.icon]
				local x, y = HBD:GetZoneCoordinatesFromWorldInstance(data.x, data.y, data.instanceID, mapID)
				CHECK(same(x, y, spot.x, spot.y), "zone " .. mapID .. ": the stored position maps back to the spot")
				CHECK(same(pin.nx, pin.ny, spot.x, spot.y), "zone " .. mapID .. ": the icon is placed on it")
				checked = checked + 1
			end
		end
	end
	EQUAL(checked, total, "every spot has its icon")
	EQUAL(total, 1836 - 13, "Searing Gorge's spots are not among them")
	local onMinimap = 0
	for _ in pairs(ns.Pins.minimapPins) do
		onMinimap = onMinimap + 1
	end
	CHECK(onMinimap > 0, "the minimap icons are registered too")
end)

TEST("the commands answer in Spanish", function()
	local before = #WOW_STUB.chat
	WOW_STUB.Slash("ayuda")
	EQUAL(WOW_STUB.chat[before + 1], ns.L.help[1], "the help is the Spanish one")
	CHECK(ns.L.loaded:find("/skinf", 1, true), "and the line on loading still points at the command")
	CHECK(ns.L.help[1]:find("/skinf", 1, true), "naming the short command")
	CHECK(ns.L.help[2]:find("mostrar", 1, true), "with the Spanish verbs")
	WOW_STUB.Slash("filter all")
	EQUAL(WOW_STUB.chat[#WOW_STUB.chat], ns.C.accent .. ns.L.title .. ":|r " .. ns.L.chat.filterAll, "and the answer to a command")
	WOW_STUB.Slash("ruta cuero")
	EQUAL(ns.db.routeMode, "leather", "the Spanish route command")
	WOW_STUB.Slash("cuero grueso")
	EQUAL(ns.db.routeLeather, "thick", "the Spanish leather command")
	WOW_STUB.Slash("ruta no")
	EQUAL(ns.db.routeMode, "off", "and off again")
	before = #WOW_STUB.chat
	WOW_STUB.Slash("estado")
	CHECK(WOW_STUB.chat[before + 1]:find("Versi", 1, true), "status reports in Spanish")
	CHECK(not WOW_STUB.chat[before + 1]:find("Version", 1, true), "and not in English")
end)

TEST("the lookup answers in Spanish, from a Spanish word or from the client's own name of an item", function()
	W.player.skill = 300
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
	local said = ns.C.accent .. ns.L.title .. ":|r "
	local from = #WOW_STUB.chat
	WOW_STUB.Slash("buscar ligero")
	local found = ns.FindSkins("light")
	EQUAL(WOW_STUB.chat[from + 1], said .. ns.L.find.heading:format(ns.L.leather.light), "a heading in Spanish, naming the leather in Spanish")
	local zone = found[1]
	local levels = zone.low < zone.high and ns.L.levelRange:format(zone.low, zone.high) or tostring(zone.high)
	EQUAL(WOW_STUB.chat[from + 2], said .. ns.L.find.line:format(1, ns.ZoneLink(zone.mapID, zone.name), math.floor(zone.percent + 0.5), levels, ns.Areas(zone.areas)), "the best zone, in the Spanish line, under its Spanish name")
	EQUAL(ns.ZoneNames[zone.mapID].esES, zone.name, "the zone goes by the name the client shows")
	EQUAL(WOW_STUB.chat[#WOW_STUB.chat], said .. ns.L.find.showing:format(zone.name), "and that its map is shown")
	EQUAL(WorldMapFrame:GetMapID(), zone.mapID, "on that zone")

	-- The client names the item in Spanish, accent and all; the player types it without.
	WOW_STUB.itemNames[15417] = "Cuero de demoniosaurio"
	WOW_STUB.itemNames[15408] = "Escama de escórpido pesada"
	local _, scales = ns.FindSkins("escorpid")
	EQUAL(scales, "Escama de escórpido pesada", "found by part of a Spanish name, without the accent")
	EQUAL(#scales, 27, "the name whole")
	from = #WOW_STUB.chat
	WOW_STUB.Slash("buscar demoniosaurio")
	EQUAL(WOW_STUB.chat[from + 1], said .. ns.L.find.heading:format("Cuero de demoniosaurio"), "the lookup names the item as the client does")
	EQUAL(WOW_STUB.chat[from + 2], said .. ns.L.find.elites, "and says, in Spanish, that only elites give it")
	W.player.skill = nil
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
end)

TEST("the add-on's button and its settings page speak the client's language", function()
	openMap(ns.zoneIDs[1])
	local button = ns.mapButton
	CHECK(button ~= nil, "the map has the add-on's button")
	EQUAL(button:GetWidth(), 32, "a round button, as the map's own")
	WOW_STUB.Run(button, "OnEnter")
	EQUAL(GameTooltip.lines[1][1], ns.L.title, "named after the add-on")
	local whatItDoes = nil
	for _, line in ipairs(GameTooltip.lines) do
		if line[1] == ns.L.button.click then
			whatItDoes = line[1]
		end
	end
	CHECK(whatItDoes ~= nil, "and says what it does")
	CHECK(whatItDoes:find("ajustes", 1, true), "in Spanish")
	CHECK(not whatItDoes:find("Click:", 1, true), "and not in English")
	CHECK(GameTooltip.lines[2][1]:find("Desuello", 1, true), "the character's skill is said first, in Spanish")
	WOW_STUB.Run(button, "OnClick")
	local S = WOW_STUB.options
	EQUAL(S.lastOpened, S.addonCategory.ID, "it opens the add-on's page in the game's options")

	-- The page: its parts, and every control's name and explanation, in Spanish.
	EQUAL(S.rows[1].heading, "Mapa", "the first part")
	EQUAL(S.rows[8].heading, "Ruta", "the second")
	EQUAL(S.rows[11].heading, "Mensajes", "and the third")
	local words = {
		[ns.OPTION.mapIcons] = "Iconos en el mapa",
		[ns.OPTION.filter] = "Solo lo que puedo desollar",
		[ns.OPTION.iconScale] = "Tamaño de los iconos",
		[ns.OPTION.iconAlpha] = "Opacidad de los iconos",
		[ns.OPTION.minimap] = "Iconos en el minimapa",
		[ns.OPTION.zoomedOut] = "También en continentes y mapa mundial",
		[ns.OPTION.routeMode] = "Ruta",
		[ns.OPTION.routeLeather] = "Cuero",
		[ns.OPTION.announce] = "Decir las áreas de una zona al entrar",
	}
	for _, control in ipairs(S.controls) do
		EQUAL(control.label, words[control.variable], control.variable .. " is named in Spanish")
		CHECK(type(control.tooltip) == "string" and #control.tooltip > 20, control.variable .. " is explained")
		CHECK(control.tooltip:find("[\195\128-\191]") ~= nil or control.variable == ns.OPTION.routeLeather, control.variable .. ": the explanation is Spanish, and reads as such")
	end
	EQUAL(S.controls[1].tooltip,
		"Un icono por cada área de desuello de la zona.\nEl color del anillo es el cuero que puedes desollar allí:\nclaro, Cuero ligero; verde, Cuero medio; azul, Cuero pesado;\nnaranja, Cuero grueso; rojo, Cuero basto.\nApagado, no se dibuja nada en el mapa ni en el minimapa.",
		"the explanation of the icons, in Spanish")
	CHECK(ns.L.options.hints.route:find("Una línea en el mapa", 1, true), "the explanations are in Spanish")
	CHECK(not ns.L.options.hints.route:find("A line on the map", 1, true), "and not in English")
	local route = {}
	for _, choice in ipairs(S.controls[7].choices()) do
		route[choice.value] = choice.text
	end
	EQUAL(route.off, "No", "the route's choices in Spanish: off")
	EQUAL(route.skill, "Para subir tu habilidad", "for the skill")
	EQUAL(route.leather, "Hacia un cuero", "for a leather")
	local leathers = S.controls[8].choices()
	EQUAL(leathers[1].text, "El mejor disponible", "the leather's first choice")
	EQUAL(leathers[2].text, "Cuero ligero", "and the leathers, by their names")
	CHECK(ns.L.chat.worldMapUnavailable:find("El cliente", 1, true), "and so has the one message about the world map")
end)

TEST("zoomed out, every spot is a dot on its own continent's part of the world map here too", function()
	W.player.skill = 400 -- above everything: the world dragons need 310
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
	local total = 0
	for _, mapID in ipairs(ns.zoneIDs) do
		-- leaving out the spaces the world map has no part for
		if W.zones[mapID].instance == 0 or W.zones[mapID].instance == 1 then
			total = total + #ns.zones[mapID].spots
		end
	end
	openMap(947)
	local placed, misplaced = 0, 0
	for _, pin in ipairs(WorldMapFrame.pins) do
		if pin.icon then
			placed = placed + 1
			-- worked out from the stand-in's own geography
			local zone, row = W.zones[pin.icon.spot.mapID], nil
			for _, candidate in ipairs(W.worldRows) do
				if candidate.instance == zone.instance then
					row = candidate
				end
			end
			local x = row.x0 + (row.left - (zone.left - zone.width * pin.icon.spot.x)) / row.width * (row.x1 - row.x0)
			local y = row.y0 + (row.top - (zone.top - zone.height * pin.icon.spot.y)) / row.height * (row.y1 - row.y0)
			if not same(x, y, pin.nx, pin.ny) then
				misplaced = misplaced + 1
			end
		end
	end
	EQUAL(placed, total, "a dot for every spot in the world")
	EQUAL(misplaced, 0, "each where its continent's part of the world map puts it")
end)

TEST("a beast and a zone are looked up in Spanish, with the accent or without", function()
	W.player.skill = 300
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
	local said = ns.C.accent .. ns.L.title .. ":|r "
	local count = 0
	for _, creature in pairs(ns.creatures) do
		if ns.Fold(ns.CreatureName(creature)):find("jabali", 1, true) then
			count = count + 1
		end
	end
	CHECK(count > 5, "many beasts are called some sort of jabalí")
	local from = #WOW_STUB.chat
	WOW_STUB.Slash("donde jabali")
	EQUAL(WOW_STUB.chat[from + 1], said .. ns.L.find.beasts:format(count, "jabali"), "the heading counts them, in Spanish")
	CHECK(WOW_STUB.chat[from + 2]:find("jabalí", 1, true), "and names some of them as the client does")
	CHECK(WOW_STUB.chat[from + 3]:find("áreas", 1, true), "and lists the zones by their areas")
	EQUAL(ns.Areas(1), "1 área", "and one area is said in the singular, with its accent")
	EQUAL(ns.L.creature, "1 criatura", "as one creature is in an area's tooltip")
	local found = ns.FindBeasts("jabali")
	CHECK(WorldMapFrame:GetMapID() == found[1].mapID, "on the zone with the most of them")
	from = #WOW_STUB.chat
	WOW_STUB.Slash("donde montañas")
	EQUAL(WOW_STUB.chat[from + 1], said .. ns.L.find.zoneHeading:format("montañas"), "a zone is looked up with its accent")
	CHECK(table.concat(WOW_STUB.chat, "\n", from + 1):find("Alterac", 1, true), "and found: Montañas de Alterac")
	from = #WOW_STUB.chat
	WOW_STUB.Slash("donde montanas")
	EQUAL(WOW_STUB.chat[from + 1], said .. ns.L.find.zoneHeading:format("montanas"), "and without it")
	CHECK(table.concat(ns.L.help, "\n"):find("jabalí", 1, true), "and the list says so, in Spanish")
end)

TEST("in Spanish: where to learn the next rank, the line on entering a zone, and its switch in the settings", function()
	local said = ns.C.accent .. ns.L.title .. ":|r "
	local skill, spells, faction = W.player.skill, W.spells, W.player.faction
	ns.toldTraining = true -- the line about a rank that can be learned is looked at below
	-- The trainers: named as the client has them, those of the character's side first.
	W.player.faction, W.spells, W.player.skill = "Alliance", { [8613] = true, [8617] = true }, 150
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
	local from = #WOW_STUB.chat
	WOW_STUB.Slash("donde instructor")
	local lines = {}
	for index = from + 1, #WOW_STUB.chat do lines[#lines + 1] = WOW_STUB.chat[index] end
	EQUAL(lines[1], said .. ns.L.find.trainerNextSkill:format(150, ns.L.rank[8617], ns.L.rank[8618], 125), "what the next rank takes, in Spanish")
	EQUAL(lines[2], said .. ns.L.find.trainerListRank:format(ns.L.rank[8618]), "and how to read the list, and the rank it is for")
	local mine, theirs = {}, 0
	for _, entry in pairs(ns.Trainers) do
		-- Only those that teach the rank next to learn are of use: by their spells where they list them.
		local spells = entry[5]
		local teaches = spells == nil
		for _, taught in ipairs(spells or {}) do
			if taught == 8618 then
				teaches = true
			end
		end
		if teaches then
			for _, place in ipairs(entry[4]) do
				local link = ns.PlaceLink(place[1], place[2], place[3],
					entry[2] .. ", " .. ns.L.place:format(ns.ZoneDisplayName(place[1]), place[2] * 100 + 0.5, place[3] * 100 + 0.5))
				if entry[3] == "A" or entry[3] == "AH" then
					mine[link] = true
				else
					theirs = theirs + 1
				end
			end
		end
	end
	local count = 0
	for _ in pairs(mine) do count = count + 1 end
	EQUAL(#lines, 2 + count + 1, "a line a trainer of the character's side, then the count of the others")
	local listed = 0
	for index = 3, #lines - 1 do
		local link = lines[index]:sub(#said + 1):match("^%d+%. (.+)$")
		CHECK(link ~= nil and mine[link] == true, "line " .. index .. ": a trainer of the character's side, in the client's own names")
		CHECK(#lines[index] < 255, "line " .. index .. " fits in a line of chat")
		listed = listed + 1
	end
	EQUAL(listed, count, "each of them once")
	CHECK(table.concat(lines, "\n"):find("Tejecrín", 1, true), "one is named in Spanish, accents and all")
	EQUAL(lines[#lines], said .. ns.L.find.trainerHidden:format(theirs), "and how many of the other side are left out")
	-- A zone no trainer stands in, by its Spanish name.
	local empty = nil
	for _, mapID in ipairs(ns.zoneIDs) do
		local name = ns.ZoneDisplayName(mapID)
		if not empty and name:match("^[%a ]+$") and #ns.FindTrainers(name) == 0 then
			empty = name
		end
	end
	CHECK(empty ~= nil, "there is a zone no trainer stands in")
	from = #WOW_STUB.chat
	WOW_STUB.Slash("entrenador " .. empty)
	EQUAL(WOW_STUB.chat[from + 1], said .. ns.L.find.trainerNoZone:format(empty), "a zone no trainer stands in, by the Spanish word")

	-- The moment a rank can be learned is said, in Spanish.
	W.player.faction, ns.toldTraining = "Horde", nil
	W.player.skill = 151
	from = #WOW_STUB.chat
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
	EQUAL(WOW_STUB.chat[from + 1], said .. ns.L.chat.canTrain:format(ns.L.rank[8618]), "and the line that a rank can be learned")

	-- The line on entering a zone: from a map that has no areas, so that it is entered afresh.
	local zone = ns.zoneIDs[1]
	WOW_STUB.Zone(1499, 0.5, 0.5)
	from = #WOW_STUB.chat
	WOW_STUB.Zone(zone, 0.5, 0.5)
	EQUAL(WOW_STUB.chat[from + 1], said .. ns.ZoneLine(zone), "one line for the zone entered")
	CHECK(ns.ZoneLine(zone):find("áreas", 1, true), "and it speaks of áreas")
	CHECK(#ns.ZoneLine(zone) < 255, "and it fits in a line of chat")

	-- The settings page: what is said on entering a zone is switched there, in Spanish, and
	-- every explanation is a sentence to a line.
	local S = WOW_STUB.options
	EQUAL(S.controls[9].label, "Decir las áreas de una zona al entrar", "the switch for the zone's line")
	CHECK(S.controls[9].tooltip:find("Una línea en el chat", 1, true), "explained in Spanish")
	for _, control in ipairs(S.controls) do
		for line in control.tooltip:gmatch("[^\n]+") do
			CHECK(#line <= 76, "an explanation a sentence a line: " .. line)
		end
	end
	W.player.skill, W.spells, W.player.faction = skill, spells, faction
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
end)
