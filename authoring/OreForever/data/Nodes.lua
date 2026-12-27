-- GENERATED FILE: do not edit by hand. Produced by tools/build_nodes.py for Ore Forever 1.3.0.
-- Where each node stands, the skill it takes and what gathering it gives: players' own counts as
-- Wowhead's WoW Forever database keeps them, every object of a node's, with what the table the
-- GatherLite add-on ships (MIT) adds; where no page was read, pfQuest (MIT) and the classic
-- database of cMaNGOS (GPL-3.0). Map IDs and names: WoW Forever client tables, build
-- 1.60.1.70205. See THIRD_PARTY_NOTICES.md.
local ADDON, ns = ...
-- kindID = { "name in English", the skill gathering it takes, { the game's objects of the kind } }.
-- The kindID is the lowest of its objects' numbers.
ns.Nodes = {
	[656332] = { "Chunk of Amber", 1, { 656332 } },
	[1731] = { "Copper Vein", 1, { 1731, 2055, 3763, 103713, 181248 } },
	[656333] = { "Large Chunk of Amber", 1, { 656333 } },
	[562111] = { "Poor Copper Vein", 1, { 562111 } },
	[1610] = { "Incendicite Mineral Vein", 65, { 1610, 1667 } },
	[1732] = { "Tin Vein", 65, { 1732, 2054, 3764, 103711, 181249 } },
	[2653] = { "Lesser Bloodstone Deposit", 75, { 2653 } },
	[73940] = { "Ooze Covered Silver Vein", 75, { 73940 } },
	[1733] = { "Silver Vein", 75, { 1733, 105569 } },
	[439558] = { "Cold Iron Deposit", 125, { 439558 } },
	[1735] = { "Iron Deposit", 125, { 1735 } },
	[1734] = { "Gold Vein", 155, { 1734, 150080, 181109 } },
	[73941] = { "Ooze Covered Gold Vein", 155, { 73941 } },
	[439628] = { "Fool's Gold Vein", 175, { 439628 } },
	[2040] = { "Mithril Deposit", 175, { 2040, 150079, 176645 } },
	[123310] = { "Ooze Covered Mithril Deposit", 175, { 123310 } },
	[165658] = { "Dark Iron Deposit", 230, { 165658 } },
	[123309] = { "Ooze Covered Truesilver Deposit", 230, { 123309 } },
	[2047] = { "Truesilver Deposit", 230, { 2047, 150081, 181108 } },
	[439815] = { "Greater Moonstone Formation", 245, { 439815 } },
	[123848] = { "Ooze Covered Thorium Vein", 245, { 123848 } },
	[324] = { "Small Thorium Vein", 245, { 324, 150082, 176643 } },
	[439778] = { "Starsilver Vein", 245, { 439778 } },
	[177388] = { "Ooze Covered Rich Thorium Vein", 275, { 177388 } },
	[175404] = { "Rich Thorium Vein", 275, { 175404 } },
	[566779] = { "Heavy Thorium Vein", 300, { 566779 } },
	[181069] = { "Large Obsidian Chunk", 305, { 181069 } },
	[181068] = { "Small Obsidian Chunk", 305, { 181068 } },
}
