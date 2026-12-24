-- Die Texte des Motors, Deutsch: was alle Sammel-AddOns gleich sagen. Die eigene Datei des AddOns
-- für diese Sprache wird zuerst gelesen: sie enthält L.profession, die Wörter seines Berufs, und
-- was über sie gesagt wird.
local ADDON, ns = ...

local L = ns.Locales.deDE
local p = L.profession
local command = p.command

L.zonesUnresolved = "Diese Zonen gibt es auf diesem Client nicht, ihre Fundorte sind daher verborgen: %s"
L.noLibrary = "Die Kartenbibliothek (HereBeDragons-Pins) wurde nicht geladen. Die Symbole bleiben aus, bis das AddOn neu installiert wird."
-- Said on loading while the icons are switched off: the map is empty then, and
-- nothing else on it says why.
L.switchedOff = "Die Symbole sind ausgeschaltet. Rechtsklick auf die Schaltfläche des AddOns auf der Karte oder |cff6ed1ff" .. command .. "|r show eingeben, und sie sind wieder da."

L.levelUnknown = "?"
L.statusMissing = "nicht geladen"
L.gives = "Gibt"
L.noLoot = "nichts bekannt"
L.needSkill = "Noch %d Fertigkeit nötig"
L.skillUp = {
	best = "Beste Steigerung",
	some = "Etwas Steigerung",
	little = "Kaum oder keine Steigerung",
}

L.spawns = "%d Spawnpunkte"
L.kindsHeading = "WAS DORT ZU FINDEN IST"
L.clickKind = "Namen anklicken: wo es zu finden ist"
L.moreKinds = "und %d weitere - Linksklick zeigt alle"
L.spotHint = "Linksklick: Details    Rechtsklick: Wegpunkt    Shift + Rechtsklick: teilen"
L.waypoint = "Wegpunkt"
L.waypointSet = "Wegpunkt gesetzt: %s (%d, %d)"
L.guideDone = "Route abgeschlossen."
L.guideStopped = "Routenführung beendet."
L.guideIdle = "Keine Routenführung aktiv."
L.guideWait = "Routenführung pausiert. Versucht es gleich erneut."
L.guideUsage = "Wählt 3 bis 12 Ziele."
L.waypointArrived = "Wegpunkt entfernt: Ihr seid angekommen."
L.waypointUnavailable = "Dieser Client erlaubt AddOns nicht, Wegpunkte auf der Karte zu setzen."

L.discoveredSpot = "Mit der Maus entdeckt"
L.showAll = "Alle zeigen (%d)"
L.showLess = "Weniger zeigen"

-- Was im Chat über einen geteilten Ort gesagt wird.
L.place = "%s (%d, %d)"

-- Was die Schaltfläche auf der Karte über sich und über die Zone sagt.
L.button = L.button or {}
L.button.click = "Klick: die Optionen des AddOns."
L.button.rightClick = "Rechtsklick: Kartensymbole ein oder aus."
L.button.off = "Ausgeschaltet. Rechtsklick: die Symbole an."
L.button.controlClick = "Strg-Klick: ein Wegpunkt zum nächsten Fundort Eurer Zone."
L.button.zoneAreas = "%s: %d von %d Fundorten innerhalb Eurer Fertigkeit"

-- Die Seite des AddOns in den Optionen des Spiels: drei Teile und was jede Einstellung tut.
L.options = L.options or {}
L.options.map = "Karte"
L.options.route = "Route"
L.options.messages = "Meldungen"
L.options.icons = "Symbole auf der Karte"
L.options.iconSize = "Symbolgröße"
L.options.opacity = "Symboldeckkraft"
L.options.minimap = "Symbole auf der Minimap"
L.options.zoomedOut = "Auch auf Kontinent- und Weltkarte"
L.options.routeOff = "Aus"
L.options.routeSkill = "Zum Steigern Eurer Fertigkeit"
L.options.kindAuto = "Bestes verfügbares"
L.options.announce = "Beim Betreten einer Zone ihre Fundorte nennen"
L.options.learn = "Die Fundorte merken, die die Maus entdeckt"
L.options.hints = L.options.hints or {}
L.options.hints.icons = "Ein Symbol für jeden Fundort der Zone.\nDie Farbe des Rings ist der Rang, den man dafür braucht:\nhell: Fertigkeit 1-49, grün: 50-124, blau: 125-199,\norange: 200 und mehr.\nGrau liegt über Eurer Fertigkeit. Aus: Auf Karte und Minimap\nwird nichts gezeichnet."
L.options.hints.onlyWithin = "Verbirgt Fundorte, die mehr Fertigkeit brauchen als Ihr.\nAus: Auch sie werden gezeigt, grau."
L.options.hints.iconSize = "Wie groß die Symbole auf Karte und Minimap sind."
L.options.hints.opacity = "Wie deckend die Symbole auf Karte und Minimap sind."
L.options.hints.minimap = "Die Fundorte der Zone, in der Ihr Euch befindet."
L.options.hints.zoomedOut = "Auf der Karte eines Kontinents und auf der Weltkarte\ndieselben Fundorte als kleine farbige Punkte."
L.options.hints.route = "Eine Linie auf der Karte durch die Fundorte einer Zone.\nZum Steigern Eurer Fertigkeit verbindet sie die schwersten,\ndie in Eurer Fertigkeit liegen.\nZu einer Art verbindet sie die Fundorte dieser Art."
L.options.hints.kind = "Die Art, der die Route folgt, wenn sie zu nur einer Art geht.\nBestes verfügbar ist die Art,\ndie in der Zone die meiste Fertigkeit braucht."
L.options.hints.announce = "Eine Zeile im Chat beim Betreten einer Zone mit Fundorten:\nwie viele in Eurer Fertigkeit liegen und was dort zu finden ist."
L.options.hints.learn = "Das Spiel zeigt den Namen eines Fundorts, wenn die Maus darüber ist.\nWo die Karte dort keinen hat, wird einer eingesetzt und gespeichert,\nin jeder Sitzung danach."
L.noOptions = "Dieser Client hat kein Optionenfenster für AddOns. Die Befehle sind:"
L.routeNone = "Nichts in dieser Zone passt zur aktuellen Route."

