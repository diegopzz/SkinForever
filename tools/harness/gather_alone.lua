-- No library to join: no other add-on is there that stacks its round button. The add-on's button
-- then stands where that stack begins, just under the map's own pin button.
local W, ns = WOW_STUB.world, NS
local ADDON = WOW_STUB.addon

TEST("with no stack to join, the button stands just under the map's own pin button", function()
	EQUAL(LibStub("Krowi_WorldMapButtons-1.4", true), nil, "the library is not loaded")
	WOW_STUB.Fire("ADDON_LOADED", ADDON)
	LOGIN()
	local button = ns.mapButton
	CHECK(button ~= nil, "the add-on made its button")
	CHECK(button.standsAlone == true, "and it knows it stands alone")
	EQUAL(button.Refresh, nil, "with nothing to refresh: no library asks it to")
	EQUAL(_G[ADDON .. "MapButton"], button, "and a name of its own")
	OPEN_MAP(ns.zoneIDs[1])
	CHECK(button:IsVisible(), "the button is on the map")
	local point, relativeTo, relativePoint, x, y = button:GetPoint(1)
	EQUAL(point, "TOPLEFT", "by its top left corner")
	EQUAL(relativeTo, WorldMapFrame.ScrollContainer, "on what shows the map")
	EQUAL(relativePoint, "TOPLEFT", "from its top left corner")
	EQUAL(x, 3, "a little in from the edge")
	EQUAL(y, -32, "and one button's height under the corner, under the map's own pin button")
	-- The settings need nothing that stands on the map: the page is in the game's options, with
	-- or without the library.
	EQUAL(WOW_STUB.options.addonCategory.name, ns.L.title, "the add-on's page is in the game's options")
	-- And the rest works as with the library: the icons of the zone are on the map.
	CHECK(#WOW_STUB.MapIcons() > 0, "the zone's patches have their icons")
end)

TEST("under GatherLite's button when that one is there, and back when it is not", function()
	-- GatherLite stands its button just there too, having no library to join either.
	local gather = CreateFrame("Button", "GatherLiteWorldmapButton", WorldMapFrame)
	gather:SetSize(32, 32)
	gather:SetPoint("TOPLEFT", WorldMapFrame.ScrollContainer, "TOPLEFT", 3, -32)
	local button = ns.mapButton
	-- The map changes: the button looks for one to stand under.
	WorldMapFrame:SetMapID(ns.zoneIDs[5])
	WOW_STUB.Tick(0.5, 3)
	local point, relativeTo, relativePoint, x, y = button:GetPoint(1)
	EQUAL(relativeTo, gather, "under GatherLite's button")
	EQUAL(relativePoint, "BOTTOMLEFT", "by its lower left corner")
	EQUAL(x, 0, "flush to the left")
	EQUAL(y, 0, "right under it")
	gather:Hide()
	WorldMapFrame:Hide()
	WorldMapFrame:Show()
	point, relativeTo, relativePoint, x, y = button:GetPoint(1)
	EQUAL(relativeTo, WorldMapFrame.ScrollContainer, "and back under the map's own pin button without it")
	EQUAL(y, -32, "where it stood before")
	EQUAL(#ns.db.errors, 0, "with nothing gone wrong on the way")
end)
