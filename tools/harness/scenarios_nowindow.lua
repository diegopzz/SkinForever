-- A client with no settings window to put a page in, one with only part of what the page needs,
-- and one whose window comes after login: nothing is built that cannot be, whoever asks for the
-- settings is told so and given the commands, and the button on the map still works.
local W, ns = WOW_STUB.world, NS

local L, C = ns.L, ns.C
local SAID = C.accent .. L.title .. ":|r " -- what the add-on prints begins with this

-- What the add-on printed since `before`.
local function linesFrom(before)
	local lines = {}
	for index = before + 1, #WOW_STUB.chat do
		lines[#lines + 1] = WOW_STUB.chat[index]
	end
	return lines
end

TEST("with no settings window at all, asking for the settings says so and lists the commands", function()
	EQUAL(Settings, nil, "this client has no settings window")
	WOW_STUB.Fire("ADDON_LOADED", WOW_STUB.addon)
	WOW_STUB.Fire("PLAYER_LOGIN")
	CHECK(ns.mapButton ~= nil, "the button is on the map all the same")

	local before = #WOW_STUB.chat
	WOW_STUB.Slash("")
	local lines = linesFrom(before)
	EQUAL(lines[1], SAID .. L.noOptions, "the reason first")
	EQUAL(#lines, 1 + #L.help, "then the list of commands")
	for index, line in ipairs(L.help) do
		EQUAL(lines[index + 1], line, "command line " .. index)
	end
	before = #WOW_STUB.chat
	WOW_STUB.Slash("options")
	EQUAL(#linesFrom(before), 1 + #L.help, "the options command says the same")
	before = #WOW_STUB.chat
	WOW_STUB.Slash("opciones")
	EQUAL(#linesFrom(before), 1 + #L.help, "in Spanish too")

	WorldMapFrame:Show()
	WorldMapFrame:SetMapID(ns.zoneIDs[1])
	before = #WOW_STUB.chat
	WOW_STUB.Run(ns.mapButton, "OnClick", "LeftButton")
	EQUAL(linesFrom(before)[1], SAID .. L.noOptions, "and the button on the map says why, once")
	EQUAL(#linesFrom(before), 1, "without the list: /skinf gives that")

	-- The rest of what the button does is the add-on's own, not the window's.
	before = #WOW_STUB.chat
	WOW_STUB.Run(ns.mapButton, "OnClick", "RightButton")
	EQUAL(ns.db.mapIcons, false, "a right click switches the icons off")
	EQUAL(linesFrom(before)[1], SAID .. L.chat.mapHidden, "and says so")
	EQUAL(#ns.db.errors, 0, "and nothing went wrong in any of it")
end)

TEST("a window with only part of what the page needs is not asked for anything", function()
	-- All but the dropdowns; any of these called would be an error, and so recorded.
	Settings = { VarType = { Boolean = "boolean", Number = "number", String = "string" } }
	for _, name in ipairs({ "RegisterVerticalLayoutCategory", "RegisterProxySetting", "RegisterAddOnCategory", "CreateCheckbox", "CreateSlider", "CreateSliderOptions", "OpenToCategory" }) do
		Settings[name] = function() error("the client's window was asked for " .. name) end
	end
	local before = #WOW_STUB.chat
	WOW_STUB.Fire("PLAYER_LOGIN") -- when the page would be built
	EQUAL(WOW_STUB.options, nil, "no page is built: there is no window to build it in")
	before = #WOW_STUB.chat
	WOW_STUB.Slash("options")
	lines = linesFrom(before)
	EQUAL(lines[1], SAID .. L.noOptions, "the page is not built, and asking for it says why")
	EQUAL(#lines, 1 + #L.help, "and the commands are listed")
	EQUAL(#ns.db.errors, 0, "and the window was asked for nothing")
end)

TEST("a window that comes after the character logged in: the page is built the first time it is asked for", function()
	WOW_STUB_ADD_WINDOW() -- the client's window, as a client that loads it late would have it
	EQUAL(WOW_STUB.options.addonCategory, nil, "the page is not built yet: there was no window at login")
	local before = #WOW_STUB.chat
	WOW_STUB.Slash("options")
	EQUAL(#linesFrom(before), 0, "nothing is said against it")
	EQUAL(WOW_STUB.options.addonCategory.name, L.title, "the page is built then, under the add-on's name")
	EQUAL(WOW_STUB.options.lastOpened, WOW_STUB.options.addonCategory.ID, "and the options open on it")
	before = #WOW_STUB.chat
	WOW_STUB.Slash("opciones")
	EQUAL(WOW_STUB.options.opened, 4, "asked for again, twice as the client is asked")
	EQUAL(#linesFrom(before), 0, "and nothing is said")
	EQUAL(#ns.db.errors, 0, "with nothing going wrong")
end)
