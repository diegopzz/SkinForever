-- What a skin gives: the data, the tooltips, the details window, the lookup command, the map
-- button's right click and Escape.
local W, ns = WOW_STUB.world, NS
local L, C = ns.L, ns.C

local function count(table_)
	local n = 0
	for _ in pairs(table_) do
		n = n + 1
	end
	return n
end

-- Sets the character's skill and re-judges every spot. Returns what the skill was.
local function skill(value)
	local before = W.player.skill
	W.player.skill = value
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
	return before
end

local SAID = C.accent .. L.title .. ":|r " -- what the add-on prints begins with this
-- What the add-on has printed since `from`.
local function said(from)
	local lines = {}
	for index = from + 1, #WOW_STUB.chat do
		lines[#lines + 1] = WOW_STUB.chat[index]
	end
	return lines
end

-- The zone the client calls `name`.
local function zoneNamed(name)
	for _, mapID in ipairs(ns.zoneIDs) do
		if ns.ZoneDisplayName(mapID) == name then
			return mapID
		end
	end
end

-- The levels a lookup line names, as the command writes them.
local function levels(zone)
	if zone.low and zone.high then
		return zone.low < zone.high and L.levelRange:format(zone.low, zone.high) or tostring(zone.high)
	end
	return L.levelUnknown
end

-- Every creature placed on some map.
local function placedCreatures()
	local placed = {}
	for _, mapID in ipairs(ns.zoneIDs) do
		for _, spot in ipairs(ns.zones[mapID].spots) do
			for _, row in ipairs(spot.rows) do
				placed[row.creature.id] = row.creature
			end
		end
	end
	return placed
end

-- Every creature the add-on knows: in this session, earlier scenarios have discovered some.
local function known()
	local n = 0
	for _, creature in pairs(ns.creatures) do
		if not creature.discovered then
			n = n + 1
		end
	end
	return n
end

TEST("the data says what one skin of a creature gives, and how likely each result is", function()
	EQUAL(known(), 991, "creatures in the data")
	EQUAL(count(ns.Skins), 991, "and every one of them has skin results on record")
	EQUAL(count(ns.Items), 47, "items a skin can give")
	for creatureID, results in pairs(ns.Skins) do
		CHECK(ns.creatures[creatureID] ~= nil, "creature " .. creatureID .. " is in the data")
		CHECK(#results > 0, "creature " .. creatureID .. " has a result")
		local previous = 101
		for index = 1, #results do
			local itemID, chance = results[index][1], results[index][2]
			CHECK(ns.Items[itemID] ~= nil, "item " .. itemID .. " is named")
			CHECK(chance > 0 and chance <= previous, "creature " .. creatureID .. ": likelier results first, each more than none")
			previous = chance
		end
	end
	for tier, itemID in pairs(ns.LeatherItems) do
		CHECK(L.leather[tier] ~= nil, "each leather has a name")
		EQUAL(ns.Items[itemID], L.leather[tier], "and its item is that leather")
	end

	local boar = ns.creatures[113]
	EQUAL(boar.name, "Stonetusk Boar", "a creature whose skins are much recorded")
	EQUAL(ns.SkinText(boar), "Ruined Leather Scraps 60%, Light Leather 40%", "both results with their chances, likeliest first")
	EQUAL(ns.SkinText(boar, 1), "Ruined Leather Scraps 60%", "or only the first of them")
	EQUAL(ns.SkinChance(boar, 2934), 60, "the chance of one item")
	EQUAL(ns.SkinChance(boar, 2318), 40, "of another")
	EQUAL(ns.SkinChance(boar, 15417), 0, "and none of one it never gives")

	-- Where the page of a creature in Wowhead's database was read, the list it made for its Skinning
	-- tab is what a skin gives: the counts Skin to Win's tables are built from, as they stand today.
	local yeti = ns.creatures[274259]
	EQUAL(yeti.name, "Deepscar Yeti", "a creature Skin to Win has nothing on record for")
	EQUAL(ns.SkinText(yeti), "Rugged Leather 47%, Fel Leather 39%, Pristine Hide 7%, Rugged Hide 4%, Fel Hide 2%",
		"what its page says, likeliest first")
	EQUAL(ns.SkinChance(yeti, 248825), 39, "and the chance of one of them")
	EQUAL(ns.SkinChance(ns.creatures[260809], 4234), 21, "Highland Tortoise gives Heavy Leather, which Skin to Win's table lacks")

	-- A creature nothing is on record for gives the leather of its level, and that is what is said.
	-- One is made up for it here: since the pages of Wowhead's database were read, every creature of
	-- the data may have a skin on record, and this is to hold whatever the data says.
	local unrecorded = { id = 424241, name = "Unrecorded", tier = "medium" }
	EQUAL(ns.SkinText(unrecorded), L.leather.medium, "gives the leather of its level, and that is what is said")
	EQUAL(ns.SkinChance(unrecorded, ns.LeatherItems.medium), 100, "counted as certain to")
	EQUAL(ns.SkinChance(unrecorded, 15417), 0, "and as never giving anything else")
end)

TEST("only what can be skinned in WoW Forever is in the data: none of the old lists' spiders, vultures, crabs or owls", function()
	-- The original add-on was a hunter's tool first, and its lists are of tameable beasts. In WoW
	-- Forever spiders, the old vultures and buzzards, the old crabs and the owls cannot be skinned:
	-- Wowhead's list of the skinnable there has none of them, and nobody has a skin of one on record.
	local function named(part)
		local found = {}
		for _, creature in pairs(ns.creatures) do
			if not creature.discovered and creature.name:find(part) then
				found[#found + 1] = creature.name
			end
		end
		table.sort(found)
		return table.concat(found, ", ")
	end
	EQUAL(named("Spider"), "", "no spider")
	EQUAL(named("Owl"), "", "no owl")
	EQUAL(named("Buzzard"), "High Plains Buzzard, Low Plains Buzzard", "only the two buzzards new in Forever, which can be skinned there")
	EQUAL(ns.creatures[30], nil, "Forest Spider")
	EQUAL(ns.creatures[154], nil, "Greater Fleshripper")
	EQUAL(ns.creatures[830], nil, "Sand Crawler of Darkshore")
	EQUAL(ns.creatures[1995], nil, "Strigid Owl")
	-- A bat can be skinned in WoW Forever, which a player of the other versions would not expect:
	-- what can be skinned there is read from its own data, not remembered from another version.
	CHECK(ns.creatures[1512] ~= nil, "Duskbat is in the data")
	CHECK(ns.Skins[1512] ~= nil, "with skins of it on record")
	-- The creatures nothing had a skin of on record were those Wowhead's list names alone, 22: each
	-- has a level, so that the leather of it is said for its place. Since their pages in Wowhead's
	-- database were read, each says what its Skinning tab lists.
	local unrecorded = 0
	for id, creature in pairs(ns.creatures) do
		if not creature.discovered and not ns.Skins[id] then
			unrecorded = unrecorded + 1
			CHECK(creature.level ~= nil and creature.tier ~= nil, "creature " .. id .. " has a level and a leather")
		end
	end
	EQUAL(unrecorded, 0, "the creatures without a skin on record")
	CHECK(ns.creatures[1193] ~= nil, "Loch Frenzy, which the old lists did not have, is in the data")
	EQUAL(ns.SkinText(ns.creatures[1193]), "Shiny Fish Scales 100%", "and says what its page lists: no leather")
	CHECK(ns.creatures[272391] ~= nil, "and Moonstrider, which the old lists had, is kept")
end)

TEST("a place's line says what players' skins gave there, leaving out what cannot be skinned or is not on record", function()
	-- Goretusk: Light Leather 60, Ruined Leather Scraps 34, Light Hide 5, Pristine Leather 1.
	-- Timber Wolf: Ruined Leather Scraps 100.
	local boar, goretusk, wolf = ns.creatures[113], ns.creatures[157], ns.creatures[69]
	EQUAL(table.concat({ ns.SkinChance(goretusk, 2318), ns.SkinChance(goretusk, 2934), ns.SkinChance(goretusk, 783), ns.SkinChance(goretusk, 249427) }, " "),
		"60 34 5 1", "Goretusk's four results")
	local function row(creature, status)
		return { creature = creature, status = status }
	end
	-- A creature nothing is on record for, one that Wowhead's list of the skinnable in WoW Forever
	-- names alone, does not weigh as certain leather against what the others' skins did give.
	local stranger = { id = 424242, name = "Stranger", tier = "light" }
	EQUAL(ns.SkinText(stranger), L.leather.light, "alone it gives the leather of its level, and that is what is said")
	EQUAL(ns.SpotSkinText({ rows = { row(goretusk, "ok"), row(wolf, "ok"), row(stranger, "ok") } }),
		"Ruined Leather Scraps 67%, Light Leather 30%", "left out, it changes nothing in the line of a place")
	EQUAL(ns.SpotSkinText({ rows = { row(stranger, "ok"), row(wolf, "locked") } }), nil, "and with nothing else on record, nothing is said")
	EQUAL(ns.SpotSkinText({ rows = { row(boar, "ok") } }), "Ruined Leather Scraps 60%, Light Leather 40%", "one creature: its own results")
	EQUAL(ns.SpotSkinText({ rows = { row(boar, "locked") } }), nil, "nothing the character can skin: nothing is said")
	EQUAL(ns.SpotSkinText({ rows = { row(goretusk, "ok"), row(wolf, "locked") } }), "Light Leather 60%, Ruined Leather Scraps 34%, Light Hide 5%", "a creature above the skill is left out, and a result at exactly 5 in 100 is still named")
	EQUAL(ns.SpotSkinText({ rows = { row(goretusk, "ok"), row(wolf, "ok") } }), "Ruined Leather Scraps 67%, Light Leather 30%", "two creatures: their average, likeliest first, the smallest results left out")
	EQUAL(ns.SpotSkinText({ rows = { row(wolf, "unknown"), row(boar, "locked") } }), "Ruined Leather Scraps 100%", "a creature whose level is unknown counts, one above the skill does not")
	EQUAL(ns.SpotSkinText({}), nil, "a place with no rows")

	-- Every place in the data, against the same sum worked out here.
	local before = skill(400)
	local checked, withLine = 0, 0
	for _, mapID in ipairs(ns.zoneIDs) do
		for _, spot in ipairs(ns.zones[mapID].spots) do
			local totals, counted, order = {}, 0, {}
			for _, row in ipairs(spot.rows) do
				local results = row.status ~= "locked" and ns.Skins[row.creature.id]
				if results then
					counted = counted + 1
					for index = 1, #results do
						local item = results[index][1]
						totals[item] = (totals[item] or 0) + results[index][2]
					end
				end
			end
			for item in pairs(totals) do
				order[#order + 1] = item
			end
			table.sort(order, function(a, b)
				return totals[a] > totals[b] or (totals[a] == totals[b] and a < b)
			end)
			local parts = {}
			for index = 1, math.min(3, #order) do
				local share = totals[order[index]] / counted
				if share >= 5 then
					parts[#parts + 1] = ns.ItemName(order[index]) .. " " .. math.floor(share + 0.5) .. "%"
				end
			end
			EQUAL(ns.SpotSkinText(spot), #parts > 0 and table.concat(parts, ", ") or nil, "zone " .. mapID .. ", place " .. spot.x .. "," .. spot.y)
			checked = checked + 1
			if #parts > 0 then
				withLine = withLine + 1
			end
		end
	end
	-- Earlier scenarios of this session have added two places of their own.
	local places = 0
	for _, mapID in ipairs(ns.zoneIDs) do
		places = places + #ns.zones[mapID].spots
	end
	EQUAL(checked, places, "every place was compared")
	EQUAL(places, 1836 + 2, "the data's 1836 places and the two the session discovered")
	CHECK(withLine > 1500, "most places have a line")
	skill(before)
end)

TEST("the map's tooltip says what the skins of a place give, and of each creature in it", function()
	local before = skill(400)
	local chosen = nil
	for _, mapID in ipairs(ns.zoneIDs) do
		for _, spot in ipairs(ns.zones[mapID].spots) do
			if spot.shown and ns.SpotSkinText(spot) then
				chosen = spot
			end
		end
		if chosen then
			break
		end
	end
	CHECK(chosen ~= nil, "a place with results")
	OPEN_MAP(chosen.mapID)
	local icon
	for _, candidate in ipairs(WOW_STUB.MapIcons()) do
		if candidate.spot == chosen then
			icon = candidate
		end
	end
	WOW_STUB.Run(icon, "OnEnter")
	EQUAL(GameTooltip.lines[1][1], ns.ZoneDisplayName(chosen.mapID), "titled with the zone")
	CHECK(GameTooltip.lines[2][1]:find(C.leather .. ns.SpotSkinText(chosen) .. "|r", 1, true), "the summary line names what the skins there give")
	for index = 1, math.min(2, #chosen.rows) do
		local line = GameTooltip.lines[2 + index][1]
		CHECK(line:find(C.leather .. ns.SkinText(chosen.rows[index].creature, 2) .. "|r", 1, true), "creature " .. index .. " names its own two likeliest")
	end
	WOW_STUB.Run(icon, "OnLeave")
	skill(before)
end)

TEST("the details window says what the skins of the place give and what each creature's gives", function()
	local before = skill(400)
	local zone, chosen = nil, nil
	for _, mapID in ipairs(ns.zoneIDs) do
		for _, spot in ipairs(ns.zones[mapID].spots) do
			if spot.shown and #spot.rows >= 3 and ns.SpotSkinText(spot) then
				zone, chosen = mapID, spot
			end
		end
		if chosen then
			break
		end
	end
	OPEN_MAP(zone)
	local icon
	for _, candidate in ipairs(WOW_STUB.MapIcons()) do
		if candidate.spot == chosen then
			icon = candidate
		end
	end
	WOW_STUB.Run(icon, "OnClick", "LeftButton")
	local window = _G.SkinForeverDetails
	CHECK(window:IsShown(), "the window opens")
	CHECK(window.subtitle:GetText():find(C.leather .. ns.SpotSkinText(chosen) .. "|r", 1, true), "its second line says what the skins of the place give")
	for index = 1, math.min(3, #chosen.rows) do
		local creature = chosen.rows[index].creature
		EQUAL(window.rows[index].material:GetText(), C.dim .. L.material .. ":|r " .. C.leather .. ns.SkinText(creature, 2) .. "|r", "row " .. index .. " says what its creature's skin gives")
	end
	WOW_STUB.Run(icon, "OnClick", "LeftButton")
	skill(before)
end)

TEST("the tooltip of a beast in the world says what its skin gives", function()
	local before = skill(400)
	local recorded = nil
	for id, creature in pairs(ns.creatures) do
		if ns.Skins[id] and #ns.Skins[id] >= 2 and not creature.discovered and not recorded and creature.required then
			recorded = creature
		end
	end
	CHECK(recorded ~= nil, "a creature with several results")
	GameTooltip.lines = {}
	for _, handler in ipairs(WOW_STUB.tooltipPostCalls) do
		handler(GameTooltip, { guid = "Creature-0-1-0-0-" .. recorded.id })
	end
	local found = false
	for _, line in ipairs(GameTooltip.lines) do
		if line[1] == L.material then
			found = true
			EQUAL(line[2], ns.SkinText(recorded, 3), "the three likeliest results with their chances")
		end
	end
	CHECK(found, "a line names what the skin gives")
	skill(before)
end)

TEST("find says where a leather comes from, the most of it first, and shows that map", function()
	local before = skill(300)
	CHECK(zoneNamed("Un'Goro Crater") ~= nil, "Un'Goro is on the map")

	WorldMapFrame:Hide()
	local from = #WOW_STUB.chat
	WOW_STUB.Slash("find light")
	local lines = said(from)
	local found, what, note = ns.FindSkins("light")
	EQUAL(what, "Light Leather", "a leather by the name of its tier")
	EQUAL(note, nil, "nothing unusual had to be counted")
	CHECK(#found > 8, "more zones than are listed")
	EQUAL(lines[1], SAID .. L.find.heading:format("Light Leather"), "a heading names what was looked for")
	for index = 1, 8 do
		local zone = found[index]
		EQUAL(lines[1 + index], SAID .. L.find.line:format(index, ns.ZoneLink(zone.mapID, zone.name), math.floor(zone.percent + 0.5), levels(zone), ns.Areas(zone.areas)), "zone " .. index .. " as ranked")
	end
	EQUAL(lines[10], SAID .. L.find.more:format(#found - 8), "how many more zones there are")
	EQUAL(lines[11], SAID .. L.find.showing:format(found[1].name), "and that the best of them is shown")
	EQUAL(#lines, 11, "nothing else")
	CHECK(WorldMapFrame:IsShown(), "the map is open")
	EQUAL(WorldMapFrame:GetMapID(), found[1].mapID, "on the best zone")
	for index = 1, #found do
		local zone = found[index]
		CHECK(zone.areas >= 1 and zone.percent > 0 and zone.percent <= 100, "each zone has its share and its areas")
		CHECK(zone.low and zone.high and zone.low <= zone.high, "and the levels of the creatures that give it")
		CHECK(zone.plenty > 0, "and something to rank by")
		if index > 1 then
			CHECK(found[index - 1].plenty >= zone.plenty, "ranked by how much of it the zones give")
		end
	end
	CHECK(found[1].low >= 1 and found[1].high <= 20, "Light Leather comes from beasts of the first levels")

	from = #WOW_STUB.chat
	WOW_STUB.Slash("buscar ligero")
	lines = said(from)
	EQUAL(lines[1], SAID .. L.find.heading:format("Light Leather"), "the Spanish word for the tier finds the same leather")
	EQUAL(lines[2], SAID .. L.find.line:format(1, ns.ZoneLink(found[1].mapID, found[1].name), math.floor(found[1].percent + 0.5), levels(found[1]), ns.Areas(found[1].areas)), "in the same order")

	local rugged = ns.FindSkins("rugged")
	CHECK(#rugged > 0 and rugged[1].low >= 40, "Rugged Leather comes from beasts of level 40 and up")
	local scales, scalesWhat = ns.FindSkins("scale")
	CHECK(#scales > 0, "part of a name finds every item so called")
	EQUAL(scalesWhat, L.find.several:format(17, "scale"), "and counts them instead of joining seventeen names")
	from = #WOW_STUB.chat
	WOW_STUB.Slash("find scale")
	lines = said(from)
	EQUAL(lines[1], SAID .. L.find.heading:format(L.find.several:format(17, "scale")), "the heading gives the count, not seventeen names")
	CHECK(#lines[1] < 200, "and is short enough for a line of chat")
	EQUAL(lines[2], SAID .. L.find.line:format(1, ns.ZoneLink(scales[1].mapID, scales[1].name), math.floor(scales[1].percent + 0.5), levels(scales[1]), ns.Areas(scales[1].areas)), "then the zones")
	skill(before)
end)

TEST("find counts elites where only they give a thing, and everything when none is skinnable yet", function()
	local before = skill(300)
	local ungoro = zoneNamed("Un'Goro Crater")
	local found, what, note = ns.FindSkins("devilsaur")
	EQUAL(what, "Devilsaur Leather", "an item by part of its name")
	EQUAL(note, L.find.elites, "only elite beasts give it")
	EQUAL(#found, 1, "in one zone")
	EQUAL(found[1].mapID, ungoro, "Un'Goro")
	EQUAL(found[1].low, 54, "from level 54")
	EQUAL(found[1].high, 56, "to 56")
	EQUAL(found[1].areas, 6, "in six areas")
	EQUAL(math.floor(found[1].percent + 0.5), 71, "seven skins in ten there give it")
	local placed = 0
	for _, spot in ipairs(ns.zones[ungoro].spots) do
		for _, row in ipairs(spot.rows) do
			if row.creature.name:find("Devilsaur", 1, true) then
				placed = placed + 1
				EQUAL(row.creature.flags, 2, "every devilsaur is an elite")
			end
		end
	end
	CHECK(placed > 0, "the devilsaurs are placed")
	skill(100)
	found, what, note = ns.FindSkins("devilsaur")
	EQUAL(note, L.find.locked, "nothing that gives it is within a skill of 100")
	EQUAL(found[1].name, "Un'Goro Crater", "and it is still said where")
	EQUAL(math.floor(found[1].percent + 0.5), 71, "with the same numbers")

	WorldMapFrame:Hide()
	local from = #WOW_STUB.chat
	WOW_STUB.Slash("find devilsaur")
	local lines = said(from)
	EQUAL(lines[1], SAID .. L.find.heading:format("Devilsaur Leather"), "the heading")
	EQUAL(lines[2], SAID .. L.find.locked, "then the line that says what had to be counted")
	EQUAL(lines[3], SAID .. L.find.line:format(1, ns.ZoneLink(ungoro, "Un'Goro Crater"), 71, L.levelRange:format(54, 56), ns.Areas(6)), "the zone")
	EQUAL(lines[4], SAID .. L.find.showing:format("Un'Goro Crater"), "and that its map is shown")
	EQUAL(#lines, 4, "nothing else")
	EQUAL(WorldMapFrame:GetMapID(), ungoro, "the map is on Un'Goro")

	WorldMapFrame:Hide()
	from = #WOW_STUB.chat
	WOW_STUB.Slash("find core")
	lines = said(from)
	EQUAL(lines[1], SAID .. L.find.heading:format("Core Leather"), "an item the data knows")
	EQUAL(lines[2], SAID .. L.find.nowhere:format("Core Leather"), "that no beast on any map gives")
	EQUAL(#lines, 2, "and no zone")
	CHECK(not WorldMapFrame:IsShown(), "no map was opened for it")

	from = #WOW_STUB.chat
	WOW_STUB.Slash("find zzz")
	lines = said(from)
	EQUAL(lines[1], SAID .. L.find.none:format("zzz"), "a name nothing answers to")
	EQUAL(#lines, 1, "and one line only")
	skill(before)
end)

TEST("find knows an item by the name the client shows, whatever its accents or its case", function()
	local before = skill(300)
	local names = WOW_STUB.itemNames
	EQUAL(ns.ItemName(2318), "Light Leather", "until the client says otherwise, the English name")
	names[15417], names[15408] = "Cuero de demoniosaurio", "Escama de escórpido pesada"
	EQUAL(ns.ItemName(15417), "Cuero de demoniosaurio", "the client's name, in the character's language")
	EQUAL(ns.ItemName(999), "999", "an item the data does not know")
	EQUAL(ns.ItemName(4234), "Heavy Leather", "an item the client has not named yet: the English name stands in")
	names[4234] = "Cuero pesado"
	EQUAL(ns.ItemName(4234), "Cuero pesado", "and it is asked again, and not remembered as English")
	local found, what = ns.FindSkins("DEMONIOSAURIO")
	EQUAL(what, "Cuero de demoniosaurio", "found by that name, in any case")
	EQUAL(found[1].name, "Un'Goro Crater", "in Un'Goro")
	found, what = ns.FindSkins("escorpido pesada")
	EQUAL(what, "Escama de escórpido pesada", "found without the accent")
	found, what = ns.FindSkins("ESCÓRPIDO")
	EQUAL(what, "Escama de escórpido pesada", "and with it typed, in capitals")
	EQUAL(#what, 27, "the name as the client shows it, its accented letter whole")
	WorldMapFrame:Hide()
	local from = #WOW_STUB.chat
	WOW_STUB.Slash("buscar demoniosaurio")
	local lines = said(from)
	EQUAL(lines[1], SAID .. L.find.heading:format("Cuero de demoniosaurio"), "the lookup names it as the client does")
	EQUAL(lines[2], SAID .. L.find.elites, "the note that only elites give it")
	EQUAL(lines[4], SAID .. L.find.showing:format("Un'Goro Crater"), "and shows where it comes from")
	EQUAL(#lines, 4, "nothing else")

	names[15417], names[15408], names[4234] = nil, nil, nil
	EQUAL(ns.ItemName(15417), "Cuero de demoniosaurio", "a name the client has told is kept")
	skill(before)
end)

TEST("small letters are made without touching an accented name", function()
	local name = "Dragón Ábaco Ñu"
	EQUAL(ns.Lower(name), "dragón Ábaco Ñu", "the capitals of the alphabet are lowered, and only those")
	EQUAL(#ns.Lower(name), #name, "and no accented letter loses a byte")
end)

TEST("once the character is in, the client is asked for the name of every item", function()
	WOW_STUB.Tick(6, 6)
	local asked = {}
	for _, itemID in ipairs(WOW_STUB.itemRequests) do
		asked[itemID] = (asked[itemID] or 0) + 1
	end
	for itemID in pairs(ns.Items) do
		CHECK(asked[itemID], "item " .. itemID .. " was asked for")
	end
end)

TEST("a right click on the map's button switches the icons off and on, and leaves the settings shut", function()
	OPEN_MAP(ns.zoneIDs[1])
	local toggle = MAP_BUTTON()
	local answers = {}
	for _, name in ipairs(toggle.clicks) do
		answers[name] = true
	end
	CHECK(answers.LeftButtonUp and answers.RightButtonUp, "the button answers both mouse buttons")
	local asked = WOW_STUB.options.opened
	local shown = #WOW_STUB.MapIcons()
	CHECK(shown > 0, "and the icons are on the map")

	local from = #WOW_STUB.chat
	WOW_STUB.Run(toggle, "OnClick", "RightButton")
	EQUAL(ns.db.mapIcons, false, "off")
	EQUAL(#WOW_STUB.MapIcons(), 0, "and gone from the map")
	EQUAL(said(from)[1], C.accent .. L.title .. ":|r " .. L.chat.mapHidden, "said in chat")
	EQUAL(WOW_STUB.options.opened, asked, "the settings were not asked for")
	WOW_STUB.Run(toggle, "OnClick", "RightButton")
	EQUAL(ns.db.mapIcons, true, "and on again")
	EQUAL(#WOW_STUB.MapIcons(), shown, "back on the map")
	CHECK(WOW_STUB.chat[#WOW_STUB.chat]:find(L.chat.mapShown, 1, true), "said in chat")
	EQUAL(WOW_STUB.options.opened, asked, "nor then")
	WOW_STUB.Run(toggle, "OnClick", "LeftButton")
	EQUAL(WOW_STUB.options.opened, asked + 2, "a left click opens the add-on's page in the game's options")
	EQUAL(WOW_STUB.options.lastOpened, WOW_STUB.options.addonCategory.ID, "that page, and no other")
	-- The page is the client's own window: the add-on shows and hides nothing on the map for it.
	CHECK(WorldMapFrame:IsShown(), "and the map stays as it was")

	WOW_STUB.Run(toggle, "OnEnter")
	EQUAL(GameTooltip.anchor, "ANCHOR_NONE", "the tooltip is placed by hand, as Questie's")
	EQUAL(GameTooltip.lines[1][1], L.title, "named after the add-on")
	local click, rightClick, control = false, false, false
	for _, line in ipairs(GameTooltip.lines) do
		click = click or line[1] == L.button.click
		rightClick = rightClick or line[1] == L.button.rightClick
		control = control or line[1] == L.button.controlClick
	end
	CHECK(click, "says what a click does")
	CHECK(rightClick, "and what a right click does")
	CHECK(control, "and what Control with a click does")
	WOW_STUB.Run(toggle, "OnLeave")
end)

TEST("the game's options close by themselves: the add-on has no settings window of its own to close", function()
	OPEN_MAP(ns.zoneIDs[1])
	-- The details window of a place is the add-on's, and is listed as any window is; nothing of
	-- the settings is: their page is the client's own.
	local listed = {}
	for _, entry in ipairs(UISpecialFrames) do
		local name = type(entry) == "string" and entry or (entry.GetName and entry:GetName())
		listed[#listed + 1] = tostring(name)
	end
	for _, name in ipairs(listed) do
		CHECK(name ~= "SkinForeverSettings", "no settings window of the add-on's is among the windows that close on Escape: " .. name)
	end
	local details = rawget(_G, "SkinForeverDetails")
	if details and details:IsShown() then
		EQUAL(WOW_STUB.Escape(), details, "Escape closes the details window, and")
	end
	EQUAL(WOW_STUB.Escape(), nil, "then finds nothing else of the add-on's to close")
	CHECK(WorldMapFrame:IsShown(), "and the map itself stays open")
end)

TEST("the beasts added to the data: bosses at their level, and the families the first data left out", function()
	local highest, dragons = 0, 0
	for _, creature in pairs(ns.creatures) do
		highest = math.max(highest, creature.high)
		local boss = ({ Taerar = true, Emeriss = true, Lethon = true, Ysondre = true })[creature.name]
		if boss then
			dragons = dragons + 1
			EQUAL(creature.level, 63, creature.name .. " is a level 63 boss, as the client has it")
		end
	end
	EQUAL(highest, 63, "no creature stands at a level beyond 63")
	EQUAL(dragons, 4, "the four dragons of the emerald dream are in the data")
	local placed = placedCreatures()
	CHECK(count(placed) > 650, "more than 650 creatures are placed on the maps")
	CHECK(placed[898] ~= nil, "Nightbane Worgen is placed")
	EQUAL(ns.creatures[898].model, 657, "and has a model")
	-- Spiders, crabs, vultures and owls are not among them: in WoW Forever they cannot be skinned.
	for _, family in ipairs({ "Bat", "Crocolisk", "Turtle", "Hyena", "Scorpid" }) do
		local some = 0
		for id in pairs(placed) do
			if ns.creatures[id].family == family then
				some = some + 1
			end
		end
		CHECK(some > 0, family .. "s are placed")
	end
	local moonglade = zoneNamed("Moonglade")
	CHECK(moonglade ~= nil and #ns.zones[moonglade].spots > 0, "Moonglade has its areas")
end)
