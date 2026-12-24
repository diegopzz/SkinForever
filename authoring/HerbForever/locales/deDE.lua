-- Was dieses AddOn über sein eigenes Gebiet sagt, Deutsch: die Wörter seines Berufs und was über
-- sie gesagt wird. Die Texte des Motors, gemeinsam für alle Sammel-AddOns, stehen in
-- src\Strings-deDE.lua.
local ADDON, ns = ...

-- Eine Zeile der Befehlsliste: erst die Wörter, dann Platz, dann ihre Wirkung, alle in einer Spalte.
local function H(words, what)
	return "|cff6ed1ff/herbf|r " .. words .. string.rep(" ", math.max(3, 48 - #words)) .. "- " .. what
end
ns.Locales = ns.Locales or {}

local L = {}
ns.Locales.deDE = L

-- Die Wörter des Berufs, in dieser Sprache.
L.profession = {
	command = "/herbf", -- mit seiner Farbe in den Zeilen des Chat gezeigt
	skill = "Kräuterkunde", -- wie die Fertigkeitenliste ihn nennt, wo der Client nichts sagt
	canGather = "Pflücken möglich",
	onlyWithin = "Nur was ich pflücken kann",
	kindOne = "1 Kraut",
	kinds = "%d Kräuter",
	kindLabel = "Kraut", -- die Art, der eine Route folgt, in den Optionen
	routeKind = "Zu einem Kraut",
}

L.title = "Herb Forever"
L.loaded = "%s bereit: %d Kräuterfundorte in %d Zonen. /herbf öffnet die Optionen."
L.firstRun = "Erstes Mal hier: Öffnet die Weltkarte und drückt die Kräuter-Schaltfläche an ihrem linken Rand für die Optionen; |cff6ed1ff/herbf|r allein öffnet sie ebenfalls. /herbf where Friedensblume sagt, wo ein Kraut zu finden ist."
-- Einmal gesagt zu einem Charakter, der zuletzt eine frühere Version gespielt hat. In jeder Version neu geschrieben.
L.updated = "Aktualisiert auf %s. Mit /herbf guide 5 werden Ziele nummeriert und Wegpunkte automatisch gesetzt."
L.zonesUnresolved = "Diese Zonen gibt es auf diesem Client nicht, ihre Fundorte sind daher verborgen: %s"

L.noSkill = "Kräuterkunde nicht gelernt"
L.spot = "Kräuterfundort"
L.discovered = "Gespeichert: %s gefunden in %s, wo die Karte keinen hatte."
L.discoverNothing = "Zuerst die Maus über ein Kraut halten."
L.discoverKnown = "Dieses ist hier in der Gegend schon auf der Karte."
L.noSpot = "In dieser Zone gibt es keinen Kräuterfundort, auf den gezeigt werden könnte."
L.share = "Kräuter bei %s: %s"
L.sharePlain = "Kräuter bei %s"

-- Die Ränge der Kräuterkunde nach dem Zauber, mit dem jeder gelernt wird.
L.rank = {
	[2366] = "Kräuterkunde (Lehrling)",
	[2368] = "Kräuterkunde (Geselle)",
	[3570] = "Kräuterkunde (Experte)",
	[11993] = "Kräuterkunde (Fachmann)",
}

L.button = {
	yourSkill = "Eure Kräuterkunde: %d",
	zoneAreasUnlearned = "%s: %d Fundorte, für wenn Ihr Kräuterkunde lernt",
}

L.options = {
	onlyWithin = "Nur was ich pflücken kann",
	kind = "Kraut",
}

L.find = {
	heading = "Wo Sammeln %s gibt, zuerst die Zonen, die es am meisten geben: der Anteil des Sammelns, der es gibt, und in wie vielen Fundorten",
	oneKind = "Wo %s zu finden ist: die Zonen mit den meisten Fundorten zuerst",
	kinds = '%d Kräuter mit "%s" im Namen: die Zonen mit den meisten Fundorten zuerst',
	none = 'Nichts heißt "%s". Ein Kraut, eine Zone, "skill" für Eure nächste Steigerung oder ein Teil eines Gegenstandsnamens.',
	ask = 'Ein Kraut, eine Zone, "skill" für Eure nächste Steigerung oder ein Teil eines Gegenstandsnamens.',
	skillHeading = "Wo Ihr Eure Kräuterkunde steigert, jetzt %d: die Fundorte, deren Kräuter Euch am meisten beibringen, zuerst",
	noSkill = "Ihr habt Kräuterkunde noch nicht gelernt.",
	trainerFirst = "Ein Ausbilder lehrt %s.",
	trainerList = "Kräuterkunde-Ausbilder, je eine Zeile. Anklicken öffnet die Karte, auf der er steht.",
	trainerListRank = "Kräuterkunde-Ausbilder, die %s lehren, je eine Zeile. Anklicken öffnet die Karte, auf der er steht.",
	trainerNoZone = 'In einer Zone namens "%s" steht kein Kräuterkunde-Ausbilder.',
	trainerNoRankZone = 'In einer Zone namens "%s" lehrt kein Kräuterkunde-Ausbilder %s: /herbf where trainer zeigt, wer es tut.',
}

L.chat = {
	canTrain = "Ihr könnt jetzt %s lernen. Ein Ausbilder lehrt ihn: /herbf where trainer sagt, wo.",
	filterWithin = "Es werden nur Kräuter gezeigt, die Ihr pflücken könnt.",
	filterAll = "Es werden alle Kräuter gezeigt.",
	routeSkill = "Steigerungsroute an: die schwersten Kräuter, die Ihr in dieser Zone pflücken könnt. /herbf route off beendet sie.",
	routeKind = "Kräuterroute an: %s. /herbf route off beendet sie.",
}

L.zone = {
	enteredNone = "%s: %d Kräuterfundorte, noch keiner in Eurer Fertigkeit",
	enteredUnlearned = "%s: %d Kräuterfundorte, für wenn Ihr Kräuterkunde lernt",
}

L.status = {
	noSkill = "Kräuterkunde: nicht gelernt",
}

L.help = {
	"|cff6ed1ff/herbf|r allein öffnet die Optionen des AddOns; /herbforever ist dasselbe. Klickt auf den Namen einer Zone im Chat, um ihre Karte zu öffnen.",
	H("show | hide", "Symbole auf der Karte ein oder aus"),
	H("filter all | within", "jedes Kraut oder nur das, was Ihr pflücken könnt"),
	H("route skill | kind | off", "eine Route durch die Fundorte dieser Zone"),
	H("kind Friedensblume | auto", "welchem Kraut die Route folgt"),
	H("where skill | trainer", "wo Ihr Eure Fertigkeit steigert oder den nächsten Rang lernt"),
	H("where Friedensblume | Durotar", "wo ein Kraut oder ein Gegenstand zu finden ist oder welche Fundorte eine Zone hat"),
	H("minimap", "Minimapsymbole ein oder aus"),
	H("waypoint | next", "nächsten Fundort oder nächsten Routenpunkt markieren"),
	H("save", "das Kraut unter der Maus auf die Karte setzen"),
	H("status | errors", "was geladen wurde und was schiefging"),
	H("options | refresh", "die Optionen des AddOns öffnen / alles neu einlesen"),
	H("guide [3-12] | skip | stop", "Führung starten, Ziel überspringen oder Führung beenden"),
	H("help", "diese Liste. Die spanischen Wörter funktionieren auch"),
}
