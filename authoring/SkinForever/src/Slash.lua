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

local function Help()
	for _, line in ipairs(L.help) do
		print(line)
	end
end

-- The next setting in `cycle` after `current`.
local function Next(cycle, current)
	for index = 1, #cycle do
		if cycle[index] == current then
			return cycle[index % #cycle + 1]
		end
	end
	return cycle[1]
end

local function SetFilter(filter)
	ns.db.filter = filter
	ns.ApplySettings()
	ns.Print(filter == "skinnable" and L.chat.filterSkinnable or L.chat.filterAll)
end

local function SetLeather(leather)
	ns.db.routeLeather = leather
	ns.UpdateRoute()
	ns.UpdatePanel()
	if ns.route then
		ns.Print(L.chat.routeLeather:format(L.leather[ns.route.tier]))
	elseif ns.db.routeMode == "leather" then
		ns.Print(L.routeNone)
	end
end

-- Switches the map icons on or off, and says which.
function ns.ToggleMapIcons()
	ns.db.mapIcons = not ns.db.mapIcons
	ns.ApplySettings()
	ns.Print(ns.db.mapIcons and L.chat.mapShown or L.chat.mapHidden)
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
		local line = L.find.skillLine:format(index, ns.ZoneLink(zone.mapID, zone.name), Levels(zone), zone.areas)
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

-- Lists where a leather, or anything a skin gives, comes from: the best zones first. Then shows
-- the map of the best of them. "skill" asks where to raise the skill instead.
local function Find(query)
	if query == "" then
		ns.Print(L.find.ask)
		return
	end
	if SKILL_WORDS[ns.Fold(query)] then
		WhereSkill()
		return
	end
	local found, what, note = ns.FindSkins(query)
	if not what then
		ns.Print(L.find.none:format(query))
		return
	end
	ns.Print(L.find.heading:format(what))
	if #found == 0 then
		ns.Print(L.find.nowhere:format(what))
		return
	end
	if note then
		ns.Print(note)
	end
	List(found, function(index, zone)
		return L.find.line:format(index, ns.ZoneLink(zone.mapID, zone.name), math.floor(zone.percent + 0.5), Levels(zone), zone.areas)
	end)
	Show(found[1])
end

-- The lookup of the settings' "Where?": where the chosen leather comes from or, with "Best
-- available", where to raise the skill now.
function ns.FindLeather(key)
	if key == "auto" or not key then
		WhereSkill()
	else
		Find(key)
	end
end


-- Points the client's waypoint at the closest spot shown in the player's zone.
function ns.WaypointToNearest()
	local mapID = ns.playerMapID
	local zone = mapID and ns.zones[mapID]
	local position = mapID and C_Map.GetPlayerMapPosition and C_Map.GetPlayerMapPosition(mapID, "player")
	local x, y = ns.SplitPosition(position)
	if not (zone and x and y) then
		return false
	end
	local nearest, best = nil, math.huge
	for _, spot in ipairs(zone.spots) do
		if spot.shown then
			local dx, dy = spot.x - x, spot.y - y
			local distance = dx * dx + dy * dy
			if distance < best then
				nearest, best = spot, distance
			end
		end
	end
	if not nearest then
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
	ns.Print(L.status.errors:format(#errors))
	-- The last few, so that a screenshot of the status says what went wrong.
	for index = math.max(1, #errors - 2), #errors do
		ErrorLine(errors[index])
	end
end

SLASH_SKINFOREVER1 = "/skinf"
SLASH_SKINFOREVER2 = "/skinforever"
SlashCmdList.SKINFOREVER = ns.Guard("command", function(message)
	local word, argument = ns.Lower(message or ""):match("^%s*(%S*)%s*(.-)%s*$")
	-- The word without its accent, as it may have been typed: "dónde" is "donde".
	local command = ns.Fold and ns.Fold(word) or word
	if command == "" or command == "help" or command == "ayuda" then
		Help()
	elseif command == "show" or command == "mostrar" then
		ns.db.enabled = true
		ns.ApplySettings()
		ns.Print(L.chat.shown)
	elseif command == "hide" or command == "ocultar" then
		ns.db.enabled = false
		ns.ApplySettings()
		ns.Print(L.chat.hidden)
	elseif command == "map" or command == "mapa" then
		ns.ToggleMapIcons()
	elseif command == "minimap" or command == "minimapa" then
		ns.db.minimap = not ns.db.minimap
		ns.ApplySettings()
		ns.Print(ns.db.minimap and L.chat.minimapOn or L.chat.minimapOff)
	elseif command == "filter" or command == "filtro" then
		SetFilter(FILTERS[argument] or Next({ "skinnable", "all" }, ns.db.filter))
	elseif command == "route" or command == "ruta" then
		ns.SetRouteMode(ROUTES[argument] or Next(ROUTE_CYCLE, ns.db.routeMode))
	elseif command == "leather" or command == "cuero" then
		SetLeather(LEATHERS[argument] or Next(LEATHER_CYCLE, ns.db.routeLeather))
	elseif command == "waypoint" or command == "marcador" then
		if not ns.WaypointToNearest() then
			ns.Print(L.noSpot)
		end
	elseif command == "discover" or command == "descubrir" then
		ns.DiscoverFromTarget()
	elseif command == "find" or command == "buscar" or command == "where" or command == "donde" then
		Find(argument)
	elseif command == "options" or command == "opciones" or command == "settings" or command == "ajustes" then
		ns.OpenSettings()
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
