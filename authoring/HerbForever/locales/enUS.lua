-- What this add-on says of its own, English: the words of its profession and what is said of them.
-- The engine's strings, which every gathering add-on shares, are in src\Strings-enUS.lua.
local ADDON, ns = ...

-- One line of the list of commands: the words, then room, then what they do, all at one column.
local function H(words, what)
	return "|cff6ed1ff/herbf|r " .. words .. string.rep(" ", math.max(3, 48 - #words)) .. "- " .. what
end
ns.Locales = ns.Locales or {}

local L = {}
ns.Locales.enUS = L

-- The words of the profession, in this language.
L.profession = {
	command = "/herbf", -- shown with its colour in the lines of chat
	skill = "Herbalism", -- as the skill list names it, where the client says nothing
	canGather = "You can pick it",
	onlyWithin = "Only what I can pick",
	kindOne = "1 herb",
	kinds = "%d herbs",
	kindLabel = "Herb", -- the kind a route follows, in the settings
	routeKind = "To one herb",
}

L.title = "Herb Forever"
L.loaded = "%s ready: %d herb patches in %d zones. Type /herbf for options."
L.firstRun = "First time here: open the map and press the herb button at its left edge for the settings; /herbf alone opens them too. /herbf where dreamfoil says where a herb is found."
-- Said once to a character that last played an earlier version. Rewritten with every version.
L.updated = "Updated to %s. Try /herbf guide 5 for numbered stops and automatic waypoint updates."
L.zonesUnresolved = "These zones are not on this client, so their patches are hidden: %s"

L.noSkill = "Herbalism not learned"
L.spot = "Herb patch"
L.discovered = "Saved: %s found in %s, where the map had none."
L.discoverNothing = "Put the mouse over a herb first."
L.discoverKnown = "That one is already on the map around here."
L.noSpot = "There is no herb patch to point at in this zone."
L.share = "Herbs at %s: %s"
L.sharePlain = "Herbs at %s"

-- The ranks of Herbalism by the spell that is learned with each.
L.rank = {
	[2366] = "Apprentice Herbalism",
	[2368] = "Journeyman Herbalism",
	[3570] = "Expert Herbalism",
	[11993] = "Artisan Herbalism",
}

L.button = {
	yourSkill = "Your Herbalism: %d",
	zoneAreasUnlearned = "%s: %d patches, for when you learn Herbalism",
}

L.options = {
	onlyWithin = "Only what I can pick",
	kind = "Herb",
}

L.find = {
	heading = "Where gathering gives %s, the zones that give the most first: the share of gatherings that give it, and in how many patches",
	oneKind = "Where %s is found: the zones with the most patches first",
	kinds = '%d herbs with "%s" in their name: the zones with the most patches first',
	none = 'Nothing is called "%s". Name a herb, a zone, "skill" for where to raise yours, or part of the name of an item.',
	ask = 'Name a herb, a zone, "skill" for where to raise yours, or part of the name of an item.',
	skillHeading = "Where to raise your Herbalism, now %d: the patches whose herbs teach you most come first",
	noSkill = "You have not learned Herbalism yet.",
	trainerFirst = "A trainer teaches %s.",
	trainerList = "Herbalism trainers, a line each. Click one to open the map where they stand.",
	trainerListRank = "Herbalism trainers that teach %s, a line each. Click one to open the map where they stand.",
	trainerNoZone = 'No Herbalism trainer stands in a zone called "%s".',
	trainerNoRankZone = 'No Herbalism trainer in "%s" teaches %s: /herbf where trainer lists those that do.',
}

L.chat = {
	canTrain = "You can learn %s now. A trainer teaches it: /herbf where trainer says where.",
	filterWithin = "Showing only herbs you can pick.",
	filterAll = "Showing every herb.",
	routeSkill = "Skill route on: the hardest herbs you can pick in this zone. /herbf route off ends it.",
	routeKind = "Herb route on: %s. /herbf route off ends it.",
}

L.zone = {
	enteredNone = "%s: %d herb patches, none within your skill yet",
	enteredUnlearned = "%s: %d herb patches, for when you learn Herbalism",
}

L.status = {
	noSkill = "Herbalism: not learned",
}

L.help = {
	"|cff6ed1ff/herbf|r alone opens the add-on's settings; /herbforever is the same. Click a zone's name in chat to open its map.",
	H("show | hide", "icons on the map on or off"),
	H("filter all | within", "every herb, or only what you can pick"),
	H("route skill | kind | off", "a route through this zone's patches"),
	H("kind dreamfoil | auto", "which herb that route follows"),
	H("where skill | trainer", "where to raise your skill, or where to learn its next rank"),
	H("where dreamfoil | swiftthistle | Durotar", "where a herb is found, an item is given, or a zone's patches are"),
	H("minimap", "minimap icons on or off"),
	H("waypoint | next", "mark the nearest spot or the next route stop"),
	H("save", "put the herb under the mouse on the map"),
	H("status | errors", "what loaded, and what went wrong"),
	H("options | refresh", "open the add-on's settings / read everything in again"),
	H("guide [3-12] | skip | stop", "start a guided route, skip a stop or end guidance"),
	H("help", "this list. The Spanish words work too"),
}
