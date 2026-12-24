-- Les textes du moteur, en français : ce que disent pareil tous les addons de récolte. Le fichier
-- propre à l'addon pour cette langue est lu d'abord : il contient L.profession, les mots de son
-- métier, et ce qui est dit d'eux.
local ADDON, ns = ...

local L = ns.Locales.frFR
local p = L.profession
local command = p.command

L.zonesUnresolved = "Ces zones n'existent pas sur ce client, leurs nœuds ne sont donc pas montrés : %s"
L.noLibrary = "La bibliothèque de cartes (HereBeDragons-Pins) ne s'est pas chargée. Les icônes restent éteintes jusqu'à réinstaller l'addon."
-- Said on loading while the icons are switched off: the map is empty then, and
-- nothing else on it says why.
L.switchedOff = "Les icônes sont éteintes. Clic droit sur le bouton de l'addon sur la carte, ou tapez |cff6ed1ff" .. command .. "|r show, et elles reviennent."

L.levelUnknown = "?"
L.statusMissing = "non chargé"
L.gives = "Donne"
L.noLoot = "aucune donnée"
L.needSkill = "%d de compétence en plus"
L.skillUp = {
	best = "Meilleur gain",
	some = "Un peu de gain",
	little = "Peu ou pas de gain",
}

L.spawns = "%d points d'apparition"
L.kindsHeading = "CE QUI S'Y TROUVE"
L.clickKind = "Clic sur un nom : où il se trouve"
L.moreKinds = "et %d de plus - clic gauche pour tout voir"
L.spotHint = "Clic gauche : fiche    Clic droit : marqueur    Maj + clic droit : partager"
L.waypoint = "Marqueur"
L.waypointSet = "Marqueur posé : %s (%d, %d)"
L.guideDone = "Itinéraire terminé."
L.guideStopped = "Guidage arrêté."
L.guideIdle = "Aucun guidage en cours."
L.guideWait = "Guidage en pause. Réessayez dans un instant."
L.guideUsage = "Choisissez entre 3 et 12 étapes."
L.waypointArrived = "Marqueur retiré : vous êtes arrivé."
L.waypointUnavailable = "Ce client ne laisse pas les addons poser de marqueurs sur la carte."

L.discoveredSpot = "Trouvé à la souris"
L.showAll = "Tout montrer (%d)"
L.showLess = "Montrer moins"

-- Ce qui se dit dans le chat d'un lieu partagé.
L.place = "%s (%d, %d)"

-- Ce que le bouton de la carte dit de lui et de la zone.
L.button = L.button or {}
L.button.click = "Clic : les options de l'addon."
L.button.rightClick = "Clic droit : allume ou éteint les icônes de la carte."
L.button.off = "Éteintes. Clic droit : les icônes allumées."
L.button.controlClick = "Ctrl+clic : un marqueur sur le nœud le plus proche de votre zone."
L.button.zoneAreas = "%s : %d nœuds sur %d à votre portée"

-- La page de l'addon dans les options du jeu : trois parties, et ce que fait chaque option.
L.options = L.options or {}
L.options.map = "Carte"
L.options.route = "Itinéraire"
L.options.messages = "Messages"
L.options.icons = "Icônes sur la carte"
L.options.iconSize = "Taille des icônes"
L.options.opacity = "Opacité des icônes"
L.options.minimap = "Icônes sur la minicarte"
L.options.zoomedOut = "Aussi sur les continents et la carte du monde"
L.options.routeOff = "Désactivé"
L.options.routeSkill = "Pour monter votre compétence"
L.options.kindAuto = "Le meilleur disponible"
L.options.announce = "En entrant dans une zone, nommer ses nœuds"
L.options.learn = "Retenir les nœuds que la souris trouve"
L.options.hints = L.options.hints or {}
L.options.hints.icons = "Une icône pour chaque nœud de la zone.\nLa couleur de l'anneau est le rang qu'il faut pour le récolter :\nclair, compétence 1-49 ; vert, 50-124 ; bleu, 125-199 ;\norange, 200 et plus.\nGris dépasse votre compétence. Éteint, rien n'est dessiné\nsur la carte ni sur la minicarte."
L.options.hints.onlyWithin = "Cache les nœuds qui demandent plus de compétence que vous n'avez.\nÉteint, ils sont montrés aussi, en gris."
L.options.hints.iconSize = "La taille des icônes, sur la carte et sur la minicarte."
L.options.hints.opacity = "L'opacité des icônes, sur la carte et sur la minicarte."
L.options.hints.minimap = "Les nœuds de la zone où vous êtes."
L.options.hints.zoomedOut = "Sur la carte d'un continent et sur la carte du monde,\nles mêmes nœuds en petits points colorés."
L.options.hints.route = "Une ligne sur la carte à travers les nœuds d'une zone.\nPour monter votre compétence, elle relie les plus durs\nqui sont à votre portée.\nVers une seule sorte, elle relie les nœuds de cette sorte."
L.options.hints.kind = "La sorte de nœud que suit l'itinéraire\nquand il va vers une seule sorte.\nLe meilleur disponible est celle qui demande\nle plus de compétence dans la zone."
L.options.hints.announce = "Une ligne dans le chat en entrant dans une zone avec des nœuds :\ncombien sont à votre portée et ce qui s'y trouve."
L.options.hints.learn = "Le jeu montre le nom d'un nœud quand la souris passe dessus.\nLà où la carte n'en a aucun, il en est mis un, et gardé,\nà chaque session ensuite."
L.noOptions = "Ce client n'a pas de fenêtre d'options pour les addons. Les commandes sont :"
L.routeNone = "Rien dans cette zone ne convient à l'itinéraire actuel."

