-- The names the client gives come before the add-on's own: of a leather, of a rank of Skinning
-- and of the skill itself. Until the client says, the strings stand in. A session of its own, as a
-- name the client gives is remembered for the whole session.
local W, ns = WOW_STUB.world, NS

local L = ns.L

WOW_STUB.Fire("ADDON_LOADED", WOW_STUB.addon)
for id, names in pairs(ns.ZoneNames) do
	W.names[id] = names.enUS
	WOW_STUB.AddZone(id)
end
WOW_STUB.loggedIn = true
WOW_STUB.Fire("PLAYER_LOGIN")

TEST("a leather is named as the client names its item, and by the strings until it says", function()
	EQUAL(ns.LeatherName("heavy"), L.leather.heavy, "before the client has said: the strings")
	WOW_STUB.itemNames[4234] = "Heavy Leather as the client has it"
	EQUAL(ns.LeatherName("heavy"), "Heavy Leather as the client has it", "and after: the client's own name")
	WOW_STUB.itemNames[4234] = nil
	EQUAL(ns.LeatherName("heavy"), "Heavy Leather as the client has it", "said once, it is remembered for the session")
	EQUAL(ns.LeatherName("rugged"), L.leather.rugged, "another the client has not named: the strings")
end)

TEST("the ranks of Skinning are named as the strings have them, for the client calls every rank's spell as the profession; the skill is the client's name, else the strings'", function()
	-- Forever teaches the ranks as spells the client names "Skinning" one and all: they cannot be
	-- told apart by the client's names, so the strings name them.
	local ranks = ns.Ranks
	EQUAL(#ranks, 4, "four ranks")
	for index, rank in ipairs(ranks) do
		EQUAL(ns.RankName(rank.spell), L.rank[rank.spell], "rank " .. index .. ": the strings' name")
		CHECK(type(L.rank[rank.spell]) == "string" and L.rank[rank.spell] ~= "", "rank " .. index .. " is named")
		for other = index + 1, #ranks do
			CHECK(L.rank[rank.spell] ~= L.rank[ranks[other].spell], "ranks " .. index .. " and " .. other .. " are told apart")
		end
	end
	EQUAL(WOW_STUB.spellNames.enUS[ranks[1].spell], "Skinning", "as the client names the spell")
	EQUAL(ns.RankName(861999), "861999", "a spell that is no rank: its number")
	EQUAL(ns.SkillName(), L.skill, "without Skinning learned the client says nothing: the strings")
	local before = W.player.skill
	W.player.skill = 100
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
	EQUAL(ns.SkillName(), "Skinning", "learned, the client names the skill")
	W.player.skill = before
	WOW_STUB.Fire("SKILL_LINES_CHANGED")
end)

TEST("a creature the client has no name for yet is asked for again", function()
	local id
	for candidate in pairs(ns.creatures) do
		if not id or candidate < id then
			id = candidate
		end
	end
	local creature = ns.creatures[id]
	WOW_STUB.creatureNames[id] = nil
	local asked = WOW_STUB.creatureAsks
	EQUAL(ns.CreatureName(creature), creature.name, "the data's English name while the client has none")
	EQUAL(WOW_STUB.creatureAsks, asked + 1, "the client is asked")
	ns.CreatureName(creature)
	EQUAL(WOW_STUB.creatureAsks, asked + 1, "and not again at once")
	WOW_STUB.clock = WOW_STUB.clock + 3
	WOW_STUB.creatureNames[id] = "Learnt since"
	EQUAL(ns.CreatureName(creature), "Learnt since", "asked again later, once the client has learnt it")
	asked = WOW_STUB.creatureAsks
	EQUAL(ns.CreatureName(creature), "Learnt since", "and kept")
	EQUAL(WOW_STUB.creatureAsks, asked, "asked no more once it has answered")
	WOW_STUB.creatureNames[id] = nil
end)

TEST("a leather is found by its name in every language the add-on speaks", function()
	-- By the best zone each name leads to, as the English name leads: the same leather.
	local english = {}
	for tier, name in pairs(ns.Locales.enUS.leather) do
		local zones = ns.FindSkins(name)
		english[tier] = zones and zones[1] and zones[1].mapID
	end
	for locale, strings in pairs(ns.Locales) do
		local leather = rawget(strings, "leather")
		if leather then
			for tier, name in pairs(leather) do
				local zones = ns.FindSkins(name)
				EQUAL(zones and zones[1] and zones[1].mapID, english[tier], name .. " of " .. locale .. " names the " .. tier .. " leather")
			end
		end
	end
end)

-- The word of a leather's name that tells it from the others, where the name is written in Latin
-- letters: "light", "ligero", "leichtes". A word in the names of two leathers, "Leather" itself,
-- names none.
local function tellingWords()
	local owner = {}
	for _, strings in pairs(ns.Locales) do
		local leather = rawget(strings, "leather")
		if leather then
			for tier, name in pairs(leather) do
				for word in ns.Fold(name):gmatch("%a+") do
					owner[word] = owner[word] == nil and tier or (owner[word] == tier and tier or false)
				end
			end
		end
	end
	return owner
end

TEST("a leather is found by its telling word alone, where its name is written in Latin letters", function()
	local counted = 0
	for word, tier in pairs(tellingWords()) do
		if tier then
			counted = counted + 1
			local zones = ns.FindSkins(word)
			local english = ns.FindSkins(ns.Locales.enUS.leather[tier])
			CHECK(zones and zones[1] and english and zones[1].mapID == english[1].mapID, word .. " names the " .. tier .. " leather")
		end
	end
	CHECK(counted >= 25, "the words that name one leather: " .. counted)
end)

TEST("every leather word the hints of a language list is one the command takes", function()
	-- What /skinf where says when it is asked for nothing names the leathers in a bracket.
	local function leather(what)
		for tier in pairs(ns.LeatherItems) do
			if what == ns.LeatherName(tier) then
				return true
			end
		end
		return false
	end
	-- What /skinf where says when it is asked for nothing names the leathers in a bracket, one
	-- after another. The Chinese comma is looked for whole between the pieces, as a letter of
	-- Korean shares a byte with it.
	local function pieces(list)
		local out, at = {}, 1
		repeat
			local comma = list:find("、", at, true)
			for piece in list:sub(at, comma and comma - 1 or #list):gmatch("[^,]+") do
				piece = piece:gsub("^%s+", ""):gsub("%s+$", "")
				if piece ~= "" then
					out[#out + 1] = piece
				end
			end
			at = comma and comma + 3
		until not comma
		return out
	end
	local function leather(what)
		for tier in pairs(ns.LeatherItems) do
			if what == ns.LeatherName(tier) then
				return true
			end
		end
		return false
	end
	for locale, strings in pairs(ns.Locales) do
		local hint = rawget(rawget(strings, "find"), "ask")
		-- The bracket is written with the client's own corners where it has full-width ones, which
		-- are looked for whole too.
		local open, shut = hint:find("（", 1, true), hint:find("）", 1, true)
		local list = hint:match("%(([^)]+)%)") or (open and shut and hint:sub(open + 3, shut - 1) or nil)
		CHECK(list ~= nil, locale .. " names its leathers in a bracket")
		for _, piece in ipairs(pieces(list or "")) do
			local zones, what = ns.FindSkins(piece)
			CHECK(zones ~= nil and leather(what), locale .. ": " .. piece .. " is taken by /skinf where as a leather")
		end
	end
end)
