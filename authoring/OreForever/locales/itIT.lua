-- Ciò che questo addon dice di ciò che è suo, in italiano: le parole della sua professione e ciò che
-- se ne dice. I testi del motore, comuni a tutti gli addon di raccolta, sono in src\Strings-itIT.lua.
-- I nomi delle vene restano in inglese: nessuna fonte li elenca in italiano.
local ADDON, ns = ...

-- Una riga dell'elenco dei comandi: le parole, poi spazi, poi ciò che fanno, tutti in una colonna.
local function H(words, what)
	return "|cff6ed1ff/oref|r " .. words .. string.rep(" ", math.max(3, 48 - #words)) .. "- " .. what
end
ns.Locales = ns.Locales or {}

local L = {}
ns.Locales.itIT = L

-- Le parole della professione, in questa lingua.
L.profession = {
	command = "/oref", -- mostrato con il suo colore nelle righe della chat
	skill = "Estrazione", -- come la chiama l'elenco delle abilità, dove il client non dice nulla
	canGather = "Puoi estrarla",
	onlyWithin = "Solo ciò che posso estrarre",
	kindOne = "1 vena",
	kinds = "%d vene",
	kindLabel = "Vena", -- il tipo che un percorso segue, nelle opzioni
	routeKind = "Verso una vena",
}

L.title = "Ore Forever"
L.loaded = "%s pronto: %d nodi di minerale in %d zone. Scrivi /oref per vedere le opzioni."
L.firstRun = "Prima volta: apri la mappa e premi il pulsante del minerale sul suo bordo sinistro per vedere le opzioni; anche solo |cff6ed1ff/oref|r le apre. /oref where Tin Vein dice dove si trova una vena."
-- Detto una volta a chi ha giocato per ultimo con una versione precedente. Riscritto a ogni versione.
L.updated = "Aggiornato alla versione %s. Usa /oref guide 5 per numerare le tappe e aggiornare automaticamente il segnaposto."
L.zonesUnresolved = "Queste zone non esistono su questo client, quindi i loro nodi non sono mostrati: %s"

L.noSkill = "Estrazione non imparata"
L.spot = "Nodo di minerale"
L.discovered = "Salvato: %s trovato in %s, dove la mappa non ne aveva."
L.discoverNothing = "Prima passa il mouse su una vena."
L.discoverKnown = "Quella è già sulla mappa da queste parti."
L.noSpot = "In questa zona non c'è alcun nodo di minerale da segnare."
L.share = "Minerale in %s: %s"
L.sharePlain = "Minerale in %s"

-- I gradi dell'Estrazione, dall'incantesimo con cui ciascuno si impara.
L.rank = {
	[2575] = "Estrazione (Apprendista)",
	[2576] = "Estrazione (Artigiano)",
	[3564] = "Estrazione (Esperto)",
	[10248] = "Minatore Artigiano",
}

L.button = {
	yourSkill = "La tua Estrazione: %d",
	zoneAreasUnlearned = "%s: %d nodi, per quando imparerai l'Estrazione",
}

L.options = {
	onlyWithin = "Solo ciò che posso estrarre",
	kind = "Vena",
}

L.find = {
	heading = "Dove l'estrazione dà %s, prima le zone che ne danno di più: quanta parte delle estrazioni lo dà, e in quanti nodi",
	oneKind = "Dove si trova %s: prima le zone con più nodi",
	kinds = '%d vene con "%s" nel nome: prima le zone con più nodi',
	none = 'Nulla si chiama "%s". Di\' una vena, una zona, "skill" per sapere dove aumentare la tua abilità, o parte del nome di un oggetto.',
	ask = 'Di\' una vena, una zona, "skill" per sapere dove aumentare la tua abilità, o parte del nome di un oggetto.',
	skillHeading = "Dove aumentare la tua Estrazione, ora %d: prima i nodi le cui vene ti insegnano di più",
	noSkill = "Non hai ancora imparato l'Estrazione.",
	trainerFirst = "Un istruttore insegna %s.",
	trainerList = "Istruttori di Estrazione, uno per riga. Clicane uno per aprire la mappa dove si trova.",
	trainerListRank = "Istruttori di Estrazione che insegnano %s, uno per riga. Clicane uno per aprire la mappa dove si trova.",
	trainerNoZone = 'Nessun istruttore di Estrazione è in una zona chiamata "%s".',
	trainerNoRankZone = 'Nessun istruttore di Estrazione della zona "%s" insegna %s: /oref where trainer indica chi lo insegna.',
}

L.chat = {
	canTrain = "Ora puoi imparare %s. Lo insegna un istruttore: /oref where trainer dice dove.",
	filterWithin = "Mostrate solo le vene che puoi estrarre.",
	filterAll = "Mostrate tutte le vene.",
	routeSkill = "Percorso di abilità attivato: le vene più dure che puoi estrarre in questa zona. /oref route off lo toglie.",
	routeKind = "Percorso di vena attivato: %s. /oref route off lo toglie.",
}

L.zone = {
	enteredNone = "%s: %d nodi di minerale, nessuno ancora alla tua portata",
	enteredUnlearned = "%s: %d nodi di minerale, per quando imparerai l'Estrazione",
}

L.status = {
	noSkill = "Estrazione: non imparata",
}

L.help = {
	"|cff6ed1ff/oref|r da solo apre le opzioni dell'addon; /oreforever è lo stesso. Clic sul nome di una zona in chat per aprire la sua mappa.",
	H("show | hide", "icone della mappa, attiva o disattiva"),
	H("filter all | within", "tutte le vene, o solo quelle che puoi estrarre"),
	H("route skill | kind | off", "un percorso attraverso i nodi di questa zona"),
	H("kind Tin Vein | auto", "quale vena segue il percorso"),
	H("where skill | trainer", "dove aumentare la tua abilità o imparare il grado successivo"),
	H("where Tin Vein | Durotar", "dove si trova una vena o un oggetto, o i nodi di una zona"),
	H("minimap", "icone della minimappa, attiva o disattiva"),
	H("waypoint | next", "segna il punto più vicino o la prossima tappa"),
	H("save", "metti sulla mappa la vena sotto il mouse"),
	H("status | errors", "cosa ha caricato e cosa è andato storto"),
	H("options | refresh", "apri le opzioni dell'addon / rileggi tutto da capo"),
	H("guide [3-12] | skip | stop", "avvia la guida, salta una tappa o termina la guida"),
	H("help", "questo elenco. Funzionano anche le parole spagnole"),
}
