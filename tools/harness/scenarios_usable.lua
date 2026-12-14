-- Easier to use and to understand: the help, the explanations of the settings, "Where?", where to
-- raise the skill, the names in chat as links, and what the map's button says.
local W, ns = WOW_STUB.world, NS
local L, C = ns.L, ns.C

local SAID = C.accent .. L.title .. ":|r " -- what the add-on prints begins with this

local function skill(value)
	local before = W.player.skill
	W.player.skill = value
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
	return before
end

local function said(from)
	local lines = {}
	for index = from + 1, #WOW_STUB.chat do
		lines[#lines + 1] = WOW_STUB.chat[index]
	end
	return lines
end

local function hasLine(text)
	for _, line in ipairs(GameTooltip.lines) do
		if line[1] == text then
			return true
		end
	end
	return false
end

-- A line of the help without its colour codes.
local function plain(line)
	return (line:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""))
end

TEST("the help is short, in the player's own language, and every line says what its command does", function()
	CHECK(#ns.L.help <= 14, "fourteen lines at most, where there were twenty")
	CHECK(#ns.L.help >= 10, "and every command is still in it")
	local leather = 0
	for index, line in ipairs(ns.L.help) do
		CHECK(#line < 255, "line " .. index .. " fits in a line of chat")
		local text = plain(line)
		if index > 1 then
			CHECK(text:sub(1, 7) == "/skinf ", "line " .. index .. " names the command")
			local at = text:find("- ", 1, true)
			local what = text:sub(at + 2)
			CHECK(#what > 10, "line " .. index .. " says what it does")
			if #text:sub(1, at - 1) > 55 then
				-- The leather's names are too many for the column: its line runs on past it.
				leather = leather + 1
				CHECK(text:find("leather light", 1, true), "and only the leather line does")
			else
				EQUAL(at, 56, "line " .. index .. ": what it does begins at one column")
			end
			CHECK(not text:find("mostrar", 1, true) and not text:find("buscar", 1, true), "line " .. index .. " is in the player's language")
		end
	end
	EQUAL(leather, 1, "one line is longer than the column")
	CHECK(ns.L.help[#ns.L.help]:find("Spanish", 1, true), "and the last line says the other language works too")
end)

TEST("every control of the settings explains itself to the mouse", function()
	OPEN_MAP(ns.zoneIDs[1])
	local panel = PANEL()
	local hints = L.panel.hints
	local controls = { panel.icons, panel.onlySkinnable, panel.routeButton, panel.leatherButton, panel.whereButton, panel.sizeSlider, panel.opacitySlider, panel.minimap, panel.zoomedOut }
	local expected = { hints.icons, hints.onlySkinnable, hints.route, hints.leather, hints.where, hints.iconSize, hints.opacity, hints.minimap, hints.zoomedOut }
	for index, control in ipairs(controls) do
		CHECK(type(expected[index]) == "string" and #expected[index] > 20, "control " .. index .. " has a sentence for it")
		WOW_STUB.Run(control, "OnEnter")
		CHECK(GameTooltip:IsOwned(control), "control " .. index .. ": the tooltip belongs to it")
		EQUAL(GameTooltip.anchor, "ANCHOR_RIGHT", "control " .. index .. ": and stands beside the mouse")
		EQUAL(GameTooltip.lines[1][1], expected[index], "control " .. index .. ": and says what it does")
		CHECK(GameTooltip.lines[1].wrap == true, "control " .. index .. ": and the client wraps a line too long for the screen")
		-- A sentence a line: where the client does not wrap, no line is wider than seventy letters.
		for line in expected[index]:gmatch("[^\n]+") do
			local letters = 0
			for position = 1, #line do
				if line:byte(position) < 192 then
					letters = letters + 1
				end
			end
			CHECK(letters <= 70, "control " .. index .. ": a line of at most seventy letters, not " .. letters)
		end
		WOW_STUB.Run(control, "OnLeave")
		CHECK(not GameTooltip:IsShown(), "control " .. index .. ": and goes away with the mouse")
	end
end)

TEST("a switch takes the mouse over its label too", function()
	OPEN_MAP(ns.zoneIDs[1])
	local panel = PANEL()
	WOW_STUB.Run(panel.toggle, "OnClick")
	CHECK(panel:IsShown(), "the settings are open, so their labels are measured")
	for _, box in ipairs({ panel.icons, panel.onlySkinnable, panel.minimap, panel.zoomedOut }) do
		local width = box.text:GetStringWidth()
		CHECK(width > 0, box.text:GetText() .. ": its label has a width")
		local insets = box.hitInsets
		CHECK(insets ~= nil, box.text:GetText() .. ": the box says how far in the mouse counts")
		EQUAL(insets[1] + insets[3] + insets[4], 0, box.text:GetText() .. ": on the other three sides, from its own edge")
		CHECK(insets[2] <= -(width + 3), box.text:GetText() .. ": and out as far as its label goes")
	end
	WOW_STUB.Run(panel.toggle, "OnClick")
end)

TEST("Where? beside the leather says where it comes from, and with Best available where to raise the skill", function()
	local before = skill(300)
	local route, leather = ns.db.routeMode, ns.db.routeLeather
	ns.db.routeMode = "off"
	OPEN_MAP(ns.zoneIDs[1])
	local panel = PANEL()
	EQUAL(panel.whereButton:GetText(), L.panel.where, "labelled")
	CHECK(panel.whereButton:IsEnabled(), "always there")
	local point, _, corner, dx = panel.whereButton:GetPoint(1)
	EQUAL(point, "TOPRIGHT", "by its top right corner")
	EQUAL(corner, "TOPLEFT", "to the left of the leather's button")
	EQUAL(dx, -4, "four pixels off it")
	local leatherPoint, _, _, leatherX = panel.leatherButton:GetPoint(1)
	EQUAL(leatherPoint, "TOPRIGHT", "which stands by its own top right corner")
	local whereLeft = panel:GetWidth() + leatherX - panel.leatherButton:GetWidth() + dx - panel.whereButton:GetWidth()
	CHECK(whereLeft > 11 + panel.leatherLabel:GetStringWidth(), "clear of the word Leather")
	CHECK(panel.whereButton:GetWidth() >= 62, "wide enough for ¿Dónde?")

	ns.db.routeLeather = "rugged"
	ns.UpdatePanel()
	WorldMapFrame:Hide()
	local from = #WOW_STUB.chat
	WOW_STUB.Run(panel.whereButton, "OnClick")
	local lines = said(from)
	local found, what = ns.FindSkins("rugged")
	EQUAL(lines[1], SAID .. L.find.heading:format(what), "the lookup of that leather")
	CHECK(#lines >= 3, "with its zones")
	CHECK(lines[#lines]:find(L.find.showing:format(found[1].name), 1, true), "ending with the map it opened")
	EQUAL(WorldMapFrame:GetMapID(), found[1].mapID, "that zone's map")
	EQUAL(ns.db.routeMode, "off", "and no route was switched on for it")

	ns.db.routeLeather = "auto"
	ns.UpdatePanel()
	from = #WOW_STUB.chat
	WOW_STUB.Run(panel.whereButton, "OnClick")
	lines = said(from)
	EQUAL(lines[1], SAID .. L.find.skillHeading:format(300), "with Best available: where to raise the skill")
	ns.db.routeLeather = leather
	ns.db.routeMode = route
	ns.UpdatePanel()
	skill(before)
end)

TEST("where skill names the zones whose beasts teach the most, and the one that comes next", function()
	local before = skill(150)
	local found, beyond = ns.FindSkill()
	CHECK(#found > 1, "zones to raise the skill in")
	CHECK(beyond ~= nil and beyond.required > 150, "and a zone lies just beyond the skill")
	for index, zone in ipairs(found) do
		CHECK(zone.areas > 0 and zone.best + zone.some == zone.areas, "zone " .. index .. " counts the areas that teach")
		CHECK(zone.low and zone.high and zone.low <= zone.high, "with the levels of their beasts")
		CHECK(zone.top <= 150, "and nothing in it is above the skill")
		if index > 1 then
			local a = found[index - 1]
			CHECK(a.best > zone.best or (a.best == zone.best and (a.some > zone.some or (a.some == zone.some and (a.top > zone.top or (a.top == zone.top and a.name <= zone.name))))), "zone " .. index .. " comes after a better one")
		end
	end
	CHECK(found[1].best > 0 and found[1].top > 125, "the first has beasts the character can just skin")
	-- The levels are those of the beasts that teach: the hardest skinnable one of each area.
	local teacher = nil
	for _, spot in ipairs(ns.zones[found[1].mapID].spots) do
		for _, row in ipairs(spot.rows) do
			local creature = row.creature
			if row.status == "ok" and creature.flags % 4 < 1 and 150 - creature.required < 25 then
				if not teacher or creature.high > teacher.high then
					teacher = creature
				end
			end
		end
	end
	EQUAL(found[1].high, teacher.high, "and the highest level it names is that of the hardest beast in its best areas")

	WorldMapFrame:Hide()
	local from = #WOW_STUB.chat
	WOW_STUB.Slash("where skill")
	local lines = said(from)
	EQUAL(lines[1], SAID .. L.find.skillHeading:format(150), "a heading with the skill")
	local shown = math.min(8, #found)
	for index = 1, shown do
		local zone = found[index]
		local levels = zone.low < zone.high and L.levelRange:format(zone.low, zone.high) or tostring(zone.high)
		local line = L.find.skillLine:format(index, ns.ZoneLink(zone.mapID, zone.name), levels, ns.Areas(zone.areas))
		if zone.some > 0 then
			line = line .. L.find.skillSome:format(zone.best)
		end
		EQUAL(lines[1 + index], SAID .. line, "zone " .. index .. ", with how many of its areas are at the character's level")
	end
	local last = 1 + shown
	if #found > shown then
		EQUAL(lines[last + 1], SAID .. L.find.more:format(#found - shown), "how many more zones there are")
		last = last + 1
	end
	local level = beyond.low ~= beyond.high and L.levelRange:format(beyond.low, beyond.high) or tostring(beyond.high)
	EQUAL(lines[last + 1], SAID .. L.find.beyond:format(beyond.required, ns.ZoneLink(beyond.mapID, beyond.name), level), "the zone that comes next")
	EQUAL(lines[last + 2], SAID .. L.find.showing:format(found[1].name), "and that the map is shown")
	EQUAL(#lines, last + 2, "nothing else")
	EQUAL(WorldMapFrame:GetMapID(), found[1].mapID, "on the best zone")

	for _, words in ipairs({ "donde habilidad", "DÓNDE skill", "buscar habilidad", "FIND skill" }) do
		from = #WOW_STUB.chat
		WOW_STUB.Slash(words)
		EQUAL(said(from)[1], SAID .. L.find.skillHeading:format(150), "\"" .. words .. "\" asks the same")
	end

	from = #WOW_STUB.chat
	WOW_STUB.Slash("where")
	EQUAL(said(from)[1], SAID .. L.find.ask, "with nothing named, it asks what to look for")
	EQUAL(#said(from), 1, "in one line")

	skill(nil)
	WorldMapFrame:Hide()
	from = #WOW_STUB.chat
	WOW_STUB.Slash("where skill")
	EQUAL(said(from)[1], SAID .. L.find.noSkill, "without Skinning learned there is nothing to raise")
	EQUAL(#said(from), 1, "and one line")
	CHECK(not WorldMapFrame:IsShown(), "and no map was opened")
	skill(before)
end)

TEST("a zone's name in chat is a link that opens that zone's map", function()
	EQUAL(ns.ZoneLink(1436, "Westfall"), "|cffffd100|Hskinf:zone:1436|h[Westfall]|h|r", "as the client writes a link")
	for _, mapID in ipairs({ ns.zoneIDs[3], ns.zoneIDs[5] }) do
		WorldMapFrame:Hide()
		SetItemRef("skinf:zone:" .. mapID, "|cffffd100|Hskinf:zone:" .. mapID .. "|h[name]|h|r")
		CHECK(WorldMapFrame:IsShown(), "the map opens")
		EQUAL(WorldMapFrame:GetMapID(), mapID, "on that zone")
	end
	WorldMapFrame:Hide()
	SetItemRef("item:6948", "[Hearthstone]")
	CHECK(not WorldMapFrame:IsShown(), "a link of another kind is left to the client")
end)

TEST("where the client has LinkUtil, as Forever has, the link is given to it as one the add-on has seen to", function()
	-- Questie registers its own links with it on that client. Recorded here as the client keeps them.
	local handlers = {}
	local responses = { Unhandled = 0, Handled = 1 }
	LinkUtil, LinkProcessorResponse = { RegisterLinkHandler = function(prefix, handler)
		handlers[prefix] = handler
	end }, responses
	ns.WireLinks()
	LinkUtil, LinkProcessorResponse = nil, nil
	local handler = handlers.skinf
	CHECK(handler ~= nil, "a handler is registered for the first word of the link")
	local mapID = ns.zoneIDs[7]
	WorldMapFrame:Hide()
	EQUAL(handler("skinf:zone:" .. mapID), responses.Handled, "a zone's link is seen to")
	CHECK(WorldMapFrame:IsShown(), "and opens the map")
	EQUAL(WorldMapFrame:GetMapID(), mapID, "on that zone")
	-- The client calls SetItemRef for the link as well, and the hook that stands in for the
	-- handler on other clients sees it a second time.
	SetItemRef("skinf:zone:" .. mapID, "[name]")
	EQUAL(WorldMapFrame:GetMapID(), mapID, "and the map stays on that zone")
	WorldMapFrame:Hide()
	EQUAL(handler("item:6948"), responses.Unhandled, "a link of another kind is left to the client")
	CHECK(not WorldMapFrame:IsShown(), "and opens nothing")
end)

TEST("the map's button says the character's skill and how much of the zone lies within it", function()
	local before = skill(100)
	local zone = ns.zoneIDs[1]
	OPEN_MAP(zone)
	local panel = PANEL()
	WOW_STUB.Run(panel.toggle, "OnEnter")
	EQUAL(GameTooltip.lines[1][1], L.title, "named after the add-on")
	EQUAL(GameTooltip.lines[2][1], L.panel.yourSkill:format(100), "the skill")
	local within = 0
	for _, spot in ipairs(ns.zones[zone].spots) do
		if spot.skinnable > 0 then
			within = within + 1
		end
	end
	EQUAL(GameTooltip.lines[3][1], L.panel.zoneAreas:format(ns.ZoneDisplayName(zone), within, #ns.zones[zone].spots), "and the zone")
	CHECK(hasLine(L.panel.toggle) and hasLine(L.panel.rightClick), "and still what a click and a right click do")
	WOW_STUB.Run(panel.toggle, "OnLeave")

	skill(nil)
	WOW_STUB.Run(panel.toggle, "OnEnter")
	EQUAL(GameTooltip.lines[2][1], L.noSkill, "without Skinning learned, that is said")
	WOW_STUB.Run(panel.toggle, "OnLeave")
	skill(before)

	-- On a continent's map there is no one zone to speak of.
	skill(100)
	OPEN_MAP(1414)
	WOW_STUB.Run(panel.toggle, "OnEnter")
	EQUAL(GameTooltip.lines[2][1], L.panel.yourSkill:format(100), "the skill")
	EQUAL(GameTooltip.lines[3][1], L.panel.toggle, "and no zone: the map is of a continent")
	WOW_STUB.Run(panel.toggle, "OnLeave")
	skill(before)
end)

TEST("a beast above the skill says, in a place's tooltip, how much skill it takes", function()
	local before = skill(100)
	local chosen = nil
	for _, mapID in ipairs(ns.zoneIDs) do
		for _, spot in ipairs(ns.zones[mapID].spots) do
			if spot.locked > 0 and spot.skinnable > 0 and #spot.rows <= 8 and not chosen then
				chosen = { mapID = mapID, spot = spot }
			end
		end
		if chosen then
			break
		end
	end
	CHECK(chosen ~= nil, "a place with a beast above the skill and others within it")
	OPEN_MAP(chosen.mapID)
	local icon
	for _, candidate in ipairs(WOW_STUB.MapIcons()) do
		if candidate.spot == chosen.spot then
			icon = candidate
		end
	end
	WOW_STUB.Run(icon, "OnEnter")
	local missing, counted = 0, 0
	for _, row in ipairs(chosen.spot.rows) do
		local line = nil
		for _, entry in ipairs(GameTooltip.lines) do
			if entry[1]:find(ns.CreatureName(row.creature), 1, true) then
				line = entry[1]
			end
		end
		if line then
			counted = counted + 1
			local tail = C.bad .. L.needSkill:format(row.creature.required - 100) .. "|r"
			if row.status == "locked" then
				missing = missing + 1
				CHECK(line:find(tail, 1, true), row.creature.name .. " ends with how much more skill it takes")
			else
				CHECK(not line:find("more skill needed", 1, true), row.creature.name .. ", which can be skinned, says nothing of the kind")
			end
		end
	end
	EQUAL(counted, #chosen.spot.rows, "every creature of the place has its line")
	CHECK(missing > 0, "at least one is above the skill")
	WOW_STUB.Run(icon, "OnLeave")
	skill(before)
end)

TEST("without Skinning learned, the rings still say what leather an area gives, and it is said why nothing can be skinned", function()
	local before = skill(nil)
	local byRing, compared = {}, 0
	for _, mapID in ipairs(ns.zoneIDs) do
		for _, spot in ipairs(ns.zones[mapID].spots) do
			byRing[spot.ring] = (byRing[spot.ring] or 0) + 1
			local hardest = nil
			for _, row in ipairs(spot.rows) do
				local creature = row.creature
				if creature.required and (not hardest or creature.required > hardest.required) then
					hardest = creature
				end
			end
			EQUAL(spot.ring, hardest and hardest.tier or "unknown", "zone " .. mapID .. ": the leather of the area's hardest beast")
			compared = compared + 1
		end
	end
	EQUAL(compared, 1745 + 2, "every area, and the two the session discovered")
	EQUAL(byRing.unknown, nil, "none is ringed as a level nobody knows")
	for _, tier in ipairs({ "light", "medium", "heavy", "thick", "rugged" }) do
		CHECK((byRing[tier] or 0) > 0, tier .. " areas are ringed in their leather")
	end

	local zone = ns.zoneIDs[1]
	OPEN_MAP(zone)
	local panel = PANEL()
	WOW_STUB.Run(panel.toggle, "OnEnter")
	EQUAL(GameTooltip.lines[3][1], L.panel.zoneAreasUnlearned:format(ns.ZoneDisplayName(zone), #ns.zones[zone].spots), "the button does not count areas within a skill the character has none of")
	WOW_STUB.Run(panel.toggle, "OnLeave")
	local icon = WOW_STUB.MapIcons()[1]
	WOW_STUB.Run(icon, "OnEnter")
	local text = {}
	for _, line in ipairs(GameTooltip.lines) do
		text[#text + 1] = line[1]
	end
	text = table.concat(text, "|")
	local first, last = text:find(L.noSkill, 1, true)
	CHECK(first ~= nil, "the place's tooltip says why nothing can be skinned")
	CHECK(not text:find(L.noSkill, (last or 0) + 1, true), "and once, not for every beast in the place")
	WOW_STUB.Run(icon, "OnLeave")
	WOW_STUB.Run(icon, "OnClick", "LeftButton")
	local window = _G.SkinForeverDetails
	CHECK(window.subtitle:GetText():find(L.noSkill, 1, true), "and the details window says it too")
	EQUAL(WOW_STUB.Escape(), window, "Escape closes the details window")
	CHECK(WorldMapFrame:IsShown(), "and the map stays")

	-- The lookup says that nothing is within reach, and still says where.
	WorldMapFrame:Hide()
	local from = #WOW_STUB.chat
	WOW_STUB.Slash("where light")
	local lines = said(from)
	EQUAL(lines[2], SAID .. L.find.locked, "the lookup says nothing is within reach")
	CHECK(lines[3]:find("1. ", 1, true), "and still lists the zones")
	CHECK(WorldMapFrame:IsShown(), "and opens a map")
	skill(before)
end)

TEST("/skinf options opens the map and the settings", function()
	WorldMapFrame:Hide()
	EQUAL(ns.OpenSettings(), true, "the settings open")
	CHECK(WorldMapFrame:IsShown(), "with the map")
	CHECK(PANEL():IsShown(), "and are shown")
	ns.OpenSettings()
	CHECK(PANEL():IsShown(), "a second time leaves them open")
	WOW_STUB.Run(PANEL().toggle, "OnClick")
	WorldMapFrame:Hide()
	WOW_STUB.Slash("opciones")
	CHECK(WorldMapFrame:IsShown() and PANEL():IsShown(), "by its Spanish name too")
	WOW_STUB.Run(PANEL().toggle, "OnClick")
	CHECK(not PANEL():IsShown(), "and the button still closes them")
	local listed = false
	for _, line in ipairs(ns.L.help) do
		listed = listed or plain(line):find("/skinf options", 1, true) ~= nil
	end
	CHECK(listed, "the help lists it")
end)

TEST("the route says in chat how to end it, and the key speaks of an unknown level", function()
	local before = skill(300)
	OPEN_MAP(ns.zoneIDs[1])
	WOW_STUB.Slash("route skill")
	CHECK(WOW_STUB.chat[#WOW_STUB.chat]:find("/skinf route off", 1, true), "the skill-up route")
	WOW_STUB.Slash("route leather")
	CHECK(WOW_STUB.chat[#WOW_STUB.chat]:find("/skinf route off", 1, true), "the leather route")
	WOW_STUB.Slash("route off")
	CHECK(not WOW_STUB.chat[#WOW_STUB.chat]:find("/skinf route off", 1, true), "and ending it does not offer to end it")
	skill(before)
	EQUAL(ns.L.ringLegend.unknown, "Level unknown", "the key says what it means")
	CHECK(not ns.L.ringLegend.unknown:find("data", 1, true), "and not how the add-on came to not know")
end)

TEST("the minimap's icons are the size of the map's, and take the opacity setting too", function()
	local before = skill(300)
	local alpha = ns.db.iconAlpha
	WOW_STUB.Zone(ns.zoneIDs[1], 0.5, 0.5)
	local pins = {}
	for _, frame in ipairs(WOW_STUB.frames) do
		if frame.ring and frame.icon and frame:GetParent() == Minimap and frame.spot then
			pins[#pins + 1] = frame
		end
	end
	CHECK(#pins > 0, "the minimap carries the zone's icons")
	for _, pin in ipairs(pins) do
		EQUAL(pin:GetWidth(), 14, "a 14-pixel marker")
		local _, _, _, left = pin.ring:GetPoint(1)
		local _, _, _, right = pin.ring:GetPoint(2)
		EQUAL(right - left, 6, "in a ring three pixels larger on every side: 20 across")
		EQUAL(pin:GetAlpha(), alpha, "at the opacity setting")
	end
	ns.db.iconAlpha = 0.4
	ns.RefreshPinAppearance()
	for _, pin in ipairs(pins) do
		EQUAL(pin:GetAlpha(), 0.4, "the opacity setting reaches the minimap")
	end
	ns.db.iconAlpha = alpha
	ns.RefreshPinAppearance()
	for _, pin in ipairs(pins) do
		EQUAL(pin:GetAlpha(), alpha, "and back")
	end
	CHECK(ns.L.panel.hints.opacity:find("minimap", 1, true), "and its explanation says so")
	skill(before)
end)

TEST("not the first time: no line says where to begin", function()
	EQUAL(ns.freshInstall, nil, "settings were saved before this session")
	CHECK(not table.concat(WOW_STUB.chat, "\n"):find(L.firstRun, 1, true), "and the first-time line was not printed")
end)

TEST("/skinf on its own opens the map and the settings, and prints nothing", function()
	WorldMapFrame:Hide()
	local before = #WOW_STUB.chat
	WOW_STUB.Slash("")
	CHECK(WorldMapFrame:IsShown(), "the map opens")
	CHECK(PANEL():IsShown(), "and the settings with it")
	EQUAL(#WOW_STUB.chat, before, "and nothing is printed")
	CHECK(ns.L.loaded:find("/skinf", 1, true), "as the line on loading says it does")
	WOW_STUB.Run(PANEL().toggle, "OnClick")
	CHECK(not PANEL():IsShown(), "the button closes them again")
	WorldMapFrame:Hide()
	before = #WOW_STUB.chat
	WOW_STUB.Slash("help")
	EQUAL(#WOW_STUB.chat - before, #ns.L.help, "the list is still had for the asking")
	CHECK(plain(ns.L.help[1]):find("alone opens the map and the settings", 1, true), "and its first line says what /skinf alone does")
	CHECK(plain(ns.L.unknownCommand):find("/skinf help", 1, true), "as an unknown command is told where the list is")
	CHECK(table.concat(ns.L.help, "\n"):find("boar", 1, true), "and the list says a beast can be looked up")
end)

TEST("in combat nothing tries to open the map, and the chat says why", function()
	WorldMapFrame:Hide()
	local before = #WOW_STUB.chat
	W.inCombat = true
	EQUAL(ns.OpenSettings(), "combat", "the settings are left closed")
	CHECK(not WorldMapFrame:IsShown(), "and the map with them")
	EQUAL(ns.OpenZone(ns.zoneIDs[1]), false, "a zone's map too, as from a link in chat")
	CHECK(not WorldMapFrame:IsShown(), "and nothing was opened")
	EQUAL(said(before)[1], SAID .. L.chat.inCombat, "and the chat says why")
	local from = #WOW_STUB.chat
	WOW_STUB.Slash("")
	CHECK(not WorldMapFrame:IsShown(), "nor does /skinf on its own")
	EQUAL(said(from)[1], SAID .. L.chat.inCombat, "and it says the same instead of the list")
	from = #WOW_STUB.chat
	WOW_STUB.Slash("where light")
	local answered = said(from)
	CHECK(#answered >= 3, "a lookup still answers")
	EQUAL(answered[#answered], SAID .. L.chat.inCombat, "and ends by saying that the map stays closed")
	CHECK(not WorldMapFrame:IsShown(), "and nothing was opened")
	W.inCombat = false
	EQUAL(ns.OpenSettings(), true, "out of combat they open again")
	CHECK(WorldMapFrame:IsShown(), "with the map")
	WOW_STUB.Run(PANEL().toggle, "OnClick")
	WorldMapFrame:Hide()
end)

-- The levels of a zone as a line of the lookup writes them.
local function levelsOf(zone)
	if zone.low and zone.high then
		return zone.low < zone.high and L.levelRange:format(zone.low, zone.high) or tostring(zone.high)
	end
	return L.levelUnknown
end

TEST("a beast can be looked up: the zones that hold it, the most areas first, and the best one's map", function()
	local before = skill(300)
	WorldMapFrame:Hide()
	local from = #WOW_STUB.chat
	WOW_STUB.Slash("where tiger")
	local lines = said(from)
	-- What is found is counted again here, from the data, by hand.
	local beasts, folded = {}, {}
	for _, creature in pairs(ns.creatures) do
		folded[creature.id] = ns.Fold(ns.CreatureName(creature)) .. " " .. ns.Fold(creature.name)
		if folded[creature.id]:find("tiger", 1, true) then
			beasts[creature.id] = true
		end
	end
	local count = 0
	for _ in pairs(beasts) do
		count = count + 1
	end
	CHECK(count >= 3, "several beasts are called some sort of tiger")
	EQUAL(lines[1], SAID .. L.find.beasts:format(count, "tiger"), "a heading says how many beasts, and by what word")
	CHECK(lines[2]:find("Tiger", 1, true), "and their names follow")
	local zones = {}
	for _, mapID in ipairs(ns.zoneIDs) do
		local holds, within, low, high = 0, 0, nil, nil
		for _, spot in ipairs(ns.zones[mapID].spots) do
			local here, can = false, false
			for _, row in ipairs(spot.rows or {}) do
				if beasts[row.creature.id] then
					here, can = true, can or row.status == "ok"
					low = low and math.min(low, row.creature.low) or row.creature.low
					high = high and math.max(high, row.creature.high) or row.creature.high
				end
			end
			if here then
				holds = holds + 1
				if can then
					within = within + 1
				end
			end
		end
		if holds > 0 then
			zones[#zones + 1] = { mapID = mapID, name = ns.ZoneDisplayName(mapID), areas = holds, within = within, low = low, high = high }
		end
	end
	table.sort(zones, function(a, b)
		if a.areas ~= b.areas then
			return a.areas > b.areas
		end
		return a.name < b.name
	end)
	CHECK(#zones >= 2, "and they live in more zones than one")
	local shown = math.min(#zones, 8)
	EQUAL(#lines, 2 + shown + (#zones > 8 and 1 or 0) + 1, "a heading, the names, a line a zone, and the map that was opened")
	for index = 1, shown do
		EQUAL(lines[2 + index], SAID .. L.find.placeLine:format(index, ns.ZoneLink(zones[index].mapID, zones[index].name), levelsOf(zones[index]), ns.Areas(zones[index].areas), zones[index].within), "zone " .. index .. ": the most areas first, its areas and how many are within the skill")
		CHECK(#lines[2 + index] < 255, "zone " .. index .. ": its line fits in a line of chat")
	end
	local found = ns.FindBeasts("tiger")
	EQUAL(#found, #zones, "the lookup lists every zone that holds them")
	for index = 1, shown do
		EQUAL(found[index].mapID, zones[index].mapID, "zone " .. index .. " in the same order")
		EQUAL(found[index].areas, zones[index].areas, "zone " .. index .. ": its areas counted the same")
		EQUAL(found[index].within, zones[index].within, "zone " .. index .. ": and how many are within the skill")
	end
	EQUAL(lines[#lines], SAID .. L.find.showing:format(zones[1].name), "and the map of the first is opened")
	CHECK(WorldMapFrame:IsShown() and WorldMapFrame:GetMapID() == zones[1].mapID, "on that zone")
	skill(before)
end)

TEST("one beast is named by its name, and a plural is looked up without its ending", function()
	local before = skill(300)
	local named, folded = nil, {}
	for _, creature in pairs(ns.creatures) do
		folded[creature.id] = ns.Fold(ns.CreatureName(creature)) .. " " .. ns.Fold(creature.name)
	end
	for id, text in pairs(folded) do
		local creature = ns.creatures[id]
		local word = ns.Fold(ns.CreatureName(creature))
		local others = 0
		for other, otherText in pairs(folded) do
			if other ~= id and otherText:find(word, 1, true) then
				others = others + 1
			end
		end
		local zones = others == 0 and ns.FindBeasts(creature) or nil
		if zones and #zones >= 2 then
			named = ns.CreatureName(creature)
			break
		end
	end
	CHECK(named ~= nil, "a beast is found whose name is its own alone, and that lives in several zones")
	WorldMapFrame:Hide()
	local from = #WOW_STUB.chat
	WOW_STUB.Slash("where " .. named)
	local lines = said(from)
	EQUAL(lines[1], SAID .. L.find.oneBeast:format(named), "the heading names it, and counts nothing")
	CHECK(lines[2]:find("1. ", 1, true), "and the zones follow at once")
	local expected = ns.FindBeasts(named)
	EQUAL(#lines, 1 + math.min(#expected, 8) + 1, "a line a zone, and the map that was opened")
	EQUAL(lines[#lines], SAID .. L.find.showing:format(expected[1].name), "the zone with the most of it is opened")
	CHECK(WorldMapFrame:IsShown() and WorldMapFrame:GetMapID() == expected[1].mapID, "on that zone")

	local count = 0
	for id, text in pairs(folded) do
		if text:find("crocolisk", 1, true) then
			count = count + 1
		end
	end
	CHECK(count >= 2, "several crocolisks")
	from = #WOW_STUB.chat
	WOW_STUB.Slash("where crocolisks")
	lines = said(from)
	EQUAL(lines[1], SAID .. L.find.beasts:format(count, "crocolisk"), "a plural is looked up by what it names")
	EQUAL(ns.FindBeasts("crocolisks"), nil, "and not as it is typed")
	skill(before)
end)

TEST("a zone can be looked up by its name, with its marks or without", function()
	local before = skill(300)
	local durotar = nil
	for _, mapID in ipairs(ns.zoneIDs) do
		if ns.ZoneDisplayName(mapID) == "Durotar" then
			durotar = mapID
		end
	end
	CHECK(durotar ~= nil, "Durotar is a zone of the data")
	local zone = ns.zones[durotar]
	local areas, within, low, high = 0, 0, nil, nil
	for _, spot in ipairs(zone.spots) do
		areas = areas + 1
		if spot.skinnable > 0 then
			within = within + 1
		end
		for _, row in ipairs(spot.rows or {}) do
			low = low and math.min(low, row.creature.low) or row.creature.low
			high = high and math.max(high, row.creature.high) or row.creature.high
		end
	end
	WorldMapFrame:Hide()
	local from = #WOW_STUB.chat
	WOW_STUB.Slash("where durotar")
	local lines = said(from)
	EQUAL(lines[1], SAID .. L.find.zoneHeading:format("durotar"), "a heading says what was looked for")
	EQUAL(lines[2], SAID .. L.find.placeLine:format(1, ns.ZoneLink(durotar, "Durotar"), levelsOf({ low = low, high = high }), ns.Areas(areas), within), "its areas, how many are within the skill, and its levels")
	CHECK(WorldMapFrame:IsShown() and WorldMapFrame:GetMapID() == durotar, "and its map is opened")
	from = #WOW_STUB.chat
	WOW_STUB.Slash("where ungoro")
	lines = said(from)
	EQUAL(lines[1], SAID .. L.find.zoneHeading:format("ungoro"), "a zone with a mark in its name is looked up without it")
	CHECK(lines[2]:find("Un'Goro", 1, true), "and named as the client shows it")
	skill(before)
end)

TEST("in an area's window, a click on a beast says where it lives, and the window gives way to the map", function()
	local before = skill(300)
	local zone, chosen = nil, nil
	for _, mapID in ipairs(ns.zoneIDs) do
		for _, spot in ipairs(ns.zones[mapID].spots) do
			if spot.shown and #spot.rows >= 3 then
				zone, chosen = mapID, spot
			end
		end
		if chosen then
			break
		end
	end
	OPEN_MAP(zone)
	local icon = nil
	for _, candidate in ipairs(WOW_STUB.MapIcons()) do
		if candidate.spot == chosen then
			icon = candidate
		end
	end
	WOW_STUB.Run(icon, "OnClick", "LeftButton")
	local window = _G.SkinForeverDetails
	CHECK(window:IsShown(), "the window opens")
	EQUAL(window.clickHint:GetText(), L.clickBeast, "and says that a beast can be clicked")
	local creature = chosen.rows[1].creature
	local from = #WOW_STUB.chat
	WOW_STUB.Run(window.rows[1], "OnClick")
	CHECK(not window:IsShown(), "the window closes before the map changes")
	local lines = said(from)
	local expected = ns.FindBeasts(creature)
	EQUAL(lines[1], SAID .. L.find.oneBeast:format(ns.CreatureName(creature)), "the chat names the beast")
	EQUAL(lines[#lines], SAID .. L.find.showing:format(expected[1].name), "and says which zone's map is opened")
	CHECK(WorldMapFrame:GetMapID() == expected[1].mapID, "the zone with the most of it")
	skill(before)
end)

TEST("in the settings, a right click on Route or on Leather steps back, and a left click steps on", function()
	OPEN_MAP(ns.zoneIDs[1])
	local panel = PANEL()
	ns.SetRouteMode("off")
	WOW_STUB.Run(panel.routeButton, "OnClick", "RightButton")
	EQUAL(ns.db.routeMode, "leather", "back from Off is the last of them")
	EQUAL(panel.routeButton:GetText(), L.panel.routeLeather, "and the button says so")
	WOW_STUB.Run(panel.routeButton, "OnClick", "LeftButton")
	EQUAL(ns.db.routeMode, "off", "and on again, round the end")
	ns.SetRouteMode("off")
	ns.SetLeather("auto")
	WOW_STUB.Run(panel.leatherButton, "OnClick", "RightButton")
	EQUAL(ns.db.routeLeather, "rugged", "back from the first leather is the last")
	EQUAL(panel.leatherButton:GetText(), L.leather.rugged, "and the button says so")
	WOW_STUB.Run(panel.leatherButton, "OnClick", "LeftButton")
	EQUAL(ns.db.routeLeather, "auto", "and on again")
	local order = { "auto", "light", "medium", "heavy", "thick", "rugged" }
	for step = 1, 6 do
		WOW_STUB.Run(panel.leatherButton, "OnClick", "LeftButton")
		EQUAL(ns.db.routeLeather, order[step % 6 + 1], "a left click takes the next one, step " .. step)
	end
	ns.SetLeather("auto")
	CHECK(L.panel.hints.route:find("right-click", 1, true), "and the explanation of the route says so")
	CHECK(L.panel.hints.leather:find("right-click", 1, true), "and the leather's")
end)

TEST("with Control held, a click on the map's button points the way to the nearest area", function()
	local zone = ns.zoneIDs[1]
	local before = skill(100)
	OPEN_MAP(zone)
	local panel = PANEL()
	if panel:IsShown() then
		WOW_STUB.Run(panel.toggle, "OnClick")
	end
	WOW_STUB.Zone(zone, 0.43, 0.57)
	W.waypoint = nil
	W.controlDown = true
	local from = #WOW_STUB.chat
	WOW_STUB.Run(panel.toggle, "OnClick", "LeftButton")
	W.controlDown = false
	CHECK(W.waypoint ~= nil and W.waypoint.mapID == zone, "a waypoint is set in this zone")
	CHECK(not panel:IsShown(), "and the settings stay closed")
	CHECK(said(from)[1]:find(L.waypointSet:match("^%S+"), 1, true), "and said in chat")
	WOW_STUB.Run(panel.toggle, "OnEnter")
	CHECK(hasLine(L.panel.controlClick), "and the button's tooltip says so")
	WOW_STUB.Run(panel.toggle, "OnLeave")
	skill(before)
end)

TEST("the icon size setting reaches the minimap's icons", function()
	local before = skill(300)
	WOW_STUB.Zone(ns.zoneIDs[1], 0.5, 0.5)
	local pins = {}
	for _, frame in ipairs(WOW_STUB.frames) do
		if frame.ring and frame.icon and frame:GetParent() == Minimap and frame.spot then
			pins[#pins + 1] = frame
		end
	end
	CHECK(#pins > 0, "the minimap carries icons")
	local scale, alpha = ns.db.iconScale, ns.db.iconAlpha
	for _, pin in ipairs(pins) do
		EQUAL(pin:GetWidth(), 14, "the marker, as on the map")
	end
	ns.db.iconScale = 2
	ns.RefreshPinAppearance()
	for _, pin in ipairs(pins) do
		EQUAL(pin:GetWidth(), 28, "twice as wide at 200%")
		local _, _, _, left = pin.ring:GetPoint(1)
		local _, _, _, right = pin.ring:GetPoint(2)
		EQUAL(right - left, 6, "in a ring still six pixels larger")
	end
	CHECK(ns.L.panel.hints.iconSize:find("minimap", 1, true), "and its explanation says so")
	ns.db.iconScale, ns.db.iconAlpha = scale, alpha
	ns.RefreshPinAppearance()
	for _, pin in ipairs(pins) do
		EQUAL(pin:GetWidth(), 14, "and back to the marker's size")
	end
	skill(before)
end)

TEST("a count of one is said in the singular: one creature in an area's tooltip, one area in a lookup", function()
	local before = skill(300)
	local zone, alone = nil, nil
	for _, mapID in ipairs(ns.zoneIDs) do
		for _, spot in ipairs(ns.zones[mapID].spots) do
			if spot.shown and #spot.rows == 1 then
				zone, alone = mapID, spot
			end
		end
	end
	CHECK(alone ~= nil, "some areas hold one creature")
	OPEN_MAP(zone)
	local icon
	for _, candidate in ipairs(WOW_STUB.MapIcons()) do
		if candidate.spot == alone then icon = candidate end
	end
	CHECK(icon ~= nil, "the area has an icon")
	WOW_STUB.Run(icon, "OnEnter")
	local text = {}
	for _, line in ipairs(GameTooltip.lines) do text[#text + 1] = line[1] end
	text = table.concat(text, "\n")
	CHECK(text:find(L.creature .. "   ", 1, true), "the tooltip says one creature")
	CHECK(not text:find(L.creatures:format(1), 1, true), "and not one creatures")
	WOW_STUB.Run(icon, "OnLeave")

	local one = nil
	for _, creature in pairs(ns.creatures) do
		local found = ns.FindBeasts(creature)
		if found and found[1].areas == 1 then
			one = creature
		end
	end
	CHECK(one ~= nil, "some beast lives in one area of a zone")
	WorldMapFrame:Hide()
	local from = #WOW_STUB.chat
	ns.WhereIs(one)
	local lines = said(from)
	local found = ns.FindBeasts(one)
	CHECK(#lines >= 3, "a heading, the zone, and the map")
	EQUAL(lines[2], SAID .. L.find.placeLine:format(1, ns.ZoneLink(found[1].mapID, found[1].name), levelsOf(found[1]), L.find.areaOne, found[1].within),
		"the zone with one area of it, in the singular")
	CHECK(not table.concat(lines, "\n"):find(L.find.areas:format(1), 1, true), "and no line says one areas")
	EQUAL(ns.Areas(1), L.find.areaOne, "the count of one has its own line")
	EQUAL(ns.Areas(2), L.find.areas:format(2), "and the others have theirs")
	-- Every line a lookup prints takes the noun in the count's place, with the arguments the add-on passes.
	local function written(format, count)
		if format == L.find.line then
			return format:format(1, "zone", 50, "5-9", ns.Areas(count))
		end
		if format == L.find.skillLine then
			return format:format(1, "zone", "5-9", ns.Areas(count))
		end
		return format:format(1, "zone", "5-9", ns.Areas(count), count)
	end
	for _, format in ipairs({ L.find.line, L.find.skillLine, L.find.placeLine }) do
		CHECK(written(format, 1):find(L.find.areaOne, 1, true) ~= nil, "one area, in the singular")
		CHECK(written(format, 2):find(L.find.areas:format(2), 1, true) ~= nil, "and more than one in the plural")
	end
	skill(before)
end)
