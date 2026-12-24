-- Los textos del motor, en español: lo que dicen igual todos los addons de recolección. El
-- archivo propio del addon para este idioma se lee antes: trae L.profession, las palabras de su
-- profesión, y lo que se dice de ellas.
local ADDON, ns = ...

local L = ns.Locales.esES
local p = L.profession
local command = p.command

L.zonesUnresolved = "Estas zonas no existen en este cliente, así que no se muestran sus nodos: %s"
L.noLibrary = "No se cargó la biblioteca de mapas (HereBeDragons-Pins). Los iconos permanecen apagados hasta reinstalar el addon."
-- Said on loading while the icons are switched off: the map is empty then, and
-- nothing else on it says why.
L.switchedOff = "Los iconos están apagados. Pulsa con el clic derecho en el botón del addon del mapa, o escribe |cff6ed1ff" .. command .. "|r show, y vuelven."

L.levelUnknown = "?"
L.statusMissing = "no cargada"
L.gives = "Da"
L.noLoot = "sin datos"
L.needSkill = "Faltan %d puntos"
L.skillUp = {
	best = "Mejor para subir",
	some = "Sube algo",
	little = "Sube poco o nada",
}

L.spawns = "%d puntos de aparición"
L.kindsHeading = "QUÉ HAY AHÍ"
L.clickKind = "Clic en un nombre: dónde vive"
L.moreKinds = "y %d más - clic izquierdo para verlos todos"
L.spotHint = "Clic izquierdo: ficha    Clic derecho: marcador    Mayús + clic derecho: compartir"
L.waypoint = "Marcador"
L.waypointSet = "Marcador puesto: %s (%d, %d)"
L.guideDone = "Ruta completada."
L.guideStopped = "Guía detenida."
L.guideIdle = "No hay ninguna ruta guiada activa."
L.guideWait = "Guía en pausa. Vuelve a intentarlo en unos instantes."
L.guideUsage = "Elige entre 3 y 12 paradas."
L.waypointArrived = "Marcador quitado: has llegado."
L.waypointUnavailable = "Este cliente no permite que los addons pongan marcadores en el mapa."

L.discoveredSpot = "Encontrado con el ratón"
L.showAll = "Mostrar la lista completa (%d)"
L.showLess = "Mostrar menos"

-- Lo que se dice en el chat de un lugar que se comparte.
L.place = "%s (%d, %d)"

-- Lo que dice de sí mismo y de la zona el botón del mapa.
L.button = L.button or {}
L.button.click = "Clic: los ajustes del addon."
L.button.rightClick = "Clic derecho: activa o desactiva los iconos del mapa."
L.button.off = "Apagado. Clic derecho: enciende los iconos."
L.button.controlClick = "Ctrl+clic: un marcador en el nodo más cercano de tu zona."
L.button.zoneAreas = "%s: %d de %d nodos a tu alcance"

-- La página del addon en las opciones del juego: tres partes, y qué hace cada ajuste.
L.options = L.options or {}
L.options.map = "Mapa"
L.options.route = "Ruta"
L.options.messages = "Mensajes"
L.options.icons = "Iconos en el mapa"
L.options.iconSize = "Tamaño de los iconos"
L.options.opacity = "Opacidad de los iconos"
L.options.minimap = "Iconos en el minimapa"
L.options.zoomedOut = "También en continentes y mapa mundial"
L.options.routeOff = "No"
L.options.routeSkill = "Para subir tu habilidad"
L.options.kindAuto = "El mejor disponible"
L.options.announce = "Decir los nodos de una zona al entrar"
L.options.learn = "Recordar los nodos que encuentra el ratón"
L.options.hints = L.options.hints or {}
L.options.hints.icons = "Un icono por cada nodo de la zona.\nEl color del anillo es el rango que hace falta para aprovecharlo:\nclaro, habilidad 1-49; verde, 50-124; azul, 125-199;\nnaranja, 200 o más.\nGris está por encima de tu habilidad. Apagado, no se dibuja nada\nen el mapa ni en el minimapa."
L.options.hints.onlyWithin = "Oculta los nodos que necesitan más habilidad de la que tienes.\nApagado, también se muestran, en gris."
L.options.hints.iconSize = "Cuánto ocupan los iconos, en el mapa y en el minimapa."
L.options.hints.opacity = "Cuán opacos son los iconos, en el mapa y en el minimapa."
L.options.hints.minimap = "Los nodos de la zona en la que estás."
L.options.hints.zoomedOut = "En el mapa de un continente y en el mapa mundial,\nlos mismos nodos como puntos pequeños de color."
L.options.hints.route = "Una línea en el mapa por los nodos de una zona.\nPara subir tu habilidad une los más difíciles que están a tu alcance.\nA uno solo une los nodos de esa clase."
L.options.hints.kind = "La clase de nodo que sigue la ruta A uno solo.\nEl mejor disponible es la que más habilidad necesita en la zona."
L.options.hints.announce = "Una línea en el chat al entrar en una zona con nodos:\ncuántos están a tu alcance y qué se encuentra allí."
L.options.hints.learn = "El juego muestra el nombre de un nodo al pasar el ratón por encima.\nDonde el mapa no tiene ninguno allí, se pone uno y se guarda,\nen todas las sesiones siguientes."
L.noOptions = "Este cliente no tiene ventana de ajustes para los addons. Los comandos son:"
L.routeNone = "Nada en esta zona coincide con la ruta actual."

