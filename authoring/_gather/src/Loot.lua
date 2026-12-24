-- What gathering a node gives, and where to go for a node or for what it gives. The chances are
-- the generated tables': what players' own gathering counts say of WoW: Forever, kind by kind.
local ADDON, ns = ...

local L = ns.L

local named = {} -- itemID -> its name in the character's language, once the client has told it
local nodeIcons = {} -- kindID -> the icon of what gathering it gives, once the client has told it

-- The name of an item as the client shows it, in the character's language: nothing until the
-- client has told it, as it learns items one at a time. Told once, it is remembered.
function ns.ClientItemName(itemID)
	local name = named[itemID]
	if name then
		return name
	end
	if C_Item and C_Item.GetItemNameByID then
		name = C_Item.GetItemNameByID(itemID)
	end
	if not name and GetItemInfo then
		name = GetItemInfo(itemID)
	end
	if type(name) == "string" and name ~= "" then
		named[itemID] = name
		return name
	end
	return nil
end

-- The name of an item as the character reads it: as the client shows it; where the client will
-- not say yet, the English name from the data stands in, and nothing is remembered, so that the
-- client is asked again next time.
function ns.ItemName(itemID)
	return ns.ClientItemName(itemID) or (ns.Items and ns.Items[itemID]) or tostring(itemID)
end

-- A rank of the profession, by the spell that is learned with it, named as the strings have it in
-- the character's language. The client is not asked: it gives the spell of every rank the name
-- of the profession itself ("Herbalism"), which does not say which rank is meant.
function ns.RankName(spellID)
	return L.rank[spellID] or tostring(spellID)
end

-- The profession by the name the client gives the skill; where it says nothing, as the strings
-- have it.
function ns.SkillName()
	local info = C_SkillInfo and C_SkillInfo.GetSkillLineInfoByID and C_SkillInfo.GetSkillLineInfoByID(ns.profession.skillLine)
	local name = type(info) == "table" and info.name or nil
	return type(name) == "string" and name ~= "" and name or L.profession.skill
end

-- Asks the client for the name of every item the data knows. It learns them one at a time and
-- answers in the character's language; from then on a search by name finds the item there too.
function ns.AskItemNames()
	for itemID in pairs(ns.Items or {}) do
		ns.ItemName(itemID)
	end
end

-- The icon the client gives the first item gathering `node` gives; nothing until the client has
-- that item, as it learns items one at a time.
function ns.ItemIcon(itemID)
	local icon = C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(itemID)
	if not icon and GetItemIcon then
		icon = GetItemIcon(itemID)
	end
	return type(icon) == "string" and icon ~= "" and icon or nil
end

-- The icon the client gives the item that stands for `node`: the herb or the ore itself, where
-- gathering gives it; a kind of the like where nothing is on record yet (see ns.KindItem). Nothing
-- where neither is. Told once, it is kept: every icon on the map asks for it.
function ns.NodeIcon(node)
	local icon = nodeIcons[node.id]
	if icon then
		return icon
	end
	local item = ns.KindItem and ns.KindItem[node.id]
	icon = item and ns.ItemIcon(item) or nil
	if icon then
		nodeIcons[node.id] = icon
	end
	return icon
end

-- The texture for the icon of `spot`: that of its best kind of node, the one the ring's colour
-- speaks of; where the client has none, that of the next; and the add-on's own marker where it
-- has none of any. Says as well whether it is a node's own.
function ns.SpotIcon(spot)
	for _, row in ipairs(spot.rows or {}) do
		local icon = ns.NodeIcon(row.node)
		if icon then
			return icon, true
		end
	end
	return ns.MARKER, false
end

local MARKER_INSET, ICON_INSET = 0.06, 0.07 -- as a share of the texture's side, cut off on every side
-- Gives the `icon` texture of a pin with `spot` its face: the plant's or the ore's own icon in its
-- ring, as the map and the minimap draw it. An icon of the client's has a border of its own, cut
-- off with a wider margin than the marker's. Asked again for the same face, nothing is set again.
function ns.SetIconFace(pin, spot)
	local texture, own = ns.SpotIcon(spot)
	if pin.face ~= texture then
		pin.face = texture
		local inset = own and ICON_INSET or MARKER_INSET
		pin.icon:SetTexture(texture)
		pin.icon:SetTexCoord(inset, 1 - inset, inset, 1 - inset)
	end
