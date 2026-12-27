-- GENERATED FILE: do not edit by hand. Produced by tools/build_nodes.py for Ore Forever 1.3.0.
-- Where each node stands, the skill it takes and what gathering it gives: players' own counts as
-- Wowhead's WoW Forever database keeps them, every object of a node's, with what the table the
-- GatherLite add-on ships (MIT) adds; where no page was read, pfQuest (MIT) and the classic
-- database of cMaNGOS (GPL-3.0). Map IDs and names: WoW Forever client tables, build
-- 1.60.1.70205. See THIRD_PARTY_NOTICES.md.
local ADDON, ns = ...
-- What gathering one node gives, the likeliest first: kindID = { { itemID, chance in percent, least, most }, ... }
-- A node left out here has nothing on record yet of what gathering gives.
ns.Loot = {
	[324] = { { 10620, 97, 1, 1 }, { 12365, 39, 1, 3 }, { 249426, 3, 1, 1 }, { 9262, 1, 1, 1 } },
	[1610] = { { 3340, 100, 1, 1 }, { 249391, 2, 1, 1 } },
	[1731] = { { 2770, 96, 1, 1 }, { 2835, 43, 1, 2 }, { 249391, 3, 1, 1 }, { 818, 1.1, 1, 1 }, { 1210, 1.1, 1, 1 }, { 774, 1, 1, 1 } },
	[1732] = { { 2771, 97, 1, 1 }, { 2836, 38, 1, 2 }, { 249391, 2, 1, 1 }, { 1206, 1.3, 1, 1 }, { 1210, 1.1, 1, 1 }, { 1705, 1, 1, 1 } },
	[1733] = { { 2775, 100, 1, 1 }, { 249391, 2, 1, 1 }, { 1206, 1.7, 1, 1 }, { 1210, 1.2, 1, 1 }, { 1705, 1.1, 1, 1 } },
	[1734] = { { 2776, 99, 1, 1 }, { 249425, 3, 1, 1 }, { 1705, 1.1, 1, 1 }, { 1529, 1, 1, 1 }, { 3864, 1, 1, 1 } },
	[1735] = { { 2772, 97, 1, 1 }, { 2838, 38, 1, 3 }, { 249391, 1.7, 1, 1 }, { 1529, 1.3, 1, 1 }, { 1705, 1.1, 1, 1 } },
	[2040] = { { 3858, 97, 1, 1 }, { 7912, 38, 1, 4 }, { 249425, 3, 1, 1 }, { 9262, 1.1, 1, 1 } },
	[2047] = { { 7911, 99, 1, 1 }, { 249426, 3, 1, 1 }, { 7909, 1.5, 1, 1 }, { 7910, 1.2, 1, 1 } },
	[2653] = { { 4278, 100, 1, 1 } },
	[73940] = { { 2775, 100, 1, 1 }, { 1206, 1.9, 1, 1 }, { 1210, 1, 1, 1 }, { 249391, 1, 1, 1 } },
	[73941] = { { 2776, 99, 1, 1 }, { 249425, 3, 1, 1 }, { 1705, 1.5, 1, 1 } },
	[123309] = { { 7911, 97, 1, 1 }, { 7909, 5, 1, 1 }, { 249426, 3, 1, 1 }, { 7910, 1.4, 1, 1 } },
	[123310] = { { 3858, 93, 1, 1 }, { 7912, 37, 1, 4 }, { 249425, 4, 1, 1 }, { 7909, 1.5, 1, 1 }, { 7910, 1.1, 1, 1 }, { 3864, 1, 1, 1 } },
	[123848] = { { 10620, 96, 1, 1 }, { 12365, 38, 1, 3 }, { 249426, 3, 1, 1 }, { 12800, 1.2, 1, 1 }, { 9262, 1.1, 1, 1 }, { 12364, 1, 1, 1 } },
	[165658] = { { 11370, 99, 1, 1 }, { 249426, 4, 1, 1 }, { 9262, 1, 1, 1 } },
	[175404] = { { 10620, 95, 1, 1 }, { 12365, 37, 1, 3 }, { 249426, 4, 1, 1 }, { 12363, 3, 1, 1 } },
	[177388] = { { 10620, 83, 1, 1 }, { 12365, 38, 1, 3 }, { 249426, 7, 1, 1 }, { 12363, 5, 1, 1 }, { 12361, 1.6, 1, 1 }, { 12800, 1.3, 1, 1 } },
	[181068] = { { 22202, 90, 1, 1 }, { 7076, 4, 1, 1 }, { 22203, 4, 1, 1 }, { 12364, 1.1, 1, 1 } },
	[181069] = { { 22202, 49, 2, 3 }, { 22203, 39, 1, 1 }, { 7076, 9, 1, 1 }, { 12800, 1.6, 1, 1 } },
	[562111] = { { 2770, 96, 1, 1 }, { 2835, 91, 1, 1 } },
	[566779] = { { 10620, 90, 1, 1 }, { 248815, 84, 1, 1 }, { 12365, 35, 1, 3 }, { 249426, 4, 1, 1 }, { 248819, 3, 1, 1 }, { 248820, 2, 1, 1 } },
	[656332] = { { 2770, 93, 1, 1 }, { 2835, 85, 1, 1 }, { 779, 3, 1, 1 }, { 4877, 3, 1, 1 }, { 275842, 3, 1, 1 }, { 275843, 3, 1, 1 } },
	[656333] = { { 2770, 96, 1, 1 }, { 2835, 41, 1, 2 }, { 249391, 3, 1, 1 }, { 779, 2, 1, 1 }, { 4877, 2, 1, 1 }, { 7096, 2, 1, 1 } },
}

