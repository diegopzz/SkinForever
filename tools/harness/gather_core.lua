-- Loading, settings, start-up, and the per-node skill judgement, on the add-on's own data.
-- The scenarios are the same for every gathering add-on: what differs is the data, which they
-- read from the add-on as it loads.
local W, ns = WOW_STUB.world, NS
local ADDON = WOW_STUB.addon
local SAVED = ns.profession.saved

TEST("the add-on and its libraries load", function()
	EQUAL(_G["SLASH_" .. ADDON:upper() .. "1"], ns.profession.commands[1], "the short command")
	EQUAL(_G["SLASH_" .. ADDON:upper() .. "2"], ns.profession.commands[2], "the long one")
	EQUAL(type(SlashCmdList[ADDON:upper()]), "function", "and what the client calls for them")
	CHECK(type(LibStub("HereBeDragons-Pins-2.0")) == "table", "pin library registered")
	CHECK(type(LibStub("HereBeDragons-2.0")) == "table", "map library registered")
	CHECK(ns.Pins ~= nil, "add-on found the pin library")
	EQUAL(ns.version, WOW_STUB.version, "version read from the add-on metadata")
	EQUAL(#WOW_STUB.chat, 0, "nothing is printed before login")
	EQUAL(ns.db, nil, "settings are not read before ADDON_LOADED")
	CHECK(ns.L.profession and ns.L.profession.command == ns.profession.commands[1], "the strings and the profession name the same command")
end)

TEST("settings load for this add-on only, and are validated", function()
	local lowest = NODES()[1].id
	_G[SAVED] = { routeStops = 99, filter = "bogus", routeMode = "kind", routeKind = "nonsense", iconAlpha = 7, iconScale = 9, discoveries = "no" }
	WOW_STUB.Fire("ADDON_LOADED", "SomeOtherAddOn")
	EQUAL(ns.db, nil, "another add-on's saved variables are ignored")
	WOW_STUB.Fire("ADDON_LOADED", ADDON)
	EQUAL(ns.db.enabled, true, "the default where nothing was saved")
	EQUAL(ns.db.iconScale, 2.3, "a size beyond the most is clamped to 230%")
	EQUAL(ns.db.routeStops, 12, "an out-of-range stop count is clamped")
	EQUAL(ns.db.filter, "within", "an unknown filter falls back to the default")
	EQUAL(ns.db.routeMode, "kind", "a valid setting is kept")
	EQUAL(ns.db.routeKind, "auto", "a kind the data has not falls back to the best available")
	EQUAL(ns.db.iconAlpha, 1, "opacity is clamped")
	EQUAL(type(ns.db.discoveries), "table", "corrupt discoveries are replaced by a table")

	_G[SAVED] = { routeKind = tostring(lowest), learn = false }
	WOW_STUB.Fire("ADDON_LOADED", ADDON)
	EQUAL(ns.db.routeKind, lowest, "a kind the data has is kept, as the number of its node")
	EQUAL(ns.db.learn, false, "a switch that was saved is kept")

	ns.db.routeMode, ns.db.iconScale, ns.db.routeKind = "off", 1, "auto"

	-- With no saved settings at all, as on a fresh install, the defaults come and it is remembered.
	_G[SAVED] = nil
	WOW_STUB.Fire("ADDON_LOADED", ADDON)
	EQUAL(ns.freshInstall, true, "a fresh install is known")
	EQUAL(type(_G[SAVED]), "table", "and the global the client saves is made")
end)

TEST("login places every zone and reports the totals", function()
	LOGIN()
	EQUAL(#ns.unresolvedZones, 0, "no zone left unresolved")
	CHECK(#ns.zoneIDs >= 30, "zones on the map")
	local spots = 0
	for _, zone in pairs(ns.zones) do
		spots = spots + #zone.spots
		for _, spot in ipairs(zone.spots) do
			EQUAL(spot.mapID, zone.mapID, "spot carries its map ID")
		end
	end
	CHECK(spots > 500, "patches")
	EQUAL(WOW_STUB.chat[1], "|cff6ed1ff" .. ns.L.title .. ":|r " .. ns.L.loaded:format(ns.version, spots, #ns.zoneIDs), "the loaded line names the counts")
	EQUAL(ns.playerMapID, 1411, "player's zone tracked")
	EQUAL(_G[ADDON .. "Details"], nil, "the details window is only built on first use")
	EQUAL(WOW_STUB.chat[2], "|cff6ed1ff" .. ns.L.title .. ":|r " .. ns.L.firstRun, "a fresh install is told where to begin")
end)

TEST("a character that last played with the icons switched off is told so, and how to switch them on", function()
	-- As the client saved it: every switch off, so the map is empty and nothing said why.
	local said = "|cff6ed1ff" .. ns.L.title .. ":|r "
	local before = #WOW_STUB.chat
	local function linesSayingOff()
		local off = 0
		for index = before + 1, #WOW_STUB.chat do
			if WOW_STUB.chat[index] == said .. ns.L.switchedOff then
				off = off + 1
			end
		end
		return off
	end
	-- The settings are put back before anything is judged, so that a failed check leaves nothing off.
	ns.db.enabled, ns.db.mapIcons = false, false
	before = #WOW_STUB.chat
	LOGIN()
	local everything = linesSayingOff()
	-- The map's switch alone leaves the map as empty.
	ns.db.enabled, ns.db.mapIcons = true, false
	before = #WOW_STUB.chat
	LOGIN()
	local mapAlone = linesSayingOff()
	-- The minimap's and the dots' switches leave the map as it is: nothing is said.
	ns.db.enabled, ns.db.mapIcons, ns.db.minimap, ns.db.zoomedOut = true, true, false, false
	before = #WOW_STUB.chat
	LOGIN()
	local others = linesSayingOff()
	ns.db.enabled, ns.db.mapIcons, ns.db.minimap, ns.db.zoomedOut = true, true, true, true
	ns.ApplySettings()

	EQUAL(everything, 1, "one line says the icons are switched off")
	CHECK(ns.L.switchedOff:find(ns.L.profession.command, 1, true) and ns.L.switchedOff:find(" show", 1, true), "and names the command that switches them on")
	EQUAL(mapAlone, 1, "and is said to be off with the map's switch alone")
	EQUAL(others, 0, "nothing says the icons are off while they are on the map")
end)

TEST("a patch is shown when any of its nodes can be gathered", function()
	W.player.skill, W.player.bonus = 100, 0
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
	EQUAL(ns.skill, 100, "skill read from the client")
	local mixed, locked = 0, 0
	EVERY_SPOT(function(spot)
		-- Worked out again here from the raw nodes, by hand: can the character gather it?
		local can, cannot = 0, 0
		for _, kindID in ipairs(spot.ids) do
			local required = ns.nodes[kindID].required
			if not required or required <= 100 then can = can + 1 else cannot = cannot + 1 end
		end
		EQUAL(spot.within, can, "nodes that can be gathered")
		EQUAL(spot.locked, cannot, "nodes above the skill")
		EQUAL(spot.shown, can > 0, "shown exactly when something can be gathered")
		if can > 0 and cannot > 0 then
			mixed = mixed + 1
		elseif can == 0 then
			locked = locked + 1
			EQUAL(spot.ring, "locked", "a patch with nothing gatherable is ringed grey")
		end
		if spot.best then
			CHECK(spot.best.required <= 100, "the ring's node is one the character can gather")
			EQUAL(spot.ring, spot.best.band, "ring shows the band of the best node that can be gathered")
		end
	end)
	CHECK(mixed > 0, "the data has patches mixing gatherable and locked nodes")
	CHECK(locked > 0, "the data has patches entirely above skill 100")
end)

TEST("rows list what can be gathered first, hardest first", function()
	local checked = 0
	local rank = { ok = 1, unknown = 2, locked = 3 }
	EVERY_SPOT(function(spot)
		local previousStatus, previousRequired = "ok", math.huge
		for _, entry in ipairs(spot.rows) do
			CHECK(rank[entry.status] >= rank[previousStatus], "gatherable rows come first")
			if entry.status == "ok" and previousStatus == "ok" then
				CHECK(entry.node.required <= previousRequired, "gatherable rows go from hardest to easiest")
			end
			previousStatus, previousRequired = entry.status, entry.node.required or 0
			checked = checked + 1
		end
	end)
	CHECK(checked > 1000, "rows were built for every node")
end)

TEST("the bands of skill follow the ranks a trainer teaches", function()
	EQUAL(ns.BandFor(1), "apprentice", "skill 1")
	EQUAL(ns.BandFor(49), "apprentice", "skill 49")
	EQUAL(ns.BandFor(50), "journeyman", "skill 50")
	EQUAL(ns.BandFor(124), "journeyman", "skill 124")
	EQUAL(ns.BandFor(125), "expert", "skill 125")
	EQUAL(ns.BandFor(199), "expert", "skill 199")
	EQUAL(ns.BandFor(200), "artisan", "skill 200")
	EQUAL(ns.BandFor(300), "artisan", "skill 300")
	EQUAL(ns.BandIndex("apprentice"), 1, "the bands in order")
	EQUAL(ns.BandIndex("artisan"), 4, "the last of them")
	CHECK(ZONES_WITH_BAND("apprentice") > 0 and ZONES_WITH_BAND("expert") > 0, "the data holds nodes of more than one band")
	for _, node in ipairs(EVERY_KIND()) do
		EQUAL(node.band, ns.BandFor(node.required), "every node is given its band")
	end
end)

TEST("skill-ups are likeliest just above what a node takes", function()
	EQUAL(ns.SkillUp(200, 100), "best", "below the requirement")
	EQUAL(ns.SkillUp(76, 100), "best", "24 above the requirement")
	EQUAL(ns.SkillUp(75, 100), "some", "25 above")
	EQUAL(ns.SkillUp(26, 100), "some", "74 above")
	EQUAL(ns.SkillUp(25, 100), "little", "75 above")
end)

TEST("the profession's skill is read from the client, bonuses included", function()
	local L = ns.L
	W.player.skill, W.player.bonus = 160, 5
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
	EQUAL(ns.skill, 165, "rank and modifier")
	EQUAL(ns.SkillName(), L.profession.skill, "the client's name for the skill")
	CHECK(ns.StatusText(NODES()[1], 165):find(L.profession.canGather, 1, true), "said the character can gather it")
	local hardest = NODES()[#NODES()]
	if hardest.required > 165 then
		CHECK(ns.StatusText(hardest, 165):find(L.needSkill:format(hardest.required - 165), 1, true), "said how much is lacking")
	end
	W.player.skill, W.player.bonus = nil, 0
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
	EQUAL(ns.skill, nil, "nothing when the profession is not learned")
end)
