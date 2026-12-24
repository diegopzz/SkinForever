-- Shared state, settings and event plumbing. The other files attach what they need to `ns`.
-- This engine is shared by the gathering add-ons: each says what it gathers in its
-- Profession.lua, and in its own strings and data.
local ADDON, ns = ...

ns.ADDON = ADDON
ns.Locale = GetLocale and GetLocale() or "enUS"
local profession = ns.profession

local function metadata(field)
	if C_AddOns and C_AddOns.GetAddOnMetadata then
		return C_AddOns.GetAddOnMetadata(ADDON, field)
	end
	return GetAddOnMetadata and GetAddOnMetadata(ADDON, field) or nil
end
ns.version = metadata("Version") or "?"

ns.MARKER = "Interface\\AddOns\\" .. ADDON .. "\\assets\\marker.tga"
ns.RING = "Interface\\AddOns\\" .. ADDON .. "\\assets\\ring.tga"
ns.DOT = "Interface\\AddOns\\" .. ADDON .. "\\assets\\dot.tga"

-- The marker of a map icon, in pixels, at the size setting's 100%; and the least and the most
-- that setting can be. The ring round the marker is 1.45 times its size.
ns.BASE_ICON_SIZE = 14
ns.ICON_SCALE_MIN, ns.ICON_SCALE_MAX = 0.65, 2.3

-- Colour codes used in chat, tooltips and panels.
ns.C = {
	accent = "|cff6ed1ff",
	gold = "|cffffd166",
	loot = "|cffffd36a",
	good = "|cff50e878",
	bad = "|cffff6060",
	dim = "|cffaaaaaa",
	white = "|cffffffff",
	reset = "|r",
}

-- The bands of skill, the lowest first: what a node takes decides the rank that gathers it, as a
-- trainer teaches the next rank at 50, 125 and 200. The ring round a map icon has the colour of
-- the band of the best node the character can gather there.
ns.BANDS = { "apprentice", "journeyman", "expert", "artisan" }
ns.BAND_COLORS = {
	apprentice = { 0.91, 0.88, 0.82 },
	journeyman = { 0.35, 0.77, 0.35 },
	expert = { 0.29, 0.61, 0.94 },
	artisan = { 0.94, 0.63, 0.16 },
	locked = { 0.54, 0.54, 0.54 },
	unknown = { 0.78, 0.50, 0.88 },
}

function ns.BandFor(required)
	if required < 50 then
		return "apprentice"
	elseif required < 125 then
		return "journeyman"
	elseif required < 200 then
		return "expert"
	end
	return "artisan"
end

function ns.BandIndex(band)
	for index = 1, #ns.BANDS do
		if ns.BANDS[index] == band then
			return index
		end
	end
	return 0
end

-- The skill a band's rank reaches at most: the trainer of the next rank is needed from the band
-- after it.
function ns.BandCeiling(band)
	return ({ apprentice = 75, journeyman = 150, expert = 225 })[band] or 300
end

ns.defaults = {
	enabled = true, -- master switch
	mapIcons = true, -- icons on the world map
	filter = "within", -- "within": hide what the character cannot gather; "all": show everything
	routeMode = "off", -- "off", "skill" or "kind"
	routeKind = "auto", -- "auto" or the number of one kind of node
	routeStops = 8, -- 3 to 12
	iconScale = 1, -- 0.65 to 2.3
	iconAlpha = 1, -- 0.3 to 1
	minimap = true, -- icons on the minimap
	zoomedOut = true, -- dots for the patches on the continent and the world maps
	announce = true, -- one line in chat on entering a zone that has patches
	learn = true, -- remember a node the mouse passes over where the map has none

	discoveries = {}, -- key -> { id, name, mapID, x, y, at }
	errors = {}, -- the last thirty things that went wrong: { at, where, err, version }
}
ns.CHOICES = {
	filter = { within = true, all = true },
	routeMode = { off = true, skill = true, kind = true },
}

