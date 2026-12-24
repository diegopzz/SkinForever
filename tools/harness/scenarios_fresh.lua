-- A fresh install: no saved settings exist yet, and the original add-on is installed next to it.
local W, ns = WOW_STUB.world, NS

TEST("before the add-on loads there are no saved settings at all", function()
	EQUAL(SkinForeverDB, nil, "the client has not saved anything for this add-on yet")
	EQUAL(ns.db, nil, "and the add-on has not read any")
	ns.RecordError("while loading", "an early failure")
	EQUAL(ns.db, nil, "an error before that changes nothing")
end)

TEST("after loading, the settings live in the very table the client will save", function()
	WOW_STUB.Fire("ADDON_LOADED", "SkinForever")
	CHECK(type(SkinForeverDB) == "table", "the saved-settings table now exists")
	EQUAL(ns.db == SkinForeverDB, true, "and it is the one the add-on works with")
	EQUAL(ns.db.enabled, true, "a default is filled in")
	EQUAL(ns.db.filter, "skinnable", "another default")
	EQUAL(ns.db.routeStops, 8, "and another")

	-- A change made in play must reach the table the client saves at logout.
	ns.db.filter = "all"
	EQUAL(SkinForeverDB.filter, "all", "a change made in play is in that table")
	ns.db.filter = "skinnable"
	-- An error from before the settings existed waits for them, and is saved with them.
	EQUAL(#ns.db.errors, 1, "one error was on record from the loading")
	EQUAL(ns.db.errors[1].where, "while loading", "with where")
	EQUAL(ns.db.errors[1].err, "an early failure", "and what")
end)

TEST("the original add-on's discoveries are carried over, and new ones are saved next to them", function()
	local level12 = nil
	for id, creature in pairs(ns.creatures) do
		if creature.high == 12 and not level12 then
			level12 = id
		end
	end
	CHECK(level12 ~= nil, "a level-12 beast is in the data")
	-- The original add-on's saved variables, as it writes them: one real find and one record it
	-- cannot have meant, with no level in it.
	PelteriaPorZonaDB = { discoveries = {
		[level12 .. ":1411:6:9"] = { key = level12 .. ":1411:6:9", id = level12, name = "Whatever", levels = "12", mapID = 1411, x = 0.2, y = 0.3 },
		["999:1411:1:1"] = { key = "999:1411:1:1", id = 999, name = "No Level", levels = "?", mapID = 1411, x = 0.1, y = 0.1 },
	} }
	for id, names in pairs(ns.ZoneNames) do
		W.names[id] = names.enUS
	end
	WOW_STUB.loggedIn = true
	local before = #WOW_STUB.chat
	WOW_STUB.Fire("PLAYER_LOGIN")
	local carried = SkinForeverDB.discoveries[level12 .. ":1411:6:9"]
	CHECK(carried ~= nil, "the original's find is now in this add-on's table")
	EQUAL(carried and carried.level, 12, "with its level read from the original's text")
	CHECK(SkinForeverDB.discoveries["999:1411:1:1"] == nil, "a record without a level is not carried over")
	local announced = false
	for index = before + 1, #WOW_STUB.chat do
		if WOW_STUB.chat[index] == ns.C.accent .. ns.L.title .. ":|r " .. ns.L.chat.imported:format(1) then
			announced = true
		end
	end
	CHECK(announced, "the carry-over is announced once, with the number carried over")
	local placed = 0
	for _, spot in ipairs(ns.zones[1411].spots) do
		if spot.discovered then
			placed = placed + 1
		end
	end
	EQUAL(placed, 1, "and the find is on the map")

	-- The first time, the chat says where to begin.
	local begun = false
	for _, line in ipairs(WOW_STUB.chat) do
		if line == ns.C.accent .. ns.L.title .. ":|r " .. ns.L.firstRun then
			begun = true
		end
	end
	CHECK(begun, "one line says where to begin")
	CHECK(ns.freshInstall == true, "and the add-on knows it is the first time")
	local said = ns.C.accent .. ns.L.title .. ":|r "
	local updated = false
	for _, line in ipairs(WOW_STUB.chat) do
		if line == said .. ns.L.updated:format(ns.version) then
			updated = true
		end
	end
	CHECK(not updated, "and nothing of an update: it is the first time")
	EQUAL(SkinForeverDB.seenVersion, ns.version, "the version is remembered from now on, to know the next time")

	-- Skinning something new saves it next to the carried-over find.
	W.player.skill = 100
	WOW_STUB.Zone(1411, 0.8, 0.8)
	W.units.target = { guid = "Creature-0-1-0-0-55555", name = "Fresh Find", level = 10 }
	WOW_STUB.Fire("UNIT_SPELLCAST_START", "player", "cast-1", 8613)
	W.units.target = nil
	WOW_STUB.Fire("UNIT_SPELLCAST_SUCCEEDED", "player", "cast-1", 8613)
	CHECK(SkinForeverDB.discoveries["55555:1411:25:25"] ~= nil, "a new discovery is saved in the same table")
	local saved = 0
	for _ in pairs(SkinForeverDB.discoveries) do
		saved = saved + 1
	end
	EQUAL(saved, 2, "two discoveries are saved")
end)

TEST("a character that last played an earlier version is told once what is new, and when a trainer has a rank to teach", function()
	-- As the client saved it under 2.7.0: with that version remembered, and a character that can
	-- learn Journeyman Skinning.
	SkinForeverDB.seenVersion = "2.7.0"
	W.player.skill, W.spells, ns.toldTraining = 50, { [8613] = true }, nil
	local said = ns.C.accent .. ns.L.title .. ":|r "
	-- What the login says, among the lines after `before`: the two counted.
	local before = #WOW_STUB.chat
	local function counted()
		local updated, canTrain = 0, 0
		for index = before + 1, #WOW_STUB.chat do
			if WOW_STUB.chat[index] == said .. ns.L.updated:format(ns.version) then
				updated = updated + 1
			elseif WOW_STUB.chat[index] == said .. ns.L.chat.canTrain:format(ns.L.rank[8617]) then
				canTrain = canTrain + 1
			end
		end
		return updated, canTrain
	end
	WOW_STUB.Fire("PLAYER_LOGIN")
	local updated, canTrain = counted()
	EQUAL(updated, 1, "one line says the version, and what is new in it")
	EQUAL(canTrain, 1, "and one that a trainer teaches Journeyman Skinning now")
	EQUAL(SkinForeverDB.seenVersion, ns.version, "and this version is remembered")
	before = #WOW_STUB.chat
	WOW_STUB.Fire("PLAYER_LOGIN")
	updated, canTrain = counted()
	EQUAL(updated + canTrain, 0, "and neither again at the next login")
end)

TEST("a character that last played with the icons switched off is told so, and how to switch them on", function()
	-- As the client saved it: every switch off, so the map is empty and nothing said why.
	local said = ns.C.accent .. ns.L.title .. ":|r "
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
	ns.db.enabled, ns.db.mapIcons = false, false
	WOW_STUB.Fire("PLAYER_LOGIN")
	EQUAL(linesSayingOff(), 1, "one line says the icons are switched off")
	CHECK(ns.L.switchedOff:find("/skinf", 1, true) and ns.L.switchedOff:find(" show", 1, true), "and names the command that switches them on")
	-- The map's switch alone leaves the map as empty.
	ns.db.enabled, ns.db.mapIcons = true, false
	before = #WOW_STUB.chat
	WOW_STUB.Fire("PLAYER_LOGIN")
	EQUAL(linesSayingOff(), 1, "and is said to be off")
	-- The minimap's and the dots' switches leave the map as it is: nothing is said.
	ns.db.enabled, ns.db.mapIcons, ns.db.minimap, ns.db.zoomedOut = true, true, false, false
	before = #WOW_STUB.chat
	WOW_STUB.Fire("PLAYER_LOGIN")
	EQUAL(linesSayingOff(), 0, "nothing says the icons are off")
	ns.db.minimap, ns.db.zoomedOut = true, true
end)
