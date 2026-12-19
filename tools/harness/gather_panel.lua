-- The settings page, the button on the map, the commands in English and in Spanish, what is said
-- on entering a zone, sharing a place, and the details window of a patch with many kinds.
local W, ns = WOW_STUB.world, NS
local ADDON = WOW_STUB.addon
local L = ns.L

local function same(x1, y1, x2, y2)
	return math.abs(x1 - x2) < 0.00001 and math.abs(y1 - y2) < 0.00001
end

-- The kinds of a zone's patches as its line on entering names them: of the patches the character
-- can gather, and where there are none, of every patch; the best first.
local function Kinds(mapID, onlyWithin)
	local seen, list = {}, {}
	for _, spot in ipairs(ns.zones[mapID].spots) do
		for _, row in ipairs(spot.rows) do
			local gatherable = row.status == "ok" or row.status == "unknown"
			if not seen[row.node.id] and (not onlyWithin or gatherable) then
				seen[row.node.id] = true
				list[#list + 1] = row.node
			end
		end
	end
	local count = 0
	for _ in pairs(seen) do
		count = count + 1
	end
	if count == 0 and onlyWithin then
		return Kinds(mapID, false)
	end
	table.sort(list, function(a, b)
		if a.required ~= b.required then
			return a.required > b.required
		end
		return ns.NodeName(a) < ns.NodeName(b)
	end)
	local names = {}
	for index, node in ipairs(list) do
		names[index] = ns.NodeName(node)
	end
	return names
end

-- What the line on entering `mapID` says after the count, as "Kinds" above names them.
local function kindsOf(mapID)
	local names = Kinds(mapID, true)
	if #names == 0 then
		return ""
	end
	return ": " .. table.concat(names, ", ", 1, math.min(#names, 4)) .. (#names > 4 and ", …" or "")
end

-- The icon frames of a spot: the one on the map and the one on the minimap.
local function iconsOf(spot)
	local map, minimap = nil, nil
	for _, icon in ipairs(WOW_STUB.MapIcons()) do
		if icon.spot == spot then
			map = icon
		end
	end
	for _, frame in ipairs(WOW_STUB.frames) do
		if frame.ring and frame.icon and frame:GetParent() == Minimap and frame.spot == spot then
			minimap = frame
		end
	end
	return map, minimap
end

TEST("the settings page stands in the game's options, in three parts, with only what is useful", function()
	local S = WOW_STUB.options
	EQUAL(#S.categories, 1, "one page, and no page more")
	local shape = {}
	for _, row in ipairs(S.rows) do
		shape[#shape + 1] = row.heading and "heading" or row.kind
	end
	EQUAL(table.concat(shape, " "), "heading checkbox checkbox slider slider checkbox checkbox heading dropdown dropdown heading checkbox checkbox",
		"Map: six controls. Route: two dropdowns. Messages: two switches")
	local page = S.addonCategory
	CHECK(page ~= nil, "it is registered with the client")
	EQUAL(page.name, L.title, "under the add-on's name")
	EQUAL(S.rows[1].heading, L.options.map, "the first part is named")
	EQUAL(S.rows[8].heading, L.options.route, "the second")
	EQUAL(S.rows[11].heading, L.options.messages, "and the third")
	-- Every setting is the client's own control, and there is no legend, no box to write in and
	-- no button of the add-on's among them.
	for _, control in ipairs(S.controls) do
		CHECK(control.kind == "checkbox" or control.kind == "slider" or control.kind == "dropdown", "a control of the client's own: " .. control.variable)
		CHECK(control.variable:find("^" .. ADDON .. "%."), control.variable .. " is known to the client under the add-on's name")
		CHECK(type(control.label) == "string" and #control.label > 0, control.variable .. " is named")
		CHECK(type(control.tooltip) == "string" and #control.tooltip > 0, control.variable .. " says what it does")
	end
	EQUAL(#S.controls, 10, "ten settings")
	-- What the ring's colours mean is said where the icons are switched, in the client's own
	-- tooltip: nowhere on the map.
	for _, band in ipairs(ns.BANDS) do
		CHECK(L.options.hints.icons:find(ns.BandCeiling(band) == 75 and "pale" or band == "journeyman" and "green" or band == "expert" and "blue" or "orange", 1, true),
			"the hint of the icons speaks of the colour of the " .. band .. " band")
	end
	CHECK(L.options.hints.icons:find("Grey", 1, true), "and of grey, for what is above the skill")
end)

TEST("the settings page's controls change the settings, and read back what was saved", function()
	local S = WOW_STUB.options
	local zone = ns.zoneIDs[1]
	SKILL(100)
	OPEN_MAP(zone)
	CHECK(#WOW_STUB.MapIcons() > 0, "icons on the map")
	SET_OPTION("mapIcons", false)
	CHECK(not ns.db.enabled and not ns.db.mapIcons, "unticking the box turns the icons off")
	EQUAL(#WOW_STUB.MapIcons(), 0, "they are gone from the map")
	SET_OPTION("mapIcons", true)
	CHECK(#WOW_STUB.MapIcons() > 0, "and back")
	-- The commands keep the two switches apart; the page reads them together, and sets both.
	WOW_STUB.Slash("map")
	EQUAL(S.settings[ns.OPTION.mapIcons].read(), false, "the map's switch alone, off, reads as off")
	SET_OPTION("mapIcons", true)
	CHECK(ns.db.enabled and ns.db.mapIcons, "and ticking the box sets both")
	SET_OPTION("filter", false)
	EQUAL(ns.db.filter, "all", "the filter box shows everything")
	SET_OPTION("filter", true)
	EQUAL(ns.db.filter, "within", "and back to what can be gathered")
	SET_OPTION("minimap", false)
	EQUAL(ns.db.minimap, false, "the minimap box switches the icons off")
	SET_OPTION("minimap", true)
	EQUAL(ns.db.minimap, true, "and on")
	SET_OPTION("zoomedOut", false)
	EQUAL(ns.db.zoomedOut, false, "the box for the zoomed-out maps")
	SET_OPTION("zoomedOut", true)
	EQUAL(ns.db.zoomedOut, true, "and back")
	SET_OPTION("announce", false)
	EQUAL(ns.db.announce, false, "the switch for the line on entering a zone")
	SET_OPTION("announce", true)
	EQUAL(ns.db.announce, true, "and back")
	SET_OPTION("learn", false)
	EQUAL(ns.db.learn, false, "the switch for what the mouse finds")
	SET_OPTION("learn", true)
	EQUAL(ns.db.learn, true, "and back")

	-- The dropdowns set a value, and show the word of the value that is saved.
	local routeWords = { off = L.options.routeOff, skill = L.options.routeSkill, kind = L.profession.routeKind }
	for _, mode in ipairs({ "skill", "kind", "off" }) do
		SET_OPTION("routeMode", mode)
		EQUAL(ns.db.routeMode, mode, "the route dropdown sets the mode")
		EQUAL(OPTION_CONTROL("routeMode"):Text(), routeWords[mode], "and shows it")
	end
	local kinds = OPTION_CONTROL("routeKind")
	local choices = kinds.choices()
	EQUAL(#choices, #EVERY_KIND() + 1, "the kind dropdown offers every kind, and the best available")
	local shown = {}
	for _, choice in ipairs(choices) do
		shown[choice.value] = choice.text
	end
	EQUAL(shown.auto, L.options.kindAuto, "the best available")
	for _, node in ipairs(EVERY_KIND()) do
		EQUAL(shown[tostring(node.id)], ns.NodeName(node) .. "  (" .. node.required .. ")", "and each kind, by its name and the skill it takes")
	end
	-- The ones that take the most skill come first, after the automatic choice.
	EQUAL(choices[1].value, "auto", "the automatic choice first")
	local previous = math.huge
	for index = 2, #choices do
		local required = ns.nodes[tonumber(choices[index].value)].required
		CHECK(required <= previous, "the kinds that take the most skill come first")
		previous = required
	end
	for index = #NODES(), 1, -1 do
		local node = NODES()[index]
		SET_OPTION("routeKind", tostring(node.id))
		EQUAL(ns.db.routeKind, node.id, "the kind dropdown sets " .. node.name)
		EQUAL(kinds:Text(), ns.NodeName(node) .. "  (" .. node.required .. ")", "and shows it")
	end
	SET_OPTION("routeKind", "auto")
	EQUAL(kinds:Text(), L.options.kindAuto, "and back to the best available")
	SET_OPTION("routeMode", "off")

	-- The sliders: their range, and the value shown beside them as a percentage.
	local size = OPTION_CONTROL("iconScale")
	EQUAL(size.min, 0.65, "the least the size slider offers")
	EQUAL(size.max, 2.3, "and the most")
	EQUAL(size.step, 0.05, "in steps of five percent")
	SET_OPTION("iconScale", 1.25)
	EQUAL(ns.db.iconScale, 1.25, "the size slider")
	EQUAL(size.formatter(1.25), "125%", "shown as a percentage")
	SET_OPTION("iconScale", 2)
	EQUAL(size.formatter(2), "200%", "twice the size, shown as a percentage")
	SET_OPTION("iconScale", 1)
	local opacity = OPTION_CONTROL("iconAlpha")
	EQUAL(opacity.min, 0.3, "the least the opacity slider offers")
	EQUAL(opacity.max, 1, "and the most")
	SET_OPTION("iconAlpha", 0.45)
	EQUAL(ns.db.iconAlpha, 0.45, "the opacity slider")
	EQUAL(opacity.formatter(0.45), "45%", "shown as a percentage")
	ns.db.iconScale, ns.db.iconAlpha = 1, 1
	ns.ApplySettings()

	-- Every setting is read as it was saved, whatever saved it, and its default is the add-on's.
	local saved = {
		mapIcons = true, filter = true, iconScale = 1, iconAlpha = 1, minimap = true, zoomedOut = true,
		routeMode = "off", routeKind = "auto", announce = true, learn = true,
	}
	for key, value in pairs(saved) do
		local entry = S.settings[ns.OPTION[key]]
		CHECK(entry ~= nil, key .. " is declared to the client")
		EQUAL(entry.read(), value, key .. " is read as it was saved")
	end
	EQUAL(S.settings[ns.OPTION.routeKind].default, ns.defaults.routeKind, "and the client is told the default, to put back")
	EQUAL(S.settings[ns.OPTION.filter].default, true, "the filter's, as a switch: only what can be gathered")
	EQUAL(#ns.db.errors, 0, "and nothing went wrong")
end)

TEST("nothing of the settings is drawn on the map: only the add-on's button", function()
	OPEN_MAP(ns.zoneIDs[1])
	CHECK(MAP_BUTTON():IsVisible(), "the button is on the map")
	local windows = {}
	for _, frame in ipairs(WOW_STUB.frames) do
		local node = frame.parent
		while node do
			if node == WorldMapFrame then
				if frame.backdrop then
					windows[#windows + 1] = frame
				end
				break
			end
			node = node.parent
		end
	end
	EQUAL(#windows, 0, "no window of the add-on's: no panel, no legend")
end)

TEST("commands work in English and in Spanish", function()
	local before = #WOW_STUB.chat
	WOW_STUB.Slash("help")
	EQUAL(#WOW_STUB.chat - before, #L.help, "help prints the list")
	for index, line in ipairs(L.help) do
		EQUAL(WOW_STUB.chat[before + index], line, "help line " .. index)
	end
	before = #WOW_STUB.chat
	WOW_STUB.Slash("ayuda")
	EQUAL(#WOW_STUB.chat - before, #L.help, "so does the Spanish word for help")
	WOW_STUB.Slash("bogus")
	CHECK(WOW_STUB.chat[#WOW_STUB.chat]:find(L.unknownCommand:match("^%S+"), 1, true), "an unknown command is answered")

	WOW_STUB.Slash("filter all")
	EQUAL(ns.db.filter, "all", "filter all")
	EQUAL(SAID(#WOW_STUB.chat - 1)[1], L.chat.filterAll, "saying so")
	WOW_STUB.Slash("filtro disponibles")
	EQUAL(ns.db.filter, "within", "in Spanish")
	EQUAL(SAID(#WOW_STUB.chat - 1)[1], L.chat.filterWithin, "saying so")
	WOW_STUB.Slash("filtro todos")
	EQUAL(ns.db.filter, "all", "in Spanish, everything")
	WOW_STUB.Slash("filter")
	EQUAL(ns.db.filter, "within", "without an argument the filter switches over")
	OPEN_MAP(ROUTE_ZONE(12))
	WOW_STUB.Slash("route skill")
	EQUAL(ns.db.routeMode, "skill", "route skill")
	WOW_STUB.Slash("ruta tipo")
	EQUAL(ns.db.routeMode, "kind", "in Spanish")
	WOW_STUB.Slash("route off")
	EQUAL(ns.db.routeMode, "off", "route off")
	WOW_STUB.Slash("ruta nivel")
	EQUAL(ns.db.routeMode, "skill", "in Spanish, for the skill")
	WOW_STUB.Slash("route")
	EQUAL(ns.db.routeMode, "kind", "without an argument the route switches over")
	WOW_STUB.Slash("route")
	EQUAL(ns.db.routeMode, "off", "and round again")
	EQUAL(OPTION_CONTROL("routeMode"):Text(), L.options.routeOff, "the settings page's dropdown shows what a command set")
	local node = NODES()[#NODES()]
	WOW_STUB.Slash("kind " .. ns.NodeName(node))
	EQUAL(ns.db.routeKind, node.id, "kind by its name")
	WOW_STUB.Slash("tipo auto")
	EQUAL(ns.db.routeKind, "auto", "back to the best available")
	WOW_STUB.Slash("hide")
	EQUAL(ns.db.enabled, false, "hide")
	WOW_STUB.Slash("mostrar")
	EQUAL(ns.db.enabled, true, "show, in Spanish")
	WOW_STUB.Slash("ocultar")
	EQUAL(ns.db.enabled, false, "hide, in Spanish")
	WOW_STUB.Slash("show")
	EQUAL(ns.db.enabled, true, "show")
	WOW_STUB.Slash("map")
	EQUAL(ns.db.mapIcons, false, "the map switch")
	WOW_STUB.Slash("mapa")
	EQUAL(ns.db.mapIcons, true, "back, in Spanish")
	WOW_STUB.Slash("minimap")
	EQUAL(ns.db.minimap, false, "the minimap switch")
	WOW_STUB.Slash("minimapa")
	EQUAL(ns.db.minimap, true, "back, in Spanish")
	WOW_STUB.Slash("  ROUTE   SKILL ")
	EQUAL(ns.db.routeMode, "skill", "capitals and extra spaces do not matter")
	WOW_STUB.Slash("route off")
	before = #WOW_STUB.chat
	WOW_STUB.Slash("refresh")
	WOW_STUB.Slash("actualizar")
	EQUAL(#WOW_STUB.chat - before, 2, "refresh answers once in each language")
end)

TEST("status says what loaded, with nothing left blank", function()
	local before = #WOW_STUB.chat
	WOW_STUB.Slash("status")
	local text = {}
	for index = before + 1, #WOW_STUB.chat do
		text[#text + 1] = WOW_STUB.chat[index]
	end
	text = table.concat(text, "\n")
	CHECK(#WOW_STUB.chat - before >= 5, "several lines")
	local zones, total = 0, 0
	for _, zone in pairs(ns.zones) do
		zones = zones + 1
		total = total + #zone.spots
	end
	local discoveries = 0
	for _ in pairs(ns.db.discoveries) do
		discoveries = discoveries + 1
	end
	CHECK(text:find(ns.version, 1, true), "the version")
	CHECK(text:find(L.status.skill:format(ns.SkillName(), ns.skill), 1, true), "the skill")
	CHECK(text:find(L.status.zones:format(zones, total, #(ns.unresolvedZones or {})), 1, true), "the zones, the patches and the zones not found, each in its place")
	CHECK(text:find(L.status.spots:format(
		select(1, COUNTS(ns.viewedMapID)) or 0, ns.viewedMapID and #(ns.zones[ns.viewedMapID] and ns.zones[ns.viewedMapID].spots) or 0), 1, true), "the map's patches")
	CHECK(text:find(L.status.libraries:match("^[^%%]+"), 1, true), "the libraries")
	CHECK(text:find("HereBeDragons-Pins-2.0 r17", 1, true), "the pin library and its version")
	CHECK(text:find("HereBeDragons-2.0 r35", 1, true), "the map library and its version")
	CHECK(text:find("LibStub r", 1, true), "the library registry and its version")
	CHECK(text:find(L.status.discoveries:format(discoveries), 1, true), "the number of discoveries")
	CHECK(not text:find(L.statusMissing, 1, true), "nothing is reported missing")
	CHECK(not text:find("nil", 1, true), "nothing is blank")
	CHECK(not text:find("%%", 1, true), "and no format mark is left")
	CHECK(text:find(L.status.switches:format(L.status.on, L.status.on, L.status.on), 1, true), "each switch, said to be on")
end)

TEST("the status says which switch is off", function()
	ns.db.enabled, ns.db.mapIcons, ns.db.minimap = false, false, false
	ns.ApplySettings()
	local before = #WOW_STUB.chat
	WOW_STUB.Slash("status")
	local text = {}
	for index = before + 1, #WOW_STUB.chat do
		text[#text + 1] = WOW_STUB.chat[index]
	end
	text = table.concat(text, "\n")
	CHECK(text:find(L.status.switches:format(L.status.off, L.status.off, L.status.on), 1, true), "the map and the minimap off, the dots on")
	ns.db.enabled, ns.db.mapIcons, ns.db.minimap = true, true, true
	ns.ApplySettings()
end)

TEST("with everything switched off, one click or one word brings the icons back, and the add-on says they are off", function()
	local zone = ns.zoneIDs[1]
	OPEN_MAP(zone)
	local shown = #WOW_STUB.MapIcons()
	CHECK(shown > 0, "icons on the map")
	EQUAL(MAP_BUTTON():GetAlpha(), 1, "the add-on's button is lit")

	-- As the settings page leaves it when its box is unticked, and as a saved setting may have it.
	SET_OPTION("mapIcons", false)
	CHECK(not ns.db.enabled and not ns.db.mapIcons, "the add-on and its icons, off together")
	EQUAL(#WOW_STUB.MapIcons(), 0, "nothing on the map")
	EQUAL(MAP_BUTTON():GetAlpha(), 0.5, "and the button on the map is dimmed")
	WOW_STUB.Run(MAP_BUTTON(), "OnEnter")
	local off, toggles = false, false
	for _, line in ipairs(GameTooltip.lines) do
		off = off or line[1] == L.button.off
		toggles = toggles or line[1] == L.button.rightClick
	end
	CHECK(off, "under the mouse, the button says it is switched off")
	CHECK(not toggles, "and not, as it does while lit, that a click switches the icons off")

	-- Until now this click said "on" over a map that stayed empty: the add-on itself was off.
	local before = #WOW_STUB.chat
	WOW_STUB.Run(MAP_BUTTON(), "OnClick", "RightButton")
	EQUAL(WOW_STUB.chat[before + 1], SAY_PREFIX .. L.chat.mapShown, "one right click says the icons are on")
	CHECK(ns.db.enabled and ns.db.mapIcons, "and the add-on is switched on with them")
	EQUAL(#WOW_STUB.MapIcons(), shown, "the icons are back")
	EQUAL(MAP_BUTTON():GetAlpha(), 1, "the button is lit again")

	-- The show command says the same, and does the same.
	ns.db.enabled, ns.db.mapIcons = false, false
	ns.ApplySettings()
	EQUAL(MAP_BUTTON():GetAlpha(), 0.5, "dimmed as soon as the settings say so, without a click")
	before = #WOW_STUB.chat
	WOW_STUB.Slash("show")
	EQUAL(WOW_STUB.chat[before + 1], SAY_PREFIX .. L.chat.shown, "show answers")
	CHECK(ns.db.enabled and ns.db.mapIcons, "and both are on: before, the map alone stayed off")
	EQUAL(#WOW_STUB.MapIcons(), shown, "with the icons on the map")
	ns.db.enabled, ns.db.mapIcons = false, true
	ns.ApplySettings()
	WOW_STUB.Slash("mostrar")
	CHECK(ns.db.enabled and ns.db.mapIcons, "the add-on on, in Spanish, with the map's switch kept")
	EQUAL(#WOW_STUB.MapIcons(), shown, "and the icons on the map")

	-- The map command and the hide command take the map off alone, or everything.
	WOW_STUB.Slash("map")
	CHECK(not ns.db.mapIcons and ns.db.enabled, "the map alone")
	EQUAL(MAP_BUTTON():GetAlpha(), 0.5, "and the button is dimmed")
	WOW_STUB.Slash("mapa")
	CHECK(ns.db.mapIcons and ns.db.enabled, "back, in Spanish")
	WOW_STUB.Slash("hide")
	CHECK(not ns.db.enabled and not ns.db.mapIcons, "hide takes everything")
	EQUAL(#WOW_STUB.MapIcons(), 0, "nothing on the map")
	EQUAL(#ns.db.errors, 0, "and nothing went wrong")
	ns.db.enabled, ns.db.mapIcons = true, true
	ns.ApplySettings()
	EQUAL(#WOW_STUB.MapIcons(), shown, "the icons are back for what follows")
end)

TEST("entering a zone says in chat its patches within the skill and what is found there, once, and nothing where there are none", function()
	local before = SKILL(300)
	-- From a map that has no patches, so that every zone below is entered afresh.
	WOW_STUB.Zone(2600, 0.5, 0.5)
	-- Two zones with patches: the first with many, and the next one.
	local first, second = nil, nil
	for index, mapID in ipairs(ns.zoneIDs) do
		if #ns.zones[mapID].spots > 10 then
			first = mapID
			if ns.zoneIDs[index + 1] then
				second = ns.zoneIDs[index + 1]
			end
			break
		end
	end
	CHECK(first ~= nil and second ~= nil, "two zones with patches")
	EQUAL(ns.db.announce, true, "on unless switched off")
	EQUAL(WOW_STUB.options.settings[ns.OPTION.announce].read(), true, "and the settings page's switch says so")

	local from = #WOW_STUB.chat
	WOW_STUB.Zone(first, 0.5, 0.5)
	local lines = SAID(from)
	EQUAL(#lines, 1, "one line")
	-- What it says, counted again here by hand.
	local within, total = 0, #ns.zones[first].spots
	for _, spot in ipairs(ns.zones[first].spots) do
		for _, row in ipairs(spot.rows) do
			if row.status == "ok" then
				within = within + 1
				break
			end
		end
	end
	local link = ns.ZoneLink(first, ns.ZoneDisplayName(first))
	local expected
	if within > 0 then
		expected = L.zone.entered:format(link, within, total)
	else
		expected = L.zone.enteredNone:format(link, total)
	end
	EQUAL(lines[1], expected .. kindsOf(first) .. ".", "its patches within the skill, and what is found there")
	CHECK(#lines[1] < 255, "and it fits in a line of chat")
	CHECK(lines[1]:find("|H" .. ns.profession.link .. ":zone:" .. first .. "|h", 1, true), "the zone's name is a link to its map")

	from = #WOW_STUB.chat
	WOW_STUB.Zone(2600, 0.5, 0.5)
	EQUAL(#SAID(from), 0, "nothing for a map that has no patches")
	WOW_STUB.Zone(second, 0.5, 0.5)
	EQUAL(#SAID(from), 1, "and one line again for the next zone")
	EQUAL(SAID(from)[1], ns.ZoneLine(second), "that zone's own line")
	CHECK(SAID(from)[1] ~= lines[1], "its own, not the one before")

	-- The switch on the settings page, as the command has none of its own.
	SET_OPTION("announce", false)
	EQUAL(ns.db.announce, false, "the switch is saved")
	from = #WOW_STUB.chat
	WOW_STUB.Zone(first, 0.5, 0.5)
	EQUAL(#SAID(from), 0, "nothing with the switch off")
	SET_OPTION("announce", true)
	EQUAL(ns.db.announce, true, "and back on")

	-- A beginner, in a zone where everything is above the skill: said so, with what is there.
	SKILL(1)
	local high = nil
	for _, mapID in ipairs(ns.zoneIDs) do
		if SHOWN_IN(mapID) == 0 then
			high = mapID
		end
	end
	CHECK(high ~= nil, "a zone with nothing for a beginner")
	from = #WOW_STUB.chat
	WOW_STUB.Zone(high, 0.5, 0.5)
	lines = SAID(from)
	EQUAL(lines[1], L.zone.enteredNone:format(ns.ZoneLink(high, ns.ZoneDisplayName(high)), #ns.zones[high].spots) .. kindsOf(high) .. ".",
		"the patches there are, none within the skill yet, and what is found there")
	CHECK(lines[1]:find(Kinds(high, false)[1], 1, true), "which names a kind found there")

	SKILL(nil)
	from = #WOW_STUB.chat
	WOW_STUB.Zone(second, 0.5, 0.5)
	lines = SAID(from)
	EQUAL(#lines, 1, "without the profession, still one line")
	EQUAL(lines[1], L.zone.enteredUnlearned:format(ns.ZoneLink(second, ns.ZoneDisplayName(second)), #ns.zones[second].spots) .. kindsOf(second) .. ".",
		"the patches there are, for when it is learned, and what is found there")
	SKILL(before)
end)

TEST("Shift with a right click on an icon puts the place into the chat box, as a link to it", function()
	local before = SKILL(300)
	local zone, chosen = nil, nil
	for _, mapID in ipairs(ns.zoneIDs) do
		for _, spot in ipairs(ns.zones[mapID].spots) do
			if spot.shown and #ns.SpotKinds(spot) > 0 then
				zone, chosen = mapID, spot
			end
		end
		if chosen then
			break
		end
	end
	CHECK(chosen ~= nil, "a patch the character can gather")
	WOW_STUB.Zone(zone, 0.5, 0.5)
	OPEN_MAP(zone)
	local icon, pin = iconsOf(chosen)
	CHECK(icon ~= nil and pin ~= nil, "the patch has an icon on the map and one on the minimap")
	-- What the line is: the place as a link of the client's own kind, and the kinds found there.
	local place = L.place:format(ns.ZoneDisplayName(zone), chosen.x * 100 + 0.5, chosen.y * 100 + 0.5)
	local link = ns.PlaceLink(chosen.mapID, chosen.x, chosen.y, place)
	local names = ns.SpotKinds(chosen)
	local line = L.share:format(link, table.concat(names, ", ", 1, math.min(#names, 3)))
	CHECK(line:find("|Hworldmap:" .. chosen.mapID .. ":" .. math.floor(chosen.x * 10000 + 0.5) .. ":" .. math.floor(chosen.y * 10000 + 0.5) .. "|h[" .. place .. "]", 1, true),
		"the link names the map and the point, in ten-thousandths of it")
	CHECK(line:find(names[1], 1, true), "and the first kind found there")
	CHECK(not line:find(L.title, 1, true), "and nothing of the add-on's own name: it is said to others")

	local opened, waypoint, quiet = #W.chatOpened, W.waypoint, #WOW_STUB.chat
	W.shiftDown = true
	WOW_STUB.Run(icon, "OnClick", "LeftButton")
	EQUAL(#W.chatOpened, opened, "a left click, Shift or not, opens the window")
	WOW_STUB.Run(icon, "OnClick", "RightButton")
	EQUAL(#W.chatOpened, opened + 1, "a right click with Shift puts a line into the chat box")
	EQUAL(W.chatOpened[#W.chatOpened], line, "the place as a link, and what is found there")
	EQUAL(W.waypoint, waypoint, "and puts no waypoint")
	EQUAL(#WOW_STUB.chat, quiet, "and nothing is said in chat: the line waits there for Enter")
	WOW_STUB.Run(pin, "OnClick", "RightButton")
	EQUAL(#W.chatOpened, opened + 2, "the same from the minimap's icon")
	EQUAL(W.chatOpened[#W.chatOpened], line, "the same line")

	-- Without Shift a right click sets the waypoint, as before.
	W.shiftDown = false
	WOW_STUB.Run(icon, "OnClick", "RightButton")
	EQUAL(#W.chatOpened, opened + 2, "and nothing more in the chat box")
	CHECK(W.waypoint ~= waypoint, "but the waypoint")

	-- Where the client does not let an add-on open its chat box, the line is said in chat instead.
	local open = ChatFrame_OpenChat
	ChatFrame_OpenChat = nil
	W.shiftDown = true
	local from = #WOW_STUB.chat
	WOW_STUB.Run(icon, "OnClick", "RightButton")
	ChatFrame_OpenChat = open
	EQUAL(SAID(from)[1], line, "said in chat, link and all")
	EQUAL(#W.chatOpened, opened + 2, "and nothing in the chat box")
	W.shiftDown = false

	-- The tooltip says so.
	WOW_STUB.Run(icon, "OnEnter")
	local text = {}
	for _, entry in ipairs(GameTooltip.lines) do
		text[#text + 1] = entry[1]
	end
	text = table.concat(text, "\n")
	CHECK(text:find(L.spotHint, 1, true), "the tooltip's hint is said whole")
	CHECK(L.spotHint:find("Shift", 1, true), "and names Shift")
	WOW_STUB.Run(icon, "OnLeave")
	SKILL(before)
end)

TEST("the add-on's round button stands in the map's column of them, and opens the game's options", function()
	local before = SKILL(100)
	local button = MAP_BUTTON()
	-- The map opened afresh.
	WorldMapFrame:Hide()
	OPEN_MAP(ns.zoneIDs[1])
	CHECK(button:IsVisible(), "the button is on the map")

	-- A member of the stack the other add-ons' round buttons stand in, after them.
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
	placed(button.icon, 20, 20, 7, -6, "the icon, as wide as the ring's opening")
	EQUAL(button.icon:GetTexture(), C_Spell.GetSpellTexture(ns.profession.spell), "the client's own icon for the profession")
	EQUAL(button:GetHighlightTexture(), 136477, "and the minimap buttons' shine under the mouse")
	EQUAL(button.highlightMode, "ADD", "added to what is drawn, as Questie's is")
	EQUAL(button:GetFrameLevel(), 9000, "above every pin on the map")
	EQUAL(button.clicks[1], "LeftButtonUp", "it takes a left click")

	-- Where the client names no icon for the profession, the button wears the add-on's own.
	local named = C_Spell.GetSpellTexture
	local own
	for _, answer in ipairs({ false, "", 136341 }) do
		C_Spell.GetSpellTexture = function()
			return answer or nil
		end
		own = ns.ButtonIcon()
		CHECK(own == "Interface" .. string.char(92) .. "AddOns" .. string.char(92) .. ADDON .. string.char(92) .. "assets" .. string.char(92) .. "icon.tga",
			"the add-on's own icon where the client answers " .. tostring(answer))
	end
	C_Spell.GetSpellTexture = named

	-- Everything the client is asked to draw, it is asked for by a path it can read: single
	-- separators.
	local BS = string.char(92)
	local function loads(what, path)
		CHECK(type(path) == "string" and #path > 0, what .. ": a path")
		CHECK(not path:find(BS .. BS, 1, true) and not path:find("/", 1, true), what .. ": single separators, not " .. tostring(path))
	end
	loads("the button's icon", button.icon:GetTexture())
	loads("the add-on's own icon", own)
	loads("the marker", ns.MARKER)
	loads("the ring", ns.RING)
	loads("the dot", ns.DOT)
	for _, path in ipairs({ ns.MARKER, ns.RING, ns.DOT, own }) do
		CHECK(path:find("AddOns" .. BS .. ADDON .. BS, 1, true), "each under this add-on's own folder: " .. path)
	end

	-- Hovering it says what it is and what it does, under it, as the column's other buttons do.
	WOW_STUB.Run(button, "OnEnter")
	EQUAL(GameTooltip.anchor, "ANCHOR_NONE", "placed by hand")
	local tpoint, tto, tcorner, tdx, tdy = GameTooltip:GetPoint(1)
	EQUAL(tpoint, "TOPRIGHT", "the tooltip by its top right corner")
	EQUAL(tto, button, "on the button")
	EQUAL(tcorner, "BOTTOMRIGHT", "by the button's lower right corner")
	EQUAL(tdx + tdy, 0, "right under it")
	EQUAL(GameTooltip.lines[1][1], L.title, "named after the add-on")
	local text = {}
	for _, line in ipairs(GameTooltip.lines) do
		text[#text + 1] = line[1]
	end
	text = table.concat(text, "\n")
	CHECK(text:find(L.button.yourSkill:format(ns.skill), 1, true), "the character's skill")
	local zone = ns.zoneIDs[1]
	local within = 0
	for _, spot in ipairs(ns.zones[zone].spots) do
		if spot.within > 0 then
			within = within + 1
		end
	end
	CHECK(text:find(L.button.zoneAreas:format(ns.ZoneDisplayName(zone), within, #ns.zones[zone].spots), 1, true), "and the zone's patches within it")
	CHECK(text:find(L.button.click, 1, true), "and it says what a click does")
	CHECK(text:find(L.button.rightClick, 1, true), "and a right click")
	CHECK(text:find(L.button.controlClick, 1, true), "and Control with a click")
	WOW_STUB.Run(button, "OnLeave")
	EQUAL(GameTooltip:IsShown(), false, "and gone with the mouse")

	-- Pressing it asks the client's options for the add-on's page.
	local asked = WOW_STUB.options.opened
	WOW_STUB.Run(button, "OnClick", "LeftButton")
	EQUAL(WOW_STUB.options.opened, asked + 2, "pressing the button asks for the add-on's page")
	EQUAL(WOW_STUB.options.lastOpened, WOW_STUB.options.addonCategory.ID, "and for no other")
	CHECK(button:IsVisible(), "and leaves the button where it is")
	-- A right click switches the map icons; Control with a click points the waypoint at the
	-- nearest patch of the zone the character is in.
	EQUAL(ns.db.mapIcons, true, "icons on")
	WOW_STUB.Run(button, "OnClick", "RightButton")
	EQUAL(ns.db.mapIcons, false, "a right click switches them off")
	WOW_STUB.Run(button, "OnClick", "RightButton")
	EQUAL(ns.db.mapIcons, true, "and on again")
	local spot = ns.zones[zone].spots[1]
	WOW_STUB.Zone(zone, spot.x, spot.y)
	W.waypoint = nil
	W.controlDown = true
	WOW_STUB.Run(button, "OnClick", "LeftButton")
	CHECK(W.waypoint ~= nil and W.waypoint.mapID == zone, "Control with a click sets a waypoint in the zone")
	EQUAL(WOW_STUB.options.opened, asked + 2, "and opens no options")
	W.controlDown = false
	SKILL(before)
end)

TEST("the details window of a patch with more than three kinds grows to list them all", function()
	local before = SKILL(400)
	local zone, chosen = nil, nil
	for _, mapID in ipairs(ns.zoneIDs) do
		for _, spot in ipairs(ns.zones[mapID].spots) do
			if spot.shown and #spot.rows > 3 and (not chosen or #spot.rows > #chosen.rows) then
				zone, chosen = mapID, spot
			end
		end
	end
	if not chosen then
		SKILL(before)
		return -- this data has no patch with more than three kinds
	end
	OPEN_MAP(zone)
	local icon = ICON_OF(chosen)
	WOW_STUB.Run(icon, "OnClick", "LeftButton")
	local window = _G[ADDON .. "Details"]
	CHECK(window:IsShown(), "the window opens")
	EQUAL(#window.rows, 3, "collapsed: three rows are built")
	CHECK(window.expandButton:IsShown(), "and the button offers the rest")
	EQUAL(window.expandButton:GetText(), L.showAll:format(#chosen.rows), "saying how many")
	WOW_STUB.Run(window.expandButton, "OnClick")
	EQUAL(#window.rows, #chosen.rows, "expanding builds a row for every kind")
	for index = 1, #chosen.rows do
		CHECK(window.rows[index]:IsShown(), "row " .. index .. " is built and shown")
		CHECK(window.rows[index].name:GetText():find(ns.NodeName(chosen.rows[index].node), 1, true), "row " .. index .. " names its node")
	end
	EQUAL(window.rowContainer:GetHeight(), #chosen.rows * 72, "the rows stack to their full height")
	CHECK(window.expandButton:GetText() == L.showLess, "the button now offers less")
	-- A click on a row says where that kind lives, and gives the window way to the map.
	local from = #WOW_STUB.chat
	WOW_STUB.Run(window.rows[1], "OnClick")
	CHECK(not window:IsShown(), "the window closes")
	local zones = ns.FindNodes(chosen.rows[1].node)
	CHECK(#SAID(from) >= 2 and SAID(from)[1] == L.find.oneKind:format(ns.NodeName(chosen.rows[1].node)), "and where that kind lives is said")
	WOW_STUB.Run(window.expandButton, "OnClick")
	for index = 4, #window.rows do
		CHECK(not window.rows[index]:IsShown(), "collapsing hides row " .. index)
	end
	SKILL(before)
end)
