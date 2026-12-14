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

TEST("the settings' controls change the settings", function()
	local panel = PANEL()
	OPEN_MAP(ns.zoneIDs[1])
	CHECK(panel.toggle:IsVisible(), "the add-on's button is on the map")
	CHECK(not panel:IsShown(), "and nothing else: the settings wait for the button")
	WOW_STUB.Run(panel.toggle, "OnClick")
	CHECK(panel:IsVisible(), "which opens them")
	EQUAL(panel.icons:GetChecked(), true, "the icons box is ticked")
	EQUAL(panel.onlySkinnable:GetChecked(), true, "the filter box is ticked")
	EQUAL(panel.minimap:GetChecked(), true, "the minimap box is ticked")
	panel.icons:SetChecked(false)
	WOW_STUB.Run(panel.icons, "OnClick")
	CHECK(not ns.db.enabled and not ns.db.mapIcons, "unticking the box turns the icons off")
	EQUAL(#WOW_STUB.MapIcons(), 0, "they are gone from the map")
	panel.icons:SetChecked(true)
	WOW_STUB.Run(panel.icons, "OnClick")
	CHECK(#WOW_STUB.MapIcons() > 0, "and back")
	panel.onlySkinnable:SetChecked(false)
	WOW_STUB.Run(panel.onlySkinnable, "OnClick")
	EQUAL(ns.db.filter, "all", "the filter box shows everything")
	panel.onlySkinnable:SetChecked(true)
	WOW_STUB.Run(panel.onlySkinnable, "OnClick")
	EQUAL(ns.db.filter, "skinnable", "and back to what can be skinned")
	panel.minimap:SetChecked(false)
	WOW_STUB.Run(panel.minimap, "OnClick")
	EQUAL(ns.db.minimap, false, "the minimap box switches the icons off")
	panel.minimap:SetChecked(true)
	WOW_STUB.Run(panel.minimap, "OnClick")
	EQUAL(ns.db.minimap, true, "and on")

	ns.db.routeMode = "off"
	for _, expected in ipairs({ "skill", "leather", "off" }) do
		WOW_STUB.Run(panel.routeButton, "OnClick")
		EQUAL(ns.db.routeMode, expected, "the route button steps through its modes")
		EQUAL(panel.routeButton:GetText(), ({ off = ns.L.panel.routeOff, skill = ns.L.panel.routeSkill, leather = ns.L.panel.routeLeather })[expected], "and is labelled")
	end
	CHECK(panel.leatherButton:IsEnabled(), "the leather can be chosen at any time: Where? looks it up")
	WOW_STUB.Run(panel.routeButton, "OnClick")
	WOW_STUB.Run(panel.routeButton, "OnClick")
	CHECK(ns.db.routeMode == "leather" and panel.leatherButton:IsEnabled(), "and with a leather route it is the leather that route follows")
	WOW_STUB.Run(panel.leatherButton, "OnClick")
	local nextLeather = ns.db.routeLeather
	CHECK(nextLeather ~= "rugged", "the leather button changes the leather")
	EQUAL(panel.leatherButton:GetText(), nextLeather == "auto" and ns.L.panel.leatherAuto or ns.L.leather[nextLeather], "and is labelled")
	WOW_STUB.Slash("route off")

	panel.sizeSlider:SetValue(1.25)
	EQUAL(ns.db.iconScale, 1.25, "the size slider")
	EQUAL(panel.sizeValue:GetText(), "125%", "shown as a percentage")
	panel.sizeSlider:SetValue(2)
	EQUAL(ns.db.iconScale, 2, "twice the size can be chosen")
	EQUAL(panel.sizeValue:GetText(), "200%", "shown as a percentage")
	EQUAL(panel.sizeSlider.min, 0.65, "the least the slider offers")
	EQUAL(panel.sizeSlider.max, 2.3, "and the most")
	panel.sizeSlider:SetValue(1)
	EQUAL(ns.db.iconScale, 1, "and back")
	-- Seen in the client: anchored at both top corners, a value is stretched across the panel
	-- and its text lands in the title row. It takes one anchor, at the right end of its row.
	EQUAL(panel.sizeValue:GetNumPoints(), 1, "the size value has one anchor")
	EQUAL(select(1, panel.sizeValue:GetPoint(1)), "TOPRIGHT", "on the right")
	EQUAL(select(5, panel.sizeValue:GetPoint(1)), -125, "in the row of the size slider, beside it")
	EQUAL(panel.opacityValue:GetNumPoints(), 1, "so has the opacity value")
	EQUAL(select(5, panel.opacityValue:GetPoint(1)), -153, "in the row of the opacity slider, beside it")
	panel.opacitySlider:SetValue(0.45)
	EQUAL(ns.db.iconAlpha, 0.45, "the opacity slider")
	EQUAL(panel.opacityValue:GetText(), "45%", "shown as a percentage")
	ns.db.iconScale, ns.db.iconAlpha = 1, 1
	ns.ApplySettings()

	EQUAL(panel:GetNumPoints(), 1, "the settings are tied to the button, and not dragged about")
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
	EQUAL(PANEL().routeButton:GetText(), ns.L.panel.routeOff, "the panel follows a command")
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
	CHECK(text:find("2.8.0", 1, true), "the version")
	CHECK(text:find(ns.L.status.skill:format(ns.skill), 1, true), "the skill")
	CHECK(text:find(tostring(total), 1, true), "the number of spots")
	CHECK(text:find(tostring(discoveries), 1, true), "the number of discoveries")
	CHECK(text:find("HereBeDragons-Pins-2.0 r17", 1, true), "the pin library and its version")
	CHECK(text:find("HereBeDragons-2.0 r35", 1, true), "the map library and its version")
	CHECK(text:find("LibStub r", 1, true), "the library registry and its version")
	CHECK(not text:find(ns.L.statusMissing, 1, true), "nothing is reported missing")
	CHECK(not text:find("nil", 1, true), "nothing is blank")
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
