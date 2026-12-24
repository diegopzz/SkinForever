-- Ce que cet addon dit de son propre métier, en français : les mots de son métier et ce qui est dit
-- d'eux. Les textes du moteur, communs à tous les addons de récolte, sont dans src\Strings-frFR.lua.
local ADDON, ns = ...

-- Une ligne de la liste des commandes : les mots, puis de l'espace, puis ce qu'ils font, tout aligné.
local function H(words, what)
	return "|cff6ed1ff/herbf|r " .. words .. string.rep(" ", math.max(3, 48 - #words)) .. "- " .. what
end
ns.Locales = ns.Locales or {}

local L = {}
ns.Locales.frFR = L

-- Les mots du métier, dans cette langue.
L.profession = {
	command = "/herbf", -- montré avec sa couleur dans les lignes du chat
	skill = "Herboristerie", -- comme la nomme la liste des compétences, là où le client ne dit rien
	canGather = "Vous pouvez la cueillir",
	onlyWithin = "Seulement ce que je peux cueillir",
	kindOne = "1 herbe",
	kinds = "%d herbes",
	kindLabel = "Herbe", -- la sorte que suit un itinéraire, dans les options
	routeKind = "Vers une herbe",
}

L.title = "Herb Forever"
L.loaded = "%s prêt : %d nœuds d'herbes dans %d zones. Écrivez /herbf pour voir les options."
L.firstRun = "Première fois : ouvrez la carte et cliquez, sur son bord gauche, sur le bouton des herbes pour voir les options ; |cff6ed1ff/herbf|r seul les ouvre aussi. /herbf where Pacifique dit où se trouve une herbe."
-- Dit une fois à qui a joué pour la dernière fois avec une version antérieure. Réécrit à chaque version.
L.updated = "Mise à jour vers %s. Utilisez /herbf guide 5 pour numéroter les étapes et actualiser les repères automatiquement."
L.zonesUnresolved = "Ces zones n'existent pas sur ce client, leurs nœuds ne sont donc pas montrés : %s"

L.noSkill = "Herboristerie non apprise"
L.spot = "Nœud d'herbes"
L.discovered = "Enregistré : %s trouvé dans %s, là où la carte n'en avait aucun."
L.discoverNothing = "Passez d'abord la souris sur une herbe."
L.discoverKnown = "Celui-là est déjà sur la carte par ici."
L.noSpot = "Il n'y a dans cette zone aucun nœud d'herbes à viser."
L.share = "Herbes à %s : %s"
L.sharePlain = "Herbes à %s"

-- Les rangs de l'Herboristerie par le sort avec lequel chacun s'apprend.
L.rank = {
	[2366] = "Herboristerie (apprenti)",
	[2368] = "Herboristerie (compagnon)",
	[3570] = "Herboristerie (expert)",
	[11993] = "Herboristerie d’artisan",
}

L.button = {
	yourSkill = "Votre Herboristerie : %d",
	zoneAreasUnlearned = "%s : %d nœuds, pour quand vous apprendrez l’Herboristerie",
}

L.options = {
	onlyWithin = "Seulement ce que je peux cueillir",
	kind = "Herbe",
}

L.find = {
	heading = "Où une cueillette donne %s, d'abord les zones qui en donnent le plus : quelle part des cueillettes le donnent, et dans combien de nœuds",
	oneKind = "Où se trouve %s : d'abord les zones avec le plus de nœuds",
	kinds = "%d herbes avec « %s » dans le nom : d'abord les zones avec le plus de nœuds",
	none = "Rien ne s'appelle « %s ». Donnez une herbe, une zone, « skill » pour monter le vôtre, ou une partie du nom d’un objet.",
	ask = "Donnez une herbe, une zone, « skill » pour monter le vôtre, ou une partie du nom d’un objet.",
	skillHeading = "Où monter votre Herboristerie, maintenant %d : d'abord les nœuds dont les herbes vous en apprennent le plus",
	noSkill = "Vous n'avez pas encore appris l’Herboristerie.",
	trainerFirst = "Un entraîneur enseigne %s.",
	trainerList = "Entraîneurs d’Herboristerie, un par ligne. Cliquez sur l'un d'eux pour ouvrir la carte où il se trouve.",
	trainerListRank = "Entraîneurs d’Herboristerie qui enseignent %s, un par ligne. Cliquez sur l'un d'eux pour ouvrir la carte où il se trouve.",
	trainerNoZone = "Aucun entraîneur d’Herboristerie ne se trouve dans une zone nommée « %s ».",
	trainerNoRankZone = "Aucun entraîneur d’Herboristerie de la zone « %s » n'enseigne %s : /herbf where trainer indique ceux qui le font.",
}

L.chat = {
	canTrain = "Vous pouvez apprendre %s. Un entraîneur l'enseigne : /herbf where trainer dit où.",
	filterWithin = "Seules les herbes que vous pouvez cueillir sont montrées.",
	filterAll = "Toutes les herbes sont montrées.",
	routeSkill = "Itinéraire de compétence allumé : les herbes les plus dures que vous pouvez cueillir dans cette zone. /herbf route off l'éteint.",
	routeKind = "Itinéraire d'herbe allumé : %s. /herbf route off l'éteint.",
}

L.zone = {
	enteredNone = "%s : %d nœuds d'herbes, aucun encore à votre portée",
	enteredUnlearned = "%s : %d nœuds d'herbes, pour quand vous apprendrez l’Herboristerie",
}

L.status = {
	noSkill = "Herboristerie : non apprise",
}

L.help = {
	"|cff6ed1ff/herbf|r seul ouvre les options de l'addon ; /herbforever fait pareil. Cliquez sur le nom d'une zone dans le chat pour ouvrir sa carte.",
	H("show | hide", "allume ou éteint les icônes de la carte"),
	H("filter all | within", "toutes les herbes, ou seulement celles que vous pouvez cueillir"),
	H("route skill | kind | off", "un itinéraire à travers les nœuds de cette zone"),
	H("kind Pacifique | auto", "quelle herbe l'itinéraire suit"),
	H("where skill | trainer", "où monter votre compétence ou apprendre le rang suivant"),
	H("where Pacifique | Durotar", "où se trouve une herbe ou un objet, ou les nœuds d'une zone"),
	H("minimap", "allume ou éteint les icônes de la minicarte"),
	H("waypoint | next", "marquer le lieu le plus proche ou la prochaine étape"),
	H("save", "met sur la carte l'herbe sous la souris"),
	H("status | errors", "ce qui a été chargé et ce qui a mal tourné"),
	H("options | refresh", "ouvre les options de l'addon / relit tout"),
	H("guide [3-12] | skip | stop", "démarrer le guidage, passer une étape ou arrêter"),
	H("help", "cette liste. Les mots espagnols marchent aussi"),
}