L.find = L.find or {}
L.find.line = "%d. %s   %d%%   %s"
L.find.more = "... und %d weitere Zonen"
L.find.andMore = "und %d weitere"
L.find.zoneHeading = 'Zonen mit "%s" im Namen: ihre Fundorte und wie viele in Eurer Fertigkeit liegen'
L.find.placeLine = "%d. %s   %s, %d in Eurer Fertigkeit"
L.find.patchOne = "1 Fundort"
L.find.patches = "%d Fundorte"
L.find.showing = "%s wird auf der Karte gezeigt."
L.find.locked = "Keiner der Fundorte, die es geben, ist in Eurer Fertigkeit, daher werden alle hier gezählt."
L.find.several = '%d Gegenstände mit "%s" im Namen'
L.find.skillLine = "%d. %s   %s"
L.find.skillSome = " (%d auf Eurem Niveau)"
L.find.beyond = "Ab Fertigkeit %d außerdem: %s in %s"
L.find.trainerNextSkill = "Eure %s ist %d. %s ist gelernt; %s braucht %d Fertigkeit."
L.find.trainerNextLevel = "Eure %s ist %d. %s ist gelernt; %s braucht %d Fertigkeit und Stufe %d."
L.find.trainerAll = "Eure %s ist %d und jeder Rang ist gelernt: Kein Ausbilder hat mehr zu lehren."
L.find.trainerHidden = "... und %d der anderen Seite, nicht aufgeführt."
L.find.trainerLine = "%d. %s"

L.chat = L.chat or {}
L.chat.shown = "Symbole aktiviert."
L.chat.hidden = "Symbole deaktiviert."
L.chat.mapShown = "Kartensymbole an."
L.chat.mapHidden = "Kartensymbole aus. Auf Karte und Minimap wird nichts gezeichnet."
L.chat.minimapOn = "Minimapsymbole an."
L.chat.minimapUnseen = "Die Minimapsymbole sind an, aber die Symbole sind aus, daher ist auf der Minimap nichts. " .. command .. " map schaltet sie wieder ein."
L.chat.minimapOff = "Minimapsymbole aus."
L.chat.refreshed = "Aktualisiert."
L.chat.inCombat = "Im Kampf hält das Spiel die Fenster eines AddOns geschlossen, auch Karte und Optionen. Fragt nach dem Kampf wieder."
L.chat.routeOff = "Route aus."
L.chat.routeUnseen = "Die Route ist an, aber die Symbole sind aus, daher wird nichts gezeichnet. " .. command .. " map schaltet sie wieder ein."
L.chat.kindChosen = "Routen zu einer Art folgen ab jetzt %s."
L.chat.worldMapUnavailable = "Der Client wollte nicht sagen, wie seine Weltkarte aufgebaut ist; die Fundorte werden darum nur auf Zonen- und Kontinentkarten gezeigt."
L.chat.errorsNone = "Keine Fehler aufgezeichnet."
L.chat.errorsCleared = "Das Fehlerprotokoll ist geleert."

L.zone = L.zone or {}
L.zone.entered = "%s: %d von %d Fundorten in Eurer Fertigkeit"

L.status = L.status or {}
L.status.version = "Version %s, Client-Sprache %s"
L.status.skill = "Eure %s-Fertigkeit: %d"
L.status.zones = "Zonen: %d geladen mit %d Fundorten, %d auf diesem Client nicht gefunden"
L.status.spots = "Diese Karte: %d von %d Fundorten gezeigt"
L.status.switches = "Kartensymbole: %s   Minimapsymbole: %s   Punkte auf Kontinent- und Weltkarte: %s"
L.status.on = "an"
L.status.off = "aus"
L.status.libraries = "Bibliotheken: %s"
L.status.discoveries = "Gespeicherte Entdeckungen: %d"
L.status.errors = "Aufgezeichnete Fehler: %d, %d davon aus dieser Version. " .. command .. " errors liest sie."

L.unknownCommand = "Unbekannter Befehl. |cff6ed1ff" .. command .. "|r help zeigt die Liste."
