-- /skinf (also /skinforever), the console interface. The English and the Spanish verbs work in
-- every language.
local ADDON, ns = ...

local L, C = ns.L, ns.C

local FILTERS = { skinnable = "skinnable", disponibles = "skinnable", all = "all", todos = "all" }
local ROUTES = { off = "off", no = "off", skill = "skill", nivel = "skill", leather = "leather", cuero = "leather" }
local LEATHERS = {
	auto = "auto", light = "light", ligero = "light", medium = "medium", medio = "medium",
	heavy = "heavy", pesado = "heavy", thick = "thick", grueso = "thick", rugged = "rugged", basto = "rugged",
}
local ROUTE_CYCLE = { "off", "skill", "leather" }
local LEATHER_CYCLE = { "auto", "light", "medium", "heavy", "thick", "rugged" }
local LIBRARIES = { "LibStub", "CallbackHandler-1.0", "HereBeDragons-2.0", "HereBeDragons-Pins-2.0" }
local OPENS_OPTIONS = { options = true, opciones = true, settings = true, ajustes = true }

local function Help()
	for _, line in ipairs(L.help) do
		print(line)
	end
end

local function SetFilter(filter)
	ns.db.filter = filter
	ns.ApplySettings()
	ns.Print(filter == "skinnable" and L.chat.filterSkinnable or L.chat.filterAll)
end

-- The leather the settings and the commands choose: a By leather route follows it.
function ns.SetLeather(leather)
	ns.StopGuide(true)
	ns.db.routeLeather = leather
	ns.UpdateRoute()
	if ns.route then
		ns.Print(L.chat.routeLeather:format(ns.LeatherName(ns.route.tier)))
	elseif ns.db.routeMode ~= "off" and not (ns.db.enabled and ns.db.mapIcons) then
		ns.Print(L.chat.routeUnseen)
	elseif ns.db.routeMode == "leather" then
		ns.Print(L.routeNone)
	end
end

-- Switches the map icons on or off, and says which. Switched on, the add-on is switched on with
-- them: with everything off, the button would say "on" and the map would stay empty.
function ns.ToggleMapIcons()
	local show = not (ns.db.enabled and ns.db.mapIcons)
	ns.db.mapIcons = show
	if show then
		ns.db.enabled = true
	end
	ns.ApplySettings()
	ns.Print(show and L.chat.mapShown or L.chat.mapHidden)
end

local FIND_SHOWN = 8
local SKILL_WORDS = { skill = true, habilidad = true }

-- The levels of the beasts a lookup line names, as the line writes them.
local function Levels(zone)
	if zone.low and zone.high then
		return zone.low < zone.high and L.levelRange:format(zone.low, zone.high) or tostring(zone.high)
	end
	return L.levelUnknown
end

-- How many areas a line names: "12 areas", or "1 area".
function ns.Areas(count)
	return (count == 1 and L.find.areaOne or L.find.areas):format(count)
end

