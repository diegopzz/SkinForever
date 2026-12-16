-- What one skin of a creature gives, and where to go for a leather. The chances are the generated
-- tables': what players' own loot counts say, creature by creature. Only what can be skinned in WoW
-- Forever is in those tables: Wowhead's own list of it, and what its players have a skin of on
-- record. A spider or a vulture of the old lists is not among them, since there it cannot be skinned.
local ADDON, ns = ...

local L = ns.L

local named = {} -- itemID -> its name in the character's language, once the client has told it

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

-- A leather by its tier, named as the character reads it: as the client shows the item, and where
-- it has not said yet, as the strings have it in the character's language.
function ns.LeatherName(tier)
	return ns.ClientItemName(ns.LeatherItems[tier]) or L.leather[tier]
end

-- A rank of Skinning, named as the client has it, in the character's language; where the client
-- says nothing, as the strings have it.
function ns.RankName(spellID)
	local name = C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(spellID)
		or GetSpellInfo and GetSpellInfo(spellID)
	return type(name) == "string" and name ~= "" and name or L.rank[spellID]
end

-- Skinning by the name the client gives the skill; where it says nothing, as the strings have it.
function ns.SkillName()
	local info = C_SkillInfo and C_SkillInfo.GetSkillLineInfoByID and C_SkillInfo.GetSkillLineInfoByID(393)
	local name = type(info) == "table" and info.name or nil
	return type(name) == "string" and name ~= "" and name or L.skill
end

-- Asks the client for the name of every item the data knows. It learns them one at a time and
-- answers in the character's language; from then on a search by name finds the item there too.
function ns.AskItemNames()
	for itemID in pairs(ns.Items or {}) do
		ns.ItemName(itemID)
	end
end