end

-- What gathering `node` gives, the likeliest `limit` of them: the first with how many, as
-- "Peacebloom 1-3"; the rest with how likely, as "Swiftthistle 20%".
function ns.LootText(node, limit)
	local results = ns.Loot and ns.Loot[node.id]
	if not results then
		return L.noLoot
	end
	local parts = {}
	for index = 1, math.min(limit or #results, #results) do
		local result = results[index]
		local text = ns.ItemName(result[1])
		if index == 1 or result[2] >= 100 then
			text = text .. " " .. (result[3] ~= result[4] and result[3] .. "-" .. result[4] or result[3])
		else
			text = text .. " " .. result[2] .. "%"
		end
		parts[#parts + 1] = text
	end
	return table.concat(parts, ", ")
end

-- How likely gathering `node` is to give `itemID`, in percent.
function ns.LootChance(node, itemID)
	local results = ns.Loot and ns.Loot[node.id] or {}
	for index = 1, #results do
		if results[index][1] == itemID then
			return results[index][2]
		end
	end
	return 0
end

-- What the nodes of `rows` give on the whole: { { itemID, summed chance }, ... }, likeliest first,
-- and how many rows went in. Nodes above the character's skill are left out.
local function Pool(rows)
	local totals, count = {}, 0
	for _, row in ipairs(rows) do
		local results = row.status ~= "locked" and ns.Loot and ns.Loot[row.node.id]
		if results then
			count = count + 1
			for index = 1, #results do
				totals[results[index][1]] = (totals[results[index][1]] or 0) + results[index][2]
			end
		end
	end
	local list = {}
	for item, total in pairs(totals) do
		list[#list + 1] = { item, total }
	end
	table.sort(list, function(a, b)
		return a[2] > b[2] or (a[2] == b[2] and a[1] < b[1])
	end)
	return list, count
end

local SHARE_NAMED, SPOT_SHARES = 5, 3 -- percent below which a result is not named, and how many at most

-- What the nodes of a patch give on the whole, the likeliest few: "Peacebloom 64%, Earthroot 36%".
-- Nothing for a patch nothing is on record for.
function ns.SpotLootText(spot)
	local list, count = Pool(spot.rows or {})
	local parts = {}
	for index = 1, math.min(SPOT_SHARES, #list) do
		local share = list[index][2] / count
		if share >= SHARE_NAMED then
			parts[#parts + 1] = ns.ItemName(list[index][1]) .. " " .. math.floor(share + 0.5) .. "%"
		end
	end
	return #parts > 0 and table.concat(parts, ", ") or nil
end

-- The kinds of node of a patch, each once, the best first, as the character reads their names.
function ns.SpotKinds(spot)
	local seen, names = {}, {}
	for _, row in ipairs(spot.rows or {}) do
		if not seen[row.node.id] then
			seen[row.node.id] = true
			names[#names + 1] = ns.NodeName(row.node)
		end
	end
	return names
end

-- The accented Latin letters names are written with, each with its accent taken off, so that
-- "dreamfoil" finds "Dreamfoil" and nothing is missed for an accent. In the way the client writes
-- text each is two bytes, and the second says which letter it is.
local PLAIN = {
	[0x81] = "a", [0xA0] = "a", [0xA1] = "a", [0xA3] = "a", [0xA4] = "a", [0xA5] = "a", -- Á à á ã ä å
	[0x89] = "e", [0xA8] = "e", [0xA9] = "e", [0xAB] = "e", -- É è é ë
	[0x8D] = "i", [0xAC] = "i", [0xAD] = "i", [0xAF] = "i", -- Í ì í ï
	[0x93] = "o", [0xB2] = "o", [0xB3] = "o", [0xB5] = "o", [0xB6] = "o", [0xB8] = "o", -- Ó ò ó õ ö ø
	[0x9A] = "u", [0xB9] = "u", [0xBA] = "u", [0xBC] = "u", -- Ú ù ú ü
	[0x91] = "n", [0xB1] = "n", -- Ñ ñ
	[0x87] = "c", [0xA7] = "c", -- Ç ç
}

-- `word` in small letters with its accents off, read byte by byte: the client's patterns do not
-- treat the bytes above 127 alike on every build. A Latin letter of the table is written plain, a
-- capital Cyrillic letter is written small, and every other letter is kept as it is written, in
-- whatever language: a name in Russian, Korean or Chinese is looked for as it is spelled.
local function Fold(word)
	local out, index = {}, 1
	while index <= #word do
		local first, second = word:byte(index, index + 1)
		if first == 195 and PLAIN[second] then
			out[#out + 1] = PLAIN[second]
			index = index + 2
		elseif first == 208 and second and second >= 0x80 and second <= 0x9F then
			-- А to Џ: the small letter is 16 on in the next range, or 32 on in this one.
			out[#out + 1] = second < 0x90 and string.char(209, second + 16) or string.char(208, second + 32)
			index = index + 2
		elseif first < 128 then
			out[#out + 1] = string.char(first >= 65 and first <= 90 and first + 32 or first)
			index = index + 1
		else
			out[#out + 1] = string.char(first)
			index = index + 1
		end
	end
	return table.concat(out)
end
ns.Fold = Fold -- the commands fold their word the same way

-- `text` as a word is looked for in names by: in small letters, its accents off, and without its
-- spaces and marks, so that "ungoro" finds "Un'Goro Crater". The marks are the writing's own; a
-- letter of any language stays.
local function Key(text)
	return (Fold(text):gsub("[%s%p%c]", ""))
end
ns.Key = Key -- the trainers are looked for by a zone's name the same way

-- A word without the "s" a plural ends in, to be tried where the word itself names nothing:
-- "herbs" is looked up as "herb". The word as it is where there is no such ending.
function ns.Singular(word)
	local plain = ns.Lower(word)
	return #plain > 3 and plain:sub(-1) == "s" and plain:sub(1, -2) or word
end

-- The least a word must have to look nodes and zones up by: with two letters "a" would name
-- half the world.
local LEAST = 3

-- What `query` asks for among the items: every item whose name has the query in it, in English or
-- as the client shows it. One item is named, more are counted: a line of chat has little room.
-- Nothing when nothing is.
local function Items(query)
	local items, name = {}, nil
	for itemID in pairs(ns.Items or {}) do
		local candidate = ns.ItemName(itemID)
		if Fold(candidate):find(Fold(query), 1, true) then
			items[#items + 1] = itemID
			name = candidate
		end
	end
	table.sort(items)
	if #items == 0 then
		return nil
	end
	return items, #items == 1 and name or L.find.several:format(#items, query)
end

-- What gathering the nodes of `zone` give of `items`: how large a share of the gatherings give
-- it in the patches where any does, how many patches those are, and the first two multiplied, to
-- rank by. Nothing where no node in the zone gives any. Only nodes the character can gather
-- count, or all of them where `counts` says so.
local function Measure(zone, items, counts)
	local total, areas = 0, 0
	for _, spot in ipairs(zone.spots) do
		local chance, nodes = 0, 0
		for _, row in ipairs(spot.rows or {}) do
			if counts(row) then
				local share = 0
				for index = 1, #items do
					share = share + ns.LootChance(row.node, items[index])
				end
				chance, nodes = chance + share, nodes + 1
			end
		end
		-- A patch where nothing gives the item says nothing about how often gathering gives it.
		if chance > 0 then
			total, areas = total + chance / nodes, areas + 1
		end
	end
	if areas > 0 then
		return total / areas, areas, total
	end
end

local function within(row)
	return row.status == "ok"
end

local function everything()
	return true
end

local RANKINGS = { within, everything }

-- Where what `query` names comes from: the zones that give it, the most of it first. Returns the
-- list (each with mapID, name, percent, areas and plenty), what was looked for, and a line to
-- print where nodes above the character's skill had to be counted. Nothing names nothing.
function ns.FindLoot(query)
	local items, what = Items(query)
	if not items then
		return nil
	end
	local found, note = {}, nil
	for index, counts in ipairs(RANKINGS) do
		for _, mapID in ipairs(ns.zoneIDs or {}) do
			local percent, areas, plenty = Measure(ns.zones[mapID], items, counts)
			if percent then
				found[#found + 1] = { mapID = mapID, name = ns.ZoneDisplayName(mapID), percent = percent, areas = areas, plenty = plenty }
			end
		end
		if #found > 0 then
			break
		end
		note = L.find.locked
	end
	-- The most of it first: how often gathering gives it, times in how many patches.
	table.sort(found, function(a, b)
		if a.plenty ~= b.plenty then
			return a.plenty > b.plenty
		end
		return a.name < b.name
	end)
	return found, what, note
end

-- Where nodes live: those whose name has `query` in it, as the tables have it in any language, or
-- in English; or, when `query` is a node, that one alone. A word that is the whole name of a
-- kind, in any language, names that kind alone: "Peacebloom" is one herb and "Wilted Peacebloom"
-- another. Returns the zones that hold them, the ones with the most patches first (each with
-- mapID, name, patches, within and kinds), and the nodes themselves. Nothing for a word too
-- short, a node that is not, or one that is placed in no zone.
function ns.FindNodes(query)
	local one = type(query) == "table" and query.id or nil
	local word = not one and Key(query) or ""
	if not one and #word < LEAST then
		return nil
	end
	local nodes, whole = {}, {}
	for kindID, node in pairs(ns.nodes) do
		if one then
			nodes[kindID] = kindID == one and node or nil
		else
			-- `hit`: the word is part of a name; `same`: it is the whole of one.
			local hit, same = false, false
			local function test(text)
				local key = Key(text)
				if key == word then
					same = true
				end
				if key:find(word, 1, true) then
					hit = true
				end
			end
			test(node.name)
			test(ns.NodeName(node))
			-- A name in any other language the tables have: a character may have learned a
			-- herb under another client's name.
			for _, names in pairs(ns.NodeNames or {}) do
				if names[kindID] then
					test(names[kindID])
				end
			end
			nodes[kindID] = hit and node or nil
			whole[kindID] = same and node or nil
		end
	end
	if not one and next(whole) ~= nil then
		nodes = whole
	end
	local any = next(nodes) ~= nil
	local found = {}
	if not any then
		return nil
	end
	for _, mapID in ipairs(ns.zoneIDs or {}) do
		local patches, withinCount, kinds = 0, 0, 0
		local counted = {}
		for _, spot in ipairs(ns.zones[mapID].spots) do
			local holds, can = false, false
			for _, row in ipairs(spot.rows or {}) do
				if nodes[row.node.id] then
					holds, can = true, can or row.status == "ok"
					if not counted[row.node.id] then
						counted[row.node.id] = true
						kinds = kinds + 1
					end
				end
			end
			if holds then
				patches = patches + 1
				if can then
					withinCount = withinCount + 1
				end
			end
		end
		if patches > 0 then
			found[#found + 1] = { mapID = mapID, name = ns.ZoneDisplayName(mapID), patches = patches, within = withinCount, kinds = kinds }
		end
	end
	if #found == 0 then
		return nil
	end
	table.sort(found, function(a, b)
		if a.patches ~= b.patches then
			return a.patches > b.patches
		end
		if a.kinds ~= b.kinds then
			return a.kinds > b.kinds
		end
		return a.name < b.name
	end)
	return found, nodes
end

-- The kinds of every zone the player is in or looks at, the best first: for the line said on
-- entering a zone and for the button's tooltip.
function ns.ZoneKinds(zone, onlyWithin)
	local seen, list = {}, {}
	for _, spot in ipairs(zone and zone.spots or {}) do
		for _, row in ipairs(spot.rows or {}) do
			if not seen[row.node.id] and (not onlyWithin or row.status ~= "locked") then
				seen[row.node.id] = true
				list[#list + 1] = row.node
			end
		end
	end
	table.sort(list, function(a, b)
		if a.required ~= b.required then
			return a.required > b.required
		end
		return ns.NodeName(a) < ns.NodeName(b)
	end)
	local names = {}
	for index, node in ipairs(list) do
		names[index] = ns.NodeName(node)
	end
	return names
end

-- The zones whose name, as the client shows it or as the data has it, has `query` in it: each
-- with its patches, how many of them are within the character's skill, and the kinds that grow
-- there, the ones with the most patches first. Nothing for a word too short or that no zone is
-- called.
function ns.FindZones(query)
	local word = Key(query)
	if #word < LEAST then
		return nil
	end
	local found = {}
	for _, mapID in ipairs(ns.zoneIDs or {}) do
		local zone = ns.zones[mapID]
		local name = ns.ZoneDisplayName(mapID)
		if Key(name):find(word, 1, true) or Key(zone.name):find(word, 1, true) then
			local patches, withinCount = 0, 0
			for _, spot in ipairs(zone.spots) do
				patches = patches + 1
				if spot.within > 0 then
					withinCount = withinCount + 1
				end
			end
			found[#found + 1] = { mapID = mapID, name = name, patches = patches, within = withinCount, kinds = #ns.ZoneKinds(zone) }
		end
	end
	if #found == 0 then
		return nil
	end
	table.sort(found, function(a, b)
		if a.patches ~= b.patches then
			return a.patches > b.patches
		end
		return a.name < b.name
	end)
	return found
end

-- Shows the map of a zone, unless the map is open on it already, or the character is in combat.
-- False where this client does not let an add-on open its map, or in combat.
function ns.OpenZone(mapID)
	if not ns.OutOfCombat() then
		return false
	end
	if WorldMapFrame.IsShown and WorldMapFrame:IsShown() and WorldMapFrame.GetMapID
		and WorldMapFrame:GetMapID() == mapID then
		return true
	end
	if C_Map and C_Map.OpenWorldMap then
		C_Map.OpenWorldMap(mapID)
		return true
	end
	if not (WorldMapFrame and WorldMapFrame.SetMapID) then
		return false
	end
	WorldMapFrame:Show()
	WorldMapFrame:SetMapID(mapID)
	return true
end

-- A zone's name as a link in chat: clicking it opens that zone's map.
function ns.ZoneLink(mapID, name)
	return "|cffffd100|H" .. ns.profession.link .. ":zone:" .. mapID .. "|h[" .. name .. "]|h|r"
end

-- Where to raise the skill now. What teaches in a patch is its hardest node that the character
-- can gather; the patch counts while that node is still within reach of the skill (as
-- ns.SkillUp has it: under 25 is best, under 75 some). A zone counts by how many of its patches
-- hold the best of those, then the next, then by its highest such node. Returns the list (each
-- with mapID, name, patches, best, some and top), and the zone where the lowest node lies that is
-- just out of reach, with the skill it takes. Nothing when the profession is not learned.
function ns.FindSkill()
	local skill = ns.skill
	if not skill then
		return nil
	end
	local found, beyond, lowest = {}, nil, math.huge
	for _, mapID in ipairs(ns.zoneIDs or {}) do
		local zone = ns.zones[mapID]
		local best, some, top = 0, 0, 0
		for _, spot in ipairs(zone.spots) do
			-- The node that teaches here is the hardest one the character can gather.
			local teacher = nil
			for _, row in ipairs(spot.rows or {}) do
				local node = row.node
				if not node.required then
				elseif row.status == "ok" then
					if not teacher or node.required > teacher.required then
						teacher = node
					end
				elseif row.status == "locked" and node.required < lowest then
					lowest = node.required
					beyond = { mapID = mapID, name = ns.ZoneDisplayName(mapID), required = node.required, node = node }
				end
			end
			if teacher then
				local margin = skill - teacher.required
				if margin < 75 then
					if margin < 25 then
						best = best + 1
					else
						some = some + 1
					end
					if teacher.required > top then
						top = teacher.required
					end
				end
			end
		end
		if best + some > 0 then
			found[#found + 1] = { mapID = mapID, name = ns.ZoneDisplayName(mapID), patches = best + some, best = best, some = some, top = top }
		end
	end
	table.sort(found, function(a, b)
		if a.best ~= b.best then
			return a.best > b.best
		end
		if a.some ~= b.some then
			return a.some > b.some
		end
		if a.top ~= b.top then
			return a.top > b.top
		end
		return a.name < b.name
	end)
	return found, beyond
end
