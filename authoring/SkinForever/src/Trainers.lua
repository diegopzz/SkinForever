-- Where to learn the next rank of Skinning: the trainers, from the generated table, with a line in
-- chat once a session when the character can learn a rank and has not.
local ADDON, ns = ...

local L, C = ns.L, ns.C

-- The words that ask for a trainer, in English and in Spanish.
local WORDS = { trainer = true, instructor = true, entrenador = true, maestro = true }

-- Whether the character has learned the spell. The client has the question under two names,
-- by its version.
function ns.KnowsSpell(spellID)
	local book = C_SpellBook
	local ask = book and (book.IsPlayerSpell or book.IsSpellKnown) or IsPlayerSpell or IsSpellKnown
	return ask ~= nil and ask(spellID) == true or false
end

-- How many ranks of Skinning the character has learned, from none up; nothing where the client
-- does not say.
function ns.RanksLearned()
	if not (C_SpellBook or IsPlayerSpell or IsSpellKnown) then
		return nil
	end
	local learned = 0
	for index, rank in ipairs(ns.Ranks) do
		if ns.KnowsSpell(rank.spell) then
			learned = index
		end
	end
	return learned
end

-- The side the character is on, "A" or "H"; nothing where the client does not say. The client
-- names the sides in its own language, the same in both of its answers.
function ns.PlayerFaction()
	local faction = UnitFactionGroup and UnitFactionGroup("player")
	if faction == "Alliance" or FACTION_ALLIANCE and faction == FACTION_ALLIANCE then
		return "A"
	end
	if faction == "Horde" or FACTION_HORDE and faction == FACTION_HORDE then
		return "H"
	end
	return nil
end

-- A place on a map as a link in chat, of the client's own kind for places: whoever clicks it,
-- the character or anyone it is said to, sees the place on the map.
function ns.PlaceLink(mapID, x, y, text)
	return "|cffffd100|Hworldmap:" .. mapID .. ":" .. math.floor(x * 10000 + 0.5) .. ":" .. math.floor(y * 10000 + 0.5)
		.. "|h[" .. text .. "]|h|r"
end

-- Whether a zone is called `key`, as the client shows its name or as the data has it in any
-- language, with `key` already a word without spaces or marks.
local function Called(mapID, key)
	if ns.Key(ns.ZoneDisplayName(mapID)):find(key, 1, true) then
		return true
	end
	for _, name in pairs(ns.ZoneNames and ns.ZoneNames[mapID] or {}) do
		if ns.Key(name):find(key, 1, true) then
			return true
		end
	end
	return false
end

-- A trainer's name as the character reads it: as the names of this language have it, by the
-- trainer's number in the data; on a Spanish client, as the data has it in Spanish; and else in
-- English.
function ns.TrainerName(npcID, entry)
	local names = ns.TrainerNames and ns.TrainerNames[ns.Locale]
	local name = names and names[npcID]
	if not name and ns.Locale:match("^es") then
		name = entry[2]
	end
	return name or entry[1]
end

-- Whether a trainer teaches the rank of `spell`. A trainer's fifth field lists the spells of the
-- ranks it teaches where it does not teach them all: each Junior Skinning Trainer of the starting zones teaches
-- Apprentice only. Without the field, it teaches every rank.
local function Teaches(entry, spell)
	local spells = entry[5]
	if not spells then
		return true
	end
	for _, taught in ipairs(spells) do
		if taught == spell then
			return true
		end
	end
	return false
end

-- The trainers that stand in a zone whose name has `word` in it, every one where `word` is
-- empty, and, `spell` given, those that teach the rank of it: those of the character's own side
-- first, then by the zone's name and the trainer's. Each is { name, mapID, x, y, zone, mine }.
function ns.FindTrainers(word, spell)
	local key = ns.Key(word or "")
	local side = ns.PlayerFaction()
	local found = {}
	for npcID, entry in pairs(ns.Trainers) do
		for _, place in ipairs(entry[4]) do
			local mapID = place[1]
			if (not spell or Teaches(entry, spell)) and (key == "" or Called(mapID, key)) then
				local zone = ns.ZoneDisplayName(mapID)
				found[#found + 1] = {
					name = ns.TrainerName(npcID, entry), mapID = mapID, x = place[2], y = place[3],
					-- "AH" is a trainer both sides learn from.
					zone = zone, mine = side == nil or side == entry[3] or entry[3] == "AH",
				}
			end
		end
	end
	table.sort(found, function(a, b)
		if a.mine ~= b.mine then
			return a.mine
		end
		if a.zone ~= b.zone then
			return a.zone < b.zone
		end
		return a.name < b.name
	end)
	return found
