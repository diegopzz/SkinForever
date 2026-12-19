-- The world under the mouse: the tooltip of a node says what the add-on knows of it, and a node
-- found where the map has none is kept as a patch of its own.
local W, ns = WOW_STUB.world, NS
local L = ns.L

local function same(x1, y1, x2, y2)
	return math.abs(x1 - x2) < 0.00001 and math.abs(y1 - y2) < 0.00001
end

-- The game's tooltip over something, as the client fills it: its first line says what the mouse
-- is over. Returns how many lines the add-on added, and all of it as one text.
local function hover(text, owner)
	GameTooltip:Hide()
	GameTooltip:SetOwner(owner or WorldFrame, "ANCHOR_CURSOR")
	GameTooltipTextLeft1:SetText(text)
	GameTooltip:Show()
	local out = {}
	for _, line in ipairs(GameTooltip.lines) do
		out[#out + 1] = line[1] .. (line[2] or "")
	end
	return #GameTooltip.lines, table.concat(out, "\n")
end

-- The mouse leaves: the tooltip goes and is cleared.
local function unhover()
	GameTooltip:Hide()
	WOW_STUB.Run(GameTooltip, "OnTooltipCleared")
	GameTooltipTextLeft1:SetText("")
end

TEST("the tooltip of a node in the world says the skill it takes, what gathering gives and whether the character can gather it", function()
	local before = SKILL(100)
	SET_OPTION("learn", false) -- discoveries are the next scenario's
	local easy = NODES()[1]
	local hard = nil
	for index = #NODES(), 1, -1 do
		if NODES()[index].required > 100 then
			hard = NODES()[index]
			break
		end
	end
	CHECK(hard ~= nil, "a kind of node above skill 100 is in the data")
	local easyName, hardName = ns.NodeName(easy), ns.NodeName(hard)
	local count, text = hover(easyName)
	CHECK(count >= 5, "the block was added to the tooltip")
	CHECK(text:find(L.title, 1, true), "under the add-on's name")
	CHECK(text:find(ns.SkillName(), 1, true), "the profession, and the skill it takes: " .. easy.required)
	CHECK(text:find(tostring(easy.required), 1, true), "the number")
	CHECK(text:find(L.gives, 1, true), "the word for what it gives")
	CHECK(text:find(ns.LootText(easy, 3), 1, true), "and what gathering it gives")
	CHECK(text:find(L.profession.canGather, 1, true), "and that the character can gather it now")
	CHECK(text:find(L.skillUp.little, 1, true), "and that little skill is to be had from it, so far above it as the character is")
	local first = count
	-- Hidden and shown again for the same node before it is cleared: nothing is added twice.
	local again = hover(easyName)
	EQUAL(again, 0, "the same node is not added twice before the tooltip clears")
	unhover()
	count = hover(easyName)
	EQUAL(count, first, "after clearing, it is added again")

	unhover()
	local _, high = hover(hardName)
	CHECK(high:find(L.needSkill:format(hard.required - 100), 1, true), "how much more skill a harder node needs")
	CHECK(not high:find(L.profession.canGather, 1, true), "and not that it can be gathered")

	-- A name in another language is no node to this client: it shows nodes in its own.
	local spanish = ns.NodeNames and ns.NodeNames.esES and ns.NodeNames.esES[easy.id]
	if spanish and spanish ~= easyName then
		unhover()
		local lines = hover(spanish)
		EQUAL(lines, 0, "a name the client never shows names no node here")
	end

	-- Something that is no node; and a node's name where no node stands, as in an item's link in chat.
	unhover()
	local lines = hover("Some Boulder")
	EQUAL(lines, 0, "a thing the add-on knows nothing of")
	local chat = CreateFrame("Frame")
	unhover()
	lines = hover(easyName, chat)
	EQUAL(lines, 0, "the same name in a tooltip the world does not own adds nothing")

	-- Without the profession, that is said.
	unhover()
	SKILL(nil)
	local _, plain = hover(easyName)
	CHECK(plain:find(L.noSkill, 1, true), "said that the profession is not learned")
	CHECK(not plain:find(L.profession.canGather, 1, true), "and not that it can be gathered")
	unhover()
	SET_OPTION("learn", true)
	SKILL(before)
end)

TEST("a node the mouse passes over where the map has no patch of its kind nearby is saved where the character stands", function()
	local before = SKILL(100)
	EQUAL(ns.db.learn, true, "learning is on unless switched off")
	local zone = ns.zoneIDs[1]
	local node = NODE_IN(zone) -- the easiest kind of node the first zone has a patch of
	CHECK(node ~= nil, "the first zone has a patch of some kind of node")
	local spots = ns.zones[zone].spots
	-- Whether nothing of that kind is on the map within reach of (x, y).
	local function far(x, y)
		for _, spot in ipairs(spots) do
			for _, kindID in ipairs(spot.ids) do
				if kindID == node.id then
					local dx, dy = spot.x - x, spot.y - y
					if dx * dx + dy * dy <= 0.08 * 0.08 then
						return false
					end
				end
			end
		end
		return true
	end
	-- A place off the cell's edge, so that a step of a hundredth stays in the same cell; near
	-- enough to it that the next cell over is the same place; and one well away from both, still
	-- inside the map.
	local cell, px, py = 1 / 32, nil, nil
	for row = 0, 22 do
		for column = 0, 22 do
			local x, y = column * cell + 0.015, row * cell + 0.015
			if far(x, y) and far(x + 0.05, y) and far(x + 0.2, y + 0.2) then
				px, py = x, y
			end
		end
	end
	CHECK(px ~= nil, "a place with no patch of that kind nearby")

	WOW_STUB.Zone(zone, px, py)
	local count = #spots
	local from = #WOW_STUB.chat
	hover(node.name)
	EQUAL(#spots, count + 1, "a patch was added for it")
	local found = spots[#spots]
	CHECK(found.discovered, "marked as a discovery")
	CHECK(same(found.x, found.y, px, py), "where the character stands")
	EQUAL(found.ids[1], node.id, "of that kind")
	CHECK(found.shown, "within the skill, so it is shown")
	CHECK(ns.db.discoveries[node.id .. ":" .. zone .. ":" .. math.floor(px * 32) .. ":" .. math.floor(py * 32)] ~= nil, "saved under its cell of the zone")
	EQUAL(SAID(from)[#SAID(from)], L.discovered:format(node.name, ns.ZoneDisplayName(zone)), "reported in chat, as the client named it")
	OPEN_MAP(zone)
	CHECK(ICON_OF(found) ~= nil, "and it has an icon on the map")

	-- The same cell again, a step away: one patch.
	WOW_STUB.Zone(zone, px + 0.01, py + 0.01)
	unhover()
	from = #WOW_STUB.chat
	hover(node.name)
	EQUAL(#spots, count + 1, "the same cell keeps one patch")
	EQUAL(#SAID(from), 0, "and nothing is said")
	-- The next cell over, still within reach of the patch: the same place.
	WOW_STUB.Zone(zone, px + 0.05, py)
	unhover()
	hover(node.name)
	EQUAL(#spots, count + 1, "a step within reach of a known patch is no discovery")
	-- Standing at a patch the data has.
	local known = nil
	for _, spot in ipairs(spots) do
		if not spot.discovered then
			for _, kindID in ipairs(spot.ids) do
				if kindID == node.id then
					known = spot
				end
			end
		end
	end
	CHECK(known ~= nil, "the data has a patch of that kind here")
	WOW_STUB.Zone(zone, known.x, known.y)
	unhover()
	hover(node.name)
	EQUAL(#spots, count + 1, "a node at one of its known patches is no discovery")
	-- Well away from both: another one.
	WOW_STUB.Zone(zone, px + 0.2, py + 0.2)
	unhover()
	hover(node.name)
	EQUAL(#spots, count + 2, "and one more, well away")
	-- The kind keeps the name the client showed when it was found.
	EQUAL(ns.NodeName(node), node.name, "named as the client showed it")

	-- With learning switched off on the page, the mouse saves nothing; the save command does.
	SET_OPTION("learn", false)
	EQUAL(ns.db.learn, false, "the switch is off")
	local x, y = nil, nil
	for row = 0, 28 do
		for column = 0, 28 do
			local cx, cy = column * cell + 0.008, row * cell + 0.008
			if far(cx, cy) then
				x, y = cx, cy
			end
		end
	end
	CHECK(x ~= nil, "a third place")
	WOW_STUB.Zone(zone, x, y)
	unhover()
	count = #spots
	hover(node.name)
	EQUAL(#spots, count, "nothing is saved with learning off")
	from = #WOW_STUB.chat
	WOW_STUB.Slash("save")
	EQUAL(#spots, count + 1, "the save command puts it on the map")
	EQUAL(SAID(from)[1], L.discovered:format(node.name, ns.ZoneDisplayName(zone)), "and says so")
	from = #WOW_STUB.chat
	WOW_STUB.Slash("guardar")
	EQUAL(SAID(from)[1], L.discoverKnown, "again, it is already there")
	unhover()
	from = #WOW_STUB.chat
	WOW_STUB.Slash("save")
	EQUAL(SAID(from)[1], L.discoverNothing, "with nothing under the mouse")
	SET_OPTION("learn", true)
	SKILL(before)
end)

TEST("saved discoveries are put back on the map when the add-on loads, and a record of nothing is passed over", function()
	local saved = 0
	for _ in pairs(ns.db.discoveries) do
		saved = saved + 1
	end
	CHECK(saved >= 2, "there are saved discoveries")
	-- A record of a kind the data has not: it is not placed, and not counted.
	ns.db.discoveries.keptOut = { key = "keptOut", id = 99999999, mapID = ns.zoneIDs[1], x = 0.5, y = 0.5 }
	-- Leave the map as it is before the add-on has loaded anything, then load them again.
	local known = 0
	for _, zone in pairs(ns.zones) do
		local kept = {}
		for _, spot in ipairs(zone.spots) do
			if not spot.discovered then
				kept[#kept + 1] = spot
			else
				known = known + 1
			end
		end
		zone.spots = kept
	end
	EQUAL(known, saved, "as many discoveries were on the map as are saved")
	EQUAL(ns.LoadDiscoveries(), saved, "every saved discovery is placed again, and nothing more")
	local placed = 0
	for _, zone in pairs(ns.zones) do
		for _, spot in ipairs(zone.spots) do
			if spot.discovered then
				placed = placed + 1
				CHECK(ns.nodes[spot.ids[1]] ~= nil, "its kind is known")
			end
		end
	end
	EQUAL(placed, saved, "as that many patches on the map")
	ns.db.discoveries.keptOut = nil
	ns.ApplySettings()
end)
