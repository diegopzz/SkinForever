-- GENERATED FILE: do not edit by hand. Produced by tools/build_nodes.py for Herb Forever 1.0.1.
-- Where each node stands, the skill it takes and what gathering it gives: players' own counts as
-- Wowhead's WoW Forever database keeps them, every object of a node's, with what the table the
-- GatherLite add-on ships (MIT) adds; where no page was read, pfQuest (MIT) and the classic
-- database of cMaNGOS (GPL-3.0). Map IDs and names: WoW Forever client tables, build
-- 1.60.1.70205. See THIRD_PARTY_NOTICES.md.
local ADDON, ns = ...
-- kindID = { "name in English", the skill gathering it takes, { the game's objects of the kind } }.
-- The kindID is the lowest of its objects' numbers.
ns.Nodes = {
	[175207] = { "Beached Sea Creature", 1, { 175207 } },
	[176753] = { "Doom Weed", 1, { 176753 } },
	[175566] = { "Gloom Weed", 1, { 175566 } },
	[654624] = { "Hyjal Silphium", 1, { 654624 } },
	[175928] = { "Incendia Agave", 1, { 175928 } },
	[1618] = { "Peacebloom", 1, { 1618, 3724 } },
	[13891] = { "Serpentbloom", 1, { 13891 } },
	[1617] = { "Silverleaf", 1, { 1617, 3725 } },
	[176189] = { "Skeletal Sea Turtle", 1, { 176189 } },
	[656161] = { "Stunted Silverleaf", 1, { 656161 } },
	[694732] = { "Tomb Weed", 1, { 694732 } },
	[141853] = { "Violet Tragan", 1, { 141853 } },
	[656160] = { "Wilted Peacebloom", 1, { 656160 } },
	[1619] = { "Earthroot", 15, { 1619, 3726 } },
	[1620] = { "Mageroyal", 50, { 1620, 3727 } },
	[1621] = { "Briarthorn", 70, { 1621, 3729 } },
	[2045] = { "Stranglekelp", 85, { 2045, 618987 } },
	[1622] = { "Bruiseweed", 100, { 1622, 3730 } },
	[1623] = { "Wild Steelbloom", 115, { 1623 } },
	[1628] = { "Grave Moss", 120, { 1628 } },
	[1624] = { "Kingsblood", 125, { 1624 } },
	[439557] = { "Nightmare Moss", 125, { 439557 } },
	[2041] = { "Liferoot", 150, { 2041 } },
	[2042] = { "Fadeleaf", 160, { 2042 } },
	[2046] = { "Goldthorn", 170, { 2046 } },
	[2043] = { "Khadgar's Whisker", 185, { 2043 } },
	[2044] = { "Wintersbite", 195, { 2044 } },
	[439627] = { "Dreamroot", 205, { 439627 } },
	[2866] = { "Firebloom", 205, { 2866 } },
	[142140] = { "Purple Lotus", 210, { 142140, 180165 } },
	[142141] = { "Arthas' Tears", 220, { 142141, 176642 } },
	[142142] = { "Sungrass", 230, { 142142, 176636, 180164 } },
	[142143] = { "Blindweed", 235, { 142143, 183046 } },
	[142144] = { "Ghost Mushroom", 245, { 142144 } },
	[142145] = { "Gromsblood", 250, { 142145, 176637 } },
	[439810] = { "Moonroot", 250, { 439810 } },
	[439762] = { "Star Lotus", 250, { 439762 } },
	[176583] = { "Golden Sansam", 260, { 176583, 176638, 180167 } },
	[176584] = { "Dreamfoil", 270, { 176584, 176639, 180168 } },
	[176586] = { "Mountain Silversage", 280, { 176586, 176640, 180166 } },
	[176587] = { "Plaguebloom", 285, { 176587, 176641 } },
	[176588] = { "Icecap", 290, { 176588, 619105 } },
	[176589] = { "Black Lotus", 300, { 176589 } },
	[566786] = { "Demonsage", 300, { 566786 } },
	[566788] = { "Marefoil", 300, { 566788 } },
}
