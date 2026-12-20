-- Discoveries, the tooltips of beasts in the world, the map panel and the commands.
local W, ns = WOW_STUB.world, NS

local function same(x1, y1, x2, y2)
	return math.abs(x1 - x2) < 0.00001 and math.abs(y1 - y2) < 0.00001
end

local function target(id, name, level)
	W.units.target = { guid = "Creature-0-1-0-0-" .. id, name = name, level = level, dead = true }
end

local function cast(spellID, guid)
	WOW_STUB.Fire("UNIT_SPELLCAST_START", "player", guid, spellID)
	W.units.target = nil -- the corpse is gone before the cast ends
	WOW_STUB.Fire("UNIT_SPELLCAST_SUCCEEDED", "player", guid, spellID)
end

local function spotCount(zone)
	return #ns.zones[zone].spots
end

TEST("skinning a beast the data does not place saves it where the character stands", function()
	local zone = ns.zoneIDs[1]
	WOW_STUB.Zone(zone, 0.4, 0.6)
	local before = spotCount(zone)
	target(99999, "Mottled Boar", 8)
	cast(8613, "cast-1")
	EQUAL(spotCount(zone), before + 1, "a spot was added for it")
	local spot = ns.zones[zone].spots[spotCount(zone)]
	CHECK(spot.discovered, "marked as a discovery")
	CHECK(same(spot.x, spot.y, 0.4, 0.6), "where the character stood")
	EQUAL(spot.ids[1], 99999, "holding that beast")
	CHECK(ns.db.discoveries["99999:" .. zone .. ":12:19"] ~= nil, "saved under its cell of the zone")
	EQUAL(ns.creatures[99999] ~= nil, true, "the beast itself is known now")
	EQUAL(ns.creatures[99999].required, 1, "level 8 needs skill 1")
	EQUAL(ns.CreatureName(ns.creatures[99999]), "Mottled Boar", "named as the client showed it")
	CHECK(spot.shown, "it can be skinned, so it is shown")
	CHECK(WOW_STUB.chat[#WOW_STUB.chat]:find("Mottled Boar", 1, true), "reported in chat")
	OPEN_MAP(zone)
	local found = false
	for _, icon in ipairs(WOW_STUB.MapIcons()) do
		if icon.spot == spot then
			found = true
		end
	end
	CHECK(found, "and it has an icon on the map")
end)

TEST("nothing is saved twice, for a known spot, for an interrupted cast or for another spell", function()
	local zone = ns.zoneIDs[1]
	local before = spotCount(zone)
	-- The same beast again, a step away but in the same cell of the zone.
	WOW_STUB.Zone(zone, 0.41, 0.61)
	target(99999, "Mottled Boar", 8)
	cast(8613, "cast-2")
	EQUAL(spotCount(zone), before, "the same cell holds one spot")

	-- A beast standing at one of its own known spots needs no discovery.
	local known = ns.zones[zone].spots[1]
	local creature = ns.creatures[known.ids[1]]
	WOW_STUB.Zone(zone, known.x, known.y)
	target(creature.id, creature.name, creature.high)
	cast(8613, "cast-3")
	EQUAL(spotCount(zone), before, "a beast at one of its known spots is no discovery")

	-- An interrupted cast is forgotten: the next one is credited to its own beast only.
	WOW_STUB.Zone(zone, 0.75, 0.75)
	target(88888, "Interrupted Beast", 9)
	WOW_STUB.Fire("UNIT_SPELLCAST_START", "player", "cast-4", 8613)
	WOW_STUB.Fire("UNIT_SPELLCAST_INTERRUPTED", "player", "cast-4", 8613)
	target(77777, "Skinned Beast", 9)
	cast(8613, "cast-5")
	EQUAL(spotCount(zone), before + 1, "one more spot, for the beast actually skinned")
	EQUAL(ns.creatures[88888], nil, "and none for the beast whose cast was interrupted")
	EQUAL(ns.creatures[77777] ~= nil, true, "the skinned one is known")
	EQUAL(ns.CreatureName(ns.creatures[77777]), "Skinned Beast", "by the name the client showed")

	-- Another spell is not skinning.
	WOW_STUB.Zone(zone, 0.8, 0.2)
	target(66666, "Attacked Beast", 9)
	cast(6603, "cast-6")
	EQUAL(ns.creatures[66666], nil, "an attack saves nothing")

	-- A player is not a beast at all.
	target(0, "Someplayer", 60)
	W.units.target.guid = "Player-1-1234"
	cast(8613, "cast-7")
	EQUAL(spotCount(zone), before + 1, "a player saves nothing")
end)

TEST("saved discoveries are put back on the map when the add-on loads", function()
	local saved = 0
	for _ in pairs(ns.db.discoveries) do
		saved = saved + 1
	end
	CHECK(saved >= 2, "there are saved discoveries")
	-- Leave the map as it is before the add-on has loaded anything, then load them again.
	for _, zone in pairs(ns.zones) do
		local kept = {}
		for _, spot in ipairs(zone.spots) do
			if not spot.discovered then
				kept[#kept + 1] = spot
			end
		end
		zone.spots = kept
	end
	EQUAL(ns.LoadDiscoveries(), saved, "every saved discovery is placed again")
	local placed = 0
	for _, zone in pairs(ns.zones) do
		for _, spot in ipairs(zone.spots) do
			if spot.discovered then
				placed = placed + 1
				CHECK(ns.creatures[spot.ids[1]] ~= nil, "its beast is known")
			end
		end
	end
	EQUAL(placed, saved, "as that many spots on the map")
	ns.ApplySettings()
end)

TEST("the tooltip of a beast in the world says whether it can be skinned", function()
	local easy, hard = nil, nil
	for id, creature in pairs(ns.creatures) do
		if not creature.discovered and creature.required and not easy and creature.high <= 20 then
			easy = creature
		end
		if not creature.discovered and creature.required and not hard and creature.required > 100 then
			hard = creature
		end
	end
	CHECK(easy ~= nil and hard ~= nil, "a low-level and a high-level beast are in the data")
	local function tooltipFor(creature)
		GameTooltip.lines = {}
		for _, handler in ipairs(WOW_STUB.tooltipPostCalls) do
			handler(GameTooltip, { guid = "Creature-0-1-0-0-" .. creature.id })
		end
		local text = {}
		for _, line in ipairs(GameTooltip.lines) do
			text[#text + 1] = line[1] .. (line[2] or "")
		end
		return #GameTooltip.lines, table.concat(text, "\n")
	end
	W.player.skill = 100
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
	local count, text = tooltipFor(easy)
	CHECK(count >= 5, "the block was added to the tooltip")
	CHECK(text:find(ns.L.title, 1, true), "under the add-on's name")
	CHECK(text:find(ns.L.level, 1, true), "the word for level")
	CHECK(text:find(ns.LevelText(easy), 1, true), "the level of this beast")
	CHECK(text:find(ns.L.skill, 1, true), "the word for the skill it needs")
	CHECK(text:find(tostring(easy.required), 1, true), "and the number")
	CHECK(text:find(ns.L.leather[easy.tier], 1, true), "the leather it gives")
	CHECK(text:find(ns.L.canSkin, 1, true), "and that it can be skinned now")
	local again = tooltipFor(easy)
	EQUAL(again, 0, "the same unit is not added twice before the tooltip clears")
	WOW_STUB.Run(GameTooltip, "OnTooltipCleared")
	local afterClear = tooltipFor(easy)
	EQUAL(afterClear, count, "after clearing, it is added again")
	local _, high = tooltipFor(hard)
	CHECK(high:find(ns.L.needSkill:format(hard.required - 100), 1, true), "how much more skill a high-level beast needs")
	CHECK(not high:find(ns.L.canSkin, 1, true), "and not that it can be skinned")
	local unknown = tooltipFor(easy)
	GameTooltip.lines = {}
	for _, handler in ipairs(WOW_STUB.tooltipPostCalls) do
		handler(GameTooltip, { guid = "Player-1-1234" })
	end
	EQUAL(#GameTooltip.lines, 0, "a player gets nothing added")
end)

TEST("where the client keeps a unit's identity secret, the tooltip of a beast says nothing of it, and nothing goes wrong", function()
	local creature
	for _, entry in pairs(ns.creatures) do
		if not creature and entry.required and not entry.discovered then
			creature = entry
		end
	end
	CHECK(creature ~= nil, "a beast of the data")
	target(creature.id, creature.name, creature.high)
	local errors = #ns.db.errors
	-- A dungeon, a battleground: there the client keeps the identity of a unit outside the
	-- character's group secret, and stops an add-on that reads it. 2.5.1 was stopped, and its
	-- log filled with that.
	W.restricted = true
	CHECK(C_Secrets.ShouldUnitIdentityBeSecret("target"), "the client says so beforehand")
	CHECK(not C_Secrets.ShouldUnitIdentityBeSecret("player"), "but not of the character")
	CHECK(issecretvalue(UnitGUID("target")), "what it hands back is a secret")
	local function tooltip(data)
		GameTooltip.lines = {}
		for _, handler in ipairs(WOW_STUB.tooltipPostCalls) do
			handler(GameTooltip, data)
		end
		return #GameTooltip.lines
	end
	GameTooltip.unit = "target"
	EQUAL(tooltip({ guid = UnitGUID("target") }), 0, "nothing is added to the tooltip")
	EQUAL(tooltip({}), 0, "nor when the unit is asked of the tooltip")
	EQUAL(#ns.db.errors, errors, "and no error was recorded")
	WOW_STUB.Fire("PLAYER_TARGET_CHANGED")
	EQUAL(#ns.db.errors, errors, "a change of target goes quietly")
	-- Such a beast cannot be named, so skinning it saves no discovery; nor is that an error.
	WOW_STUB.Zone(ns.zoneIDs[1], 0.4, 0.6)
	local before = spotCount(ns.zoneIDs[1])
	cast(8613, "cast-secret")
	EQUAL(spotCount(ns.zoneIDs[1]), before, "no discovery was saved")
	EQUAL(#ns.db.errors, errors, "and no error")
	-- A unit of the group keeps its identity where others lose it.
	W.units.party1 = { guid = "Creature-0-1-0-0-" .. creature.id, name = creature.name, level = 3 }
	W.group.party1 = true
	CHECK(not C_Secrets.ShouldUnitIdentityBeSecret("party1"), "the client does not keep a group member's")
	CHECK(not issecretvalue(UnitGUID("party1")), "and its identifier can be read")
	-- Back in the open world, the same tooltip speaks again.
	W.restricted = false
	target(creature.id, creature.name, creature.high)
	CHECK(tooltip({ guid = UnitGUID("target") }) >= 5, "the block is added")
	EQUAL(#ns.db.errors, errors, "with no error")
	WOW_STUB.Run(GameTooltip, "OnTooltipCleared")
	W.units.target, W.units.party1, W.group.party1, GameTooltip.unit = nil, nil, nil, nil
end)

TEST("the settings page stands in the game's options, in three parts, with only what is useful", function()
	local S = WOW_STUB.options
	EQUAL(#S.categories, 1, "one page, and no page more")
	local shape = {}
	for _, row in ipairs(S.rows) do
		shape[#shape + 1] = row.heading and "heading" or row.kind
	end
	EQUAL(table.concat(shape, " "),
		"heading checkbox checkbox slider slider checkbox checkbox heading dropdown dropdown heading checkbox",
		"Map: six controls. Route: two dropdowns. Messages: one switch")
	local page = S.addonCategory
	CHECK(page ~= nil, "it is registered with the client")
	EQUAL(page.name, ns.L.title, "under the add-on's name")
	EQUAL(S.rows[1].heading, ns.L.options.map, "the first part is named")
	EQUAL(S.rows[8].heading, ns.L.options.route, "the second")
	EQUAL(S.rows[11].heading, ns.L.options.messages, "and the third")
	-- Every setting is the client's own control, and there is no legend, no box to write in and
	-- no button of the add-on's among them.
	for _, control in ipairs(S.controls) do
		CHECK(control.kind == "checkbox" or control.kind == "slider" or control.kind == "dropdown", "a control of the client's own: " .. control.variable)
		CHECK(control.variable:find("^SkinForever%."), control.variable .. " is known to the client under the add-on's name")
		CHECK(type(control.label) == "string" and #control.label > 0, control.variable .. " is named")
		CHECK(type(control.tooltip) == "string" and #control.tooltip > 0, control.variable .. " says what it does")
	end
	EQUAL(#S.controls, 9, "nine settings")
	-- What the rings mean is said where the icons are switched, in the client's own tooltip:
	-- nowhere on the map.
	for _, tier in ipairs({ "light", "medium", "heavy", "thick", "rugged" }) do
		local word = ns.L.leather[tier]:match("^(%S+)")
		CHECK(ns.L.options.hints.icons:find(word, 1, true), "the hint of the icons speaks of the " .. word .. " leather")
	end
end)

TEST("the settings page's controls change the settings, and read back what was saved", function()
	local S = WOW_STUB.options
	local zone = ns.zoneIDs[1]
	W.player.skill = 100
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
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
	EQUAL(ns.db.filter, "skinnable", "and back to what can be skinned")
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

	-- The dropdowns set a value, and show the word of the value that is saved.
	local routeWords = { off = ns.L.options.routeOff, skill = ns.L.options.routeSkill, leather = ns.L.options.routeLeather }
	for _, mode in ipairs({ "skill", "leather", "off" }) do
		SET_OPTION("routeMode", mode)
		EQUAL(ns.db.routeMode, mode, "the route dropdown sets the mode")
		EQUAL(OPTION_CONTROL("routeMode"):Text(), routeWords[mode], "and shows it")
	end
	local leather = OPTION_CONTROL("routeLeather")
	local choices = leather.choices()
	EQUAL(#choices, 6, "the leather dropdown offers six")
	local shown = {}
	for _, choice in ipairs(choices) do
		shown[choice.value] = choice.text
	end
	EQUAL(shown.auto, ns.L.options.leatherAuto, "the best available")
	EQUAL(shown.rugged, ns.L.leather.rugged, "and each leather, by its name")
	for _, tier in ipairs({ "light", "medium", "heavy", "thick", "rugged" }) do
		SET_OPTION("routeLeather", tier)
		EQUAL(ns.db.routeLeather, tier, "the leather dropdown sets " .. tier)
		EQUAL(leather:Text(), ns.L.leather[tier], "and shows it")
	end
	SET_OPTION("routeLeather", "auto")
	EQUAL(leather:Text(), ns.L.options.leatherAuto, "and back to the best available")

	-- The sliders: their range, and the value shown beside them as a percentage.
	local size = OPTION_CONTROL("iconScale")
	EQUAL(size.min, 0.65, "the least the size slider offers")
	EQUAL(size.max, 2.3, "and the most")
	EQUAL(size.step, 0.05, "in steps of five percent")
	SET_OPTION("iconScale", 1.25)
	EQUAL(ns.db.iconScale, 1.25, "the size slider")
	EQUAL(size.formatter(1.25), "125%", "shown as a percentage")
	SET_OPTION("iconScale", 2)
	EQUAL(ns.db.iconScale, 2, "twice the size can be chosen")
	EQUAL(size.formatter(2), "200%", "shown as a percentage")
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
	WOW_STUB.Slash("leather heavy")
	local saved = {
		mapIcons = true, filter = true, iconScale = 1, iconAlpha = 1, minimap = true, zoomedOut = true,
		routeMode = ns.db.routeMode, routeLeather = "heavy", announce = true,
	}
	for key, value in pairs(saved) do
		local entry = S.settings[ns.OPTION[key]]
		CHECK(entry ~= nil, key .. " is declared to the client")
		EQUAL(entry.read(), value, key .. " is read as it was saved")
	end
	EQUAL(S.settings[ns.OPTION.routeLeather].default, ns.defaults.routeLeather, "and the client is told the default, to put back")
	EQUAL(S.settings[ns.OPTION.filter].default, true, "the filter's, as a switch: only what can be skinned")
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
	EQUAL(ns.UpdatePanel, nil, "and nothing is left to bring a panel up to date")
end)

TEST("commands work in English and in Spanish", function()
	local before = #WOW_STUB.chat
	WOW_STUB.Slash("help")
	EQUAL(#WOW_STUB.chat - before, #ns.L.help, "help prints the list")
	for index, line in ipairs(ns.L.help) do
		EQUAL(WOW_STUB.chat[before + index], line, "help line " .. index)
	end
	before = #WOW_STUB.chat
	WOW_STUB.Slash("ayuda")
	EQUAL(#WOW_STUB.chat - before, #ns.L.help, "so does the Spanish word for help")
	WOW_STUB.Slash("bogus")
	CHECK(WOW_STUB.chat[#WOW_STUB.chat]:find(ns.L.unknownCommand:match("^%S+"), 1, true), "an unknown command is answered")

	WOW_STUB.Slash("filter all")
	EQUAL(ns.db.filter, "all", "filter all")
	WOW_STUB.Slash("filtro disponibles")
	EQUAL(ns.db.filter, "skinnable", "in Spanish")
	WOW_STUB.Slash("filtro todos")
	EQUAL(ns.db.filter, "all", "in Spanish, everything")
	WOW_STUB.Slash("filter")
	EQUAL(ns.db.filter, "skinnable", "without an argument the filter switches over")
	WOW_STUB.Slash("route skill")
	EQUAL(ns.db.routeMode, "skill", "route skill")
	WOW_STUB.Slash("ruta cuero")
	EQUAL(ns.db.routeMode, "leather", "in Spanish")
	WOW_STUB.Slash("route off")
	EQUAL(ns.db.routeMode, "off", "route off")
	WOW_STUB.Slash("ruta nivel")
	EQUAL(ns.db.routeMode, "skill", "in Spanish, for the skill")
	WOW_STUB.Slash("route")
	EQUAL(ns.db.routeMode, "leather", "without an argument the route switches over")
	WOW_STUB.Slash("route off")
	EQUAL(OPTION_CONTROL("routeMode"):Text(), ns.L.options.routeOff, "the settings page's dropdown shows what a command set")
	WOW_STUB.Slash("leather heavy")
	EQUAL(ns.db.routeLeather, "heavy", "leather heavy")
	WOW_STUB.Slash("cuero ligero")
	EQUAL(ns.db.routeLeather, "light", "in Spanish, light")
	WOW_STUB.Slash("leather auto")
	EQUAL(ns.db.routeLeather, "auto", "back to automatic")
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
	local total = 0
	for _, zone in pairs(ns.zones) do
		total = total + #zone.spots
	end
	local discoveries = 0
	for _ in pairs(ns.db.discoveries) do
		discoveries = discoveries + 1
	end
	CHECK(text:find(WOW_STUB.version, 1, true), "the version")
	CHECK(text:find(ns.L.status.skill:format(ns.skill), 1, true), "the skill")
	CHECK(text:find(tostring(total), 1, true), "the number of spots")
	CHECK(text:find(tostring(discoveries), 1, true), "the number of discoveries")
	CHECK(text:find("HereBeDragons-Pins-2.0 r17", 1, true), "the pin library and its version")
	CHECK(text:find("HereBeDragons-2.0 r35", 1, true), "the map library and its version")
	CHECK(text:find("LibStub r", 1, true), "the library registry and its version")
	CHECK(not text:find(ns.L.statusMissing, 1, true), "nothing is reported missing")
	CHECK(not text:find("nil", 1, true), "nothing is blank")
	CHECK(text:find(ns.L.status.switches:format(ns.L.status.on, ns.L.status.on, ns.L.status.on), 1, true), "each switch, said to be on")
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
	CHECK(text:find(ns.L.status.switches:format(ns.L.status.off, ns.L.status.off, ns.L.status.on), 1, true), "the map and the minimap off, the dots on")
	ns.db.enabled, ns.db.mapIcons, ns.db.minimap = true, true, true
	ns.ApplySettings()
end)

TEST("with everything switched off, one click or one word brings the icons back, and the add-on says they are off", function()
	local L, C = ns.L, ns.C
	local said = C.accent .. L.title .. ":|r "
	OPEN_MAP(ns.zoneIDs[1])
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
	EQUAL(WOW_STUB.chat[before + 1], said .. L.chat.mapShown, "one right click says the icons are on")
	CHECK(ns.db.enabled and ns.db.mapIcons, "and the add-on is switched on with them")
	EQUAL(#WOW_STUB.MapIcons(), shown, "the icons are back")
	EQUAL(MAP_BUTTON():GetAlpha(), 1, "the button is lit again")
	WOW_STUB.Run(MAP_BUTTON(), "OnEnter")
	off = false
	for _, line in ipairs(GameTooltip.lines) do
		off = off or line[1] == L.button.off
	end
	CHECK(not off, "and says no longer that it is off")

	-- /skinf show says the same, and does the same.
	ns.db.enabled, ns.db.mapIcons = false, false
	ns.ApplySettings()
	EQUAL(MAP_BUTTON():GetAlpha(), 0.5, "dimmed as soon as the settings say so, without a click")
	before = #WOW_STUB.chat
	WOW_STUB.Slash("show")
	EQUAL(WOW_STUB.chat[before + 1], said .. L.chat.shown, "show answers")
	CHECK(ns.db.enabled and ns.db.mapIcons, "and both are on: before, the map alone stayed off")
	EQUAL(#WOW_STUB.MapIcons(), shown, "with the icons on the map")
	ns.db.enabled, ns.db.mapIcons = false, true
	ns.ApplySettings()
	WOW_STUB.Slash("mostrar")
	CHECK(ns.db.enabled and ns.db.mapIcons, "the add-on on, in Spanish, with the map's switch kept")
	EQUAL(#WOW_STUB.MapIcons(), shown, "and the icons on the map")

	-- /skinf map and /skinf hide take the map off alone, or everything.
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

TEST("the waypoint command aims at the nearest spot the map is showing", function()
	local zone = ns.zoneIDs[1]
	W.player.skill = 100
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
	local x, y = 0.43, 0.57
	local nearest, best = nil, math.huge
	for _, spot in ipairs(ns.zones[zone].spots) do
		if spot.shown then
			local distance = (spot.x - x) ^ 2 + (spot.y - y) ^ 2
			if distance < best then
				nearest, best = spot, distance
			end
		end
	end
	WOW_STUB.Zone(zone, x, y)
	W.waypoint = nil
	WOW_STUB.Slash("waypoint")
	CHECK(W.waypoint ~= nil, "a waypoint was set")
	CHECK(W.waypoint and W.waypoint.mapID == zone, "in this zone")
	CHECK(W.waypoint and same(W.waypoint.x, W.waypoint.y, nearest.x, nearest.y), "on the spot nearest to the character")
	W.waypoint = nil
	WOW_STUB.Slash("marcador")
	CHECK(W.waypoint ~= nil, "by its Spanish name too")

	-- Nothing shown in the zone: the command says so and sets nothing.
	W.player.skill = 1
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
	local locked = nil
	for _, mapID in ipairs(ns.zoneIDs) do
		local shown = SHOWN_IN(mapID)
		if shown == 0 then
			locked = mapID
		end
	end
	CHECK(locked ~= nil, "some zone has nothing for a beginner")
	WOW_STUB.Zone(locked, 0.5, 0.5)
	W.waypoint = nil
	local before = #WOW_STUB.chat
	WOW_STUB.Slash("waypoint")
	EQUAL(W.waypoint, nil, "no waypoint")
	EQUAL(#WOW_STUB.chat - before, 1, "one line says why")
	W.player.skill = 100
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
end)
