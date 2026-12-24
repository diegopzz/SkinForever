-- Ce que cet addon dit de son propre métier, en français : les mots de son métier et ce qui est dit
-- d'eux. Les textes du moteur, communs à tous les addons de récolte, sont dans src\Strings-frFR.lua.
local ADDON, ns = ...

-- Une ligne de la liste des commandes : les mots, puis de l'espace, puis ce qu'ils font, tout aligné.
local function H(words, what)
	return "|cff6ed1ff/oref|r " .. words .. string.rep(" ", math.max(3, 48 - #words)) .. "- " .. what
end
ns.Locales = ns.Locales or {}

local L = {}
ns.Locales.frFR = L

-- Les mots du métier, dans cette langue.
L.profession = {
	command = "/oref", -- montré avec sa couleur dans les lignes du chat
	skill = "Minage", -- comme le nomme la liste des compétences, là où le client ne dit rien
	canGather = "Vous pouvez le miner",
	onlyWithin = "Seulement ce que je peux miner",
	kindOne = "1 filon",
	kinds = "%d filons",
	kindLabel = "Filon", -- la sorte que suit un itinéraire, dans les options
	routeKind = "Vers un filon",
}

L.title = "Ore Forever"
L.loaded = "%s prêt : %d nœuds de minerai dans %d zones. Écrivez /oref pour voir les options."
L.firstRun = "Première fois : ouvrez la carte et cliquez, sur son bord gauche, sur le bouton du minerai pour voir les options ; |cff6ed1ff/oref|r seul les ouvre aussi. /oref where Filon d’étain dit où se trouve un filon."
-- Dit une fois à qui a joué pour la dernière fois avec une version antérieure. Réécrit à chaque version.
L.updated = "Mise à jour vers %s. Utilisez /oref guide 5 pour numéroter les étapes et actualiser les repères automatiquement."
L.zonesUnresolved = "Ces zones n'existent pas sur ce client, leurs nœuds ne sont donc pas montrés : %s"

L.noSkill = "Minage non appris"
L.spot = "Nœud de minerai"
L.discovered = "Enregistré : %s trouvé dans %s, là où la carte n'en avait aucun."
L.discoverNothing = "Passez d'abord la souris sur un filon."
L.discoverKnown = "Celui-là est déjà sur la carte par ici."
L.noSpot = "Il n'y a dans cette zone aucun nœud de minerai à viser."
L.share = "Minerai à %s : %s"
L.sharePlain = "Minerai à %s"

-- Les rangs du Minage par le sort avec lequel chacun s'apprend.
L.rank = {
	[2575] = "Minage (apprenti)",
	[2576] = "Minage (compagnon)",
	[3564] = "Minage (expert)",
	[10248] = "Minage d’artisan",
}

L.button = {
	yourSkill = "Votre Minage : %d",
	zoneAreasUnlearned = "%s : %d nœuds, pour quand vous apprendrez le Minage",
}

L.options = {
	onlyWithin = "Seulement ce que je peux miner",
	kind = "Filon",
}

L.find = {
	heading = "Où une extraction donne %s, d'abord les zones qui en donnent le plus : quelle part des extractions le donnent, et dans combien de nœuds",
	oneKind = "Où se trouve %s : d'abord les zones avec le plus de nœuds",
	kinds = "%d filons avec « %s » dans le nom : d'abord les zones avec le plus de nœuds",
	none = "Rien ne s'appelle « %s ». Donnez un filon, une zone, « skill » pour monter le vôtre, ou une partie du nom d’un objet.",
	ask = "Donnez un filon, une zone, « skill » pour monter le vôtre, ou une partie du nom d’un objet.",
	skillHeading = "Où monter votre Minage, maintenant %d : d'abord les nœuds dont les filons vous en apprennent le plus",
	noSkill = "Vous n'avez pas encore appris le Minage.",
	trainerFirst = "Un entraîneur enseigne %s.",
	trainerList = "Entraîneurs de Minage, un par ligne. Cliquez sur l'un d'eux pour ouvrir la carte où il se trouve.",
	trainerListRank = "Entraîneurs de Minage qui enseignent %s, un par ligne. Cliquez sur l'un d'eux pour ouvrir la carte où il se trouve.",
	trainerNoZone = "Aucun entraîneur de Minage ne se trouve dans une zone nommée « %s ».",
	trainerNoRankZone = "Aucun entraîneur de Minage de la zone « %s » n'enseigne %s : /oref where trainer indique ceux qui le font.",
}

L.chat = {
	canTrain = "Vous pouvez apprendre %s. Un entraîneur l'enseigne : /oref where trainer dit où.",
	filterWithin = "Seuls les filons que vous pouvez miner sont montrés.",
	filterAll = "Tous les filons sont montrés.",
	routeSkill = "Itinéraire de compétence allumé : les filons les plus durs que vous pouvez miner dans cette zone. /oref route off l'éteint.",
	routeKind = "Itinéraire de filon allumé : %s. /oref route off l'éteint.",
}

L.zone = {
	enteredNone = "%s : %d nœuds de minerai, aucun encore à votre portée",
	enteredUnlearned = "%s : %d nœuds de minerai, pour quand vous apprendrez le Minage",
}

L.status = {
	noSkill = "Minage : non appris",
}

L.help = {
	"|cff6ed1ff/oref|r seul ouvre les options de l'addon ; /oreforever fait pareil. Cliquez sur le nom d'une zone dans le chat pour ouvrir sa carte.",
	H("show | hide", "allume ou éteint les icônes de la carte"),
	H("filter all | within", "tous les filons, ou seulement ceux que vous pouvez miner"),
	H("route skill | kind | off", "un itinéraire à travers les nœuds de cette zone"),
	H("kind Filon d’étain | auto", "quel filon l'itinéraire suit"),
	H("where skill | trainer", "où monter votre compétence ou apprendre le rang suivant"),
	H("where Filon d’étain | Durotar", "où se trouve un filon ou un objet, ou les nœuds d'une zone"),
	H("minimap", "allume ou éteint les icônes de la minicarte"),
	H("waypoint | next", "marquer le lieu le plus proche ou la prochaine étape"),
	H("save", "met sur la carte le filon sous la souris"),
	H("status | errors", "ce qui a été chargé et ce qui a mal tourné"),
	H("options | refresh", "ouvre les options de l'addon / relit tout"),
	H("guide [3-12] | skip | stop", "démarrer le guidage, passer une étape ou arrêter"),
	H("help", "cette liste. Les mots espagnols marchent aussi"),
}
