-- What 2.8.0 adds: the find box in the settings, the line said on entering a zone, where to learn
-- the next rank of Skinning, and sharing a place.
local W, ns = WOW_STUB.world, NS
local L = ns.L

local SAID = ns.C.accent .. L.title .. ":|r " -- what the add-on prints begins with this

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

-- The leathers of a zone as its line names them: of the areas the character can skin, and where
-- there are none, of every area.
local function Leathers(mapID)
	local within, all = {}, {}
	for _, spot in ipairs(ns.zones[mapID].spots) do
		for _, row in ipairs(spot.rows) do
			local tier = row.creature.tier
			if tier then
				all[tier] = true
				if row.status ~= "locked" then
					within[tier] = true
				end
			end
		end
	end
	local set = next(within) and within or all
	local names = {}
	for _, tier in ipairs(ns.TIERS) do
		if set[tier] then
			names[#names + 1] = L.leather[tier]
		end
	end
	return #names > 0 and ": " .. table.concat(names, ", ") or ""
end

TEST("the find box in the settings looks a name up as /skinf where does, and gives the keyboard back", function()
	local before = skill(300)
	local panel = PANEL()
	local box = panel.find
	EQUAL(box.autoFocus, false, "the box never takes the keyboard by itself")
	EQUAL(box.maxLetters, 60, "and takes no more letters than a line of chat has room for")
	CHECK(box.instructions:IsShown(), "and says what to write while it is empty")
	EQUAL(box.instructions:GetText(), L.panel.findHint, "a beast, a zone or a leather")
	EQUAL(panel.findButton:GetText(), L.panel.find, "the button beside it is named for what it does")

	-- A name with spaces round it, asked for by Enter: what the command prints for the name alone.
	box:SetText("  boar  ")
	box:SetFocus()
	WorldMapFrame:Hide()
	local from = #WOW_STUB.chat
	WOW_STUB.Run(box, "OnEnterPressed")
	local byBox = said(from)
	CHECK(#byBox >= 3, "the lookup answered")
	CHECK(not box:HasFocus(), "and the keyboard is back with the game")
	EQUAL(box:GetText(), "  boar  ", "what was written is left as it was, to be changed")
	WorldMapFrame:Hide()
	from = #WOW_STUB.chat
	WOW_STUB.Slash("where boar")
	local byCommand = said(from)
	EQUAL(#byBox, #byCommand, "as many lines as the command prints for that name")
	for index = 1, #byBox do
		EQUAL(byBox[index], byCommand[index], "line " .. index .. ": the same as the command's")
	end

	box:SetText("   ")
	from = #WOW_STUB.chat
	WOW_STUB.Run(box, "OnEnterPressed")
	EQUAL(#said(from), 1, "nothing but spaces written: one line")
	EQUAL(said(from)[1], SAID .. L.find.ask, "saying what can be looked up")

	box:SetText("Durotar")
	WOW_STUB.Run(box, "OnEditFocusLost")
	CHECK(not box.instructions:IsShown(), "the what-to-write is gone once something is written")
	box:SetText("")
	WOW_STUB.Run(box, "OnEditFocusLost")
	CHECK(box.instructions:IsShown(), "and back when the box is emptied")
	box:SetText("Durotar")
	from = #WOW_STUB.chat
	WOW_STUB.Run(panel.findButton, "OnClick")
	EQUAL(said(from)[1], SAID .. L.find.zoneHeading:format("Durotar"), "the button beside the box asks for what the box holds, as it was written")

	WOW_STUB.Run(box, "OnEnter")
	local explained = false
	for _, line in ipairs(GameTooltip.lines) do
		if line[1] == L.panel.hints.find then
			explained = true
		end
	end
	CHECK(explained, "the box explains itself to the mouse")
	WOW_STUB.Run(box, "OnLeave")
	skill(before)
end)

TEST("entering a zone says in chat its areas within the skill and the leather there, once, and nothing where there are none", function()
	local before = skill(300)
	local panel = PANEL()
	-- From a map that has no areas, so that every zone below is entered afresh.
	WOW_STUB.Zone(2600, 0.5, 0.5)
	-- Two zones with areas: the first with many, and the next one.
	local first, second = nil, nil
	for _, mapID in ipairs(ns.zoneIDs) do
		if #ns.zones[mapID].spots > 10 then
			first = first or mapID
		elseif first then
			second = mapID
		end
		if second then
			break
		end
	end
	CHECK(first ~= nil and second ~= nil, "two zones with areas")
	EQUAL(ns.db.announce, true, "on unless switched off")
	EQUAL(panel.announce:GetChecked(), true, "and the switch says so")

	local from = #WOW_STUB.chat
	WOW_STUB.Zone(first, 0.5, 0.5)
	local lines = said(from)
	EQUAL(#lines, 1, "one line")
	-- What it says, counted again here by hand.
	local within, total = 0, #ns.zones[first].spots
	for _, spot in ipairs(ns.zones[first].spots) do
		if spot.skinnable > 0 then
			within = within + 1
		end
	end
	local link = ns.ZoneLink(first, ns.ZoneDisplayName(first))
	local expected
	if within > 0 then
		expected = L.zone.entered:format(link, within, total)
	else
		expected = L.zone.enteredNone:format(link, total)
	end
	EQUAL(lines[1], SAID .. expected .. Leathers(first) .. ".", "its areas within the skill, and the leather of the areas it can skin")
	CHECK(#lines[1] < 255, "and it fits in a line of chat")
	CHECK(lines[1]:find("|Hskinf:zone:" .. first .. "|h", 1, true), "the zone's name is a link to its map")

	from = #WOW_STUB.chat
	WOW_STUB.Zone(2600, 0.5, 0.5)
	EQUAL(#said(from), 0, "nothing for a map that has no areas")
	WOW_STUB.Zone(second, 0.5, 0.5)
	EQUAL(#said(from), 1, "and one line again for the next zone")
	EQUAL(said(from)[1], SAID .. ns.ZoneLine(second), "that zone's own line")
	CHECK(said(from)[1] ~= lines[1], "its own, not the one before")

	panel.announce:SetChecked(false)
	WOW_STUB.Run(panel.announce, "OnClick")
	EQUAL(ns.db.announce, false, "the switch is saved")
	from = #WOW_STUB.chat
	WOW_STUB.Zone(first, 0.5, 0.5)
	EQUAL(#said(from), 0, "nothing with the switch off")
	panel.announce:SetChecked(true)
	WOW_STUB.Run(panel.announce, "OnClick")
	EQUAL(ns.db.announce, true, "and back on")

	skill(nil)
	from = #WOW_STUB.chat
	WOW_STUB.Zone(second, 0.5, 0.5)
	lines = said(from)
	EQUAL(#lines, 1, "without Skinning, still one line")
	EQUAL(lines[1], SAID .. L.zone.enteredUnlearned:format(ns.ZoneLink(second, ns.ZoneDisplayName(second)), #ns.zones[second].spots) .. Leathers(second) .. ".",
		"the areas there are, for when it is learned, and what they give")
	skill(before)
end)

TEST("where trainer says what the next rank takes and lists the character's trainers, each a link to the place it stands", function()
	local before, faction, spells = W.player.skill, W.player.faction, W.spells
	ns.toldTraining = true -- the line about a rank that can be learned is another scenario's
	W.spells = { [8615] = true, [8619] = true, [8620] = true }
	skill(150)
	W.player.faction = "Horde"
	WorldMapFrame:Hide()
	local from = #WOW_STUB.chat
	WOW_STUB.Slash("where trainer")
	local lines = said(from)
	EQUAL(lines[1], SAID .. L.find.trainerNextLevel:format(150, L.rank[8620], L.rank[10769], 200, 35), "the rank next to learn, and what it takes")
	EQUAL(lines[2], SAID .. L.find.trainerList, "then how to read the list")

	-- Counted again here from the table: the places its trainers of the character's side stand in.
	local mine, theirs, expected = 0, 0, {}
	for _, entry in pairs(ns.Trainers) do
		for _, place in ipairs(entry[4]) do
			if entry[3] == "H" then
				mine = mine + 1
				expected[#expected + 1] = ns.PlaceLink(place[1], place[2], place[3],
					entry[1] .. ", " .. L.place:format(ns.ZoneDisplayName(place[1]), place[2] * 100 + 0.5, place[3] * 100 + 0.5))
			else
				theirs = theirs + 1
			end
		end
	end
	CHECK(mine >= 3 and theirs >= 3, "the table has trainers on both sides")
	EQUAL(#lines, 2 + mine + 1, "a line a trainer of the character's side, then the count of the others")
	EQUAL(lines[#lines], SAID .. L.find.trainerHidden:format(theirs), "how many of the other side are left out")
	local lastZone = ""
	for index = 1, mine do
		local number, link = lines[2 + index]:sub(#SAID + 1):match("^(%d+)%. (.+)$")
		EQUAL(number, tostring(index), "line " .. index .. " is numbered in order")
		local wanted = false
		for _, candidate in ipairs(expected) do
			if candidate == link then
				wanted = true
			end
		end
		CHECK(wanted, "line " .. index .. " is the link to where a trainer of the character's side stands")
		CHECK(#lines[2 + index] < 255, "line " .. index .. " fits in a line of chat")
		local text = link:match("|h%[([^%]]+)%]|h")
		local zone = text and text:match(", (.+) %(%d+, %d+%)$")
		CHECK(zone ~= nil, "line " .. index .. " names the trainer, the zone and the point")
		CHECK(zone ~= nil and zone >= lastZone, "the zones in alphabetical order")
		lastZone = zone or lastZone
		local mapID, x, y = link:match("|Hworldmap:(%d+):(%d+):(%d+)|h%[")
		CHECK(mapID and x and y, "line " .. index .. ": a link of the client's own kind for a place")
	end
	CHECK(not WorldMapFrame:IsShown(), "and no map is opened: the links are the way there")

	-- A zone named: its trainers of the character's side, and nothing of the others.
	from = #WOW_STUB.chat
	WOW_STUB.Slash("trainer mulgore")
	lines = said(from)
	EQUAL(#lines, 3, "the two headings and one trainer")
	local place = ns.Trainers[6290][4][1]
	CHECK(lines[3]:find("[" .. ns.Trainers[6290][1] .. ", " .. L.place:format(ns.ZoneDisplayName(place[1]), place[2] * 100 + 0.5, place[3] * 100 + 0.5) .. "]", 1, true),
		"the one who stands there, by name and place")
	from = #WOW_STUB.chat
	WOW_STUB.Slash("where trainer zzz")
	EQUAL(said(from)[1], SAID .. L.find.trainerNoZone:format("zzz"), "a zone no trainer stands in")

	-- Of the other side there: listed all the same, rather than nothing.
	W.player.faction = "Alliance"
	from = #WOW_STUB.chat
	WOW_STUB.Slash("trainer mulgore")
	EQUAL(#said(from), 3, "where only the other side has a trainer, that one is listed")

	-- Without the client's word for a side: every trainer is the character's.
	W.player.faction = nil
	from = #WOW_STUB.chat
	WOW_STUB.Slash("where trainer")
	EQUAL(#said(from), 2 + mine + theirs, "with no side known, every trainer is listed")

	W.player.faction = "Horde"
	W.spells = { [8615] = true, [8619] = true, [8620] = true, [10769] = true }
	skill(300)
	from = #WOW_STUB.chat
	WOW_STUB.Slash("where trainer")
	EQUAL(said(from)[1], SAID .. L.find.trainerAll:format(300), "with every rank learned, that is said")

	W.spells = { [8615] = true, [8619] = true }
	skill(120)
	from = #WOW_STUB.chat
	WOW_STUB.Slash("where trainer")
	EQUAL(said(from)[1], SAID .. L.find.trainerNextSkill:format(120, L.rank[8619], L.rank[8620], 125), "a rank that asks for skill only")

	W.spells = {}
	skill(nil)
	from = #WOW_STUB.chat
	WOW_STUB.Slash("instructor")
	lines = said(from)
	EQUAL(lines[1], SAID .. L.find.noSkill, "without Skinning, that is said first")
	EQUAL(lines[2], SAID .. L.find.trainerFirst:format(L.rank[8615]), "and that a trainer teaches the first rank")

	W.player.skill, W.player.faction, W.spells = before, faction, spells
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
end)

TEST("the chat says once that a rank can be learned, the moment it can be", function()
	local before, spells, level = W.player.skill, W.spells, W.player.level
	ns.toldTraining = nil
	W.spells = { [8615] = true, [8619] = true }
	skill(124)
	local from = #WOW_STUB.chat
	-- One point more, and Expert Skinning can be learned.
	skill(125)
	EQUAL(#said(from), 1, "one line")
	EQUAL(said(from)[1], SAID .. L.chat.canTrain:format(L.rank[8620]), "naming the rank")
	-- Not again at the next point, nor on a refresh.
	skill(126)
	ns.ApplySettings()
	EQUAL(#said(from), 1, "and not again")

	-- Artisan Skinning asks for level 35 as well: nothing until the level is reached.
	ns.toldTraining = nil
	W.spells = { [8615] = true, [8619] = true, [8620] = true }
	W.player.level = 30
	skill(250)
	from = #WOW_STUB.chat
	skill(251)
	EQUAL(#said(from), 0, "nothing at level 30")
	WOW_STUB.Fire("PLAYER_LEVEL_UP", 31)
	EQUAL(#said(from), 0, "nor at 31")
	W.player.level = 35
	WOW_STUB.Fire("PLAYER_LEVEL_UP", 35)
	EQUAL(#said(from), 1, "one line at level 35")
	EQUAL(said(from)[1], SAID .. L.chat.canTrain:format(L.rank[10769]), "naming Artisan Skinning")

	-- The last rank learned: nothing more, whatever the skill.
	ns.toldTraining = nil
	W.spells = { [8615] = true, [8619] = true, [8620] = true, [10769] = true }
	skill(299)
	from = #WOW_STUB.chat
	skill(300)
	EQUAL(#said(from), 0, "nothing when every rank is learned")

	W.player.skill, W.spells, W.player.level = before, spells, level
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
end)

TEST("Shift with a right click on an icon puts the place into the chat box, as a link to it", function()
	local before = skill(300)
	local zone, chosen = nil, nil
	for _, mapID in ipairs(ns.zoneIDs) do
		for _, spot in ipairs(ns.zones[mapID].spots) do
			if spot.shown and spot.skinnable > 0 and ns.SpotSkinText(spot) then
				zone, chosen = mapID, spot
			end
		end
		if chosen then
			break
		end
	end
	CHECK(chosen ~= nil, "an area the character can skin, with skins on record")
	WOW_STUB.Zone(zone, 0.5, 0.5)
	OPEN_MAP(zone)
	local icon, pin = nil, nil
	for _, candidate in ipairs(WOW_STUB.MapIcons()) do
		if candidate.spot == chosen then
			icon = candidate
		end
	end
	for _, frame in ipairs(WOW_STUB.frames) do
		if frame.ring and frame.icon and frame:GetParent() == Minimap and frame.spot == chosen then
			pin = frame
		end
	end
	CHECK(icon ~= nil and pin ~= nil, "the area has an icon on the map and one on the minimap")
	-- What the line is: the place as a link of the client's own kind, and what the skins give.
	local place = L.place:format(ns.ZoneDisplayName(zone), chosen.x * 100 + 0.5, chosen.y * 100 + 0.5)
	local link = ns.PlaceLink(chosen.mapID, chosen.x, chosen.y, place)
	local line = L.share:format(link, ns.SpotSkinText(chosen))
	CHECK(line:find("|Hworldmap:" .. chosen.mapID .. ":" .. math.floor(chosen.x * 10000 + 0.5) .. ":" .. math.floor(chosen.y * 10000 + 0.5) .. "|h[" .. place .. "]", 1, true),
		"the link names the map and the point, in ten-thousandths of it")
	CHECK(not line:find("Skin Forever", 1, true), "and nothing of the add-on's own name: it is said to others")

	local opened, waypoint, quiet = #W.chatOpened, W.waypoint, #WOW_STUB.chat
	W.shiftDown = true
	WOW_STUB.Run(icon, "OnClick", "LeftButton")
	EQUAL(#W.chatOpened, opened, "a left click, Shift or not, opens the window")
	WOW_STUB.Run(icon, "OnClick", "RightButton")
	EQUAL(#W.chatOpened, opened + 1, "a right click with Shift puts a line into the chat box")
	EQUAL(W.chatOpened[#W.chatOpened], line, "the place as a link, and what the skins there give")
	EQUAL(W.waypoint, waypoint, "and puts no waypoint")
	EQUAL(#said(quiet), 0, "and nothing is said in chat: the line waits there for Enter")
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
	EQUAL(said(from)[1], SAID .. line, "said in chat, link and all")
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
	skill(before)
end)