-- The items above, by the name they were read under in English.
ns.Items = {
	[774] = "Malachite",
	[779] = "Shiny Seashell",
	[818] = "Tigerseye",
	[1206] = "Moss Agate",
	[1210] = "Shadowgem",
	[1529] = "Jade",
	[1705] = "Lesser Moonstone",
	[2770] = "Copper Ore",
	[2771] = "Tin Ore",
	[2772] = "Iron Ore",
	[2775] = "Silver Ore",
	[2776] = "Gold Ore",
	[2835] = "Rough Stone",
	[2836] = "Coarse Stone",
	[2838] = "Heavy Stone",
	[3340] = "Incendicite Ore",
	[3858] = "Mithril Ore",
	[3864] = "Citrine",
	[4278] = "Lesser Bloodstone Ore",
	[4877] = "Stone Arrowhead",
	[7076] = "Essence of Earth",
	[7096] = "Plucked Feather",
	[7909] = "Aquamarine",
	[7910] = "Star Ruby",
	[7911] = "Truesilver Ore",
	[7912] = "Solid Stone",
	[9262] = "Black Vitriol",
	[10620] = "Thorium Ore",
	[11370] = "Dark Iron Ore",
	[12361] = "Blue Sapphire",
	[12363] = "Arcane Crystal",
	[12364] = "Huge Emerald",
	[12365] = "Dense Stone",
	[12800] = "Azerothian Diamond",
	[22202] = "Small Obsidian Shard",
	[22203] = "Large Obsidian Shard",
	[248815] = "Heavy Thorium Ore",
	[248819] = "Fel Crystal",
	[248820] = "Torbernite",
	[249391] = "Pyrite",
	[249425] = "Bauxite",
	[249426] = "Pitchblende",
	[275842] = "Fossilized Insect",
	[275843] = "Tuft of Hair",
}

-- The item whose icon stands for each kind of node: what gathering it gives first, and, where
-- nothing is on record yet, a kind of the like.
ns.KindItem = {
	[324] = 10620,
	[1610] = 3340,
	[1731] = 2770,
	[1732] = 2771,
	[1733] = 2775,
	[1734] = 2776,
	[1735] = 2772,
	[2040] = 3858,
	[2047] = 7911,
	[2653] = 4278,
	[73940] = 2775,
	[73941] = 2776,
	[123309] = 7911,
	[123310] = 3858,
	[123848] = 10620,
	[165658] = 11370,
	[175404] = 10620,
	[177388] = 10620,
	[181068] = 22202,
	[181069] = 22202,
	[439558] = 2770, -- like "Copper Ore"
	[439628] = 2776, -- like "Gold Ore"
	[439778] = 7911, -- like "Truesilver Ore"
	[439815] = 2775, -- like "Silver Ore"
	[562111] = 2770,
	[566779] = 10620,
	[656332] = 2770,
	[656333] = 2770,
}
