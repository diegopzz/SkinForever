-- GENERATED FILE: do not edit by hand. Produced by tools/build_nodes.py for Ore Forever 1.3.0.
-- Who teaches the profession: the creature table of cMaNGOS classic-db (GPL-3.0). Where each trainer
-- stands: pfQuest (MIT), each point checked against the database.
-- The trainers are Wowhead's list of those of the profession in WoW: Forever as well, each by the
-- side the list says it serves; a trainer no table has stands where the page saved for him has him. See THIRD_PARTY_NOTICES.md.
local ADDON, ns = ...

-- The ranks of the profession, the lowest first: the spell that is learned, what the lesson costs in copper,
-- the skill and the character level a trainer asks for, and the most skill the rank reaches. These are
-- the game's rule for every profession; the Artisan's is as the classic database has it.
ns.Ranks = {
	{ spell = 2575, cost = 10, need = 0, level = 0, cap = 75 }, -- Apprentice
	{ spell = 2576, cost = 500, need = 50, level = 0, cap = 150 }, -- Journeyman
	{ spell = 3564, cost = 5000, need = 125, level = 0, cap = 225 }, -- Expert
	{ spell = 10248, cost = 50000, need = 200, level = 0, cap = 300 }, -- Artisan
}

-- The trainers: npcID = { "name", "A", "H" or "AH" (the side it serves), { { mapID, x, y }, ... },
-- { the spells of the ranks it teaches } }, with x and y as shares of the map from its left edge
-- and from its top; the last field is there for a trainer that does not teach every rank only.
ns.Trainers = {
	[1681] = { "Brock Stoneseeker", "A", { { 1432, 0.37, 0.478 } } }, -- Loch Modan
	[1701] = { "Dank Drizzlecut", "A", { { 1426, 0.693, 0.555 } } }, -- Dun Morogh
	[3001] = { "Brek Stonehoof", "H", { { 1456, 0.344, 0.579 } } }, -- Thunder Bluff
	[3137] = { "Matt Johnson", "AH", { { 1431, 0.741, 0.496 } } }, -- Duskwood
	[3175] = { "Krunn", "H", { { 1411, 0.518, 0.409 } } }, -- Durotar
	[3357] = { "Makaru", "H", { { 1454, 0.731, 0.261 } } }, -- Orgrimmar
	[3555] = { "Johan Focht", "AH", { { 1421, 0.434, 0.405 } } }, -- Silverpine Forest
	[4254] = { "Geofram Bouldertoe", "A", { { 1455, 0.5, 0.263 } } }, -- Ironforge
	[4598] = { "Brom Killian", "H", { { 1458, 0.56, 0.375 } } }, -- Undercity
	[5392] = { "Yarr Hammerstone", "A", { { 1426, 0.5, 0.503 } } }, -- Dun Morogh
	[5513] = { "Gelman Stonehand", "A", { { 1453, 0.511, 0.173 } } }, -- Stormwind City
	[6297] = { "Kurdram Stonehammer", "A", { { 1439, 0.382, 0.41 } } }, -- Darkshore
	[8128] = { "Pikkle", "AH", { { 1446, 0.511, 0.281 } } }, -- Tanaris
	[247226] = { "Kelsey Fargo", "A", { { 1429, 0.472, 0.322 } }, { 2575 } }, -- Elwynn Forest
	[252388] = { "Halavuul Cragwind", "AH", { { 2521, 0.654, 0.804 } } }, -- Zephras Isle
	[255891] = { "Grungle", "AH", { { 2548, 0.776, 0.518 } } }, -- Riverglades
	[257022] = { "Messana Crestwind", "AH", { { 2521, 0.446, 0.446 } } }, -- Zephras Isle
	[267325] = { "Walter Mason", "H", { { 1420, 0.322, 0.654 } }, { 2575 } }, -- Tirisfal Glades
	[267328] = { "Norzsh", "H", { { 1411, 0.404, 0.68 } }, { 2575 } }, -- Durotar
	[267331] = { "Vartha Rockmane", "H", { { 1412, 0.442, 0.782 } }, { 2575 } }, -- Mulgore
	[267334] = { "Fanorran Stilloak", "A", { { 1438, 0.582, 0.414 } }, { 2575 } }, -- Teldrassil
	[267337] = { "Sally Swiftwrench", "A", { { 1426, 0.288, 0.678 } }, { 2575 } }, -- Dun Morogh
}
