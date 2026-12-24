-- The add-on's command, the console interface. The English and the Spanish verbs work in every
-- language; the command's own words are the add-on's, as its Profession.lua has them.
local ADDON, ns = ...

local L, C = ns.L, ns.C
local command = ns.profession.command

local FILTERS = { within = "within", disponibles = "within", all = "all", todos = "all" }
local ROUTES = { off = "off", no = "off", skill = "skill", nivel = "skill", kind = "kind", tipo = "kind" }
local ROUTE_CYCLE = { "off", "skill", "kind" }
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
	ns.Print(filter == "within" and L.chat.filterWithin or L.chat.filterAll)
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

-- How many patches a line names: "12 patches", or "1 patch".
function ns.Areas(count)
	return (count == 1 and L.find.patchOne or L.find.patches):format(count)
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

-- Where to raise the skill now: the zones whose patches teach the most, the best first, and the
-- zone that comes next; then the map of the first of them.
local function WhereSkill()
	local found, beyond = ns.FindSkill()
	if not found then
		ns.Print(L.find.noSkill)
		return
	end
	ns.Print(L.find.skillHeading:format(ns.skill))
	List(found, function(index, zone)
		local line = L.find.skillLine:format(index, ns.ZoneLink(zone.mapID, zone.name), ns.Areas(zone.patches))
		if zone.some > 0 then
			line = line .. L.find.skillSome:format(zone.best)
		end
		return line
	end)
	if beyond then
		ns.Print(L.find.beyond:format(beyond.required, ns.ZoneLink(beyond.mapID, beyond.name), ns.NodeName(beyond.node)))
	end
	if #found > 0 then
		Show(found[1])
	end
end

-- One zone of a list: its patches, and how many are within the character's skill.
local function Placed(index, zone)
	return L.find.placeLine:format(index, ns.ZoneLink(zone.mapID, zone.name), ns.Areas(zone.patches), zone.within)
end

-- What a word names, tried in the order a word is taken in: a kind of node, then a zone, and only
-- then an item gathering gives: a place is asked for by its name before a node that is named
-- after it. Returns "nodes" with the zones that hold them and the nodes themselves; "zones" with
-- the zones; or "loot" with the zones that give it, what was looked for and a line to print where
-- nodes above the skill had to be counted. Nothing names nothing.
local function Named(query)
	local zones, nodes = ns.FindNodes(query)
	if zones then
		return "nodes", zones, nodes
	end
	zones = ns.FindZones(query)
	if zones then
		return "zones", zones
	end
	local loot, what, note = ns.FindLoot(query)
	if loot and #loot > 0 then
		return "loot", loot, what, note
	end
	return nil
end