-- Lists zones, the best first: eight at most, and how many more there are.
local function List(found, makeLine)
	local shown = math.min(#found, FIND_SHOWN)
	for index = 1, shown do
		ns.Print(makeLine(index, found[index]))
	end
	if #found > shown then
		ns.Print(L.find.more:format(#found - shown))
	end
end

-- Opens the map of a zone found, and says so.
local function Show(zone)
	if ns.OpenZone(zone.mapID) then
		ns.Print(L.find.showing:format(zone.name))
	end
end

-- Where to raise the skill now: the zones whose beasts teach the most, the best first, and the
-- zone that comes next; then the map of the first of them.
local function WhereSkill()
	local found, beyond = ns.FindSkill()
	if not found then
		ns.Print(L.find.noSkill)
		return
	end
	ns.Print(L.find.skillHeading:format(ns.skill))
	List(found, function(index, zone)
		local line = L.find.skillLine:format(index, ns.ZoneLink(zone.mapID, zone.name), Levels(zone), ns.Areas(zone.areas))
		if zone.some > 0 then
			line = line .. L.find.skillSome:format(zone.best)
		end
		return line
	end)
	if beyond then
		local level = beyond.low and beyond.high and beyond.low ~= beyond.high and L.levelRange:format(beyond.low, beyond.high)
			or tostring(beyond.high or beyond.low)
		ns.Print(L.find.beyond:format(beyond.required, ns.ZoneLink(beyond.mapID, beyond.name), level))
	end
	if #found > 0 then
		Show(found[1])
	end
end

-- One zone of a list of beasts, or of zones: its levels, its areas, and how many are within
-- the character's skill.
local function Placed(index, zone)
	return L.find.placeLine:format(index, ns.ZoneLink(zone.mapID, zone.name), Levels(zone), ns.Areas(zone.areas), zone.within)
end

-- What a word names, tried in the order a word is taken in: a leather, or anything a skin gives
-- where any does, first, as it always was. Then a zone, and only then a beast: a place is asked
-- for by its name before the beasts that are named after it, "durotar" being Durotar and not the
-- Durotar Tiger. A thing that no skin on any map gives is not an answer where a zone or a beast is
-- called by the word: "tiger" is asked for tigers, not for the Primal Tiger Leather that is nowhere
-- skinned; it is said to be nowhere only where nothing else is called so. Returns "skins" with the
-- zones that give it, what was looked for and a line to print where other beasts than the ordinary
-- had to be counted; "zones" with the zones; "beasts" with the zones that hold them and the beasts
-- themselves. Nothing names nothing.
local function Named(query)
	local skins, what, note = ns.FindSkins(query)
	local skinned = what ~= nil and #skins > 0
	local zones = not skinned and ns.FindZones(query) or nil
	local beasts = nil
	if not (skinned or zones) then
		zones, beasts = ns.FindBeasts(query)
	end
	if skinned then
		return "skins", skins, what, note
	elseif zones and not beasts then
		return "zones", zones
	elseif zones then
		return "beasts", zones, beasts
	elseif what then
		return "skins", skins, what, note
	end
	return nil
end

-- Says what to call the beasts found: one by its name, more by how many and by the word that
-- found them, and then their names, the first four.
local function NameBeasts(beasts, word)
	local names = {}
	for _, creature in pairs(beasts) do
		names[#names + 1] = ns.CreatureName(creature)
	end
	table.sort(names)
	if #names == 1 then
		ns.Print(L.find.oneBeast:format(names[1]))
		return
	end
	ns.Print(L.find.beasts:format(#names, word))
	local shown = math.min(#names, 4)
	if #names > shown then
		names[shown] = L.find.andMore:format(#names - shown + 1)
	end
	ns.Print(table.concat(names, ", ", 1, shown))
end

-- Lists where what `query` names is, the best zones first, and shows the map of the best of them:
-- where a leather or anything a skin gives comes from, where a beast lives, or the areas of a
-- zone. "skill" asks where to raise the skill instead. A plural that names nothing is tried as a
-- singular, "boars" as "boar". `query` may be a creature itself, from the window of an area.
function ns.WhereIs(query)
	if type(query) == "table" then
		local zones, beasts = ns.FindBeasts(query)
		if zones then
			NameBeasts(beasts, ns.CreatureName(query))
			List(zones, Placed)
			Show(zones[1])
		end
		return
	end
	if query == "" then
		ns.Print(L.find.ask)
		return
	end
	if SKILL_WORDS[ns.Fold(query)] then
		WhereSkill()
		return
	end
	-- "trainer", on its own or with a zone after it.
	local first, rest = query:match("^(%S+)%s*(.-)$")
	if ns.AsksForTrainer(ns.Fold(first or "")) then
		ns.WhereToTrain(rest or "")
		return
	end
	local kind, found, third, note = Named(query)
	local tried = query
	if not kind then
		tried = ns.Singular(query)
		if tried ~= query then
			kind, found, third, note = Named(tried)
		end
	end
	if not kind then
		if SKILL_WORDS[ns.Fold(tried)] then
			WhereSkill()
			return
		end
		ns.Print(L.find.none:format(query))
		return
	end
	if kind == "skins" then
		ns.Print(L.find.heading:format(third))
		if #found == 0 then
			ns.Print(L.find.nowhere:format(third))
			return
		end
		if note then
			ns.Print(note)
		end
		List(found, function(index, zone)
			return L.find.line:format(index, ns.ZoneLink(zone.mapID, zone.name), math.floor(zone.percent + 0.5), Levels(zone), ns.Areas(zone.areas))
		end)
	elseif kind == "beasts" then
		NameBeasts(third, tried)
		List(found, Placed)
	else
		ns.Print(L.find.zoneHeading:format(tried))
		List(found, Placed)
	end
	Show(found[1])
end

-- Follow the displayed order when possible. Recheck arrival even between timer
-- ticks. With routes off, plan a one-time skill route without changing settings.
local function NextStop()
	local mode = ns.db.routeMode
	local plan = ns.BuildRoute(ns.playerMapID, ns.route, mode == "off" and "skill" or mode)
	if plan and not plan.allReached and plan.stops[1] then
		ns.SetWaypoint(plan.stops[1], plan)
	else
		ns.Print(L.routeNone)
	end
end

-- Points the client's waypoint, and with it the arrow, at the closest area shown in the player's
-- zone: the next one when the character stands on the closest already, unless there is no other.
function ns.WaypointToNearest()
	local mapID = ns.playerMapID
	local zone = mapID and ns.zones[mapID]
	local position = mapID and C_Map.GetPlayerMapPosition and C_Map.GetPlayerMapPosition(mapID, "player")
	local x, y = ns.SplitPosition(position)
	if not (zone and x and y) then
		ns.Print(L.noSpot)
		return false
	end
	local nearest = ns.NearestShown(zone, x, y)
	if not nearest then
		ns.Print(L.noSpot)
		return false
	end
	return ns.SetWaypoint(nearest)
end

local function CountSpots()
	local zones, spots = 0, 0
	for _, zone in pairs(ns.zones) do
		zones = zones + 1
		spots = spots + #zone.spots
	end
	return zones, spots
end

-- One line of the error log: when, in which version, where, and what.
local function ErrorLine(record)
	local when = record.at and record.at > 0 and date and date("%Y-%m-%d %H:%M", record.at) or "?"
	ns.Print(C.dim .. when .. "  v" .. tostring(record.version or "?") .. "  " .. tostring(record.where) .. ": "
		.. tostring(record.err) .. "|r")
end

local function ShowErrors()
	local list = ns.db.errors
	if #list == 0 then
		ns.Print(L.chat.errorsNone)
		return
	end
	for index = 1, #list do
		ErrorLine(list[index])
	end
end

local function ClearErrors()
	ns.ClearErrors()
	ns.Print(L.chat.errorsCleared)
end

local function OnOff(on)
	return on and L.status.on or L.status.off
end

-- Prints what the add-on loaded, for when something looks wrong in game.
local function Status()
	ns.Print(L.status.version:format(ns.version, ns.Locale))
	if ns.skill then
		ns.Print(L.status.skill:format(ns.skill))
	else
		ns.Print(L.status.noSkill)
	end
	local zones, spots = CountSpots()
	local missing = ns.unresolvedZones or {}
	ns.Print(L.status.zones:format(zones, #missing, spots))
	if #missing > 0 then
		ns.Print(L.zonesUnresolved:format(table.concat(missing, ", ")))
	end
	local shown, total = 0, 0
	local viewed = ns.viewedMapID and ns.zones[ns.viewedMapID]
	for _, spot in ipairs(viewed and viewed.spots or {}) do
		total = total + 1
		if spot.shown then
			shown = shown + 1
		end
	end
	ns.Print(L.status.spots:format(shown, total))
	-- The switches, each said to be on or off: an empty map is most often one of them.
	ns.Print(L.status.switches:format(OnOff(ns.db.enabled and ns.db.mapIcons), OnOff(ns.db.minimap), OnOff(ns.db.zoomedOut)))
	local loaded = {}
	for _, name in ipairs(LIBRARIES) do
		local library, minor
		if name == "LibStub" then
			-- the registry does not list itself; it keeps its version in a field of its own
			library, minor = LibStub, LibStub and LibStub.minor
		elseif LibStub then
			library, minor = LibStub(name, true)
		end
		loaded[#loaded + 1] = library and (name .. " r" .. tostring(minor)) or (name .. " (" .. L.statusMissing .. ")")
	end
	ns.Print(L.status.libraries:format(table.concat(loaded, ", ")))
	local discoveries = 0
	for _ in pairs(ns.db.discoveries) do
		discoveries = discoveries + 1
	end
	ns.Print(L.status.discoveries:format(discoveries))
	local errors = ns.db.errors
	-- Errors from a version before this one say nothing of this one: counted apart.
	local mine = 0
	for _, record in ipairs(errors) do
		if record.version == ns.version then
			mine = mine + 1
		end
	end
	ns.Print(L.status.errors:format(#errors, mine))
	-- The last few, so that a screenshot of the status says what went wrong.
	for index = math.max(1, #errors - 2), #errors do
		ErrorLine(errors[index])
	end
end

SLASH_SKINFOREVER1 = "/skinf"
SLASH_SKINFOREVER2 = "/skinforever"
SlashCmdList.SKINFOREVER = ns.Guard("command", function(message)
	-- The words as typed, and the command's word without its accent, as it may have been typed:
	-- "dónde" is "donde". A name is then said again as it was written, "Durotar" and not "durotar".
	local word, typed = (message or ""):match("^%s*(%S*)%s*(.-)%s*$")
	local argument = ns.Lower(typed)
	local command = ns.Fold and ns.Fold(word) or ns.Lower(word)
	if command == "help" or command == "ayuda" then
		Help()
	elseif command == "" or OPENS_OPTIONS[command] then
		-- As the line on loading says it does: /skinf on its own opens the add-on's page in the
		-- game's options. On a client that has no such page, the commands are listed instead.
		if ns.OpenSettings() == false then
			Help()
		end
	elseif command == "show" or command == "mostrar" then
		-- The map's switch with it, as the settings page sets both: "shown" over an empty map
		-- would say what is not so.
		ns.db.enabled, ns.db.mapIcons = true, true
		ns.ApplySettings()
		ns.Print(L.chat.shown)
	elseif command == "hide" or command == "ocultar" then
		ns.db.enabled, ns.db.mapIcons = false, false
		ns.ApplySettings()
		ns.Print(L.chat.hidden)
	elseif command == "map" or command == "mapa" then
		ns.ToggleMapIcons()
	elseif command == "minimap" or command == "minimapa" then
		ns.db.minimap = not ns.db.minimap
		ns.ApplySettings()
		-- Switched on while the icons are off, nothing comes on the minimap: said, not left to
		-- look like a switch that does nothing.
		local unseen = ns.db.minimap and not (ns.db.enabled and ns.db.mapIcons)
		ns.Print(unseen and L.chat.minimapUnseen or ns.db.minimap and L.chat.minimapOn or L.chat.minimapOff)
	elseif command == "filter" or command == "filtro" then
		SetFilter(FILTERS[argument] or ns.Step({ "skinnable", "all" }, ns.db.filter))
	elseif command == "route" or command == "ruta" then
		ns.SetRouteMode(ROUTES[argument] or ns.Step(ROUTE_CYCLE, ns.db.routeMode))
	elseif command == "leather" or command == "cuero" then
		ns.SetLeather(LEATHERS[argument] or ns.Step(LEATHER_CYCLE, ns.db.routeLeather))
	elseif command == "guide" or command == "guia" then
		ns.StartGuide(argument)
	elseif command == "skip" or command == "saltar" then
		ns.SkipGuide()
	elseif command == "stop" or command == "parar" then
		ns.StopGuide()
	elseif command == "next" or command == "siguiente" then
		NextStop()
	elseif command == "waypoint" or command == "marcador" then
		ns.WaypointToNearest()
	elseif command == "discover" or command == "descubrir" then
		ns.DiscoverFromTarget()
	elseif command == "find" or command == "buscar" or command == "where" or command == "donde" then
		ns.WhereIs(typed)
	elseif ns.AsksForTrainer(command) then
		ns.WhereToTrain(typed)
	elseif command == "status" or command == "estado" then
		Status()
	elseif command == "errors" or command == "errores" then
		if argument == "clear" or argument == "borrar" then
			ClearErrors()
		else
			ShowErrors()
		end
	elseif command == "refresh" or command == "actualizar" then
		ns.ApplySettings()
		ns.Print(L.chat.refreshed)

	else
		ns.Print(L.unknownCommand)
	end
end)
