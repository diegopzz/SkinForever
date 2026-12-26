-- What this add-on says of its own, English: the words of its profession and what is said of them.
-- The engine's strings, which every gathering add-on shares, are in src\Strings-enUS.lua.
local ADDON, ns = ...

-- One line of the list of commands: the words, then room, then what they do, all at one column.
local function H(words, what)
	return "|cff6ed1ff/oref|r " .. words .. string.rep(" ", math.max(3, 48 - #words)) .. "- " .. what
end
ns.Locales = ns.Locales or {}

local L = {}
ns.Locales.enUS = L

-- The words of the profession, in this language.
L.profession = {
	command = "/oref", -- shown with its colour in the lines of chat
	skill = "Mining", -- as the skill list names it, where the client says nothing
	canGather = "You can mine it",
	onlyWithin = "Only what I can mine",
	kindOne = "1 vein",
	kinds = "%d veins",
	kindLabel = "Vein", -- the kind a route follows, in the settings
	routeKind = "To one vein",
}

L.title = "Ore Forever"
L.loaded = "%s ready: %d ore patches in %d zones. Type /oref for options."
L.firstRun = "First time here: open the map and press the ore button at its left edge for the settings; /oref alone opens them too. /oref where tin vein says where a vein is found."
-- Said once to a character that last played an earlier version. Rewritten with every version.
L.updated = "Updated to %s: two veins that were missing are on the map, Fool's Gold Vein and Greater Moonstone Formation."
L.zonesUnresolved = "These zones are not on this client, so their patches are hidden: %s"

L.noSkill = "Mining not learned"
L.spot = "Ore patch"
L.discovered = "Saved: %s found in %s, where the map had none."
L.discoverNothing = "Put the mouse over a vein first."
L.discoverKnown = "That one is already on the map around here."
L.noSpot = "There is no ore patch to point at in this zone."
L.share = "Ore at %s: %s"
L.sharePlain = "Ore at %s"

-- The ranks of Mining by the spell that is learned with each.
L.rank = {
	[2575] = "Apprentice Mining",
	[2576] = "Journeyman Mining",
	[3564] = "Expert Mining",
	[10248] = "Artisan Mining",
}

L.button = {
	yourSkill = "Your Mining: %d",
	zoneAreasUnlearned = "%s: %d patches, for when you learn Mining",
}

L.options = {
	onlyWithin = "Only what I can mine",
	kind = "Vein",
}

L.find = {
	heading = "Where gathering gives %s, the zones that give the most first: the share of gatherings that give it, and in how many patches",
	oneKind = "Where %s is found: the zones with the most patches first",
	kinds = '%d veins with "%s" in their name: the zones with the most patches first',
	none = 'Nothing is called "%s". Name a vein, a zone, "skill" for where to raise yours, or part of the name of an item.',
	ask = 'Name a vein, a zone, "skill" for where to raise yours, or part of the name of an item.',
	skillHeading = "Where to raise your Mining, now %d: the patches whose veins teach you most come first",
	noSkill = "You have not learned Mining yet.",
	trainerFirst = "A trainer teaches %s.",
	trainerList = "Mining trainers, a line each. Click one to open the map where they stand.",
	trainerListRank = "Mining trainers that teach %s, a line each. Click one to open the map where they stand.",
	trainerNoZone = 'No Mining trainer stands in a zone called "%s".',
	trainerNoRankZone = 'No Mining trainer in "%s" teaches %s: /oref where trainer lists those that do.',
}

L.chat = {
	canTrain = "You can learn %s now. A trainer teaches it: /oref where trainer says where.",
	filterWithin = "Showing only veins you can mine.",
	filterAll = "Showing every vein.",
	routeSkill = "Skill route on: the hardest veins you can mine in this zone. /oref route off ends it.",
	routeKind = "Vein route on: %s. /oref route off ends it.",
}

L.zone = {
	enteredNone = "%s: %d ore patches, none within your skill yet",
	enteredUnlearned = "%s: %d ore patches, for when you learn Mining",
}

L.status = {
	noSkill = "Mining: not learned",
}

L.help = {
	"|cff6ed1ff/oref|r alone opens the add-on's settings; /oreforever is the same. Click a zone's name in chat to open its map.",
	H("show | hide", "icons on the map on or off"),
	H("filter all | within", "every vein, or only what you can mine"),
	H("route skill | kind | off", "a route through this zone's patches"),
	H("kind tin vein | auto", "which vein that route follows"),
	H("where skill | trainer", "where to raise your skill, or where to learn its next rank"),
	H("where tin vein | copper ore | Durotar", "where a vein is found, an item is given, or a zone's patches are"),
	H("minimap", "minimap icons on or off"),
	H("waypoint | next", "mark the nearest spot or the next route stop"),
	H("save", "put the vein under the mouse on the map"),
	H("status | errors", "what loaded, and what went wrong"),
	H("options | refresh", "open the add-on's settings / read everything in again"),
	H("guide [3-12] | skip | stop", "start a guided route, skip a stop or end guidance"),
	H("help", "this list. The Spanish words work too"),
}
