-- GENERATED FILE: do not edit by hand. Produced by tools/build_nodes.py for Herb Forever 1.0.2.
-- Who teaches the profession: the creature table of cMaNGOS classic-db (GPL-3.0). Where each trainer
-- stands: pfQuest (MIT), each point checked against the database.
-- The trainers are Wowhead's list of those of the profession in WoW: Forever as well, each by the
-- side the list says it serves; a trainer no table has stands where the page saved for him has him. See THIRD_PARTY_NOTICES.md.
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

-- The trainers: npcID = { "name", "A", "H" or "AH" (the side it serves), { { mapID, x, y }, ... },
-- { the spells of the ranks it teaches } }, with x and y as shares of the map from its left edge
-- and from its top; the last field is there for a trainer that does not teach every rank only.
ns.Trainers = {
	[812] = { "Alma Jainrose", "A", { { 1433, 0.217, 0.458 } } }, -- Redridge Mountains
	[908] = { "Flora Silverwind", "AH", { { 1434, 0.277, 0.779 } } }, -- Stranglethorn Vale
	[1218] = { "Herbalist Pomeroy", "A", { { 1429, 0.4, 0.484 } } }, -- Elwynn Forest
	[1458] = { "Telurinon Moonshadow", "A", { { 1437, 0.08, 0.558 } } }, -- Wetlands
	[1473] = { "Kali Healtouch", "A", { { 1432, 0.365, 0.485 } } }, -- Loch Modan
	[2114] = { "Faruza", "AH", { { 1420, 0.598, 0.521 } } }, -- Tirisfal Glades
	[2390] = { "Aranae Venomblood", "AH", { { 1416, 0.604, 0.812 }, { 1424, 0.617, 0.195 } } }, -- Alterac Mountains / Hillsbrad Foothills
	[2856] = { "Angrun", "AH", { { 1434, 0.322, 0.274 } } }, -- Stranglethorn Vale
	[3013] = { "Komin Winterhoof", "H", { { 1456, 0.5, 0.404 } } }, -- Thunder Bluff
	[3185] = { "Mishiki", "H", { { 1411, 0.554, 0.751 } } }, -- Durotar
	[3404] = { "Jandi", "H", { { 1454, 0.556, 0.395 } } }, -- Orgrimmar
	[3604] = { "Malorne Bladeleaf", "A", { { 1438, 0.577, 0.606 } } }, -- Teldrassil
	[3965] = { "Cylania Rootstalker", "AH", { { 1440, 0.507, 0.672 } } }, -- Ashenvale
	[4204] = { "Firodren Mooncaller", "A", { { 1457, 0.479, 0.68 } } }, -- Darnassus
	[4614] = { "Martha Alliestar", "H", { { 1458, 0.54, 0.495 } } }, -- Undercity
	[4898] = { "Brant Jasperbloom", "A", { { 1445, 0.64, 0.475 } } }, -- Dustwallow Marsh
	[5137] = { "Reyna Stonebranch", "A", { { 1455, 0.559, 0.591 } } }, -- Ironforge
	[5500] = { "Tel'Athir", "A", { { 1453, 0.463, 0.791 } } }, -- Stormwind City
	[5502] = { "Shylamiir", "A", { { 1453, 0.149, 0.496 } } }, -- Stormwind City
	[5566] = { "Tannysa", "AH", { { 1453, 0.447, 0.771 } } }, -- Stormwind City
	[8146] = { "Ruw", "AH", { { 1444, 0.76, 0.433 } } }, -- Feralas
	[12025] = { "Malvor", "AH", { { 1450, 0.454, 0.47 } } }, -- Moonglade
	[247223] = { "Nancy Songflower", "A", { { 1429, 0.522, 0.434 } }, { 2366 } }, -- Elwynn Forest
	[254345] = { "Syriel Nightrain", "AH", { { 2521, 0.578, 0.754 } } }, -- Zephras Isle
	[257021] = { "Halassa Fernbreeze", "AH", { { 2521, 0.43, 0.434 } } }, -- Zephras Isle
	[267326] = { "Florence Nightshade", "H", { { 1420, 0.324, 0.652 } }, { 2366 } }, -- Tirisfal Glades
	[267329] = { "Zor'la", "H", { { 1411, 0.426, 0.674 } }, { 2366 } }, -- Durotar
	[267332] = { "Garan Sunstrider", "H", { { 1412, 0.442, 0.778 } }, { 2366 } }, -- Mulgore
	[267335] = { "Eleyna Duskbreeze", "A", { { 1438, 0.598, 0.414 } }, { 2366 } }, -- Teldrassil
	[267338] = { "Emrys Flintbeard", "A", { { 1426, 0.288, 0.664 } }, { 2366 } }, -- Dun Morogh
	[275321] = { "Edward Egan", "A", { { 1416, 0.184, 0.632 } } }, -- Alterac Mountains
}
