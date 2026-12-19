-- Loading, settings, start-up, and the per-creature skill judgement.
local W, ns = WOW_STUB.world, NS

local function login()
	-- How many zones the data has areas in, counted before the client places them: a change to
	-- the data is not a failure of a scenario. The client may have one of them no longer.
	local named = 0
	for id, names in pairs(ns.ZoneNames) do
		W.names[id] = names[WOW_STUB.locale or "enUS"] or names.enUS
		if ns.zones[id] then
			named = named + 1
		end
		WOW_STUB.AddZone(id)
	end
	W.zonesWithData = named
	WOW_STUB.loggedIn = true
	return WOW_STUB.Fire("PLAYER_LOGIN")
end
LOGIN = login

local function everySpot(visit)
	for _, zone in pairs(ns.zones) do
		for _, spot in ipairs(zone.spots) do
			visit(spot, zone)
		end
	end
end
EVERY_SPOT = everySpot

TEST("the add-on and its libraries load", function()
	EQUAL(SLASH_SKINFOREVER1, "/skinf", "the short command")
	EQUAL(SLASH_SKINFOREVER2, "/skinforever", "the long one")
	EQUAL(type(SlashCmdList.SKINFOREVER), "function", "and what the client calls for them")
	CHECK(type(LibStub("HereBeDragons-Pins-2.0")) == "table", "pin library registered")
	CHECK(type(LibStub("HereBeDragons-2.0")) == "table", "map library registered")
	CHECK(ns.Pins ~= nil, "add-on found the pin library")
	EQUAL(ns.version, WOW_STUB.version, "version read from the add-on metadata")
	EQUAL(#WOW_STUB.chat, 0, "nothing is printed before login")
	EQUAL(ns.db, nil, "settings are not read before ADDON_LOADED")
end)

TEST("settings load for this add-on only, and are validated", function()
	SkinForeverDB = { routeStops = 99, filter = "bogus", routeMode = "leather", iconAlpha = 7, iconScale = 9, discoveries = "no" }
	WOW_STUB.Fire("ADDON_LOADED", "SkinningForeverBeta")
	EQUAL(ns.db, nil, "another add-on's saved variables are ignored")
	WOW_STUB.Fire("ADDON_LOADED", "SkinForever")
	EQUAL(ns.db.enabled, true, "the default where nothing was saved")
	EQUAL(ns.db.iconScale, 2.3, "a size beyond the most is clamped to 230%")
	EQUAL(ns.db.routeStops, 12, "an out-of-range stop count is clamped")
	EQUAL(ns.db.filter, "skinnable", "an unknown filter falls back to the default")
	EQUAL(ns.db.routeMode, "leather", "a valid setting is kept")
	EQUAL(ns.db.iconAlpha, 1, "opacity is clamped")
	EQUAL(type(ns.db.discoveries), "table", "corrupt discoveries are replaced by a table")

	ns.db.routeMode, ns.db.iconScale = "off", 1
end)

TEST("login places every zone and reports the totals", function()
	login()
	EQUAL(#ns.unresolvedZones, 0, "no zone left unresolved")
	EQUAL(#ns.zoneIDs, W.zonesWithData, "every zone of the data is on the map")
	local spots = 0
	for _, zone in pairs(ns.zones) do
		spots = spots + #zone.spots
		for _, spot in ipairs(zone.spots) do
			EQUAL(spot.mapID, zone.mapID, "spot carries its map ID")
		end
	end
	EQUAL(spots, 1763, "spots")
	CHECK(WOW_STUB.chat[1]:find(WOW_STUB.version, 1, true), "version in the loaded message")
	CHECK(WOW_STUB.chat[1]:find("1763 skinning areas in 44 zones", 1, true), "counts in the loaded message")
	EQUAL(ns.playerMapID, 1411, "player's zone tracked")
	CHECK(_G.SkinForeverDetails == nil, "the details window is only built on first use")
end)

TEST("a spot is shown when any of its creatures can be skinned", function()
	W.player.skill, W.player.bonus = 100, 0
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
	EQUAL(ns.skill, 100, "skill read from the client")
	local mixed, locked, restored = 0, 0, 0
	everySpot(function(spot)
		-- Worked out again here from the raw creatures, by hand: can the character skin it?
		local can, cannot = 0, 0
		for _, creatureID in ipairs(spot.ids) do
			local required = ns.creatures[creatureID].required
			if not required or required <= 100 then can = can + 1 else cannot = cannot + 1 end
		end
		EQUAL(spot.skinnable, can, "creatures that can be skinned")
		EQUAL(spot.locked, cannot, "creatures above the skill")
		EQUAL(spot.shown, can > 0, "shown exactly when something can be skinned")
		if can > 0 and cannot > 0 then
			mixed = mixed + 1
			restored = restored + 1
		elseif can == 0 then
			locked = locked + 1
			EQUAL(spot.ring, "locked", "a spot with nothing skinnable is ringed grey")
		end
		if spot.best then
			CHECK(spot.best.required <= 100, "the ring's creature is one the character can skin")
			EQUAL(spot.ring, spot.best.tier, "ring shows the best leather that can be skinned")
		end
	end)
	CHECK(mixed > 0, "the data has spots mixing skinnable and locked creatures")
	CHECK(locked > 0, "the data has spots entirely above skill 100")
	PY_PRINT(string.format("        at skill 100: %d spots mix skinnable and locked creatures, %d are fully locked", mixed, locked))
end)

TEST("rows list what can be skinned first, hardest first", function()
	local checked = 0
	local rank = { ok = 1, unknown = 2, locked = 3 }
	everySpot(function(spot)
		local previousStatus, previousRequired = "ok", math.huge
		for _, entry in ipairs(spot.rows) do
			CHECK(rank[entry.status] >= rank[previousStatus], "skinnable rows come first")
			if entry.status == "ok" and previousStatus == "ok" then
				CHECK(entry.creature.required <= previousRequired, "skinnable rows go from hardest to easiest")
			end
			previousStatus, previousRequired = entry.status, entry.creature.required or 0
			checked = checked + 1
		end
	end)
	CHECK(checked > 1000, "rows were built for every creature")
end)

TEST("skinning maths follows the Classic rules", function()
	EQUAL(ns.RequiredSkill(1), 1, "level 1")
	EQUAL(ns.RequiredSkill(10), 1, "level 10")
	EQUAL(ns.RequiredSkill(11), 10, "level 11")
	EQUAL(ns.RequiredSkill(20), 100, "level 20")
	EQUAL(ns.RequiredSkill(21), 105, "level 21")
	EQUAL(ns.RequiredSkill(60), 300, "level 60")
	local tiers = { [20] = "light", [21] = "medium", [30] = "medium", [31] = "heavy", [40] = "heavy", [41] = "thick", [50] = "thick", [51] = "rugged", [63] = "rugged" }
	for level, tier in pairs(tiers) do
		EQUAL(ns.TierForLevel(level), tier, "leather at level " .. level)
	end
	EQUAL(ns.SkillUp(200, 100), "best", "below the requirement")
	EQUAL(ns.SkillUp(76, 100), "best", "24 above the requirement")
	EQUAL(ns.SkillUp(75, 100), "some", "25 above")
	EQUAL(ns.SkillUp(26, 100), "some", "74 above")
	EQUAL(ns.SkillUp(25, 100), "little", "75 above")
	-- Skinning is recognised by spell ID on any client, and by name where the ID is unknown.
	CHECK(ns.IsSkinningSpell(8613), "first rank by ID")
	CHECK(ns.IsSkinningSpell(10768), "last rank by ID")
	CHECK(not ns.IsSkinningSpell(6603), "an attack is not skinning")
end)