-- What one skin of `creature` gives, the likeliest `limit` of them: "Light Leather 60%, Medium
-- Leather 40%". A creature nothing is on record for, one that only Wowhead's list names or one the
-- player skinned and the data did not place, gives the leather of its level, and that is what is said.
function ns.SkinText(creature, limit)
	local results = ns.Skins and ns.Skins[creature.id]
	if not results then
		return creature.tier and ns.LeatherName(creature.tier) or L.levelUnknown
	end
	local parts = {}
	for index = 1, math.min(limit or #results, #results) do
		parts[#parts + 1] = ns.ItemName(results[index][1]) .. " " .. results[index][2] .. "%"
	end
	return table.concat(parts, ", ")
end

-- How likely one skin of `creature` is to give `itemID`, in percent.
function ns.SkinChance(creature, itemID)
	local results = ns.Skins and ns.Skins[creature.id]
	if not results then
		if creature.tier and ns.LeatherItems[creature.tier] == itemID then
			return 100
		end
		return 0
	end
	for index = 1, #results do
		if results[index][1] == itemID then
			return results[index][2]
		end
	end
	return 0
end

-- What the skins of `rows` give on the whole: { { itemID, summed chance }, ... }, likeliest first,
-- and how many rows went in. Only creatures with results on record go in: one without them has
-- the leather of its level said for it alone, but says nothing about how often skins give
-- anything. Creatures above the character's skill are left out.
local function Pool(rows)
	local totals, count = {}, 0
	for _, row in ipairs(rows) do
		local creature = row.creature
		local results = row.status ~= "locked" and ns.Skins and ns.Skins[creature.id]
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

-- What the skins of a spot give on the whole, the likeliest few: "Light Leather 64%, Medium Leather
-- 36%". Nothing for a spot that has nothing on record the character can skin.
function ns.SpotSkinText(spot)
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

-- The accented Latin letters names are written with, each with its accent taken off, so that
-- "dragon" finds "Dragón" and "escorpido" finds "escórpido". In the way the client writes text each
-- is two bytes, and the second says which letter it is.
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
-- "boars" is looked up as "boar". The word as it is where there is no such ending.
function ns.Singular(word)
	local plain = ns.Lower(word)
	return #plain > 3 and plain:sub(-1) == "s" and plain:sub(1, -2) or word
end

-- The least a word must have to look beasts and zones up by: with two letters "a" would name
-- half the world.
local LEAST = 3

-- Notes a creature's levels in `span`: the lowest and the highest seen.
local function Note(span, creature)
	if creature.low > 0 then
		span.low = span.low and math.min(span.low, creature.low) or creature.low
	end
	if creature.high > 0 then
		span.high = span.high and math.max(span.high, creature.high) or creature.high
	end
end


-- The words a leather's tier goes by, in every language the add-on speaks: "light" and "ligero"
-- for the light one, and each leather's whole name, for the languages that write it in one word.
-- A word that is in the name of more than one leather, "Leather" itself, names none.
local function TierWords()
	local words = {}
	local function learn(word, tier)
		if words[word] == nil then
			words[word] = tier
		elseif words[word] ~= tier then
			words[word] = false
		end
	end
	for _, strings in pairs(ns.Locales or {}) do
		local leather = rawget(strings, "leather")
		if type(leather) == "table" then
			for tier, name in pairs(leather) do
				local whole = Fold(name)
				if whole ~= "" then
					learn(whole, tier)
				end
				for word in whole:gmatch("%a+") do
					learn(word, tier)
				end
			end
		end
	end
	return words
end

-- What `query` asks for: the items, and what to call them. A leather by its tier in any language
-- ("light", "ligero"), or else every item whose name has the query in it ("devilsaur"). One item
-- is named, more are counted: a line of chat has little room. Nothing when nothing is.
local function What(query)
	local tier = TierWords()[Fold(query)]
	if tier and ns.LeatherItems[tier] then
		return { ns.LeatherItems[tier] }, ns.LeatherName(tier)
	end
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

-- Whether a row counts when zones are ranked for a leather. Rares and elites are left out while
-- any ordinary creature gives the item, and counted when none does: every devilsaur is an elite.
-- What lies above the character's skill is counted only when nothing else is left.
local function ordinary(creature, skinnable)
	return skinnable and creature.flags % 4 < 1
end

local function skinnableOnly(_, can)
	return can
end

local function everything()
	return true
end

local RANKINGS = { ordinary, skinnableOnly, everything }

-- What the skins of `zone` give of `items`: how large a share of the skins give it in the areas
-- where any does, how many areas those are, the levels of the creatures that give it, and the first
-- two multiplied, to rank by. Nothing where no skin in the zone gives any. Only beasts the
-- character can skin count, so that without Skinning learned the lookup says so and falls back.
local function Measure(zone, items, counts)
	local total, areas, low, high = 0, 0, nil, nil
	for _, spot in ipairs(zone.spots) do
		local chance, creatures = 0, 0
		for _, row in ipairs(spot.rows or {}) do
			local creature = row.creature
			local can = row.status == "ok"
			if counts(creature, can) then
				local share = 0
				for index = 1, #items do
					share = share + ns.SkinChance(creature, items[index])
				end
				chance, creatures = chance + share, creatures + 1
				if share > 0 then
					if creature.low > 0 then
						low = low and math.min(low, creature.low) or creature.low
					end
					if creature.high > 0 then
						high = high and math.max(high, creature.high) or creature.high
					end
				end
			end
		end
		-- An area where nothing gives the item says nothing about how often skins give it.
		if chance > 0 then
			total, areas = total + chance / creatures, areas + 1
		end
	end
	if areas > 0 then
		return total / areas, areas, low, high, total
	end
end

-- Where what `query` names comes from: the zones that give it, the most of it first. Returns the
-- list (each with mapID, name, percent, low, high and areas, and empty where no placed beast gives
-- the item), what was looked for, and a line to print when creatures other than the ordinary
-- skinnable ones had to be counted. Nothing names nothing.
function ns.FindSkins(query)
	local items, what = What(query)
	if not items then
		return nil
	end
	local found, note = {}, nil
	for index, counts in ipairs(RANKINGS) do
		for _, mapID in ipairs(ns.zoneIDs or {}) do
			local percent, areas, low, high, plenty = Measure(ns.zones[mapID], items, counts)
			if percent then
				found[#found + 1] = {
					mapID = mapID, name = ns.ZoneDisplayName(mapID), percent = percent,
					low = low, high = high, areas = areas, plenty = plenty,
				}
			end
		end
		if #found > 0 then
			break
		end
		note = L.find[index == 1 and "elites" or "locked"]
	end
	-- The most of it first: how often skins give it, times in how many areas.
	table.sort(found, function(a, b)
		if a.plenty ~= b.plenty then
			return a.plenty > b.plenty
		end
		return a.name < b.name
	end)
	return found, what, note
end



-- Where beasts live: those whose name has `query` in it, as the client shows it, as the data
-- has it in English or in Spanish, as the commands take a word in either language; or, when
-- `query` is a creature, that one alone. Returns the zones that hold them, the ones with the most
-- areas first (each with mapID, name, low, high, areas, within and beasts), and the beasts
-- themselves. Nothing for a word too short, a beast that is not, or one that is placed in no zone.
function ns.FindBeasts(query)
	local one = type(query) == "table" and query.id or nil
	local word = not one and Key(query) or ""
	if not one and #word < LEAST then
		return nil
	end
	local beasts = {}
	local spanish = ns.CreatureNames and ns.CreatureNames.esES or {}
	for _, creature in pairs(ns.creatures) do
		if one then
			beasts[creature.id] = creature.id == one and creature or nil
		else
			local inSpanish = spanish[creature.id]
			if Key(ns.CreatureName(creature)):find(word, 1, true) or Key(creature.name):find(word, 1, true)
				or inSpanish and Key(inSpanish):find(word, 1, true) then
				beasts[creature.id] = creature
			end
		end
	end
	local found = {}
	for _, mapID in ipairs(ns.zoneIDs or {}) do
		local areas, within, kinds = 0, 0, 0
		local counted, span = {}, {}
		for _, spot in ipairs(ns.zones[mapID].spots) do
			local holds, can = false, false
			for _, row in ipairs(spot.rows or {}) do
				local creature = beasts[row.creature.id]
				if creature then
					holds, can = true, can or row.status == "ok"
					Note(span, creature)
					if not counted[creature.id] then
						counted[creature.id] = true
						kinds = kinds + 1
					end
				end
			end
			if holds then
				areas = areas + 1
				if can then
					within = within + 1
				end
			end
		end
		if areas > 0 then
			found[#found + 1] = {
				mapID = mapID, name = ns.ZoneDisplayName(mapID), low = span.low, high = span.high,
				areas = areas, within = within, beasts = kinds,
			}
		end
	end
	if #found == 0 then
		return nil
	end
	table.sort(found, function(a, b)
		if a.areas ~= b.areas then
			return a.areas > b.areas
		end
		if a.beasts ~= b.beasts then
			return a.beasts > b.beasts
		end
		return a.name < b.name
	end)
	return found, beasts
end

-- The zones whose name, as the client shows it or as the data has it, has `query` in it: each
-- with its areas, how many of them are within the character's skill, and the levels of its beasts,
-- the ones with the most areas first. Nothing for a word too short or that no zone is called.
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
			local areas, within, span = 0, 0, {}
			for _, spot in ipairs(zone.spots) do
				areas = areas + 1
				if spot.skinnable > 0 then
					within = within + 1
				end
				for _, row in ipairs(spot.rows or {}) do
					Note(span, row.creature)
				end
			end
			found[#found + 1] = {
				mapID = mapID, name = name, low = span.low, high = span.high, areas = areas, within = within,
			}
		end
	end
	if #found == 0 then
		return nil
	end
	table.sort(found, function(a, b)
		if a.areas ~= b.areas then
			return a.areas > b.areas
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
	return "|cffffd100|Hskinf:zone:" .. mapID .. "|h[" .. name .. "]|h|r"
end

-- Where to raise the skill now. What teaches in an area is its hardest beast that the character
-- can skin; the area counts while that beast is still within reach of the skill (as ns.SkillUp has
-- it: under 25 is best, under 75 some). A zone counts by how many of its areas hold the best of
-- those, then the next, then by its highest such beast, and its levels are those of the teaching
-- beasts. Rares and elites are left out. Returns the list (each with mapID, name, low, high,
-- areas, best, some and top), and the zone where the lowest beast lies that is just out of reach,
-- with the skill it takes. Nothing when Skinning is not learned.
function ns.FindSkill()
	local skill = ns.skill
	if not skill then
		return nil
	end
	local found, beyond, lowest = {}, nil, math.huge
	for _, mapID in ipairs(ns.zoneIDs or {}) do
		local zone = ns.zones[mapID]
		local best, some, low, high, top = 0, 0, nil, nil, 0
		for _, spot in ipairs(zone.spots) do
			-- The beast that teaches here is the hardest one the character can skin.
			local teacher = nil
			for _, row in ipairs(spot.rows or {}) do
				local creature = row.creature
				if creature.flags % 4 < 1 then
					if row.status == "ok" then
						if not teacher or creature.required > teacher.required then
							teacher = creature
						end
					elseif row.status == "locked" and creature.required < lowest then
						lowest = creature.required
						beyond = { mapID = mapID, name = ns.ZoneDisplayName(mapID), required = creature.required, low = creature.low, high = creature.high }
					end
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
					if teacher.low > 0 then
						low = low and math.min(low, teacher.low) or teacher.low
					end
					if teacher.high > 0 then
						high = high and math.max(high, teacher.high) or teacher.high
					end
					if teacher.required > top then
						top = teacher.required
					end
				end
			end
		end
		if best + some > 0 then
			found[#found + 1] = {
				mapID = mapID, name = ns.ZoneDisplayName(mapID), low = low, high = high,
				areas = best + some, best = best, some = some, top = top,
			}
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

