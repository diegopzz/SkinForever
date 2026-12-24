-- Where things are: the lookups by name, the waypoint, the trainers, and the minimap from zone
-- to zone. The add-on's own words are used as typed, whatever its language.
local W, ns = WOW_STUB.world, NS
local L = ns.L

local HBD = LibStub("HereBeDragons-2.0")
local same = function(a, b)
	return math.abs(a - b) < 0.00001 and true or false
end

TEST("where a kind of node is found: the zones with the most patches first, and the map of the first opened", function()
	local before = SKILL(300)
	WorldMapFrame:Hide()
	local node = COMMON_NODE(2)
	CHECK(node ~= nil, "a kind of node is found in several zones")
	local word = ns.NodeName(node)
	local zones, nodes = ns.FindNodes(word)
	CHECK(zones ~= nil and #zones >= 2, "an easy kind of node is found in several zones")
	local from = #WOW_STUB.chat
	WOW_STUB.Slash("where " .. word)
	local lines = SAID(from)
	local kinds = 0
	for _ in pairs(nodes) do
		kinds = kinds + 1
	end
	if kinds == 1 then
		EQUAL(lines[1], L.find.oneKind:format(word), "one kind: where it is found")
	else
		EQUAL(lines[1], L.find.kinds:format(kinds, word), "several kinds answer to the word")
	end
	local listed = math.min(#zones, 8)
	for index = 1, listed do
		local zone = zones[index]
		EQUAL(lines[1 + index], L.find.placeLine:format(index, ns.ZoneLink(zone.mapID, zone.name), ns.Areas(zone.patches), zone.within), "zone " .. index .. ": its patches and how many are within the skill")
		CHECK(#lines[1 + index] < 255, "zone " .. index .. " fits in a line of chat")
		if index > 1 then
			CHECK(zones[index - 1].patches >= zone.patches, "the zones with the most patches come first")
		end
	end
	local at = 2 + listed
	if #zones > 8 then
		EQUAL(lines[at], L.find.more:format(#zones - 8), "the rest are counted")
		at = at + 1
	end
	EQUAL(lines[at], L.find.showing:format(zones[1].name), "and the map of the first is opened")
	EQUAL(#lines, at, "nothing more is said")
	EQUAL(WorldMapFrame:GetMapID(), zones[1].mapID, "on that zone")
	SKILL(before)
end)

TEST("a word that is the whole name of one kind of node names that kind alone", function()
	-- Where another kind's name holds it: "Peacebloom" is one herb and "Wilted Peacebloom" another.
	local short, long = nil, nil
	for _, node in ipairs(EVERY_KIND()) do
		for _, other in ipairs(EVERY_KIND()) do
			if node ~= other and ns.NodeName(other):find(ns.NodeName(node), 1, true) then
				if not short or node.id < short.id then
					short, long = node, other
				end
			end
		end
	end
	CHECK(short ~= nil, "the data has a kind whose name is part of another kind's")
	if short then
		local zones, nodes = ns.FindNodes(ns.NodeName(short))
		CHECK(zones ~= nil, "the kind is found by its name")
		local found = 0
		for kindID in pairs(nodes or {}) do
			found = found + 1
			EQUAL(kindID, short.id, "only " .. short.name .. " answers to its own name")
		end
		EQUAL(found, 1, "one kind answers")
		-- A part of a name still finds every kind that has it.
		local part = ns.NodeName(short):sub(1, 4)
		local _, others = ns.FindNodes(part)
		CHECK(others and others[short.id] ~= nil and others[long.id] ~= nil, "and a part of the name finds both " .. short.name .. " and " .. long.name)
	end
end)

TEST("where an item comes from: the share of gatherings that give it, and in how many patches", function()
	local before = SKILL(300)
	WorldMapFrame:Hide()
	-- An item whose name is neither a node's nor a zone's: those are asked for first.
	local itemID, name = nil, nil
	for id, candidate in pairs(ns.Items) do
		if not ns.FindNodes(candidate) and not ns.FindZones(candidate) and ns.FindLoot(candidate) then
			if not itemID or id < itemID then
				itemID, name = id, candidate
			end
		end
	end
	CHECK(itemID ~= nil, "an item whose name is no node's and no zone's")
	local found, what, note = ns.FindLoot(name)
	CHECK(found and #found > 0, "the item is given somewhere")
	EQUAL(note, nil, "within the skill, there is nothing to explain")
	local from = #WOW_STUB.chat
	WOW_STUB.Slash("buscar " .. name)
	local lines = SAID(from)
	EQUAL(lines[1], L.find.heading:format(what), "the heading names the item")
	for index = 1, math.min(#found, 8) do
		local zone = found[index]
		EQUAL(lines[1 + index], L.find.line:format(index, ns.ZoneLink(zone.mapID, zone.name), math.floor(zone.percent + 0.5), ns.Areas(zone.areas)),
			"zone " .. index .. ": its share and its patches")
		CHECK(#lines[1 + index] < 255, "zone " .. index .. " fits in a line of chat")
		if index > 1 then
			CHECK(found[index - 1].plenty >= zone.plenty, "the zones with the most of it come first")
		end
	end
	local at = 2 + math.min(#found, 8)
	if #found > 8 then
		EQUAL(lines[at], L.find.more:format(#found - 8), "the rest are counted")
		at = at + 1
	end
	EQUAL(lines[at], L.find.showing:format(found[1].name), "and the map of the first is opened")
	EQUAL(#lines, at, "nothing more is said")

	-- Without the profession, every node counts, and that is said.
	SKILL(nil)
	from = #WOW_STUB.chat
	WOW_STUB.Slash("where " .. name)
	lines = SAID(from)
	EQUAL(lines[1], L.find.heading:format(what), "the heading again")
	EQUAL(lines[2], L.find.locked, "said that everything is counted")
	SKILL(before)
end)

TEST("where a zone is: its patches by name, as a link that opens its map", function()
	local before = SKILL(100)
	WorldMapFrame:Hide()
	local zone = nil
	for _, mapID in ipairs(ns.zoneIDs) do
		local name = ns.ZoneDisplayName(mapID)
		if not ns.FindNodes(name) and ns.FindZones(name) then
			zone = mapID
			break
		end
	end
	CHECK(zone ~= nil, "a zone whose name is no node's")
	local found = ns.FindZones(ns.ZoneDisplayName(zone))
	local typed = ns.Lower(ns.ZoneDisplayName(zone))
	local from = #WOW_STUB.chat
	WOW_STUB.Slash("where " .. typed)
	local lines = SAID(from)
	EQUAL(lines[1], L.find.zoneHeading:format(typed), "the heading says what was looked for, as it was typed")
	for index = 1, #found do
		local entry = found[index]
		EQUAL(lines[1 + index], L.find.placeLine:format(index, ns.ZoneLink(entry.mapID, entry.name), ns.Areas(entry.patches), entry.within), "zone " .. index)
	end
	EQUAL(lines[2 + #found], L.find.showing:format(found[1].name), "and the map of the first is opened")
	EQUAL(#lines, 2 + #found, "nothing more is said")
	EQUAL(WorldMapFrame:GetMapID(), found[1].mapID, "on that zone")

	-- The zone's name in the line is a link of the add-on's own: the client hands it to the add-on
	-- when it is clicked, and the zone's map opens.
	local link = lines[2]:match("|H[^|]+|h")
	CHECK(link ~= nil and link == "|H" .. ns.profession.link .. ":zone:" .. found[1].mapID .. "|h", "to the first zone's map")
	local other = ns.zoneIDs[3]
	OPEN_MAP(other)
	CHECK(WorldMapFrame:GetMapID() ~= found[1].mapID, "the map is on another zone")
	SetItemRef(ns.profession.link .. ":zone:" .. zone)
	WOW_STUB.Tick(0.1, 2)
	EQUAL(WorldMapFrame:GetMapID(), zone, "following the link opens the zone's map")
	SKILL(before)
end)

TEST("where skill says where to raise it, and where the next kind of node lies", function()
	local before = SKILL(100)
	WorldMapFrame:Hide()
	local found, beyond = ns.FindSkill()
	CHECK(found and #found >= 1, "somewhere teaches")
	local from = #WOW_STUB.chat
	WOW_STUB.Slash("where skill")
	local lines = SAID(from)
	EQUAL(lines[1], L.find.skillHeading:format(100), "the heading, with the skill")
	local at = 2
	for index = 1, math.min(#found, 8) do
		local entry = found[index]
		local line = L.find.skillLine:format(index, ns.ZoneLink(entry.mapID, entry.name), ns.Areas(entry.patches))
		if entry.some > 0 then
			line = line .. L.find.skillSome:format(entry.best)
		end
		EQUAL(lines[at], line, "zone " .. index .. ": its teaching patches")
		CHECK(#lines[at] < 255, "zone " .. index .. " fits in a line of chat")
		at = at + 1
	end
	if #found > 8 then
		EQUAL(lines[at], L.find.more:format(#found - 8), "the rest are counted")
		at = at + 1
	end
	if beyond then
		EQUAL(lines[at], L.find.beyond:format(beyond.required, ns.ZoneLink(beyond.mapID, beyond.name), ns.NodeName(beyond.node)),
			"the zone where the lowest node out of reach lies")
		at = at + 1
	end
	EQUAL(lines[at], L.find.showing:format(found[1].name), "and the map of the first is opened")
	EQUAL(#lines, at, "nothing more is said")

	SKILL(nil)
	from = #WOW_STUB.chat
	WOW_STUB.Slash("donde habilidad")
	EQUAL(SAID(from)[1], L.find.noSkill, "without the profession there is nowhere to raise it")
	SKILL(before)
end)

TEST("a word that names nothing is said so; a plural is tried without its s; in combat no map opens", function()
	local before = SKILL(300)
	WorldMapFrame:Hide()
	local from = #WOW_STUB.chat
	WOW_STUB.Slash("where zzzquux")
	EQUAL(SAID(from)[1], L.find.none:format("zzzquux"), "nothing is called that")
	from = #WOW_STUB.chat
	WOW_STUB.Slash("where    ")
	EQUAL(SAID(from)[1], L.find.ask, "and with no word at all, what can be named")
	from = #WOW_STUB.chat
	WOW_STUB.Slash("where ab")
	EQUAL(SAID(from)[1], L.find.none:format("ab"), "a word too short to look up by names nothing")

	local node = NODES()[1]
	local word = ns.NodeName(node)
	if not ns.FindNodes(word .. "s") then
		local zones, nodes = ns.FindNodes(word:lower())
		CHECK(zones ~= nil, "the kind is found by its name")
		from = #WOW_STUB.chat
		WOW_STUB.Slash("where " .. word .. "s")
		local lines = SAID(from)
		local kinds = 0
		for _ in pairs(nodes) do
			kinds = kinds + 1
		end
		local tried = word:lower()
		if kinds == 1 then
			-- The heading names the kind as the data has it, with its capitals.
			EQUAL(lines[1], L.find.oneKind:format(ns.NodeName(node)), "the word without its s is looked up")
		else
			EQUAL(lines[1], L.find.kinds:format(kinds, tried), "the word without its s is looked up")
		end
		EQUAL(lines[#lines], L.find.showing:format(zones[1].name), "and answers")
	end

	-- In combat the client keeps its map closed: the zones are listed all the same.
	local nodeWord = NODES()[2].name
	WorldMapFrame:Hide()
	W.inCombat = true
	from = #WOW_STUB.chat
	WOW_STUB.Slash("where " .. nodeWord)
	local lines = SAID(from)
	CHECK(#lines >= 2, "the zones are listed")
	EQUAL(lines[#lines], L.chat.inCombat, "and then why no map opened")
	CHECK(not WorldMapFrame:IsShown(), "the map stays closed")
	W.inCombat = false
	SKILL(before)
end)

TEST("the kind command chooses the kind of node a route follows, by its name in any language", function()
	local before = SKILL(300)
	EQUAL(ns.db.routeMode, "off", "no route is on")
	local node = NODES()[#NODES()]
	local from = #WOW_STUB.chat
	WOW_STUB.Slash("kind " .. ns.NodeName(node))
	EQUAL(ns.db.routeKind, node.id, "kept as the number of the kind")
	EQUAL(SAID(from)[1], L.chat.kindChosen:format(ns.NodeName(node)), "and said which")
	local spanish = ns.NodeNames and ns.NodeNames.esES and ns.NodeNames.esES[node.id]
	if spanish then
		WOW_STUB.Slash("tipo auto")
		EQUAL(ns.db.routeKind, "auto", "back to the best available")
		WOW_STUB.Slash("tipo " .. spanish)
		EQUAL(ns.db.routeKind, node.id, "found again by its name in Spanish")
	end
	from = #WOW_STUB.chat
	WOW_STUB.Slash("kind no such thing")
	EQUAL(SAID(from)[1], L.find.none:format("no such thing"), "a word that names no kind")
	EQUAL(ns.db.routeKind, node.id, "leaves the choice as it was")
	WOW_STUB.Slash("kind")
	EQUAL(ns.db.routeKind, "auto", "with no word: the best available")
	SKILL(before)
end)

TEST("the waypoint command aims at the nearest patch shown that the character is not standing on", function()
	local before = SKILL(100)
	local zone = MIXED_ZONE() or ns.zoneIDs[1]
	local spot = ns.zones[zone].spots[1]
	WOW_STUB.Zone(zone, spot.x, spot.y)
	-- The character stands on the first patch: within twenty yards of it nothing else is
	-- chosen, so the nearest one beyond that is.
	local width, height = C_Map.GetMapWorldSize(zone)
	local nearest, best = nil, math.huge
	for _, candidate in ipairs(ns.zones[zone].spots) do
		if candidate.shown then
			local yards = ((candidate.x - spot.x) * width) ^ 2 + ((candidate.y - spot.y) * height) ^ 2
			if yards > 400 and yards < best then
				nearest, best = candidate, yards
			end
		end
	end
	CHECK(nearest ~= nil, "a patch is shown beyond twenty yards in this zone")
	W.waypoint, W.tracking = nil, false
	local from = #WOW_STUB.chat
	WOW_STUB.Slash("marcador")
	CHECK(W.waypoint ~= nil, "a waypoint is set")
	EQUAL(W.waypoint.mapID, zone, "in this zone")
	CHECK(W.waypoint.x == nearest.x and W.waypoint.y == nearest.y, "on the nearest patch not underfoot")
	EQUAL(W.tracking, true, "followed by the arrow")
	EQUAL(SAID(from)[1], L.waypointSet:format(ns.SpotKinds(nearest)[1], nearest.x * 100 + 0.5, nearest.y * 100 + 0.5), "said in chat")
	W.waypoint, W.tracking = nil, false
	WOW_STUB.Tick(0.6, 2)

	WOW_STUB.Zone(2600, 0.5, 0.5) -- a map the data has no patch in
	W.waypoint = nil
	from = #WOW_STUB.chat
	WOW_STUB.Slash("waypoint")
	EQUAL(W.waypoint, nil, "no waypoint there")
	EQUAL(SAID(from)[1], L.noSpot, "and that is said")
	SKILL(before)
end)

TEST("where trainer says what the next rank takes and lists the character's trainers that teach it, each a link to the place it stands", function()
	local before, faction, spells = W.player.skill, W.player.faction, W.spells
	ns.toldTraining = true -- the line about a rank that can be learned is another scenario's
	local ranks = ns.Ranks
	EQUAL(#ranks, 4, "four ranks, as every profession has")
	W.spells = { [ranks[1].spell] = true, [ranks[2].spell] = true, [ranks[3].spell] = true }
	SKILL(150)
	W.player.faction = "Horde"
	WorldMapFrame:Hide()
	local skillName = ns.SkillName()
	local from = #WOW_STUB.chat
	WOW_STUB.Slash("where trainer")
	local lines = SAID(from)
	if ranks[4].level > 0 then
		EQUAL(lines[1], L.find.trainerNextLevel:format(skillName, 150, L.rank[ranks[3].spell], L.rank[ranks[4].spell], ranks[4].need, ranks[4].level), "the rank next to learn, and what it takes")
	else
		EQUAL(lines[1], L.find.trainerNextSkill:format(skillName, 150, L.rank[ranks[3].spell], L.rank[ranks[4].spell], ranks[4].need), "the rank next to learn, and what it takes")
	end
	EQUAL(lines[2], L.find.trainerListRank:format(L.rank[ranks[4].spell]), "then how to read the list, and the rank it is for")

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
	-- Counted again here from the table: the places of the character's side's trainers that teach the rank.
	local mine, theirs, limited, expected = 0, 0, 0, {}
	for npcID, entry in pairs(ns.Trainers) do
		if entry[4] then
			limited = limited + 1
		end
		if Teaches(entry, ranks[4].spell) then
			for _, place in ipairs(entry[3]) do
				if entry[2] == "H" or entry[2] == "AH" then
					mine = mine + 1
					expected[#expected + 1] = ns.PlaceLink(place[1], place[2], place[3],
						ns.TrainerName(npcID, entry) .. ", " .. L.place:format(ns.ZoneDisplayName(place[1]), place[2] * 100 + 0.5, place[3] * 100 + 0.5))
				else
					theirs = theirs + 1
				end
			end
		end
	end
	CHECK(mine >= 2 and theirs >= 2, "the table has trainers on both sides")
	CHECK(limited > 0, "the table has trainers that teach some of the ranks only")
	EQUAL(#lines, 2 + mine + 1, "a line a trainer of the character's side that teaches the rank, then the count of the others")
	EQUAL(lines[#lines], L.find.trainerHidden:format(theirs), "how many of the other side are left out")
	local lastZone = ""
	for index = 1, mine do
		local number, link = lines[2 + index]:match("^(%d+)%. (.+)$")
		EQUAL(number, tostring(index), "line " .. index .. " is numbered in order")
		local wanted = false
		for _, candidate in ipairs(expected) do
			if candidate == link then
				wanted = true
			end
		end
		CHECK(wanted, "line " .. index .. " is the link to where a trainer of the character's side stands")
		CHECK(#lines[2 + index] < 255, "line " .. index .. " fits in a line of chat")
		local zone = link:match("|h%[([^%]]+)%]|h")
		zone = zone and zone:match(", (.+) %(%d+, %d+%)$")
		CHECK(zone ~= nil, "line " .. index .. " names the trainer, the zone and the point")
		CHECK(zone ~= nil and zone >= lastZone, "the zones in alphabetical order")
		lastZone = zone or lastZone
		local mapID, x, y = link:match("|Hworldmap:(%d+):(%d+):(%d+)|h%[")
		CHECK(mapID and x and y, "line " .. index .. ": a link of the client's own kind for a place")
	end
	CHECK(not WorldMapFrame:IsShown(), "and no map is opened: the links are the way there")

	-- A zone named: its trainers of the character's side that teach the rank, and nothing of the others.
	local counts, here, one = {}, {}, nil
	for npcID, entry in pairs(ns.Trainers) do
		for _, place in ipairs(entry[3]) do
			counts[place[1]] = (counts[place[1]] or 0) + 1
			if Teaches(entry, ranks[4].spell) then
				here[place[1]] = true
			end
		end
	end
	for _, mapID in ipairs(ns.zoneIDs) do
		if counts[mapID] == 1 and here[mapID] then
			one = mapID
			break
		end
	end
	CHECK(one ~= nil, "a zone with a single trainer, and one that teaches the rank")
	local word = ns.Lower(ns.ZoneDisplayName(one))
	local found = ns.FindTrainers(word, ranks[4].spell)
	local mineThere = 0
	for _, trainer in ipairs(found) do
		if trainer.mine then
			mineThere = mineThere + 1
		end
	end
	from = #WOW_STUB.chat
	WOW_STUB.Slash("trainer " .. word)
	lines = SAID(from)
	local listed = mineThere > 0 and mineThere or #found
	EQUAL(#lines, 2 + listed, "the two headings and the trainers of the character's side there")
	EQUAL(lines[3], L.find.trainerLine:format(1, ns.PlaceLink(found[1].mapID, found[1].x, found[1].y,
		found[1].name .. ", " .. L.place:format(found[1].zone, found[1].x * 100 + 0.5, found[1].y * 100 + 0.5))), "the one who stands there, by name and place")
	from = #WOW_STUB.chat
	WOW_STUB.Slash("where trainer zzz")
	EQUAL(SAID(from)[1], L.find.trainerNoZone:format("zzz"), "a zone no trainer stands in")

	-- A zone whose trainers teach other ranks only: said so, with the rank named.
	local elsewhere = nil
	for _, entry in pairs(ns.Trainers) do
		if not Teaches(entry, ranks[4].spell) then
			for _, place in ipairs(entry[3]) do
				if not here[place[1]] then
					elsewhere = ns.Lower(ns.ZoneDisplayName(place[1]))
				end
			end
		end
	end
	CHECK(elsewhere ~= nil, "a zone whose trainers teach other ranks only")
	from = #WOW_STUB.chat
	WOW_STUB.Slash("trainer " .. elsewhere)
	EQUAL(SAID(from)[1], L.find.trainerNoRankZone:format(elsewhere, L.rank[ranks[4].spell]), "a zone no trainer of the next rank stands in, though other trainers do")
	-- With the rank one of them teaches to be learned, that one is listed there.
	W.spells = {}
	SKILL(10)
	local first, own = ns.FindTrainers(elsewhere, ranks[1].spell), 0
	for _, trainer in ipairs(first) do
		if trainer.mine then
			own = own + 1
		end
	end
	from = #WOW_STUB.chat
	WOW_STUB.Slash("trainer " .. elsewhere)
	lines = SAID(from)
	EQUAL(lines[2], L.find.trainerListRank:format(L.rank[ranks[1].spell]), "and the list is of those that teach the first rank")
	EQUAL(#lines, 2 + (own > 0 and own or #first), "the character's trainers there that teach it")
	EQUAL(#ns.FindTrainers(elsewhere, ranks[4].spell), 0, "and none of those who stand there teaches the fourth rank")
	W.spells = { [ranks[1].spell] = true, [ranks[2].spell] = true, [ranks[3].spell] = true }
	SKILL(150)

	-- Of the other side there: listed all the same, rather than nothing.
	W.player.faction = "Alliance"
	from = #WOW_STUB.chat
	WOW_STUB.Slash("trainer " .. word)
	local alliance = ns.FindTrainers(word, ranks[4].spell)
	local mineAlliance = 0
	for _, trainer in ipairs(alliance) do
		if trainer.mine then
			mineAlliance = mineAlliance + 1
		end
	end
	EQUAL(#SAID(from), 2 + (mineAlliance > 0 and mineAlliance or #alliance), "the same rule for the other side")

	-- Without the client's word for a side: every trainer is the character's.
	W.player.faction = nil
	from = #WOW_STUB.chat
	WOW_STUB.Slash("where trainer")
	EQUAL(#SAID(from), 2 + mine + theirs, "with no side known, every trainer is listed")

	W.player.faction = "Horde"
	W.spells = {}
	for _, rank in ipairs(ranks) do
		W.spells[rank.spell] = true
	end
	SKILL(300)
	from = #WOW_STUB.chat
	WOW_STUB.Slash("where trainer")
	EQUAL(SAID(from)[1], L.find.trainerAll:format(skillName, 300), "with every rank learned, that is said")
	EQUAL(SAID(from)[2], L.find.trainerList, "and the list is of every trainer")

	W.spells = { [ranks[1].spell] = true, [ranks[2].spell] = true }
	SKILL(120)
	from = #WOW_STUB.chat
	WOW_STUB.Slash("where trainer")
	EQUAL(SAID(from)[1], L.find.trainerNextSkill:format(skillName, 120, L.rank[ranks[2].spell], L.rank[ranks[3].spell], ranks[3].need), "a rank that asks for skill only")
	for _, rank in ipairs(ranks) do
		CHECK(type(L.rank[rank.spell]) == "string" and L.rank[rank.spell] ~= "", "rank " .. rank.spell .. " is named in the strings")
	end

	W.spells = {}
	SKILL(nil)
	from = #WOW_STUB.chat
	WOW_STUB.Slash("instructor")
	lines = SAID(from)
	EQUAL(lines[1], L.find.noSkill, "without the profession, that is said first")
	EQUAL(lines[2], L.find.trainerFirst:format(L.rank[ranks[1].spell]), "and that a trainer teaches the first rank")

	W.player.skill, W.player.faction, W.spells = before, faction, spells
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
end)

TEST("the chat says once that a rank can be learned, the moment it can be", function()
	local before, spells, level = W.player.skill, W.spells, W.player.level
	local ranks = ns.Ranks
	ns.toldTraining = nil
	W.spells = { [ranks[1].spell] = true, [ranks[2].spell] = true }
	SKILL(124)
	local from = #WOW_STUB.chat
	-- One point more, and the third rank can be learned.
	SKILL(125)
	EQUAL(#SAID(from), 1, "one line")
	EQUAL(SAID(from)[1], L.chat.canTrain:format(L.rank[ranks[3].spell], ns.profession.command), "naming the rank")
	-- Not again at the next point, nor on a refresh.
	SKILL(126)
	ns.ApplySettings()
	EQUAL(#SAID(from), 1, "and not again")

	-- The last rank, where it asks for a character level as well: nothing until the level is reached.
	SKILL(249)
	ns.toldTraining = nil
	W.spells = { [ranks[1].spell] = true, [ranks[2].spell] = true, [ranks[3].spell] = true }
	W.player.level = ranks[4].level > 0 and ranks[4].level - 1 or 30
	local from = #WOW_STUB.chat
	SKILL(250)
	if ranks[4].level > 0 then
		EQUAL(#SAID(from), 0, "nothing below the level it asks")
		W.player.level = ranks[4].level
		WOW_STUB.Fire("PLAYER_LEVEL_UP", ranks[4].level)
		EQUAL(#SAID(from), 1, "one line at that level")
	else
		EQUAL(#SAID(from), 1, "it asks for no level: said the moment the skill is there")
	end
	EQUAL(SAID(from)[1], L.chat.canTrain:format(L.rank[ranks[4].spell], ns.profession.command), "naming the last rank")
	from = #WOW_STUB.chat
	SKILL(251)
	EQUAL(#SAID(from), 0, "and not at the next point")

	-- The last rank learned: nothing more, whatever the skill.
	ns.toldTraining = nil
	W.spells = {}
	for _, rank in ipairs(ranks) do
		W.spells[rank.spell] = true
	end
	SKILL(250)
	from = #WOW_STUB.chat
	SKILL(251)
	EQUAL(#SAID(from), 0, "nothing when every rank is learned")

	W.player.skill, W.spells, W.player.level = before, spells, level
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
end)

TEST("minimap icons follow the character from zone to zone, each at its patch and shown within reach", function()
	local before = SKILL(100)
	ns.db.minimap = true
	local function census(mapID)
		local mine, others = 0, 0
		for icon, data in pairs(ns.Pins.minimapPins) do
			if data.uiMapID == mapID then
				mine = mine + 1
				local x, y = HBD:GetZoneCoordinatesFromWorldInstance(data.x, data.y, data.instanceID, mapID)
				CHECK(x ~= nil and same(x, icon.spot.x) and same(y, icon.spot.y), "each icon is at its patch")
			else
				others = others + 1
			end
		end
		return mine, others
	end
	local zone = ns.zoneIDs[1]
	local spot = ns.zones[zone].spots[1]
	WOW_STUB.Zone(zone, spot.x, spot.y)
	WOW_STUB.Tick(2.2, 3)
	local mine, others = census(zone)
	EQUAL(mine, SHOWN_IN(zone), "one icon per shown patch of the zone")
	EQUAL(others, 0, "and none of any other zone")
	-- The library shows an icon while its patch lies within the minimap's reach of the character.
	local rectangle = W.zones[zone]
	for icon, data in pairs(ns.Pins.minimapPins) do
		if data.uiMapID == zone then
			local dx, dy = (icon.spot.x - spot.x) * rectangle.width, (icon.spot.y - spot.y) * rectangle.height
			local within = (dx * dx + dy * dy) ^ 0.5 <= 210
			EQUAL(icon:IsShown(), within, "shown exactly when within reach of the minimap")
		end
	end
	local other = ns.zoneIDs[3]
	WOW_STUB.Zone(other, 0.5, 0.5)
	mine, others = census(other)
	EQUAL(mine, SHOWN_IN(other), "after moving: the new zone's patches")
	EQUAL(others, 0, "and nothing left of the old one")
	local from = #WOW_STUB.chat
	WOW_STUB.Slash("minimapa")
	local left = 0
	for _ in pairs(ns.Pins.minimapPins) do
		left = left + 1
	end
	EQUAL(left, 0, "the command switches them off")
	CHECK(not ns.db.minimap, "and remembers it")
	EQUAL(SAID(from)[1], L.chat.minimapOff, "saying so")
	WOW_STUB.Slash("minimap")
	SKILL(before)
end)

TEST("a trainer that serves both sides is the character's own on either side", function()
	local places = 0
	for _, entry in pairs(ns.Trainers) do
		if entry[2] == "AH" then
			places = places + #entry[3]
		end
	end
	CHECK(places > 0, "the table has a trainer of both sides")
	local faction = W.player.faction
	for _, side in ipairs({ "Horde", "Alliance" }) do
		W.player.faction = side
		local mine = 0
		for _, trainer in ipairs(ns.FindTrainers("")) do
			if trainer.mine then
				mine = mine + 1
			end
		end
		local own = 0
		for _, entry in pairs(ns.Trainers) do
			if entry[2] == (side == "Horde" and "H" or "A") then
				own = own + #entry[3]
			end
		end
		EQUAL(mine, own + places, side .. ": its own trainers and those of both sides")
	end
	W.player.faction = faction
end)
