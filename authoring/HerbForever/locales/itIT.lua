-- Ciò che questo addon dice di ciò che è suo, in italiano: le parole della sua professione e ciò che
-- se ne dice. I testi del motore, comuni a tutti gli addon di raccolta, sono in src\Strings-itIT.lua.
-- I nomi delle erbe restano in inglese: nessuna fonte li elenca in italiano.
local ADDON, ns = ...

-- Una riga dell'elenco dei comandi: le parole, poi spazi, poi ciò che fanno, tutti in una colonna.
local function H(words, what)
	return "|cff6ed1ff/herbf|r " .. words .. string.rep(" ", math.max(3, 48 - #words)) .. "- " .. what
end
ns.Locales = ns.Locales or {}

local L = {}
ns.Locales.itIT = L

-- Le parole della professione, in questa lingua.
L.profession = {
	command = "/herbf", -- mostrato con il suo colore nelle righe della chat
	skill = "Erbalismo", -- come lo chiama l'elenco delle abilità, dove il client non dice nulla
	canGather = "Puoi raccoglierla",
	onlyWithin = "Solo ciò che posso raccogliere",
	kindOne = "1 erba",
	kinds = "%d erbe",
	kindLabel = "Erba", -- il tipo che un percorso segue, nelle opzioni
	routeKind = "Verso un'erba",
}

L.title = "Herb Forever"
L.loaded = "%s pronto: %d nodi di erbe in %d zone. Scrivi /herbf per vedere le opzioni."
L.firstRun = "Prima volta: apri la mappa e premi il pulsante delle erbe sul suo bordo sinistro per vedere le opzioni; anche solo |cff6ed1ff/herbf|r le apre. /herbf where Peacebloom dice dove si trova un'erba."
-- Detto una volta a chi ha giocato per ultimo con una versione precedente. Riscritto a ogni versione.
L.updated = "Aggiornato alla versione %s. Usa /herbf guide 5 per numerare le tappe e aggiornare automaticamente il segnaposto."
L.zonesUnresolved = "Queste zone non esistono su questo client, quindi i loro nodi non sono mostrati: %s"

L.noSkill = "Erbalismo non imparato"
L.spot = "Nodo di erbe"
L.discovered = "Salvato: %s trovato in %s, dove la mappa non ne aveva."
L.discoverNothing = "Prima passa il mouse su un'erba."
L.discoverKnown = "Quella è già sulla mappa da queste parti."
L.noSpot = "In questa zona non c'è alcun nodo di erbe da segnare."
L.share = "Erbe in %s: %s"
L.sharePlain = "Erbe in %s"

-- I gradi dell'Erbalismo, dall'incantesimo con cui ciascuno si impara.
L.rank = {
	[2366] = "Raccolta Erbe (Apprendista)",
	[2368] = "Raccolta Erbe (Artigiano)",
	[3570] = "Raccolta Erbe (Esperto)",
	[11993] = "Erbalista Maestro Artigiano",
}

L.button = {
	yourSkill = "Il tuo Erbalismo: %d",
	zoneAreasUnlearned = "%s: %d nodi, per quando imparerai l'Erbalismo",
}

L.options = {
	onlyWithin = "Solo ciò che posso raccogliere",
	kind = "Erba",
}

L.find = {
	heading = "Dove la raccolta dà %s, prima le zone che ne danno di più: quanta parte delle raccolte lo dà, e in quanti nodi",
	oneKind = "Dove si trova %s: prima le zone con più nodi",
	kinds = '%d erbe con "%s" nel nome: prima le zone con più nodi',
	none = 'Nulla si chiama "%s". Di\' un\'erba, una zona, "skill" per sapere dove aumentare la tua abilità, o parte del nome di un oggetto.',
	ask = 'Di\' un\'erba, una zona, "skill" per sapere dove aumentare la tua abilità, o parte del nome di un oggetto.',
	skillHeading = "Dove aumentare il tuo Erbalismo, ora %d: prima i nodi le cui erbe ti insegnano di più",
	noSkill = "Non hai ancora imparato l'Erbalismo.",
	trainerFirst = "Un istruttore insegna %s.",
	trainerList = "Istruttori di Erbalismo, uno per riga. Clicane uno per aprire la mappa dove si trova.",
	trainerListRank = "Istruttori di Erbalismo che insegnano %s, uno per riga. Clicane uno per aprire la mappa dove si trova.",
	trainerNoZone = 'Nessun istruttore di Erbalismo è in una zona chiamata "%s".',
	trainerNoRankZone = 'Nessun istruttore di Erbalismo della zona "%s" insegna %s: /herbf where trainer indica chi lo insegna.',
}

L.chat = {
	canTrain = "Ora puoi imparare %s. Lo insegna un istruttore: /herbf where trainer dice dove.",
	filterWithin = "Mostrate solo le erbe che puoi raccogliere.",
	filterAll = "Mostrate tutte le erbe.",
	routeSkill = "Percorso di abilità attivato: le erbe più dure che puoi raccogliere in questa zona. /herbf route off lo toglie.",
	routeKind = "Percorso di erba attivato: %s. /herbf route off lo toglie.",
}

L.zone = {
	enteredNone = "%s: %d nodi di erbe, nessuno ancora alla tua portata",
	enteredUnlearned = "%s: %d nodi di erbe, per quando imparerai l'Erbalismo",
}

L.status = {
	noSkill = "Erbalismo: non imparato",
}

L.help = {
	"|cff6ed1ff/herbf|r da solo apre le opzioni dell'addon; /herbforever è lo stesso. Clic sul nome di una zona in chat per aprire la sua mappa.",
	H("show | hide", "icone della mappa, attiva o disattiva"),
	H("filter all | within", "tutte le erbe, o solo quelle che puoi raccogliere"),
	H("route skill | kind | off", "un percorso attraverso i nodi di questa zona"),
	H("kind Peacebloom | auto", "quale erba segue il percorso"),
	H("where skill | trainer", "dove aumentare la tua abilità o imparare il grado successivo"),
	H("where Peacebloom | Durotar", "dove si trova un'erba o un oggetto, o i nodi di una zona"),
	H("minimap", "icone della minimappa, attiva o disattiva"),
	H("waypoint | next", "segna il punto più vicino o la prossima tappa"),
	H("save", "metti sulla mappa l'erba sotto il mouse"),
	H("status | errors", "cosa ha caricato e cosa è andato storto"),
	H("options | refresh", "apri le opzioni dell'addon / rileggi tutto da capo"),
	H("guide [3-12] | skip | stop", "avvia la guida, salta una tappa o termina la guida"),
	H("help", "questo elenco. Funzionano anche le parole spagnole"),
}