L.find = L.find or {}
L.find.line = "%d. %s   %d%%   %s"
L.find.more = "... y %d zonas más"
L.find.andMore = "y %d más"
L.find.zoneHeading = 'Zonas con "%s" en el nombre: sus nodos, y cuántos están a tu alcance'
L.find.placeLine = "%d. %s   %s, %d a tu alcance"
L.find.patchOne = "1 nodo"
L.find.patches = "%d nodos"
L.find.showing = "Mostrando %s en el mapa."
L.find.locked = "Ninguno de los nodos que lo dan está aún a tu alcance, así que se cuentan todos."
L.find.several = '%d objetos con "%s" en el nombre'
L.find.skillLine = "%d. %s   %s"
L.find.skillSome = " (%d a tu nivel)"
L.find.beyond = "Desde %d de habilidad, también: %s en %s"
L.find.trainerNextSkill = "Tu %s es %d. %s está aprendido; %s necesita %d de habilidad."
L.find.trainerNextLevel = "Tu %s es %d. %s está aprendido; %s necesita %d de habilidad y nivel %d."
L.find.trainerAll = "Tu %s es %d y ya sabes todos los rangos: ningún instructor tiene más que enseñar."
L.find.trainerHidden = "... y %d del otro bando, que no se listan."
L.find.trainerLine = "%d. %s"

L.chat = L.chat or {}
L.chat.shown = "iconos activados."
L.chat.hidden = "iconos ocultos."
L.chat.mapShown = "Iconos del mapa activados."
L.chat.mapHidden = "Iconos del mapa ocultos. No se dibuja nada en el mapa ni en el minimapa."
L.chat.minimapOn = "Iconos del minimapa activados."
L.chat.minimapUnseen = "Los iconos del minimapa están activados, pero los iconos están ocultos, así que no hay nada en el minimapa. " .. command .. " map los vuelve a mostrar."
L.chat.minimapOff = "Iconos del minimapa ocultos."
L.chat.refreshed = "Actualizado."
L.chat.inCombat = "En combate el juego no deja que un addon abra sus ventanas, el mapa y los ajustes entre ellas. Pídelo otra vez al terminar el combate."
L.chat.routeOff = "Ruta desactivada."
L.chat.routeUnseen = "La ruta está activada, pero los iconos están ocultos, así que no se dibuja nada. " .. command .. " map los vuelve a mostrar."
L.chat.kindChosen = "Las rutas a uno solo seguirán %s."
L.chat.worldMapUnavailable = "El cliente no ha dicho cómo está dibujado su mapa mundial, así que los nodos solo se muestran en zonas y continentes."
L.chat.errorsNone = "No hay errores guardados."
L.chat.errorsCleared = "Registro de errores borrado."

L.zone = L.zone or {}
L.zone.entered = "%s: %d de %d nodos a tu alcance"

L.status = L.status or {}
L.status.version = "Versión %s, idioma del cliente %s"
L.status.skill = "Tu habilidad de %s: %d"
L.status.zones = "Zonas: %d cargadas con %d nodos, %d no encontradas en este cliente"
L.status.spots = "Este mapa: %d de %d nodos visibles"
L.status.switches = "Iconos del mapa: %s   Iconos del minimapa: %s   Puntos en continentes y mapa mundial: %s"
L.status.on = "activados"
L.status.off = "apagados"
L.status.libraries = "Bibliotecas: %s"
L.status.discoveries = "Nodos descubiertos guardados: %d"
L.status.errors = "Errores guardados: %d, %d de esta versión. " .. command .. " errores los muestra."

L.unknownCommand = "Comando desconocido. Escribe |cff6ed1ff" .. command .. "|r ayuda para ver la lista."
