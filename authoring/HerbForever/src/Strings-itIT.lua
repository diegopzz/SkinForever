-- I testi del motore, in italiano: ciò che tutti gli addon di raccolta dicono allo stesso modo. Il
-- file proprio dell'addon per questa lingua è letto per primo: porta L.profession, le parole della sua
-- professione, e ciò che se ne dice.
local ADDON, ns = ...

local L = ns.Locales.itIT
local p = L.profession
local command = p.command

L.zonesUnresolved = "Queste zone non esistono su questo client, quindi i loro nodi non sono mostrati: %s"
L.noLibrary = "La libreria delle mappe (HereBeDragons-Pins) non è stata caricata. Le icone restano spente finché non reinstalli l'addon."
-- Said on loading while the icons are switched off: the map is empty then, and
-- nothing else on it says why.
L.switchedOff = "Le icone sono spente. Clic destro sul pulsante dell'addon sulla mappa, oppure digita |cff6ed1ff" .. command .. "|r show, e tornano."

L.levelUnknown = "?"
L.statusMissing = "non caricato"
L.gives = "Dà"
L.noLoot = "senza dati"
L.needSkill = "Servono altri %d di abilità"
L.skillUp = {
	best = "Aumento migliore",
	some = "Aumento medio",
	little = "Aumento scarso o nullo",
}

L.spawns = "%d punti di apparizione"
L.kindsHeading = "COSA C'È LÌ"
L.clickKind = "Clic su un nome: dove si trova"
L.moreKinds = "e altri %d - clic sinistro per vederli tutti"
L.spotHint = "Clic sinistro: dettagli    Clic destro: segnalino    Maiusc + clic destro: condividi"
L.waypoint = "Segnalino"
L.waypointSet = "Segnalino impostato: %s (%d, %d)"
L.guideDone = "Percorso completato."
L.guideStopped = "Guida interrotta."
L.guideIdle = "Nessun percorso guidato attivo."
L.guideWait = "Guida in pausa. Riprova tra poco."
L.guideUsage = "Scegli da 3 a 12 tappe."
L.waypointArrived = "Segnalino rimosso: sei arrivato."
L.waypointUnavailable = "Questo client non permette agli addon di mettere segnalini sulla mappa."

L.discoveredSpot = "Trovato con il mouse"
L.showAll = "Mostra tutti (%d)"
L.showLess = "Mostra meno"

-- Ciò che si dice in chat di un luogo condiviso.
L.place = "%s (%d, %d)"

-- Ciò che il pulsante della mappa dice di sé e della zona.
L.button = L.button or {}
L.button.click = "Clic: le opzioni dell'addon."
L.button.rightClick = "Clic destro: attiva o disattiva le icone della mappa."
L.button.off = "Spente. Clic destro: accende le icone."
L.button.controlClick = "Ctrl+clic: un segnalino sul nodo più vicino della tua zona."
L.button.zoneAreas = "%s: %d nodi su %d alla tua portata"

-- La pagina dell'addon nelle opzioni del gioco: tre parti, e cosa fa ogni impostazione.
L.options = L.options or {}
L.options.map = "Mappa"
L.options.route = "Percorso"
L.options.messages = "Messaggi"
L.options.icons = "Icone sulla mappa"
L.options.iconSize = "Dimensione delle icone"
L.options.opacity = "Opacità delle icone"
L.options.minimap = "Icone sulla minimappa"
L.options.zoomedOut = "Anche sulle mappe di continente e del mondo"
L.options.routeOff = "Disattivato"
L.options.routeSkill = "Per aumentare la tua abilità"
L.options.kindAuto = "Il migliore disponibile"
L.options.announce = "Entrando in una zona, elenca i suoi nodi"
L.options.learn = "Ricorda i nodi che trova il mouse"
L.options.hints = L.options.hints or {}
L.options.hints.icons = "Un'icona per ogni nodo della zona.\nIl colore dell'anello è il grado che i suoi nodi richiedono:\nchiaro per abilità 1-49, verde 50-124,\nblu 125-199, arancione 200 e oltre.\nGrigio è oltre la tua abilità. Spento, sulla mappa e sulla minimappa\nnon viene disegnato nulla."
L.options.hints.onlyWithin = "Nasconde i nodi che richiedono più abilità della tua.\nSpento, vengono mostrati anche loro, in grigio."
L.options.hints.iconSize = "Quanto sono grandi le icone, sulla mappa e sulla minimappa."
L.options.hints.opacity = "Quanto sono opache le icone, sulla mappa e sulla minimappa."
L.options.hints.minimap = "I nodi della zona in cui ti trovi."
L.options.hints.zoomedOut = "Sulla mappa di un continente e sulla mappa del mondo,\n gli stessi nodi come piccoli punti colorati."
L.options.hints.route = "Una linea sulla mappa attraverso i nodi di una zona.\nPer aumentare la tua abilità unisce i più difficili alla tua portata.\nVerso un solo tipo unisce i nodi di quel tipo."
L.options.hints.kind = "Il tipo di nodo che il percorso segue quando è Verso un solo tipo.\nIl migliore disponibile è quello che richiede più abilità nella zona."
L.options.hints.announce = "Una riga in chat entrando in una zona con dei nodi:\nquanti sono alla tua portata e cosa c'è."
L.options.hints.learn = "Il gioco mostra il nome di un nodo quando il mouse ci passa sopra.\nDove sulla mappa non ce n'è nessuno, uno viene aggiunto e salvato,\nper tutte le sessioni successive."
L.noOptions = "Questo client non ha una finestra delle opzioni per gli addon. I comandi sono:"
L.routeNone = "Niente in questa zona si adatta al percorso attuale."

