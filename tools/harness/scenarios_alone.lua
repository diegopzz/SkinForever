-- No library to join: no other add-on is there that stacks its round button. The add-on's button
-- then stands where that stack begins, just under the map's own pin button.
local W, ns = WOW_STUB.world, NS

local function panel()
	for _, frame in ipairs(WOW_STUB.frames) do
		if frame.toggle then
			return frame
		end
	end
end

local function openMap(mapID)
	WorldMapFrame:Show()
	WorldMapFrame:SetMapID(mapID)
	WOW_STUB.Tick(0.5, 5)
end

TEST("with no stack to join, the button stands just under the map's own pin button", function()
	EQUAL(LibStub("Krowi_WorldMapButtons-1.4", true), nil, "the library is not loaded")
	WOW_STUB.Fire("ADDON_LOADED", "SkinForever")
	for id, names in pairs(ns.ZoneNames) do
		W.names[id] = names.enUS
		WOW_STUB.AddZone(id)
	end
	WOW_STUB.loggedIn = true
	WOW_STUB.Fire("PLAYER_LOGIN")
	local settings = panel()
	CHECK(settings ~= nil, "the add-on made its settings")
	local toggle = settings.toggle
	CHECK(toggle.standsAlone == true, "and its button, which knows it stands alone")
	EQUAL(toggle.Refresh, nil, "with nothing to refresh: no library asks it to")
	EQUAL(_G.SkinForeverMapButton, toggle, "and a name of its own")
	openMap(ns.zoneIDs[1])
	CHECK(toggle:IsVisible(), "the button is on the map")
	CHECK(not settings:IsShown(), "with the settings closed")
	local point, relativeTo, relativePoint, x, y = toggle:GetPoint(1)
	EQUAL(point, "TOPLEFT", "by its top left corner")
	EQUAL(relativeTo, WorldMapFrame.ScrollContainer, "on what shows the map")
	EQUAL(relativePoint, "TOPLEFT", "from its top left corner")
	EQUAL(x, 3, "a little in from the edge")
	EQUAL(y, -32, "and one button's height under the corner, under the map's own pin button")
	-- The settings open at the top of the map, right of where the column would stand.
	local _, on, corner, dx, dy = settings:GetPoint(1)
	EQUAL(on, WorldMapFrame.ScrollContainer, "on what shows the map")
	EQUAL(corner, "TOPLEFT", "at its top left corner")
	EQUAL(dx, 43, "right of the column: a button's width and a gap in")
	EQUAL(dy, -4, "level with the top of the map's own pin button")
end)

TEST("under GatherLite's button when that one is there, and back when it is not", function()
	-- GatherLite stands its button just there too, having no library to join either.
	local gather = CreateFrame("Button", "GatherLiteWorldmapButton", WorldMapFrame)
	gather:SetSize(32, 32)
	gather:SetPoint("TOPLEFT", WorldMapFrame.ScrollContainer, "TOPLEFT", 3, -32)
	local settings = panel()
	local toggle = settings.toggle
	-- The map changes: the button looks for one to stand under.
	WorldMapFrame:SetMapID(ns.zoneIDs[5])
	WOW_STUB.Tick(0.5, 3)
	local point, relativeTo, relativePoint, x, y = toggle:GetPoint(1)
	EQUAL(relativeTo, gather, "under GatherLite's button")
	EQUAL(relativePoint, "BOTTOMLEFT", "by its lower left corner")
	EQUAL(x, 0, "flush to the left")
	EQUAL(y, 0, "right under it")
	gather:Hide()
	WorldMapFrame:Hide()
	WorldMapFrame:Show()
	point, relativeTo, relativePoint, x, y = toggle:GetPoint(1)
	EQUAL(relativeTo, WorldMapFrame.ScrollContainer, "and back under the map's own pin button without it")
	EQUAL(y, -32, "where it stood before")
	EQUAL(#ns.db.errors, 0, "with nothing gone wrong on the way")
end)
