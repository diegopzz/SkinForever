-- One line in chat when the character enters a zone that has patches: how many of them lie within
-- the skill, and what grows there.
local ADDON, ns = ...

local L = ns.L
local NAMED = 4 -- kinds named in the line, the best first: a line of chat has little room

-- The line for a zone with patches, and nothing for any other map.
function ns.ZoneLine(mapID)
	local zone = type(mapID) == "number" and ns.zones[mapID]
	if not zone then
		return nil
	end
	local total, within = #zone.spots, 0
	for _, spot in ipairs(zone.spots) do
		if spot.within > 0 then
			within = within + 1
		end
	end
	local link = ns.ZoneLink(mapID, ns.ZoneDisplayName(mapID))
	local line
	if not ns.skill then
		line = L.zone.enteredUnlearned:format(link, total)
	elseif within > 0 then
		line = L.zone.entered:format(link, within, total)
	else
		line = L.zone.enteredNone:format(link, total)
	end
	local names = ns.ZoneKinds(zone, true)
	if #names == 0 then
		names = ns.ZoneKinds(zone, false)
	end
	if #names > 0 then
		line = line .. ": " .. table.concat(names, ", ", 1, math.min(#names, NAMED)) .. (#names > NAMED and ", …" or "")
	end
	return line .. "."
end

-- Nothing is said for the first zone: that is the one the character logged in to.
local seen = false

ns.OnMessage("PlayerZoneChanged", function(mapID)
	if not seen then
		seen = true
		return
	end
	local line = ns.db.announce and ns.ZoneLine(mapID)
	if line then
		ns.Print(line)
	end
end)
