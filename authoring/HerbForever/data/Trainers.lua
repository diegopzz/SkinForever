-- GENERATED FILE: do not edit by hand. Produced by tools/build_nodes.py for Herb Forever 1.0.0.
-- Who teaches the profession: the creature table of cMaNGOS classic-db (GPL-3.0). Where each trainer
-- stands: pfQuest (MIT), each point checked against the database. See THIRD_PARTY_NOTICES.md.
local ADDON, ns = ...

-- The ranks of the profession, the lowest first: the spell that is learned, what the lesson costs in copper,
-- the skill and the character level a trainer asks for, and the most skill the rank reaches. These are
-- the game's rule for every profession; the Artisan's is as the classic database has it.
ns.Ranks = {
	{ spell = 2366, cost = 10, need = 0, level = 0, cap = 75 }, -- Apprentice
	{ spell = 2368, cost = 500, need = 50, level = 0, cap = 150 }, -- Journeyman
	{ spell = 3570, cost = 5000, need = 125, level = 0, cap = 225 }, -- Expert
	{ spell = 11993, cost = 50000, need = 200, level = 0, cap = 300 }, -- Artisan
}

-- The trainers: npcID = { "name", "A" or "H" (the side it serves), { { mapID, x, y }, ... } },
-- with x and y as shares of the map from its left edge and from its top.
ns.Trainers = {
	[812] = { "Alma Jainrose", "A", { { 1433, 0.217, 0.458 } } }, -- Redridge Mountains
	[1218] = { "Herbalist Pomeroy", "A", { { 1429, 0.4, 0.484 } } }, -- Elwynn Forest
	[1458] = { "Telurinon Moonshadow", "A", { { 1437, 0.08, 0.558 } } }, -- Wetlands
	[3013] = { "Komin Winterhoof", "H", { { 1456, 0.5, 0.404 } } }, -- Thunder Bluff
	[3404] = { "Jandi", "H", { { 1454, 0.556, 0.395 } } }, -- Orgrimmar
	[4204] = { "Firodren Mooncaller", "A", { { 1457, 0.479, 0.68 } } }, -- Darnassus
	[4614] = { "Martha Alliestar", "H", { { 1458, 0.54, 0.495 } } }, -- Undercity
	[5137] = { "Reyna Stonebranch", "A", { { 1455, 0.559, 0.591 } } }, -- Ironforge
	[5502] = { "Shylamiir", "A", { { 1453, 0.149, 0.496 } } }, -- Stormwind City
	[5566] = { "Tannysa", "A", { { 1453, 0.447, 0.771 } } }, -- Stormwind City
	[8146] = { "Ruw", "H", { { 1444, 0.76, 0.433 } } }, -- Feralas
}
