-- OpenMap's map: one seamless map, where the zones next to the one the client counts as viewed
-- are on screen with it, and each shows its own patches.
local W, ns = WOW_STUB.world, NS
local O, map = WOW_STUB.openMap, WorldMapFrame

local CANVAS = { 1002, 668 } -- the client's canvas for the zone viewed, as the stand-in makes it
local A, B, C -- three zones of the data with patches to show
local before -- the skill and the dots setting as they were before these tests

-- A is the zone viewed, and the canvas shows it alone, 1002 pixels wide in a window 1000 wide.
-- B and C lie to its right on OpenMap's map, as wide as A, with a gap before B wider than the
-- margin around the view; every other zone lies far away from all three. So the view holds A
-- alone; panned 500 pixels to the right it holds A and B, and panned 1500 it holds B alone.
local function reset(stitched)
	if not before then
		before = { skill = W.player.skill, zoomedOut = ns.db.zoomedOut, mapIcons = ns.db.mapIcons }
	end
	W.player.skill = 100
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
	local found = {}
	for _, zone in ipairs(ns.zoneIDs) do
		if #found < 3 and COUNTS(zone) > 0 then
			found[#found + 1] = zone
		end
	end
	A, B, C = found[1], found[2], found[3]
	CHECK(A and B and C, "three zones with patches to show")
	local at = { [A] = 0, [B] = 0.115, [C] = 0.26 }
	for index, zone in ipairs(ns.zoneIDs) do
		O.rects[zone] = { u = at[zone] or 10 + index * 0.2, v = 0, width = 0.1, height = 0.0668 }
	end
	map:GetCanvas():SetSize(CANVAS[1], CANVAS[2])
	O.stitched, O.unreadable, O.pan.x, O.pan.y = stitched == true, false, 0, 0
end

-- Puts everything back as it was, with the map closed.
local function restore()
	O.OwnView(false)
	O.stitched, O.unreadable, O.pan.x, O.pan.y = false, false, 0, 0
	map:GetCanvas():SetSize(CANVAS[1], CANVAS[2])
	ns.db.zoomedOut, ns.db.mapIcons, W.player.skill = before.zoomedOut, before.mapIcons, before.skill
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
	WorldMapFrame:Hide()
	WOW_STUB.Tick(0.1)
end

-- Pans OpenMap's map to `x` pixels right of where the zone viewed fills the window, and lets the
-- add-on look, as it does five times a second.
local function pan(x)
	O.pan.x = x
	WOW_STUB.Tick(0.5, 5)
end

-- How many of a zone's icons are registered with the map library, and for which maps: nothing
-- for the zone's own map alone, a number from the library for maps above it.
local function registered(zone)
	local count, flag = 0, nil
	for _, at in pairs(O.added) do
		if at[1] == zone then
			count, flag = count + 1, at[4]
		end
	end
	return count, flag
end

-- The pins on the map that carry a zone's icons.
local function pinsOf(zone)
	local pins = {}
	for _, pin in ipairs(map.pins) do
		if pin.icon and pin.icon.spot and pin.icon.spot.mapID == zone then
			pins[#pins + 1] = pin
		end
	end
	return pins
end

-- The pin on the map that carries a patch's icon.
local function pinOf(spot)
	for _, pin in ipairs(map.pins) do
		if pin.icon and pin.icon.spot == spot then
			return pin
		end
	end
end

-- Whether the window of the map shows a patch. The canvas shows a tenth of OpenMap's map in its
-- 1002 pixels, and lies `pan.x` pixels to the right of where it fills the window.
local function inWindow(spot)
	local rect = O.rects[spot.mapID]
	local across = (rect.u + spot.x * rect.width) * (CANVAS[1] / rect.width)
	return across >= -O.pan.x and across <= -O.pan.x + map.ScrollContainer:GetWidth()
end

-- Every shown patch of a zone that the window shows has its icon on the map, where its zone lies
-- on OpenMap's map, and visible. B and C begin 1.15, and 2.6, widths of A right of A's left
-- edge, and are as wide and as high as A.
local function checkShown(zone, from)
	for _, spot in ipairs(ns.zones[zone].spots) do
		if spot.shown and inWindow(spot) then
			local pin = pinOf(spot)
			CHECK(pin ~= nil, "the window shows a patch of the zone at " .. spot.x .. ", " .. spot.y .. ": its icon is on the map")
			CHECK(math.abs(pin.nx - (from + spot.x)) < 0.000001, "where its zone lies on OpenMap's map")
			CHECK(math.abs(pin.ny - spot.y) < 0.000001, "at the height of the patch")
			CHECK(pin.icon:IsVisible(), "and visible")
		end
	end
end

TEST("without OpenMap's map, a zone's map shows that zone alone", function()
	reset(false)
	OPEN_MAP(A)
	local shown = COUNTS(A)
	CHECK(shown > 0, "the zone viewed has patches to show")
	EQUAL(#WOW_STUB.MapIcons(), shown, "one icon per shown patch of the zone viewed")
	local _, flag = registered(A)
	EQUAL(flag, nil, "asking for no map above it")
	EQUAL(registered(B), 0, "the zone next door has none registered")
	restore()
end)

TEST("with OpenMap's map up, a zone next door that is out of view is left out", function()
	reset(true)
	OPEN_MAP(A)
	local zones, view = ns.OpenMapZones(A)
	EQUAL(view, "zone", "the zone viewed is wide enough on screen for icons")
	EQUAL(#zones, 1, "one zone in view")
	EQUAL(zones[1], A, "the zone viewed")
	EQUAL(#pinsOf(A), COUNTS(A), "its icons are on the map")
	local _, flag = registered(A)
	EQUAL(flag, nil, "and ask for no map above it")
	EQUAL(registered(B), 0, "the zone next door, beyond the margin, has none registered")
	restore()
end)

TEST("panning OpenMap's map to a zone next door brings its icons in, each where its zone lies", function()
	reset(true)
	OPEN_MAP(A)
	pan(-500)
	local shown = COUNTS(B)
	CHECK(shown > 0, "the zone next door has patches to show")
	EQUAL(registered(B), shown, "every shown patch of the zone next door is registered")
	local _, flag = registered(B)
	EQUAL(flag, HBD_PINS_WORLDMAP_SHOW_CONTINENT, "in a way that lets OpenMap's map show it")
	EQUAL(registered(A), COUNTS(A), "and the zone viewed keeps all of its icons")
	checkShown(B, 1.15)
	EQUAL(#pinsOf(A), COUNTS(A), "the zone viewed is still on the map")
	restore()
end)

TEST("panning on within one zone, the icons newly come into view appear", function()
	reset(true)
	OPEN_MAP(A)
	pan(-500)
	EQUAL(registered(B), COUNTS(B), "the zone next door is registered at first")
	-- Still the same two zones in view, so the set of them did not change: the view moved.
	pan(-900)
	local zones = ns.OpenMapZones(A)
	EQUAL(#zones, 2, "the same two zones in view")
	checkShown(B, 1.15)
	EQUAL(#pinsOf(A), COUNTS(A), "and the zone viewed is still on the map")
	restore()
end)

TEST("panning on, the zone left behind takes its icons with it", function()
	reset(true)
	OPEN_MAP(A)
	pan(-500)
	EQUAL(registered(B), COUNTS(B), "both zones at first")
	pan(-1500)
	EQUAL(registered(A), 0, "the zone left behind has none registered")
	EQUAL(#pinsOf(A), 0, "and none on the map")
	EQUAL(#pinsOf(B), COUNTS(B), "the zone in view keeps its icons")
	restore()
end)

TEST("panning back brings the first zone's icons in again", function()
	reset(true)
	OPEN_MAP(A)
	pan(-1500)
	EQUAL(registered(A), 0, "out of view at first")
	pan(0)
	EQUAL(registered(A), COUNTS(A), "the zone viewed is back")
	EQUAL(#pinsOf(A), COUNTS(A), "on the map")
	EQUAL(registered(B), 0, "and the zone next door is gone again")
	restore()
end)

TEST("reopening the map shows the zones in view where the map was left", function()
	reset(true)
	OPEN_MAP(A)
	WorldMapFrame:Hide()
	-- The map was panned while it was closed.
	O.pan.x = -1500
	OPEN_MAP(A)
	EQUAL(registered(A), 0, "the zone out of view has none")
	EQUAL(#pinsOf(B), COUNTS(B), "and the zone in view has its icons on the map")
	restore()
end)

TEST("where OpenMap cannot say yet where the view lies, the zone viewed alone is shown, and the rest come when it can", function()
	reset(true)
	O.unreadable = true
	OPEN_MAP(A)
	EQUAL(registered(A), COUNTS(A), "the zone viewed")
	EQUAL(registered(B), 0, "the zone next door waits while the view is unknown")
	pan(-500)
	EQUAL(registered(B), 0, "and still waits")
	O.unreadable = false
	WOW_STUB.Tick(0.5, 5)
	EQUAL(registered(B), COUNTS(B), "and comes when the view can be read")
	checkShown(B, 1.15)
	restore()
end)

TEST("switching OpenMap's seamless map off takes the icons of the zones next door with it", function()
	reset(true)
	OPEN_MAP(A)
	pan(-500)
	EQUAL(registered(B), COUNTS(B), "in at first")
	O.stitched = false
	WOW_STUB.Tick(0.5, 5)
	EQUAL(registered(B), 0, "the zone next door has none registered")
	EQUAL(#pinsOf(B), 0, "and none on the map")
	EQUAL(#pinsOf(A), COUNTS(A), "the zone viewed keeps its icons")
	restore()
end)

TEST("switching the icons off leaves nothing of the add-on's with the map library", function()
	reset(true)
	OPEN_MAP(A)
	pan(-500)
	CHECK(next(O.added) ~= nil, "the icons of two zones are registered at first")
	ns.db.mapIcons = false
	ns.ApplySettings()
	EQUAL(next(O.added), nil, "none is registered")
	EQUAL(#WOW_STUB.MapIcons(), 0, "and none is on the map")
	ns.db.mapIcons = true
	restore()
end)

TEST("zoomed out far enough on OpenMap's map, the zones in view are dots, unless the dots are switched off", function()
	reset(true)
	ns.db.zoomedOut = true
	map:GetCanvas():SetSize(400, 266) -- the zone viewed is 400 pixels wide: less than an icon's worth
	OPEN_MAP(A)
	local zones, view = ns.OpenMapZones(A)
	EQUAL(view, "continent", "too small for icons")
	EQUAL(#zones, 3, "the zone viewed and the two next to it are in view")
	EQUAL(registered(A) + registered(B) + registered(C), COUNTS(A) + COUNTS(B) + COUNTS(C), "every shown patch of the three is registered")
	local _, flag = registered(C)
	EQUAL(flag, HBD_PINS_WORLDMAP_SHOW_CONTINENT, "so that OpenMap's map may show it")
	checkShown(A, 0)
	checkShown(B, 1.15)
	checkShown(C, 2.6)
	for _, icon in ipairs(WOW_STUB.MapIcons()) do
		CHECK(icon.dot ~= nil, "a dot, not an icon")
		EQUAL(icon.view, "continent", "of the size of a continent's dot")
	end

	ns.db.zoomedOut = false
	ns.ApplySettings()
	zones, view = ns.OpenMapZones(A)
	EQUAL(view, "zone", "with the dots switched off, the zones in view keep their icons")
	EQUAL(registered(A) + registered(B) + registered(C), COUNTS(A) + COUNTS(B) + COUNTS(C), "every shown patch of the three is registered")
	checkShown(B, 1.15)
	checkShown(C, 2.6)
	for _, icon in ipairs(WOW_STUB.MapIcons()) do
		CHECK(icon.ring ~= nil, "an icon, not a dot")
		EQUAL(icon.view, "zone", "of the size of a zone's icon")
	end
	restore()
end)

TEST("an icon of the zone next door gives its tooltip and takes a marker like any other", function()
	reset(true)
	OPEN_MAP(A)
	pan(-500)
	local icon
	for _, spot in ipairs(ns.zones[B].spots) do
		if spot.shown and inWindow(spot) then
			icon = pinOf(spot).icon
		end
	end
	CHECK(icon ~= nil, "the zone next door has an icon in view")
	WOW_STUB.Run(icon, "OnEnter")
	EQUAL(GameTooltip.lines[1][1], ns.ZoneDisplayName(B), "the tooltip names its own zone")
	WOW_STUB.Run(icon, "OnLeave")
	W.waypoint, W.tracking = nil, false
	WOW_STUB.Run(icon, "OnClick", "RightButton")
	CHECK(W.waypoint ~= nil, "a marker is set")
	EQUAL(W.waypoint.mapID, B, "in the zone next door")
	EQUAL(W.waypoint.x, icon.spot.x, "at the patch's x")
	EQUAL(W.waypoint.y, icon.spot.y, "at the patch's y")
	EQUAL(W.tracking, true, "and the game is asked to follow it")
	W.waypoint, W.tracking = nil, false
	WOW_STUB.Tick(0.6, 2)
	restore()
end)

local function same(x1, y1, x2, y2)
	return math.abs(x1 - x2) < 0.00001 and math.abs(y1 - y2) < 0.00001
end

-- The route's inner lines that are on a visible frame, in the order its legs were drawn.
local function routeLines()
	local found = {}
	for _, line in ipairs(WOW_STUB.frames) do
		if line.kind == "Line" and line.thickness == 2 and line:IsVisible() and line.startPoint and line.endPoint then
			found[#found + 1] = line
		end
	end
	return found
end

TEST("in a fight, on the view of OpenMap's own, the route's line is where OpenMap sets its frames, not where the client's canvas is", function()
	reset(true)
	-- A zone with a route in it, lying where A lies: the one zone in view.
	local R = nil
	for _, zone in ipairs(ns.zoneIDs) do
		local gathered = 0
		for _, spot in ipairs(ns.zones[zone].spots) do
			if spot.shown and spot.best then
				gathered = gathered + 1
			end
		end
		if not R and gathered >= 12 then
			R = zone
		end
	end
	CHECK(R ~= nil, "a zone with a skill route in it")
	if R ~= A then
		O.rects[R], O.rects[A] = O.rects[A], { u = 5, v = 5, width = 0.1, height = 0.0668 }
	end
	local rect, own = O.rects[R], O.own
	-- The view looks on the middle of the zone; a pixel of it is a five-thousandth of the map.
	own.u, own.v, own.perPx, own.zoom = rect.u + rect.width / 2, rect.v + rect.height / 2, 0.0002, 3
	-- A place of the zone, in pixels right and down of the view's centre.
	local function pixels(x, y)
		return (rect.u + x * rect.width - own.u) / own.perPx, -((rect.v + y * rect.height - own.v) / own.perPx)
	end
	local function onLayer(frame, x, y)
		local point, parent, corner, px, py = frame:GetPoint(1)
		return parent == O.layer and point == "CENTER" and corner == "CENTER" and same(px, py, x, y)
	end
	WOW_STUB.Zone(R, 0.4, 0.6)
	OPEN_MAP(R)
	WOW_STUB.Slash("route skill")
	local route = ns.route
	CHECK(route ~= nil and #route.stops >= 2, "a route in the zone viewed")
	WOW_STUB.Tick(0.1)
	local lines = routeLines()
	EQUAL(#lines, route.stops and #route.stops, "one line per patch")

	-- OpenMap's own view comes up, as it does in a fight: the client's canvas is left where it
	-- is, however the view is panned, and every icon is set on the view at its world point. The
	-- line is tied to frames set that way. Before, it was worked out from the canvas and from the
	-- scroll container's scroll, and stood a good way from the character.
	O.pan.x, O.pan.y = -777, 333
	O.OwnView(true)
	O.Scan()
	local from = lines[1].startPoint[2]
	CHECK(onLayer(from, pixels(0.4, 0.6)), "the start of the line is a frame OpenMap set at the character's place, in pixels of its view")
	for index, line in ipairs(lines) do
		local stop = route.stops[index]
		CHECK(onLayer(line.endPoint[2], pixels(stop.x, stop.y)), "line " .. index .. " ends at a frame OpenMap set at patch " .. index)
	end

	-- Walking on in the fight: the start's frame is left to OpenMap, and stays where it was set.
	WOW_STUB.Zone(R, 0.42, 0.6)
	WOW_STUB.Tick(0.1)
	EQUAL(lines[1].startPoint[2], from, "the line is tied to the same frame")
	EQUAL(from:GetParent(), O.layer, "still on OpenMap's layer")
	CHECK(onLayer(from, pixels(0.4, 0.6)), "where OpenMap set it")

	-- The fight over: the frames are given back to the library, on the client's canvas, and the
	-- start follows the character again.
	O.OwnView(false)
	WOW_STUB.Tick(0.1)
	local placedX, placedY = WOW_STUB.Placed(lines[1].startPoint[2])
	CHECK(same(placedX, placedY, 0.42, 0.6), "the start is at the place the character has come to")
	WOW_STUB.Slash("route off")
	O.pan.x, O.pan.y = 0, 0
	restore()
end)
