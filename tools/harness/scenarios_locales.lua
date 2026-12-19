-- One session to a language: the add-on loaded as a client in that language has it. Nothing here
-- names a word of the language. It checks that all the character is shown comes from that
-- language's own table, and that the commands, the settings page and the lookups work in it.
local W, ns = WOW_STUB.world, NS

local L, C = ns.L, ns.C
local SAID = C.accent .. L.title .. ":|r " -- what the add-on prints begins with this
local LOCALE = WOW_STUB.locale
local english = ns.Locales.enUS

-- The letters of a line, not its bytes: some languages write a letter with three of them.
local function letters(text)
	return #(text:gsub("[\128-\191]", ""))
end

-- How wide a line is beside a line of Latin letters: a letter of Chinese, Korean or the like
-- counts for two.
local function width(text)
	return letters(text) + select(2, text:gsub("[\224-\255]", ""))
end

local function linesFrom(before)
	local lines = {}
	for index = before + 1, #WOW_STUB.chat do
		lines[#lines + 1] = WOW_STUB.chat[index]
	end
	return lines
end

-- The client's own name for one creature, given before the add-on has asked for any: it should
-- come before every table, and be asked for once.
local CLIENT_NAME = "Client " .. LOCALE
local lowest
for id in pairs(ns.creatures) do
	if not lowest or id < lowest then
		lowest = id
	end
end
local named = lowest
WOW_STUB.creatureNames[named] = CLIENT_NAME

local function login()
	-- How many zones the data has areas in: a change to the data is not a failure of a scenario.
	local named = 0
	for id, names in pairs(ns.ZoneNames) do
		W.names[id] = names[LOCALE] or names.enUS
		if ns.zones[id] then
			named = named + 1
		end
		WOW_STUB.AddZone(id)
	end
	W.zonesWithData = named
	WOW_STUB.loggedIn = true
	return WOW_STUB.Fire("PLAYER_LOGIN")
end

TEST("the add-on speaks the client's language", function()
	EQUAL(ns.Locale, LOCALE, "the client's language is read")
	CHECK(L ~= english, "and the strings are that language's own table")
	CHECK(L.loaded ~= english.loaded, "its line on loading is not the English one")
	CHECK(L.options ~= nil and L.options.icons ~= nil and L.options.icons ~= english.options.icons, "and its settings page is named in it")
	CHECK(L.find ~= nil and L.options.hints ~= nil and L.button ~= nil, "with every part of it")
end)

TEST("login says so in the language, and nothing goes wrong", function()
	W.player.skill = 300
	WOW_STUB.Fire("ADDON_LOADED", WOW_STUB.addon)
	login()
	EQUAL(#ns.db.errors, 0, "no error in starting in this language")
	EQUAL(#ns.unresolvedZones, 0, "every zone is placed by its name in this language")
	local spots, zones = 0, 0
	for _, zone in pairs(ns.zones) do
		zones = zones + 1
		spots = spots + #zone.spots
	end
	EQUAL(WOW_STUB.chat[1], SAID .. L.loaded:format(ns.version, spots, zones), "the line on loading")
	EQUAL(#ns.zoneIDs, W.zonesWithData, "every zone of the data is on the map")
	EQUAL(spots, 1763, "areas")
end)

TEST("the help is whole and short in the language", function()
	EQUAL(#L.help, #english.help, "as many lines as in English")
	local before = #WOW_STUB.chat
	WOW_STUB.Slash("help")
	EQUAL(#WOW_STUB.chat - before, #L.help, "and all of them are printed")
	for index, line in ipairs(L.help) do
		EQUAL(WOW_STUB.chat[before + index], line, "line " .. index .. " as it is written")
		CHECK(#line < 255, "line " .. index .. " fits in a line of chat")
		CHECK(not line:find("\n", 1, true), "line " .. index .. " is one line")
	end
end)

TEST("the settings page stands in the game's options, named in the language", function()
	local S = WOW_STUB.options
	EQUAL(S.addonCategory.name, L.title, "the page is under the add-on's name")
	EQUAL(#S.controls, 9, "nine settings")
	local labels = { L.options.icons, L.options.onlySkinnable, L.options.iconSize, L.options.opacity, L.options.minimap, L.options.zoomedOut, L.options.route, L.options.leather, L.options.announce }
	local hints = { L.options.hints.icons, L.options.hints.onlySkinnable, L.options.hints.iconSize, L.options.hints.opacity, L.options.hints.minimap, L.options.hints.zoomedOut, L.options.hints.route, L.options.hints.leather, L.options.hints.announce }
	for index, control in ipairs(S.controls) do
		EQUAL(control.label, labels[index], "control " .. index .. " carries its name")
		EQUAL(control.tooltip, hints[index], "control " .. index .. " carries its explanation")
		CHECK(type(labels[index]) == "string" and #labels[index] > 0, "control " .. index .. " is named")
		CHECK(type(hints[index]) == "string" and #hints[index] > 10, "control " .. index .. " has a sentence")
		for line in hints[index]:gmatch("[^\n]+") do
			CHECK(width(line) <= 70, "control " .. index .. ": a line of at most seventy letters wide, not " .. width(line))
		end
	end
	CHECK(S.rows[1].heading == L.options.map and S.rows[8].heading == L.options.route and S.rows[11].heading == L.options.messages,
		"the three parts carry their names")
	local route, leathers = S.controls[7].choices(), S.controls[8].choices()
	EQUAL(#route, 3, "the route offers three")
	EQUAL(route[1].text, L.options.routeOff, "off")
	EQUAL(route[2].text, L.options.routeSkill, "for the skill")
	EQUAL(route[3].text, L.options.routeLeather, "for a leather")
	EQUAL(#leathers, 6, "the leather offers six")
	EQUAL(leathers[1].text, L.options.leatherAuto, "the best available first")
	for index, tier in ipairs({ "light", "medium", "heavy", "thick", "rugged" }) do
		EQUAL(leathers[index + 1].text, ns.LeatherName(tier), "and " .. tier .. " by the name the character reads")
	end
	local asked = S.opened
	WOW_STUB.Slash("")
	EQUAL(S.opened, asked + 2, "/skinf alone opens that page")
	EQUAL(#ns.db.errors, 0, "and nothing went wrong")
end)

TEST("the commands work in the language, and say what they did in it", function()
	local function said()
		return WOW_STUB.chat[#WOW_STUB.chat]
	end
	WOW_STUB.Slash("filter all")
	EQUAL(ns.db.filter, "all", "filter all")
	EQUAL(said(), SAID .. L.chat.filterAll, "said in the language")
	WOW_STUB.Slash("filter skinnable")
	EQUAL(said(), SAID .. L.chat.filterSkinnable, "and back")
	WOW_STUB.Slash("map")
	EQUAL(ns.db.mapIcons, false, "the map switch")
	EQUAL(said(), SAID .. L.chat.mapHidden, "said")
	WOW_STUB.Slash("map")
	EQUAL(said(), SAID .. L.chat.mapShown, "and back")
	WOW_STUB.Slash("minimap")
	EQUAL(said(), SAID .. L.chat.minimapOff, "the minimap switch")
	WOW_STUB.Slash("minimap")
	EQUAL(said(), SAID .. L.chat.minimapOn, "and back")
	WOW_STUB.Slash("hide")
	EQUAL(said(), SAID .. L.chat.hidden, "hide")
	EQUAL(ns.db.mapIcons, false, "and the map's switch with it")
	WOW_STUB.Slash("show")
	EQUAL(said(), SAID .. L.chat.shown, "show")
	CHECK(ns.db.enabled and ns.db.mapIcons, "both on: an empty map under the word shown would say what is not so")
	WOW_STUB.Slash("map")
	EQUAL(ns.db.mapIcons, false, "the map alone off")
	WOW_STUB.Slash("ocultar")
	WOW_STUB.Slash("map")
	CHECK(ns.db.enabled and ns.db.mapIcons, "and with everything off, the map's word switches the add-on on too")
	CHECK(said():find(L.chat.mapShown, 1, true), "saying so in the language")
	WorldMapFrame:Show()
	WorldMapFrame:SetMapID(ns.zoneIDs[1])
	WOW_STUB.Run(ns.mapButton, "OnEnter")
	local off = false
	for _, line in ipairs(GameTooltip.lines) do
		off = off or line[1] == L.button.off
	end
	CHECK(not off, "lit, the button says not that it is off")
	WOW_STUB.Slash("hide")
	WOW_STUB.Run(ns.mapButton, "OnEnter")
	off = false
	for _, line in ipairs(GameTooltip.lines) do
		off = off or line[1] == L.button.off
	end
	CHECK(off, "and dimmed, it does, in the language")
	EQUAL(ns.mapButton:GetAlpha(), 0.5, "dimmed")
	CHECK(not (L.button.off == english.button.off and LOCALE ~= "enUS"), "in words of its own")
	WOW_STUB.Slash("show")
	local before = #WOW_STUB.chat
	WOW_STUB.Slash("status")
	local switches = nil
	for index = before + 1, #WOW_STUB.chat do
		if WOW_STUB.chat[index] == SAID .. L.status.switches:format(L.status.on, L.status.on, L.status.on) then
			switches = true
		end
	end
	CHECK(switches, "and the status lists the switches, each on or off in the language")
	WorldMapFrame:Show()
	WorldMapFrame:SetMapID(ns.zoneIDs[1])
	WOW_STUB.Slash("route skill")
	CHECK(said():find("/skinf", 1, true), "the route says in the language how it is ended")
	WOW_STUB.Slash("route off")
	EQUAL(said(), SAID .. L.chat.routeOff, "and ended")
	EQUAL(#ns.db.errors, 0, "with nothing going wrong")
end)

TEST("a leather and a beast are found by their names in the language", function()
	WorldMapFrame:Hide()
	local before = #WOW_STUB.chat
	WOW_STUB.Slash("where " .. L.leather.light)
	local lines = linesFrom(before)
	EQUAL(lines[1], SAID .. L.find.heading:format(ns.LeatherName("light")), "the leather's lookup")
	CHECK(#lines >= 3, "with its zones")
	CHECK(WorldMapFrame:IsShown(), "and a map opened")

	local names = ns.CreatureNames and ns.CreatureNames[LOCALE]
	if names then
		local first = nil
		for id, name in pairs(names) do
			if id ~= named and #ns.Key(name) >= 3 and (not first or id < first[1]) then
				first = { id, name }
			end
		end
		CHECK(first ~= nil, "a creature of this language's table to look up")
		if first then
			WorldMapFrame:Hide()
			before = #WOW_STUB.chat
			WOW_STUB.Slash("where " .. first[2])
			lines = linesFrom(before)
			CHECK(#lines >= 2, "answered with where it lives")
			CHECK(lines[1] ~= SAID .. L.find.none:format(first[2]), "and not with the line that says nothing is called so")
		end
	end
	EQUAL(#ns.db.errors, 0, "with nothing going wrong")
end)

TEST("a zone's line on entering it, and a place's tooltip, are written in the language", function()
	local zone = ns.zoneIDs[1]
	WOW_STUB.Zone(2600, 0.5, 0.5)
	local before = #WOW_STUB.chat
	WOW_STUB.Zone(zone, 0.5, 0.5)
	local line = WOW_STUB.chat[#WOW_STUB.chat]
	EQUAL(#WOW_STUB.chat - before, 1, "one line")
	EQUAL(line, SAID .. ns.ZoneLine(zone), "the zone's own line")
	CHECK(#line < 255, "and it fits in a line of chat")

	WorldMapFrame:Show()
	WorldMapFrame:SetMapID(zone)
	WOW_STUB.Tick(0.5, 5)
	local icon = WOW_STUB.MapIcons()[1]
	CHECK(icon ~= nil, "the zone has icons")
	WOW_STUB.Run(icon, "OnEnter")
	local text = {}
	for _, entry in ipairs(GameTooltip.lines) do
		text[#text + 1] = entry[1]
	end
	text = table.concat(text, "\n")
	CHECK(not text:find("nil", 1, true), "nothing in it is blank")
	CHECK(text:find(L.spotHint, 1, true) and not text:find(english.spotHint, 1, true), "and what a click does is said in the language")
	EQUAL(#ns.db.errors, 0, "with nothing going wrong")
end)

TEST("creatures are named as the client names them, else as this language's table has them", function()
	local creature = ns.creatures[named]
	EQUAL(ns.CreatureName(creature), CLIENT_NAME, "the client's own name comes before every table")
	local asked = WOW_STUB.creatureAsks
	EQUAL(ns.CreatureName(creature), CLIENT_NAME, "and stays")
	EQUAL(WOW_STUB.creatureAsks, asked, "asked once, and remembered")

	local names = ns.CreatureNames and ns.CreatureNames[LOCALE]
	local counted, tabled, byTable = 0, 0, false
	local before = WOW_STUB.creatureAsks
	for id, other in pairs(ns.creatures) do
		counted = counted + 1
		if names and names[id] then
			tabled = tabled + 1
			if id ~= named and ns.CreatureName(other) == names[id] then
				byTable = true
			end
		end
	end
	EQUAL(counted, 991, "every creature is looked at")
	if names then
		CHECK(tabled > 800, "most of them are named in this language's table: " .. tabled)
		CHECK(byTable, "and shown by that name")
	else
		EQUAL(tabled, 0, "this language has no table: the client names them, or English stands in")
	end
	-- The client, which here names one creature only, is asked again for the others whenever they
	-- are named: one look over them all asks at most once for each.
	CHECK(WOW_STUB.creatureAsks - before <= counted, "the client is asked at most once for a creature in one look over them all")
	-- The trainers are named from this language's table where it has them.
	local trainers = ns.FindTrainers("")
	CHECK(#trainers > 0, "the trainers are listed")
	local allowed = {}
	for npcID, name in pairs((ns.TrainerNames or {})[LOCALE] or {}) do
		allowed[name] = true
	end
	for _, entry in pairs(ns.Trainers) do
		allowed[entry[1]] = true
		if LOCALE:match("^es") then
			allowed[entry[2]] = true
		end
	end
	for _, trainer in ipairs(trainers) do
		CHECK(allowed[trainer.name], "a trainer is named as this language has it: " .. tostring(trainer.name))
	end
	CHECK(type(ns.RankName(8613)) == "string" and ns.RankName(8613) ~= "", "and a rank of Skinning has a name")
	EQUAL(#ns.db.errors, 0, "with nothing going wrong")
end)

TEST("every line the add-on can say in chat fits in a line of chat", function()
	-- The client cuts a line of chat at 255 bytes. A long name stands in for every argument.
	local NAME = "Devilsaur of the Northern Vale"
	local function fits(text, path)
		CHECK(type(text) == "string", path .. " is a string")
		if type(text) == "string" then
			local line = SAID .. text:gsub("%%s", NAME):gsub("%%d", "1234"):gsub("%%%%", "%%")
			CHECK(#line < 255, path .. " is under 255 bytes with names in it, not " .. #line)
		end
	end
	for _, key in ipairs({ "firstRun", "switchedOff", "zonesUnresolved", "noLibrary", "waypointSet", "waypointUnavailable",
		"discovered", "discoverNothing", "discoverKnown", "noSpot", "share", "sharePlain", "routeNone", "unknownCommand" }) do
		fits(L[key], key)
	end
	-- The two that carry the version, as the client would show them.
	fits(L.loaded:format(ns.version, 1234, 41), "loaded")
	fits(L.updated:format(ns.version), "updated")
	for _, group in ipairs({ "find", "chat", "zone", "status" }) do
		for key, text in pairs(L[group]) do
			-- The line of the switches carries only "on" and "off", not names.
			if not (group == "status" and key == "switches") then
				fits(text, group .. "." .. key)
			end
		end
	end
	fits((L.status.switches:gsub("%%s", L.status.off)), "status.switches with its words")
	-- The command stands in the line in its colour, so its two words are looked for apart.
	CHECK(L.switchedOff:find("/skinf", 1, true) and L.switchedOff:find(" show", 1, true), "the line said while the icons are off names the command, in every language")
	fits(L.status.libraries:gsub("%%s", "HereBeDragons-2.0, HereBeDragons-Pins-2.0"), "status.libraries with its names")
end)