L.find = L.find or {}
L.find.line = "%d. %s   %d%%   %s"
L.find.more = "... e altre %d zone"
L.find.andMore = "e altri %d"
L.find.zoneHeading = 'Zone con "%s" nel nome: i loro nodi, e quanti sono alla tua portata'
L.find.placeLine = "%d. %s   %s, %d alla tua portata"
L.find.patchOne = "1 nodo"
L.find.patches = "%d nodi"
L.find.showing = "Sulla mappa: %s."
L.find.locked = "Nessun nodo che lo dà è ancora alla tua portata, quindi qui contano tutti."
L.find.several = '%d oggetti con "%s" nel nome'
L.find.skillLine = "%d. %s   %s"
L.find.skillSome = " (%d al tuo livello)"
L.find.beyond = "Dall'abilità %d in poi, anche: %s in %s"
L.find.trainerNextSkill = "La tua abilità in %s è %d. %s è imparato; %s richiede %d di abilità."
L.find.trainerNextLevel = "La tua abilità in %s è %d. %s è imparato; %s richiede %d di abilità e il livello %d."
L.find.trainerAll = "La tua abilità in %s è %d e hai già imparato tutto: nessun istruttore ha altro da insegnare."
L.find.trainerHidden = "... e %d dell'altra fazione, non elencati."
L.find.trainerLine = "%d. %s"

L.chat = L.chat or {}
L.chat.shown = "icone attivate."
L.chat.hidden = "icone nascoste."
L.chat.mapShown = "Icone della mappa attivate."
L.chat.mapHidden = "Icone della mappa nascoste. Sulla mappa e sulla minimappa non viene disegnato nulla."
L.chat.minimapOn = "Icone della minimappa attivate."
L.chat.minimapUnseen = "Le icone della minimappa sono attivate, ma le icone sono nascoste: sulla minimappa non c'è nulla. " .. command .. " map le mostra di nuovo."
L.chat.minimapOff = "Icone della minimappa nascoste."
L.chat.refreshed = "Aggiornato."
L.chat.inCombat = "In combattimento il gioco non lascia che un addon apra le sue finestre, mappa e opzioni comprese. Chiedilo di nuovo a combattimento finito."
L.chat.routeOff = "Percorso disattivato."
L.chat.routeUnseen = "Il percorso è attivato, ma le icone sono nascoste: non viene disegnato nulla. " .. command .. " map le mostra di nuovo."
L.chat.kindChosen = "I percorsi verso un solo tipo seguiranno %s."
L.chat.worldMapUnavailable = "Il client non ha detto com'è fatta la sua mappa del mondo, quindi i nodi sono mostrati solo su zone e continenti."
L.chat.errorsNone = "Nessun errore registrato."
L.chat.errorsCleared = "Registro degli errori cancellato."

L.zone = L.zone or {}
L.zone.entered = "%s: %d nodi su %d alla tua portata"

L.status = L.status or {}
L.status.version = "Versione %s, lingua del client %s"
L.status.skill = "La tua abilità in %s: %d"
L.status.zones = "Zone: %d caricate con %d nodi, %d non trovate su questo client"
L.status.spots = "Questa mappa: %d nodi su %d mostrati"
L.status.switches = "Icone della mappa: %s   Icone della minimappa: %s   Punti su continenti e mappa del mondo: %s"
L.status.on = "accese"
L.status.off = "spente"
L.status.libraries = "Librerie: %s"
L.status.discoveries = "Nodi scoperti salvati: %d"
L.status.errors = "Errori registrati: %d, %d di questa versione. " .. command .. " errors li mostra."

L.unknownCommand = "Comando sconosciuto. |cff6ed1ff" .. command .. "|r help mostra l'elenco."
