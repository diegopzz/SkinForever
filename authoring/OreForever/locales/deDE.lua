-- Was dieses AddOn über sein eigenes Gebiet sagt, Deutsch: die Wörter seines Berufs und was über
-- sie gesagt wird. Die Texte des Motors, gemeinsam für alle Sammel-AddOns, stehen in
-- src\Strings-deDE.lua.
local ADDON, ns = ...

-- Eine Zeile der Befehlsliste: erst die Wörter, dann Platz, dann ihre Wirkung, alle in einer Spalte.
local function H(words, what)
	return "|cff6ed1ff/oref|r " .. words .. string.rep(" ", math.max(3, 48 - #words)) .. "- " .. what
end
ns.Locales = ns.Locales or {}

local L = {}
ns.Locales.deDE = L

-- Die Wörter des Berufs, in dieser Sprache.
L.profession = {
	command = "/oref", -- mit seiner Farbe in den Zeilen des Chat gezeigt
	skill = "Bergbau", -- wie die Fertigkeitenliste ihn nennt, wo der Client nichts sagt
	canGather = "Abbauen möglich",
	onlyWithin = "Nur was ich abbauen kann",
	kindOne = "1 Vorkommen",
	kinds = "%d Vorkommen",
	kindLabel = "Vorkommen", -- die Art, der eine Route folgt, in den Optionen
	routeKind = "Zu einem Vorkommen",
}

L.title = "Ore Forever"
L.loaded = "%s bereit: %d Erzfundorte in %d Zonen. /oref öffnet die Optionen."
L.firstRun = "Erstes Mal hier: Öffnet die Weltkarte und drückt die Erz-Schaltfläche an ihrem linken Rand für die Optionen; |cff6ed1ff/oref|r allein öffnet sie ebenfalls. /oref where Zinnvorkommen sagt, wo ein Vorkommen zu finden ist."
-- Einmal gesagt zu einem Charakter, der zuletzt eine frühere Version gespielt hat. In jeder Version neu geschrieben.
L.updated = "Aktualisiert auf %s. Mit /oref guide 5 werden Ziele nummeriert und Wegpunkte automatisch gesetzt."
L.zonesUnresolved = "Diese Zonen gibt es auf diesem Client nicht, ihre Fundorte sind daher verborgen: %s"

L.noSkill = "Bergbau nicht gelernt"
L.spot = "Erzfundort"
L.discovered = "Gespeichert: %s gefunden in %s, wo die Karte keinen hatte."
L.discoverNothing = "Zuerst die Maus über ein Vorkommen halten."
L.discoverKnown = "Dieses ist hier in der Gegend schon auf der Karte."
L.noSpot = "In dieser Zone gibt es keinen Erzfundort, auf den gezeigt werden könnte."
L.share = "Erz bei %s: %s"
L.sharePlain = "Erz bei %s"

-- Die Ränge des Bergbaus nach dem Zauber, mit dem jeder gelernt wird.
L.rank = {
	[2575] = "Bergbau (Lehrling)",
	[2576] = "Bergbau (Geselle)",
	[3564] = "Bergbau (Experte)",
	[10248] = "Fachmännischer Bergbau",
}

L.button = {
	yourSkill = "Euer Bergbau: %d",
	zoneAreasUnlearned = "%s: %d Fundorte, für wenn Ihr Bergbau lernt",
}

L.options = {
	onlyWithin = "Nur was ich abbauen kann",
	kind = "Vorkommen",
}

L.find = {
	heading = "Wo Abbauen %s gibt, zuerst die Zonen, die es am meisten geben: der Anteil des Abbaus, der es gibt, und in wie vielen Fundorten",
	oneKind = "Wo %s zu finden ist: die Zonen mit den meisten Fundorten zuerst",
	kinds = '%d Vorkommen mit "%s" im Namen: die Zonen mit den meisten Fundorten zuerst',
	none = 'Nichts heißt "%s". Ein Vorkommen, eine Zone, "skill" für Eure nächste Steigerung oder ein Teil eines Gegenstandsnamens.',
	ask = 'Ein Vorkommen, eine Zone, "skill" für Eure nächste Steigerung oder ein Teil eines Gegenstandsnamens.',
	skillHeading = "Wo Ihr Euren Bergbau steigert, jetzt %d: die Fundorte, deren Vorkommen Euch am meisten beibringen, zuerst",
	noSkill = "Ihr habt Bergbau noch nicht gelernt.",
	trainerFirst = "Ein Ausbilder lehrt %s.",
	trainerList = "Bergbau-Ausbilder, je eine Zeile. Anklicken öffnet die Karte, auf der er steht.",
	trainerListRank = "Bergbau-Ausbilder, die %s lehren, je eine Zeile. Anklicken öffnet die Karte, auf der er steht.",
	trainerNoZone = 'In einer Zone namens "%s" steht kein Bergbau-Ausbilder.',
	trainerNoRankZone = 'In einer Zone namens "%s" lehrt kein Bergbau-Ausbilder %s: /oref where trainer zeigt, wer es tut.',
}

L.chat = {
	canTrain = "Ihr könnt jetzt %s lernen. Ein Ausbilder lehrt ihn: /oref where trainer sagt, wo.",
	filterWithin = "Es werden nur Vorkommen gezeigt, die Ihr abbauen könnt.",
	filterAll = "Es werden alle Vorkommen gezeigt.",
	routeSkill = "Steigerungsroute an: die schwersten Vorkommen, die Ihr in dieser Zone abbauen könnt. /oref route off beendet sie.",
	routeKind = "Vorkommensroute an: %s. /oref route off beendet sie.",
}

L.zone = {
	enteredNone = "%s: %d Erzfundorte, noch keiner in Eurer Fertigkeit",
	enteredUnlearned = "%s: %d Erzfundorte, für wenn Ihr Bergbau lernt",
}

L.status = {
	noSkill = "Bergbau: nicht gelernt",
}

L.help = {
	"|cff6ed1ff/oref|r allein öffnet die Optionen des AddOns; /oreforever ist dasselbe. Klickt auf den Namen einer Zone im Chat, um ihre Karte zu öffnen.",
	H("show | hide", "Symbole auf der Karte ein oder aus"),
	H("filter all | within", "jedes Vorkommen oder nur das, was Ihr abbauen könnt"),
	H("route skill | kind | off", "eine Route durch die Fundorte dieser Zone"),
	H("kind Zinnvorkommen | auto", "welchem Vorkommen die Route folgt"),
	H("where skill | trainer", "wo Ihr Eure Fertigkeit steigert oder den nächsten Rang lernt"),
	H("where Zinnvorkommen | Durotar", "wo ein Vorkommen oder ein Gegenstand zu finden ist oder welche Fundorte eine Zone hat"),
	H("minimap", "Minimapsymbole ein oder aus"),
	H("waypoint | next", "nächsten Fundort oder nächsten Routenpunkt markieren"),
	H("save", "das Vorkommen unter der Maus auf die Karte setzen"),
	H("status | errors", "was geladen wurde und was schiefging"),
	H("options | refresh", "die Optionen des AddOns öffnen / alles neu einlesen"),
	H("guide [3-12] | skip | stop", "Führung starten, Ziel überspringen oder Führung beenden"),
	H("help", "diese Liste. Die spanischen Wörter funktionieren auch"),
}
