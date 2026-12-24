-- The error log: what goes wrong in the add-on is kept in the saved settings and read back in game.
local ns = NS

local prefix = ns.C.accent .. ns.L.title .. ":|r "

TEST("a handler that fails is recorded and told to the game, and what was to run after it still runs", function()
	local ran = 0
	ns.On("GATHER_TEST_EVENT", function()
		error("the first handler fails")
	end)
	ns.On("GATHER_TEST_EVENT", function()
		ran = ran + 1
	end)
	local before, told = #ns.db.errors, #WOW_STUB.shownErrors
	WOW_STUB.Fire("GATHER_TEST_EVENT")
	EQUAL(ran, 1, "the handler after the failing one ran")
	EQUAL(#ns.db.errors, before + 1, "one error more on record")
	local record = ns.db.errors[#ns.db.errors]
	CHECK(record.err:find("the first handler fails", 1, true), "what went wrong")
	EQUAL(record.where, "event GATHER_TEST_EVENT", "where")
	EQUAL(record.version, ns.version, "in which version")
	CHECK(record.at > 0, "and when, as the clock of the day")
	EQUAL(ns.db.errors, _G[ns.profession.saved].errors, "in the table the client saves")
	EQUAL(#WOW_STUB.shownErrors, told + 1, "the game's error handler was told")
	CHECK(WOW_STUB.shownErrors[#WOW_STUB.shownErrors]:find(WOW_STUB.addon .. " (event GATHER_TEST_EVENT): ", 1, true),
		"naming the add-on and the place")
end)

TEST("the same error in the same place is one entry a second, not one a frame", function()
	local before, told = #ns.db.errors, #WOW_STUB.shownErrors
	for _ = 1, 20 do
		WOW_STUB.Fire("GATHER_TEST_EVENT")
	end
	-- The one in the test before was recorded in this same second.
	EQUAL(#ns.db.errors, before, "twenty failures in one second leave not one new entry")
	EQUAL(#WOW_STUB.shownErrors, told, "and the game is not told again")
	WOW_STUB.Tick(1.5, 3)
	WOW_STUB.Fire("GATHER_TEST_EVENT")
	EQUAL(#ns.db.errors, before + 1, "and one a second later is an entry of its own")
	EQUAL(#WOW_STUB.shownErrors, told + 1, "of which the game is told")
end)

TEST("a failing frame script is recorded with what it was given, and the log keeps the last thirty", function()
	WOW_STUB.Slash("errors clear")
	EQUAL(#ns.db.errors, 0, "the log starts empty")
	local button = CreateFrame("Button")
	ns.Script(button, "OnClick", function(self, which)
		error("nothing to do for " .. tostring(which))
	end)
	WOW_STUB.Run(button, "OnClick", "MiddleButton")
	local record = ns.db.errors[1]
	CHECK(record.err:find("nothing to do for MiddleButton", 1, true), "the script ran, with its arguments, up to the failure")
	EQUAL(record.where, "OnClick", "and is named by its script")
	local attempt = 0
	ns.On("GATHER_TEST_COUNTED", function()
		attempt = attempt + 1
		error("failure number " .. attempt)
	end)
	for _ = 1, 40 do
		WOW_STUB.Fire("GATHER_TEST_COUNTED")
	end
	EQUAL(attempt, 40, "every one of them failed")
	EQUAL(#ns.db.errors, 30, "and the log holds thirty")
	CHECK(ns.db.errors[1].err:find("failure number 11", 1, true), "the earliest kept is the eleventh: the button's and ten more are gone")
	CHECK(ns.db.errors[30].err:find("failure number 40", 1, true), "and the last is kept")
end)

TEST("the errors command reads the log, status counts it, and errors clear empties it", function()
	local before = #WOW_STUB.chat
	WOW_STUB.Slash("errors clear")
	EQUAL(WOW_STUB.chat[#WOW_STUB.chat], prefix .. ns.L.chat.errorsCleared, "clearing says so")
	before = #WOW_STUB.chat
	WOW_STUB.Slash("errors")
	EQUAL(WOW_STUB.chat[#WOW_STUB.chat], prefix .. ns.L.chat.errorsNone, "and an empty log says so when read")
	EQUAL(#WOW_STUB.chat, before + 1, "in one line")

	WOW_STUB.Tick(1.5, 3)
	WOW_STUB.Fire("GATHER_TEST_EVENT")
	local record = ns.db.errors[1]
	local line = prefix .. ns.C.dim .. "2023-11-14 22:13  v" .. ns.version .. "  " .. record.where .. ": " .. record.err .. "|r"
	before = #WOW_STUB.chat
	WOW_STUB.Slash("errors")
	EQUAL(#WOW_STUB.chat, before + 1, "one line for one error")
	EQUAL(WOW_STUB.chat[#WOW_STUB.chat], line, "giving when, the version, where and what")
	before = #WOW_STUB.chat
	WOW_STUB.Slash("errores")
	EQUAL(WOW_STUB.chat[#WOW_STUB.chat], line, "the Spanish word reads it too")

	-- A log carries over an update: an error of a version before this one is on record still,
	-- and status counts it apart from those of this version.
	table.insert(ns.db.errors, 1, { at = 0, err = "an old error", where = "Old.lua:1", version = "0.0.1" })
	before = #WOW_STUB.chat
	WOW_STUB.Slash("status")
	local counted = false
	for index = before + 1, #WOW_STUB.chat do
		if WOW_STUB.chat[index] == prefix .. ns.L.status.errors:format(2, 1) then
			counted = true
		end
	end
	CHECK(counted, "status gives the number on record, and how many of them are this version's")
	EQUAL(WOW_STUB.chat[#WOW_STUB.chat], line, "and ends with the latest error itself")

	WOW_STUB.Slash("errors clear")
	EQUAL(#ns.db.errors, 0, "errors clear empties the log")
	EQUAL(#_G[ns.profession.saved].errors, 0, "where it is saved as well")
end)
