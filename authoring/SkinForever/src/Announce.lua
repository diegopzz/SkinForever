-- One line in chat when the character enters a zone that has skinning areas: how many of them
-- lie within the skill, and what leather is there.
local ADDON, ns = ...

local L, C = ns.L, ns.C

-- The leathers the skins of `zone` give, the lowest first, as their names joined: of the areas the
-- character can skin and, where there are none, of every area.
local function Leathers(zone)
	local within, all = {}, {}
	for _, spot in ipairs(zone.spots) do
		for _, row in ipairs(spot.rows or {}) do
			local tier = row.creature.tier
			if tier then
				all[tier] = true
				if row.status ~= "locked" then
					within[tier] = true
				end
			end
		end
	end
	local set = next(within) and within or all
	local names = {}
	for _, tier in ipairs(ns.TIERS) do
		if set[tier] then
			names[#names + 1] = ns.LeatherName(tier)
		end
	end
	return table.concat(names, ", ")
end

-- The line for a zone with skinning areas, and nothing for any other map.
function ns.ZoneLine(mapID)
	local zone = type(mapID) == "number" and ns.zones[mapID]
	if not zone then
		return nil
	end
	local total, within = #zone.spots, 0
	for _, spot in ipairs(zone.spots) do
		if spot.skinnable > 0 then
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
	local leathers = Leathers(zone)
	if leathers ~= "" then
		line = line .. ": " .. leathers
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