end

-- What the character has to learn: the next rank, the one after the last learned; and what it takes.
local function NextRank()
	local learned = ns.RanksLearned()
	if not learned then
		return nil, nil, nil
	end
	return learned, ns.Ranks[learned + 1], learned > 0 and ns.Ranks[learned] or nil
end

-- Says where to learn Skinning in chat: what the character has and what the next rank takes,
-- then the character's own trainers that teach that rank, a line each, every line a link to the
-- place the trainer stands. `word` names a zone to look in; empty, every zone is.
function ns.WhereToTrain(word)
	word = word or ""
	local skill = ns.skill
	local learned, next, previous = NextRank()
	-- The rank to learn next, the first where none is learned; nothing where every rank is.
	local wanted = learned and (next or learned == 0 and ns.Ranks[1]) or nil
	local found = ns.FindTrainers(word, wanted and wanted.spell or nil)
	if #found == 0 then
		if wanted and word ~= "" and #ns.FindTrainers(word) > 0 then
			ns.Print(L.find.trainerNoRankZone:format(word, ns.RankName(wanted.spell)))
		else
			ns.Print(L.find.trainerNoZone:format(word))
		end
		return
	end
	if not skill or not learned or learned == 0 then
		if not skill then
			ns.Print(L.find.noSkill)
		end
		ns.Print(L.find.trainerFirst:format(ns.RankName(ns.Ranks[1].spell)))
	elseif not next then
		ns.Print(L.find.trainerAll:format(skill))
	elseif next.level > 0 then
		ns.Print(L.find.trainerNextLevel:format(skill, ns.RankName(previous.spell), ns.RankName(next.spell), next.need, next.level))
	else
		ns.Print(L.find.trainerNextSkill:format(skill, ns.RankName(previous.spell), ns.RankName(next.spell), next.need))
	end
	ns.Print(wanted and L.find.trainerListRank:format(ns.RankName(wanted.spell)) or L.find.trainerList)
	-- The character's own side where it has trainers there; else whoever stands there.
	local mine = 0
	for _, trainer in ipairs(found) do
		if trainer.mine then
			mine = mine + 1
		end
	end
	local index = 0
	for _, trainer in ipairs(found) do
		if mine == 0 or trainer.mine then
			index = index + 1
			local where = L.place:format(trainer.zone, trainer.x * 100 + 0.5, trainer.y * 100 + 0.5)
			ns.Print(L.find.trainerLine:format(index, ns.PlaceLink(trainer.mapID, trainer.x, trainer.y, trainer.name .. ", " .. where)))
		end
	end
	if mine > 0 and #found > mine then
		ns.Print(L.find.trainerHidden:format(#found - mine))
	end
end

-- Says once a session, in chat, when the character has the skill and the level that a rank of
-- Skinning asks for and has not learned it: a trainer teaches it.
function ns.CheckTraining()
	local _, next = NextRank()
	if not (ns.skill and next and next.need > 0) then
		return
	end
	local level = UnitLevel and UnitLevel("player") or 0
	if ns.toldTraining == next.spell or ns.skill < next.need or level < next.level then
		return
	end
	ns.toldTraining = next.spell
	ns.Print(L.chat.canTrain:format(ns.RankName(next.spell)))
end

-- The words that ask for a trainer.
function ns.AsksForTrainer(word)
	return WORDS[word] == true
end

ns.OnMessage("SpotsChanged", function()
	ns.CheckTraining()
end)

-- Artisan Skinning asks for a character level as well: the level is looked at when it changes.
ns.On("PLAYER_LEVEL_UP", function()
	ns.CheckTraining()
end)