L.find = L.find or {}
L.find.line = "%d. %s   %d%%   %s"
L.find.more = "... et %d zones de plus"
L.find.andMore = "et %d de plus"
L.find.zoneHeading = "Zones avec « %s » dans le nom : leurs nœuds, et combien sont à votre portée"
L.find.placeLine = "%d. %s   %s, %d à votre portée"
L.find.patchOne = "1 nœud"
L.find.patches = "%d nœuds"
L.find.showing = "Sur la carte : %s."
L.find.locked = "Aucun nœud qui le donne n'est encore à votre portée, ils sont donc tous comptés."
L.find.several = "%d objets avec « %s » dans le nom"
L.find.skillLine = "%d. %s   %s"
L.find.skillSome = " (%d à votre niveau)"
L.find.beyond = "À partir de %d de compétence, aussi : %s dans %s"
L.find.trainerNextSkill = "Votre %s est de %d. %s est appris ; %s demande %d de compétence."
L.find.trainerNextLevel = "Votre %s est de %d. %s est appris ; %s demande %d de compétence et le niveau %d."
L.find.trainerAll = "Votre %s est de %d et tous les rangs sont appris : aucun entraîneur n'a plus à enseigner."
L.find.trainerHidden = "... et %d de l'autre camp, non listés."
L.find.trainerLine = "%d. %s"

L.chat = L.chat or {}
L.chat.shown = "icônes allumées."
L.chat.hidden = "icônes éteintes."
L.chat.mapShown = "Icônes de la carte allumées."
L.chat.mapHidden = "Icônes de la carte éteintes. Rien n'est dessiné sur la carte ni sur la minicarte."
L.chat.minimapOn = "Icônes de la minicarte allumées."
L.chat.minimapUnseen = "Les icônes de la minicarte sont allumées, mais les icônes sont éteintes : rien n'est sur la minicarte. " .. command .. " map les rallume."
L.chat.minimapOff = "Icônes de la minicarte éteintes."
L.chat.refreshed = "Actualisé."
L.chat.inCombat = "En combat, le jeu ne laisse pas un addon ouvrir ses fenêtres, la carte et les options comprises. Redemandez-le après le combat."
L.chat.routeOff = "Itinéraire éteint."
L.chat.routeUnseen = "L'itinéraire est allumé, mais les icônes sont éteintes : rien n'est dessiné. " .. command .. " map les rallume."
L.chat.kindChosen = "Les itinéraires vers une seule sorte suivront désormais %s."
L.chat.worldMapUnavailable = "Le client n'a pas dit comment sa carte du monde est faite ; les nœuds ne sont donc montrés que sur les zones et les continents."
L.chat.errorsNone = "Aucune erreur enregistrée."
L.chat.errorsCleared = "Journal des erreurs effacé."

L.zone = L.zone or {}
L.zone.entered = "%s : %d nœuds sur %d à votre portée"

L.status = L.status or {}
L.status.version = "Version %s, langue du client %s"
L.status.skill = "Votre compétence en %s : %d"
L.status.zones = "Zones : %d chargées avec %d nœuds, %d introuvables sur ce client"
L.status.spots = "Cette carte : %d nœuds sur %d montrés"
L.status.switches = "Icônes de la carte : %s   Icônes de la minicarte : %s   Points sur les continents et la carte du monde : %s"
L.status.on = "allumées"
L.status.off = "éteintes"
L.status.libraries = "Bibliothèques : %s"
L.status.discoveries = "Nœuds découverts enregistrés : %d"
L.status.errors = "Erreurs enregistrées : %d, %d venant de cette version. " .. command .. " errors les montre."

L.unknownCommand = "Commande inconnue. |cff6ed1ff" .. command .. "|r help montre la liste."
