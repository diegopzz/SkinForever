-- A Spanish client that reports itself as Classic, on a later build that renumbered one zone and
-- dropped another. It says everything in Spanish, places what it can by the names that client
-- shows, and says what it could not place.
local W, ns = WOW_STUB.world, NS
local ADDON = WOW_STUB.addon
local L = ns.L

local OLD, RENUMBERED, GONE = 1413, 2600, 1427 -- the Barrens, its new number, Searing Gorge
-- An item the client names in Spanish with an accent in its name, and the name as it is typed
-- without the accent.
local ACCENTED = ({ HerbForever = { 8831, "Loto púrpura", "loto purpura" }, OreForever = { 2771, "Mineral de estaño", "mineral de estano" } })[ADDON]

local function same(x1, y1, x2, y2)
	return math.abs(x1 - x2) < 0.00001 and math.abs(y1 - y2) < 0.00001
end

-- How wide a line is beside a line of Latin letters: a letter of Chinese, Korean or the like
-- counts for two.
local function width(text)
	return #(text:gsub("[\128-\191]", "")) + select(2, text:gsub("[\224-\255]", ""))
end

-- The Spanish name of the first node on the character's side of the trainers, by the number of
-- the trainer, that differs from its English one.
local function SpanishTrainer(side)
	local names = ns.TrainerNames.esES or {}
	for npcID, entry in pairs(ns.Trainers) do
		if entry[2] == side and names[npcID] and names[npcID] ~= entry[1] then
			return names[npcID]
		end
	end
	return nil
end

-- What the data has before the client is asked for anything: what the renumbering is checked
-- against.
local dataZones, dataSpots, goneSpots = 0, 0, 0
for _, zone in pairs(ns.zones) do
	dataZones = dataZones + 1
	dataSpots = dataSpots + #zone.spots
end
if ns.zones[GONE] then
	goneSpots = #ns.zones[GONE].spots
end
CHECK(goneSpots > 0, "the data has patches in the zone this client has dropped")

-- The Barrens is now map 2600 and goes by its Spanish name; Searing Gorge is gone. Every other
-- zone the data knows is on the client, named as it names it.
W.names[RENUMBERED] = ns.ZoneNames[OLD].esES
W.zones[OLD], W.zones[GONE] = nil, nil
for id, names in pairs(ns.ZoneNames) do
	if id ~= OLD and id ~= GONE then
		WOW_STUB.AddZone(id)
		W.names[id] = names.esES
	end
end
WOW_STUB.Fire("ADDON_LOADED", WOW_STUB.addon) -- as in the game: the saved settings arrive first
WOW_STUB.loggedIn = true
WOW_STUB.Fire("PLAYER_LOGIN")

TEST("the interface follows the client's language", function()
	EQUAL(ns.Locale, "esES", "the client is Spanish")
	CHECK(WOW_PROJECT_ID == WOW_PROJECT_CLASSIC, "and calls itself Classic")
	CHECK(ns.L.loaded:find("listo", 1, true), "the strings are the Spanish ones")
	CHECK(WOW_STUB.chat[1]:find("listo", 1, true), "the message at login is in Spanish")
	EQUAL(ns.L.options.route, "Ruta", "the settings page's parts are named in Spanish")
	CHECK(type(ns.L.profession.kindLabel) == "string" and ns.L.profession.kindLabel ~= "", "and the profession has its words")
end)

