-- GENERATED FILE: do not edit by hand. Produced by tools/build_trainers.py for Skin Forever 2.9.0.
-- Who teaches Skinning and what each rank asks: the trainer and creature tables of cMaNGOS classic-db
-- (GPL-3.0). Where each trainer stands: pfQuest (MIT), each point checked against the database.
-- Spanish names: pfQuest's localisation. See THIRD_PARTY_NOTICES.md.
local ADDON, ns = ...

-- The ranks of Skinning, the lowest first: the spell that is learned, what the lesson costs in copper,
-- the skill and the character level a trainer asks for, and the most skill the rank reaches. The last is
-- the game's rule for every profession, 75 a rank; it is in none of the tables this was read from.
ns.Ranks = {
	{ spell = 8615, cost = 10, need = 0, level = 0, cap = 75 }, -- Apprentice
	{ spell = 8619, cost = 500, need = 50, level = 0, cap = 150 }, -- Journeyman
	{ spell = 8620, cost = 5000, need = 125, level = 0, cap = 225 }, -- Expert
	{ spell = 10769, cost = 50000, need = 200, level = 35, cap = 300 }, -- Artisan
}

-- The trainers: npcID = { "name", "name in Spanish", "A" or "H" (the side it serves),
-- { { mapID, x, y }, ... } }, with x and y as shares of the map from its left edge and from its top.
ns.Trainers = {
	[1292] = { "Maris Granger", "Maris Granger", "A", { { 1453, 0.678, 0.488 } } }, -- Stormwind City
	[6287] = { "Radnaal Maneweaver", "Radnaal Tejecrín", "A", { { 1438, 0.421, 0.5 } } }, -- Teldrassil
	[6288] = { "Jayla", "Jayla", "A", { { 1440, 0.5, 0.673 } } }, -- Ashenvale
	[6289] = { "Rand Rhobart", "Rand Rhobart", "H", { { 1420, 0.656, 0.6 } } }, -- Tirisfal Glades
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
}