-- ---------------------------------------------------------------------------------------------
-- strings
-- ---------------------------------------------------------------------------------------------
-- A table for every language the client can be in. Each falls back on English, string by string;
-- a language with no table of its own gets the nearest one first, as the Mexican Spanish client
-- gets the Spanish one.
local NEAREST = { esMX = "esES" }
local locales = ns.Locales or { enUS = {} }
local english = locales.enUS
for locale, strings in pairs(locales) do
	if locale ~= "enUS" then
		setmetatable(strings, { __index = locales[NEAREST[locale] or ""] or english })
	end
end
local active = locales[ns.Locale] or locales[NEAREST[ns.Locale] or ""] or english
for key, value in pairs(english) do
	if type(value) == "table" and type(active[key]) == "table" then
		if active[key] ~= value then
			setmetatable(active[key], { __index = value })
		end
	end
end
-- The English tables are not chained to themselves: a missing string is then simply nil,
-- instead of a lookup that never ends.
if active ~= english then
	setmetatable(active, { __index = locales[NEAREST[ns.Locale] or ""] or english })
end
ns.L = active

local L = ns.L

function ns.Print(message)
	print(ns.C.accent .. L.title .. ":|r " .. message)
end

-- `text` in small letters, the capital letters of the alphabet only. The client's own
-- string.lower also lowers the bytes above 127, one by one, by the Windows character set: a
-- name written with an accent ("Dragón") comes out of it as something else.
function ns.Lower(text)
	return (text:gsub("[A-Z]", function(letter)
		return letter:lower()
	end))
end