TEST("nodes carry their Spanish names where the data has them", function()
	local translated, english = nil, nil
	local names = ns.NodeNames.esES
	for id, node in pairs(ns.nodes) do
		local spanish = names[id]
		if spanish and spanish ~= node.name and not translated then
			translated = node
		end
		if not spanish and not english then
			english = node
		end
	end
	CHECK(translated ~= nil, "some nodes have a Spanish name")
	EQUAL(ns.NodeName(translated), names[translated.id], "a node is named in Spanish")
	if english then
		EQUAL(ns.NodeName(english), english.name, "a node without a Spanish name keeps its English one")
	end
	-- The same name reaches the tooltip of one of its patches.
	local _, spot = HOME(translated)
	CHECK(spot ~= nil, "that node has a patch")
	local skill = SKILL(305)
	ns.ShowSpotTooltip(CreateFrame("Button"), spot)
	local text = {}
	for _, line in ipairs(GameTooltip.lines) do
		text[#text + 1] = line[1]
	end
	CHECK(table.concat(text, "\n"):find(names[translated.id], 1, true), "and the tooltip shows it")
	SKILL(skill)
end)

TEST("zones go by the name this client shows", function()
	EQUAL(ns.ZoneDisplayName(1411), ns.ZoneNames[1411].esES, "the client's own name for the zone")
	-- Tirisfal Glades has a Spanish name of its own; Durotar is spelled the same in both.
	EQUAL(ns.ZoneDisplayName(1420), ns.ZoneNames[1420].esES, "another zone, by its Spanish name")
	CHECK(ns.ZoneNames[1420].esES ~= ns.ZoneNames[1420].enUS, "which differs from the English one")
end)

TEST("a zone the client renumbered is found again by its name", function()
	EQUAL(ns.zones[OLD], nil, "the old number is gone")
	CHECK(ns.zones[RENUMBERED] ~= nil, "its patches are on the map that now carries its name")
	EQUAL(ns.zones[RENUMBERED].name, "The Barrens", "the English name is kept, for messages")
	EQUAL(ns.zones[RENUMBERED].mapID, RENUMBERED, "keyed by the client's current number")
	local wrong = 0
	for _, spot in ipairs(ns.zones[RENUMBERED].spots) do
		if spot.mapID ~= RENUMBERED then
			wrong = wrong + 1
		end
	end
	EQUAL(wrong, 0, "each patch carries the new number, for tooltips and waypoints")
	CHECK(#ns.zones[RENUMBERED].spots > 0, "with its patches")
	local skill = SKILL(305)
	OPEN_MAP(RENUMBERED)
	EQUAL(#WOW_STUB.MapIcons(), #ns.zones[RENUMBERED].spots, "and they all have icons there")
	EQUAL(ns.ZoneDisplayName(RENUMBERED), ns.ZoneNames[OLD].esES, "named as the client names it")
	SKILL(skill)
end)

TEST("a zone the client no longer has is reported, not guessed at", function()
	EQUAL(ns.zones[GONE], nil, "Searing Gorge is not on the map")
	EQUAL(#ns.unresolvedZones, 1, "one zone could not be placed")
	EQUAL(ns.unresolvedZones[1], "Searing Gorge", "and it is named")
	local reported = false
	for _, line in ipairs(WOW_STUB.chat) do
		if line:find("Searing Gorge", 1, true) and line:find(L.title, 1, true) then
			reported = true
		end
	end
	CHECK(reported, "the message at login names it")
	EQUAL(#ns.zoneIDs, dataZones - 1, "every other zone is on the map")
end)

TEST("on a client that calls itself Classic the map library still places every icon on its patch", function()
	local HBD = LibStub("HereBeDragons-2.0")
	local skill = SKILL(305) -- above everything
	local checked, total = 0, 0
	for _, mapID in ipairs(ns.zoneIDs) do
		OPEN_MAP(mapID)
		local byPatch, count = {}, 0
		for _, pin in ipairs(WorldMapFrame.pins) do
			if pin.icon and pin.icon.spot then
				byPatch[pin.icon.spot] = pin
				count = count + 1
			end
		end
		EQUAL(count, #ns.zones[mapID].spots, "zone " .. mapID .. ": one icon per patch")
		for _, spot in ipairs(ns.zones[mapID].spots) do
			total = total + 1
			local pin = byPatch[spot]
			if pin then
				local data = ns.Pins.worldmapPins[pin.icon]
				local x, y = HBD:GetZoneCoordinatesFromWorldInstance(data.x, data.y, data.instanceID, mapID)
				CHECK(same(x, y, spot.x, spot.y), "zone " .. mapID .. ": the stored position maps back to the patch")
				CHECK(same(pin.nx, pin.ny, spot.x, spot.y), "zone " .. mapID .. ": the icon is placed on it")
				checked = checked + 1
			end
		end
	end
	EQUAL(checked, total, "every patch has its icon")
	EQUAL(total, dataSpots - goneSpots, "and they are the data's, less the zone that is gone")
	local onMinimap = 0
	for _ in pairs(ns.Pins.minimapPins) do
		onMinimap = onMinimap + 1
	end
	CHECK(onMinimap > 0, "the minimap icons are registered too")
	SKILL(skill)
end)

TEST("zoomed out, every patch is a dot on its own continent's part of the world map here too", function()
	local skill = SKILL(305)
	local total = 0
	for _, mapID in ipairs(ns.zoneIDs) do
		-- leaving out the spaces the world map has no part for
		if W.zones[mapID].instance == 0 or W.zones[mapID].instance == 1 then
			total = total + SHOWN_IN(mapID)
		end
	end
	OPEN_MAP(947)
	local placed, misplaced = 0, 0
	for _, pin in ipairs(WorldMapFrame.pins) do
		if pin.icon and pin.icon.spot then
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
	EQUAL(placed, total, "a dot for every patch in the world")
	EQUAL(misplaced, 0, "each where its continent's part of the world map puts it")
	SKILL(skill)
end)

TEST("the commands answer in Spanish", function()
	local before = #WOW_STUB.chat
	WOW_STUB.Slash("ayuda")
	EQUAL(WOW_STUB.chat[before + 1], L.help[1], "the help is the Spanish one")
	CHECK(L.help[1]:find("/" .. ns.profession.link, 1, true), "naming the short command")
	CHECK(L.help[2]:find("mostrar", 1, true), "with the Spanish verbs")
	WOW_STUB.Slash("filtro todos")
	EQUAL(WOW_STUB.chat[#WOW_STUB.chat], SAY_PREFIX .. L.chat.filterAll, "and the answer to a command")
	EQUAL(ns.db.filter, "all", "the Spanish filter command")
	WOW_STUB.Slash("filtro disponibles")
	EQUAL(ns.db.filter, "within", "and back to the default")
	WOW_STUB.Slash("ruta nivel")
	EQUAL(ns.db.routeMode, "skill", "the Spanish route command")
	WOW_STUB.Slash("ruta no")
	EQUAL(ns.db.routeMode, "off", "and off again")
	WorldMapFrame:Show()
	WorldMapFrame:SetMapID(ns.zoneIDs[1])
	WOW_STUB.Tick(0.5, 3)
	-- The kind a route follows, by the node's Spanish name.
	local named = nil
	for id, name in pairs(ns.NodeNames.esES) do
		if ns.KindByWord(name) == id and not named then
			named = name
		end
	end
	CHECK(named ~= nil, "a node is named in Spanish, and by that name alone")
	WOW_STUB.Slash("tipo " .. named)
	EQUAL(ns.db.routeKind, ns.KindByWord(named), "the Spanish kind command, by the node's Spanish name")
	CHECK(WOW_STUB.chat[#WOW_STUB.chat]:find(named, 1, true), "and it says which kind, by that name")
	WOW_STUB.Slash("tipo auto")
	EQUAL(ns.db.routeKind, "auto", "and back to the best available")
	WorldMapFrame:Hide()
	before = #WOW_STUB.chat
	WOW_STUB.Slash("estado")
	CHECK(WOW_STUB.chat[before + 1]:find("Versi", 1, true), "status reports in Spanish")
	CHECK(not WOW_STUB.chat[before + 1]:find("Version", 1, true), "and not in English")
	-- One zone of the data is not on this client: the status says so, each number in its place.
	local zones, spots = 0, 0
	for _, zone in pairs(ns.zones) do
		zones = zones + 1
		spots = spots + #zone.spots
	end
	CHECK(#ns.unresolvedZones == 1, "one zone is not found on this client")
	local expected = ns.L.status.zones:format(zones, spots, #ns.unresolvedZones)
	local said = false
	for index = before + 1, #WOW_STUB.chat do
		said = said or WOW_STUB.chat[index] == SAY_PREFIX .. expected
	end
	CHECK(said, "and the status gives the zones, the patches and the zone not found, each in its place: " .. expected)
end)

TEST("the lookup answers in Spanish, from a Spanish word or from the client's own name of an item", function()
	local skill = SKILL(305)
	-- A node whose Spanish name names it alone.
	local node, alone = nil, nil
	for id, candidate in pairs(ns.nodes) do
		local name = ns.NodeNames.esES[id]
		if name and ns.KindByWord(name) == id and not node then
			local _, found = ns.FindNodes(name)
			local matched = 0
			for _ in pairs(found or {}) do
				matched = matched + 1
			end
			if matched == 1 then
				node, alone = candidate, name
			end
		end
	end
	CHECK(node ~= nil, "a node is named in Spanish")
	WorldMapFrame:Hide()
	local from = #WOW_STUB.chat
	WOW_STUB.Slash("donde " .. alone)
	local lines = SAID(from)
	local zones = ns.FindNodes(alone)
	CHECK(zones ~= nil and #zones > 0, "found where it lives")
	local zone = zones[1]
	EQUAL(lines[1], L.find.oneKind:format(alone), "a heading in Spanish, naming the node in Spanish")
	EQUAL(lines[2], L.find.placeLine:format(1, ns.ZoneLink(zone.mapID, zone.name), ns.Areas(zone.patches), zone.within), "the best zone, in the Spanish line, under its Spanish name")
	EQUAL(ns.ZoneNames[zone.mapID].esES, zone.name, "the zone goes by the name the client shows")
	EQUAL(lines[#lines], L.find.showing:format(zone.name), "and that its map is shown")
	EQUAL(WorldMapFrame:GetMapID(), zone.mapID, "on that zone")

	-- The client names the item in Spanish, accent and all; the player types it without.
	local item, spanish, typed = ACCENTED[1], ACCENTED[2], ACCENTED[3]
	CHECK(ns.Items[item] ~= nil, "the data knows the item")
	local found = ns.FindLoot(typed)
	EQUAL(found, nil, "not found while the client has said nothing of the item")
	WOW_STUB.itemNames[item] = spanish
	local loot, what = ns.FindLoot(typed)
	CHECK(loot ~= nil and #loot > 0, "found by part of a Spanish name, without the accent")
	EQUAL(what, spanish, "and named as the client names it")
	WorldMapFrame:Hide()
	from = #WOW_STUB.chat
	WOW_STUB.Slash("donde " .. typed)
	lines = SAID(from)
	EQUAL(lines[1], L.find.heading:format(spanish), "the lookup names the item as the client does")
	local best = loot[1]
	EQUAL(lines[2], L.find.line:format(1, ns.ZoneLink(best.mapID, best.name), math.floor(best.percent + 0.5), ns.Areas(best.areas)), "the best zone, in the Spanish line")
	SKILL(skill)
end)

TEST("the add-on's button and its settings page speak the client's language", function()
	local skill = SKILL(305)
	OPEN_MAP(ns.zoneIDs[1])
	local button = MAP_BUTTON()
	CHECK(button ~= nil, "the map has the add-on's button")
	EQUAL(button:GetWidth(), 32, "a round button, as the map's own")
	WOW_STUB.Run(button, "OnEnter")
	EQUAL(GameTooltip.lines[1][1], L.title, "named after the add-on")
	local whatItDoes = nil
	for _, line in ipairs(GameTooltip.lines) do
		if line[1] == L.button.click then
			whatItDoes = line[1]
		end
	end
	CHECK(whatItDoes ~= nil, "and says what it does")
	CHECK(whatItDoes:find("ajustes", 1, true), "in Spanish")
	CHECK(not whatItDoes:find("Click:", 1, true), "and not in English")
	EQUAL(GameTooltip.lines[2][1], L.button.yourSkill:format(305), "the character's skill is said first, in Spanish")
	WOW_STUB.Run(button, "OnClick")
	local S = WOW_STUB.options
	EQUAL(S.lastOpened, S.addonCategory.ID, "it opens the add-on's page in the game's options")

	-- The page: its parts, and every control's name and explanation, in Spanish.
	EQUAL(S.rows[1].heading, "Mapa", "the first part")
	EQUAL(S.rows[8].heading, "Ruta", "the second")
	EQUAL(S.rows[11].heading, "Mensajes", "and the third")
	local english = ns.Locales.enUS.options.hints
	local labels = { L.options.icons, L.profession.onlyWithin, L.options.iconSize, L.options.opacity, L.options.minimap,
		L.options.zoomedOut, L.options.route, L.profession.kindLabel, L.options.announce, L.options.learn }
	local hints = { L.options.hints.icons, L.options.hints.onlyWithin, L.options.hints.iconSize, L.options.hints.opacity,
		L.options.hints.minimap, L.options.hints.zoomedOut, L.options.hints.route, L.options.hints.kind,
		L.options.hints.announce, L.options.hints.learn }
	local englishHints = { english.icons, english.onlyWithin, english.iconSize, english.opacity, english.minimap,
		english.zoomedOut, english.route, english.kind, english.announce, english.learn }
	EQUAL(#S.controls, 10, "ten settings")
	for index, control in ipairs(S.controls) do
		EQUAL(control.label, labels[index], "control " .. index .. " carries its name")
		EQUAL(control.tooltip, hints[index], "control " .. index .. " carries its explanation")
		CHECK(hints[index] ~= englishHints[index], "control " .. index .. ": the explanation is the Spanish one")
		for line in hints[index]:gmatch("[^\n]+") do
			CHECK(width(line) <= 70, "control " .. index .. ": a line of at most seventy letters wide, not " .. width(line))
		end
	end
	EQUAL(S.controls[1].label, "Iconos en el mapa", "the first is named in Spanish")
	EQUAL(S.controls[7].label, "Ruta", "and the route's")
	local route = {}
	for _, choice in ipairs(S.controls[7].choices()) do
		route[choice.value] = choice.text
	end
	EQUAL(route.off, "No", "the route's choices in Spanish: off")
	EQUAL(route.skill, "Para subir tu habilidad", "for the skill")
	EQUAL(route.kind, L.profession.routeKind, "for one kind of node")
	EQUAL(S.controls[8].choices()[1].text, "El mejor disponible", "the kind's first choice")
	CHECK(L.chat.worldMapUnavailable:find("El cliente", 1, true), "and so has the one message about the world map")
	SKILL(skill)
end)

TEST("a node and a zone are looked up in Spanish, with the accent or without", function()
	local skill = SKILL(305)
	-- A node whose Spanish name has an accent in it.
	local accented, plain = nil, nil
	for id, name in pairs(ns.NodeNames.esES) do
		if ns.nodes[id] and ns.KindByWord(name) == id and name:find("[\195\128-\191]") and not accented then
			accented, plain = name, ns.Fold(name)
		end
	end
	CHECK(accented ~= nil, "a node's Spanish name has an accent")
	WorldMapFrame:Hide()
	local from = #WOW_STUB.chat
	WOW_STUB.Slash("donde " .. plain)
	local lines = SAID(from)
	EQUAL(lines[1], L.find.oneKind:format(accented), "found without the accent, and named as the client writes it")

	from = #WOW_STUB.chat
	WOW_STUB.Slash("donde baldios")
	lines = SAID(from)
	EQUAL(lines[1], L.find.zoneHeading:format("baldios"), "a zone is looked up without its accent")
	CHECK(table.concat(lines, "\n"):find("Los Baldíos", 1, true), "and found: Los Baldíos, the renumbered map, as the client names it")
	from = #WOW_STUB.chat
	WOW_STUB.Slash("donde baldíos")
	lines = SAID(from)
	EQUAL(lines[1], L.find.zoneHeading:format("baldíos"), "and with it")
	EQUAL(ns.Areas(1), "1 nodo", "and one patch is said in the singular")
	SKILL(skill)
end)

TEST("in Spanish: where to learn the next rank, the line on entering a zone, and its switch in the settings", function()
	local skill, spells, faction = W.player.skill, W.spells, W.player.faction
	local ranks = ns.Ranks
	-- The trainers: named as the client has them, those of the character's side first.
	W.player.faction, W.spells, W.player.skill = "Alliance", { [ranks[1].spell] = true, [ranks[2].spell] = true }, 150
	ns.toldTraining = ranks[3].spell -- the line about a rank that can be learned is looked at below
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
	WorldMapFrame:Hide()
	local from = #WOW_STUB.chat
	WOW_STUB.Slash("donde instructor")
	local lines = SAID(from)
	EQUAL(lines[1], L.find.trainerNextSkill:format(ns.SkillName(), 150, ns.RankName(ranks[2].spell), ns.RankName(ranks[3].spell), ranks[3].need), "what the next rank takes, in Spanish")
	EQUAL(lines[2], L.find.trainerListRank:format(ns.RankName(ranks[3].spell)), "and how to read the list, and the rank it is for")
	-- Whether a trainer teaches a rank, as the add-on judges it: by the spells of the ranks it
	-- teaches where it lists them, and else every rank.
	local function Teaches(entry, spell)
		local spells = entry[4]
		for _, taught in ipairs(spells or {}) do
			if taught == spell then
				return true
			end
		end
		return spells == nil
	end
	local mine, theirs = {}, 0
	for npcID, entry in pairs(ns.Trainers) do
		if Teaches(entry, ranks[3].spell) then
			for _, place in ipairs(entry[3]) do
				local link = ns.PlaceLink(place[1], place[2], place[3],
					ns.TrainerName(npcID, entry) .. ", " .. L.place:format(ns.ZoneDisplayName(place[1]), place[2] * 100 + 0.5, place[3] * 100 + 0.5))
				if entry[2] == "A" or entry[2] == "AH" then
					mine[link] = true
				else
					theirs = theirs + 1
				end
			end
		end
	end
	local count = 0
	for _ in pairs(mine) do
		count = count + 1
	end
	CHECK(count > 0, "the character's side has trainers")
	EQUAL(#lines, 2 + count + 1, "a line a trainer of the character's side, then the count of the others")
	local listed = 0
	for index = 3, #lines - 1 do
		local link = lines[index]:match("^%d+%. (.+)$")
		CHECK(link ~= nil and mine[link] == true, "line " .. index .. ": a trainer of the character's side, in the client's own names")
		CHECK(#lines[index] < 255, "line " .. index .. " fits in a line of chat")
		listed = listed + 1
	end
	EQUAL(listed, count, "each of them once")
	local spanish = SpanishTrainer("A")
	CHECK(spanish ~= nil and table.concat(lines, "\n"):find(spanish, 1, true), "one is named in Spanish")
	EQUAL(lines[#lines], L.find.trainerHidden:format(theirs), "and how many of the other side are left out")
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
	EQUAL(WOW_STUB.chat[from + 1], SAY_PREFIX .. L.find.trainerNoZone:format(empty), "a zone no trainer stands in, by the Spanish word")

	-- The moment a rank can be learned is said, in Spanish.
	W.player.faction, ns.toldTraining = "Horde", nil
	W.player.skill = 151
	from = #WOW_STUB.chat
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
	EQUAL(WOW_STUB.chat[from + 1], SAY_PREFIX .. L.chat.canTrain:format(ns.RankName(ranks[3].spell)), "and the line that a rank can be learned")
	EQUAL(#WOW_STUB.chat - from, 1, "and nothing else")

	-- The line on entering a zone: from a map that has no patches, so that it is entered afresh.
	local zone = ns.zoneIDs[1]
	WOW_STUB.Zone(1499, 0.5, 0.5)
	from = #WOW_STUB.chat
	WOW_STUB.Zone(zone, 0.5, 0.5)
	EQUAL(WOW_STUB.chat[from + 1], SAY_PREFIX .. ns.ZoneLine(zone), "one line for the zone entered")
	CHECK(ns.ZoneLine(zone):find("nodo", 1, true), "and it speaks of nodos")
	CHECK(#ns.ZoneLine(zone) < 255, "and it fits in a line of chat")
	EQUAL(#ns.db.errors, 0, "with nothing going wrong")

	W.player.skill, W.spells, W.player.faction = skill, spells, faction
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
end)