-- Says what to call the nodes found: one by its name, more by how many and by the word that
-- found them, and then their names, the first four.
local function NameKinds(nodes, word)
	local names = {}
	for _, node in pairs(nodes) do
		names[#names + 1] = ns.NodeName(node)
	end
	table.sort(names)
	if #names == 1 then
		ns.Print(L.find.oneKind:format(names[1]))
		return
	end
	ns.Print(L.find.kinds:format(#names, word))
	local shown = math.min(#names, 4)
	if #names > shown then
		names[shown] = L.find.andMore:format(#names - shown + 1)
	end
	ns.Print(table.concat(names, ", ", 1, shown))
end

-- Lists where what `query` names is, the best zones first, and shows the map of the best of them:
-- where a kind of node is found, where an item gathering gives comes from, or the patches of a
-- zone. "skill" asks where to raise the skill instead. A plural that names nothing is tried as a
-- singular, "herbs" as "herb". `query` may be a node itself, from the window of a patch.
function ns.WhereIs(query)
	if type(query) == "table" then
		local zones, nodes = ns.FindNodes(query)
		if zones then
			NameKinds(nodes, ns.NodeName(query))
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
		ns.Print(L.find.none:format(query))
		return
	end
	if kind == "nodes" then
		NameKinds(third, tried)
		List(found, Placed)
	elseif kind == "loot" then
		ns.Print(L.find.heading:format(third))
		if note then
			ns.Print(note)
		end
		List(found, function(index, zone)
			return L.find.line:format(index, ns.ZoneLink(zone.mapID, zone.name), math.floor(zone.percent + 0.5), ns.Areas(zone.areas))
		end)
	else
		ns.Print(L.find.zoneHeading:format(tried))
		List(found, Placed)
	end
	Show(found[1])
end

-- The kind of node a word names, by its name in any language the tables have or in English, as
-- "dreamfoil" names Dreamfoil; "auto" as it is. Nothing for a word that names none, or more than one.
function ns.KindByWord(word)
	if word == "auto" then
		return "auto"
	end
	local key = ns.Key(word)
	local found = nil
	for kindID, node in pairs(ns.nodes) do
		local hit = key ~= "" and (ns.Key(node.name) == key or ns.Key(ns.NodeName(node)) == key)
		if not hit then
			for _, names in pairs(ns.NodeNames or {}) do
				if names[kindID] and ns.Key(names[kindID]) == key then
					hit = true
					break
				end
			end
		end
		if hit then
			if found then
				return nil -- two kinds answer to the word: none is chosen
			end
			found = kindID
		end
	end
	return found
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

-- Points the client's waypoint, and with it the arrow, at the closest patch shown in the player's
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
		ns.Print(L.status.skill:format(ns.SkillName(), ns.skill))
	else
		ns.Print(L.status.noSkill)
	end
	local zones, spots = CountSpots()
	local missing = ns.unresolvedZones or {}
	ns.Print(L.status.zones:format(zones, spots, #missing))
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

_G["SLASH_" .. ADDON:upper() .. "1"] = ns.profession.commands[1]
_G["SLASH_" .. ADDON:upper() .. "2"] = ns.profession.commands[2]
SlashCmdList[ADDON:upper()] = ns.Guard("command", function(message)
	-- The words as typed, and the command's word without its accent, as it may have been typed:
	-- "dónde" is "donde". A name is then said again as it was written, "Durotar" and not "durotar".
	local word, typed = (message or ""):match("^%s*(%S*)%s*(.-)%s*$")
	local argument = ns.Lower(typed)
	local name = ns.Fold and ns.Fold(word) or ns.Lower(word)
	if name == "help" or name == "ayuda" then
		Help()
	elseif name == "" or OPENS_OPTIONS[name] then
		-- As the line on loading says it does: the command on its own opens the add-on's page in
		-- the game's options. On a client that has no such page, the commands are listed instead.
		if ns.OpenSettings() == false then
			Help()
		end
	elseif name == "show" or name == "mostrar" then
		-- The map's switch with it, as the settings page sets both: "shown" over an empty map
		-- would say what is not so.
		ns.db.enabled, ns.db.mapIcons = true, true
		ns.ApplySettings()
		ns.Print(L.chat.shown)
	elseif name == "hide" or name == "ocultar" then
		ns.db.enabled, ns.db.mapIcons = false, false
		ns.ApplySettings()
		ns.Print(L.chat.hidden)
	elseif name == "map" or name == "mapa" then
		ns.ToggleMapIcons()
	elseif name == "minimap" or name == "minimapa" then
		ns.db.minimap = not ns.db.minimap
		ns.ApplySettings()
		-- Switched on while the icons are off, nothing comes on the minimap: said, not left to
		-- look like a switch that does nothing.
		local unseen = ns.db.minimap and not (ns.db.enabled and ns.db.mapIcons)
		ns.Print(unseen and L.chat.minimapUnseen or ns.db.minimap and L.chat.minimapOn or L.chat.minimapOff)
	elseif name == "filter" or name == "filtro" then
		SetFilter(FILTERS[argument] or ns.Step({ "within", "all" }, ns.db.filter))
	elseif name == "route" or name == "ruta" then
		ns.SetRouteMode(ROUTES[argument] or ns.Step(ROUTE_CYCLE, ns.db.routeMode))
	elseif name == "kind" or name == "tipo" then
		-- With a name, the kind it names; with none, the best there is.
		local kind = argument ~= "" and ns.KindByWord(typed) or nil
		if argument ~= "" and not kind then
			ns.Print(L.find.none:format(typed))
		else
			ns.SetKind(kind or "auto")
		end
	elseif name == "guide" or name == "guia" then
		ns.StartGuide(argument)
	elseif name == "skip" or name == "saltar" then
		ns.SkipGuide()
	elseif name == "stop" or name == "parar" then
		ns.StopGuide()
	elseif name == "next" or name == "siguiente" then
		NextStop()
	elseif name == "waypoint" or name == "marcador" then
		ns.WaypointToNearest()
	elseif name == "save" or name == "guardar" then
		ns.SaveHovered()
	elseif name == "find" or name == "buscar" or name == "where" or name == "donde" then
		ns.WhereIs(typed)
	elseif ns.AsksForTrainer(name) then
		ns.WhereToTrain(typed)
	elseif name == "status" or name == "estado" then
		Status()
	elseif name == "errors" or name == "errores" then
		if argument == "clear" or argument == "borrar" then
			ClearErrors()
		else
			ShowErrors()
		end
	elseif name == "refresh" or name == "actualizar" then
		ns.ApplySettings()
		ns.Print(L.chat.refreshed)

	else
		ns.Print(L.unknownCommand)
	end
end)