-- The choice after `current` in `order`, or the one before it when `back` is true. The order
-- wraps round at both ends.
function ns.Step(order, current, back)
	local at = 1
	for index = 1, #order do
		if order[index] == current then
			at = index
		end
	end
	if back then
		return order[(at - 2) % #order + 1]
	end
	return order[at % #order + 1]
end

-- False in combat, where the client does not let an add-on open its map, and says so.
function ns.OutOfCombat()
	if InCombatLockdown and InCombatLockdown() then
		ns.Print(L.chat.inCombat)
		return false
	end
	return true
end

-- ---------------------------------------------------------------------------------------------
-- events and internal messages
-- ---------------------------------------------------------------------------------------------
local eventHandlers, messageHandlers = {}, {}

ns.frame = CreateFrame("Frame")

-- Runs `handler(event, ...)` every time the game fires `event`.
function ns.On(event, handler)
	local list = eventHandlers[event]
	if not list then
		list = {}
		eventHandlers[event] = list
		ns.frame:RegisterEvent(event)
	end
	list[#list + 1] = handler
end

-- Runs `handler(...)` every time the add-on sends `message` (ns.SendMessage).
function ns.OnMessage(message, handler)
	local list = messageHandlers[message]
	if not list then
		list = {}
		messageHandlers[message] = list
	end
	list[#list + 1] = handler
end

function ns.SendMessage(message, ...)
	local list = messageHandlers[message]
	if list then
		for index = 1, #list do
			ns.Guard("message " .. message, list[index])(...)
		end
	end
end

ns.frame:SetScript("OnEvent", function(_, event, ...)
	local list = eventHandlers[event]
	if list then
		for index = 1, #list do
			ns.Guard("event " .. event, list[index])(event, ...)
		end
	end
end)

-- ---------------------------------------------------------------------------------------------
-- errors
-- ---------------------------------------------------------------------------------------------
-- What goes wrong in this add-on is kept in the saved settings, the last thirty of it and where
-- each happened, so that it can be read back in game (see the errors command). The game's own
-- error handler is told as well, so nothing is hidden. Until the settings are loaded they wait here.
local MAX_ERRORS = 30
local earlyErrors = {}

-- The same error in the same place is one entry while it keeps happening, not one a frame.
local lastError, lastPlace, lastAt

function ns.RecordError(where, err)
	where, err = tostring(where), tostring(err)
	local now = GetTime and GetTime() or 0
	if err == lastError and where == lastPlace and now - lastAt < 1 then
		return false
	end
	lastError, lastPlace, lastAt = err, where, now
	local list = ns.db and ns.db.errors or earlyErrors
	list[#list + 1] = { at = time and time() or 0, where = where, err = err, version = ns.version }
	while #list > MAX_ERRORS do
		table.remove(list, 1)
	end
	return true
end

-- Empties the log. What was last recorded is forgotten with it, so that an error that is still
-- happening is recorded again instead of taken for the same entry.
function ns.ClearErrors()
	local list = ns.db and ns.db.errors
	for index = #list, 1, -1 do
		list[index] = nil
	end
	lastError, lastPlace, lastAt = nil, nil, nil
end

-- `handler`, wrapped so that an error in it is recorded and handed on to the game, and whatever
-- else was to run still runs. For handlers that return nothing.
function ns.Guard(where, handler)
	return function(...)
		local ok, err = pcall(handler, ...)
		if ok then
			return
		end
		if not ns.RecordError(where, err) then
			return
		end
		local onError = geterrorhandler and geterrorhandler()
		if onError then
			onError(ns.ADDON .. " (" .. where .. "): " .. tostring(err))
		end
	end
end

-- A frame's script, and a hook on one, wrapped as above.
function ns.Script(frame, script, handler)
	frame:SetScript(script, ns.Guard(script, handler))
end

function ns.Hook(frame, script, handler)
	frame:HookScript(script, ns.Guard(script, handler))
end

-- ---------------------------------------------------------------------------------------------
-- settings
-- ---------------------------------------------------------------------------------------------
local function FillDefaults(target, defaults)
	for key, value in pairs(defaults) do
		if target[key] == nil or (type(value) == "boolean" and type(target[key]) ~= "boolean") then
			if type(value) == "table" then
				target[key] = {}
				FillDefaults(target[key], value)
			else
				target[key] = value
			end
		end
	end
end

local function Clamp(value, low, high, fallback)
	return math.max(low, math.min(high, tonumber(value) or fallback))
end

-- Fills in what a saved table lacks and brings what is corrupt back into range.
local function ValidateSettings(db)
	FillDefaults(db, ns.defaults)
	for key, allowed in pairs(ns.CHOICES) do
		if not allowed[db[key]] then
			db[key] = ns.defaults[key]
		end
	end
	-- The kind a route follows is "auto" or the number of a kind the data knows; a settings
	-- page may have saved that number as text.
	local kind = tonumber(db.routeKind)
	if db.routeKind ~= "auto" and not (ns.nodes and ns.nodes[kind]) then
		db.routeKind = "auto"
	elseif kind then
		db.routeKind = kind
	end
	db.routeStops = math.floor(Clamp(db.routeStops, 3, 12, ns.defaults.routeStops) + 0.5)
	db.iconScale = Clamp(db.iconScale, ns.ICON_SCALE_MIN, ns.ICON_SCALE_MAX, ns.defaults.iconScale)
	db.iconAlpha = Clamp(db.iconAlpha, 0.3, 1, ns.defaults.iconAlpha)

	if type(db.discoveries) ~= "table" then
		db.discoveries = {}
	end
	if type(db.errors) ~= "table" then
		db.errors = {}
	end
	-- The marker this add-on put last, { mapID, x, y }, while the client still has it.
	if type(db.waypoint) ~= "table" then
		db.waypoint = nil
	end
end

local function LoadSettings()
	-- Written back to its global: that is what the client saves at logout. On a fresh install the
	-- global does not exist yet, and settings kept in a temporary table would never be saved.
	local name = profession.saved
	if type(_G[name]) ~= "table" then
		_G[name] = {}
		ns.freshInstall = true -- the first time: the chat then says where to begin
	end
	local db = _G[name]
	ValidateSettings(db)
	for index = 1, #earlyErrors do
		db.errors[#db.errors + 1] = earlyErrors[index]
	end
	ns.db = db
end

ns.On("ADDON_LOADED", function(_, loaded)
	if loaded ~= ADDON then
		return
	end
	LoadSettings()
	ns.SendMessage("SettingsLoaded")
end)

function ns.IconSize()
	return math.floor(ns.BASE_ICON_SIZE * ns.db.iconScale + 0.5)
end
