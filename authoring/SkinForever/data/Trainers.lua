-- GENERATED FILE: do not edit by hand. Produced by tools/build_trainers.py for Skin Forever 2.9.1.
-- Who teaches Skinning and what each rank asks: the trainer and creature tables of cMaNGOS classic-db
-- (GPL-3.0). Where each trainer stands: pfQuest (MIT), each point checked against the database.
-- The trainers are on Wowhead's list of those of Skinning in WoW: Forever as well, each by the
-- side the list says it serves; a trainer no table has stands where the page saved for him has him, and teaches the
-- ranks the tab of the spells on that page has him teach. Spanish names: pfQuest's localisation. See THIRD_PARTY_NOTICES.md.
local ADDON, ns = ...

-- The ranks of Skinning, the lowest first: the spell that is learned, what the lesson costs in copper,
-- the skill and the character level a trainer asks for, and the most skill the rank reaches. The last is
-- the game's rule for every profession, 75 a rank; it is in none of the tables this was read from.
-- The spells are those the trainers of WoW Forever teach, as the tab of the spells on their pages in
-- Wowhead's database has them; the client names each as the profession alone, and the strings name the rank.
ns.Ranks = {
	{ spell = 8613, cost = 10, need = 0, level = 0, cap = 75 }, -- Apprentice
	{ spell = 8617, cost = 500, need = 50, level = 0, cap = 150 }, -- Journeyman
	{ spell = 8618, cost = 5000, need = 125, level = 0, cap = 225 }, -- Expert
	{ spell = 10768, cost = 50000, need = 200, level = 35, cap = 300 }, -- Artisan
}

-- The trainers: npcID = { "name", "name in Spanish", "A", "H" or "AH" (the side it serves),
-- { { mapID, x, y }, ... }, { the spells of the ranks it teaches } }, with x and y as shares of the map
-- from its left edge and from its top; the last field is there for a trainer that does not teach
-- every rank only.
ns.Trainers = {
	[1292] = { "Maris Granger", "Maris Granger", "A", { { 1453, 0.678, 0.488 } } }, -- Stormwind City
	[6287] = { "Radnaal Maneweaver", "Radnaal Tejecrín", "A", { { 1438, 0.421, 0.5 } } }, -- Teldrassil
	[6288] = { "Jayla", "Jayla", "AH", { { 1440, 0.5, 0.673 } } }, -- Ashenvale
	[6289] = { "Rand Rhobart", "Rand Rhobart", "AH", { { 1420, 0.656, 0.6 } } }, -- Tirisfal Glades
	[6290] = { "Yonn Deepcut", "Yonn Llagaprofunda", "H", { { 1412, 0.455, 0.578 } } }, -- Mulgore
	[6291] = { "Balthus Stoneflayer", "Balthus Cazarrocas", "A", { { 1455, 0.399, 0.325 } } }, -- Ironforge
	[6292] = { "Eladriel", "Eladriel", "A", { { 1457, 0.641, 0.223 } } }, -- Darnassus
	[6295] = { "Wilma Ranthal", "Wilma Ranthal", "A", { { 1433, 0.888, 0.713 } } }, -- Redridge Mountains
	[6306] = { "Helene Peltskinner", "Helene Desollapelambres", "A", { { 1429, 0.462, 0.622 } } }, -- Elwynn Forest
	[6387] = { "Dranh", "Dranh", "H", { { 1413, 0.451, 0.591 } } }, -- The Barrens
	[7087] = { "Killian Hagey", "Killian Hagey", "H", { { 1458, 0.702, 0.592 } } }, -- Undercity
	[7088] = { "Thuwd", "Thuwd", "H", { { 1454, 0.634, 0.454 } } }, -- Orgrimmar
	[7089] = { "Mooranta", "Mooranta", "H", { { 1456, 0.444, 0.432 } } }, -- Thunder Bluff
	[8144] = { "Kulleg Stonehorn", "Kulleg Cuernopiedra", "H", { { 1444, 0.745, 0.43 } } }, -- Feralas
	[12030] = { "Malux", "Malux", "H", { { 1443, 0.232, 0.697 } } }, -- Desolace
	[247227] = { "Riley Peltskinner", "Riley Peltskinner", "A", { { 1429, 0.47, 0.398 } }, { 8613 } }, -- Elwynn Forest
	[257003] = { "Ishlee Breezewhisper", "Ishlee Breezewhisper", "AH", { { 2521, 0.594, 0.76 } } }, -- Zephras Isle
	[257024] = { "Mendalass Tattermend", "Mendalass Tattermend", "AH", { { 2521, 0.432, 0.434 } } }, -- Zephras Isle
	[267324] = { "Margaret Weaver", "Margaret Weaver", "H", { { 1420, 0.324, 0.656 } }, { 8613 } }, -- Tirisfal Glades
	[267327] = { "Kagil", "Kagil", "H", { { 1411, 0.408, 0.678 } }, { 8613 } }, -- Durotar
	[267330] = { "Nawka Wildsong", "Nawka Wildsong", "H", { { 1412, 0.444, 0.768 } }, { 8613 } }, -- Mulgore
	[267333] = { "Terunne Bearshaper", "Terunne Bearshaper", "A", { { 1438, 0.594, 0.386 } }, { 8613 } }, -- Teldrassil
	[267336] = { "Brighid Stormflayer", "Brighid Stormflayer", "A", { { 1426, 0.29, 0.674 } }, { 8613 } }, -- Dun Morogh
}
