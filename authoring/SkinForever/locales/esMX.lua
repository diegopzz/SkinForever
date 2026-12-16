-- Textos en español de Latinoamérica. Cualquier clave que falte aquí se toma del español de España
-- y, si tampoco está allí, del inglés.
local ADDON, ns = ...

-- One line of the list of commands: the words, then room, then what they do, all at one column.
local function H(words, what)
	return "|cff6ed1ff/skinf|r " .. words .. string.rep(" ", math.max(3, 48 - #words)) .. "- " .. what
end
ns.Locales = ns.Locales or {}

ns.Locales.esMX = {
	loaded = "%s listo: %d áreas de desuelle en %d zonas. Escribe /skinf para ver las opciones.",
	firstRun = "Primera vez: abre el mapa y presiona el botón de Desuelle de su borde izquierdo para ver las opciones; |cff6ed1ff/skinf|r a secas también las abre. /skinf donde jabalí dice dónde vive una bestia.",
	zonesUnresolved = "Estas zonas no existen en este cliente, así que sus áreas no se muestran: %s",
	noLibrary = "No se cargó la biblioteca de mapas (HereBeDragons-Pins). Los iconos quedan apagados hasta reinstalar el addon.",
	-- Se dice una vez a quien jugó por última vez con una versión anterior. Se reescribe en cada versión.
	updated = "Actualizado a %s: las opciones son ya una página de las opciones del juego, en Opciones y luego Complementos, y no se dibuja nada más en el mapa por ellas. El addon habla todos los idiomas del juego.",

	skill = "Desuelle",
	level = "Nivel",
	levelValue = "Niv. %s",
	levelRange = "%d-%d",
	levelUnknown = "?",
	statusMissing = "no cargada",
	material = "Material probable",
	noSkill = "Desuelle no aprendido",
	canSkin = "Puedes desuellarlo",
	needSkill = "Faltan %d puntos",
	rare = "Raro",
	elite = "Élite",
	skillUp = {
		best = "Mejor para subir",
		some = "Sube algo",
		little = "Sube poco o nada",
	},
	leather = {
		light = "Cuero ligero",
		medium = "Cuero medio",
		heavy = "Cuero pesado",
		thick = "Cuero grueso",
		rugged = "Cuero basto",
	},

	spawns = "%d puntos de aparición",
	creature = "1 criatura",
	creatures = "%d criaturas",
	moreCreatures = "y %d más - clic izquierdo para verlos todos",
	spotHint = "Clic izquierdo: ficha    Clic derecho: marcador    Shift + clic derecho: compartir",
	waypoint = "Marcador",
	waypointSet = "Marcador puesto: %s (%d, %d)",
	waypointUnavailable = "Este cliente no permite que los addons pongan marcadores en el mapa.",

	spot = "Área de desuelle",
	creaturesHeading = "CRIATURAS Y DESUELLE",
	clickBeast = "Clic en una bestia: dónde vive",
	showAll = "Mostrar todos (%d)",
	showLess = "Mostrar menos",
	discoveredSpot = "Criatura descubierta",
	discovered = "Guardada una criatura más que puedes desuellar: %s (nivel %s) en %s.",
	discoverNothing = "Selecciona antes una bestia muerta, o desuella una.",
	discoverKnown = "Esa criatura ya está en el mapa por esta zona.",
	noSpot = "No hay ninguna área de desuelle a la que apuntar en esta zona.",

	-- Lo que se dice en el chat de un lugar que se comparte, y los rangos de Desuelle por el hechizo
	-- con el que se aprende cada uno. El juego mismo los nombra primero.
	place = "%s (%d, %d)",
	share = "Área de desuelle en %s: %s",
	sharePlain = "Área de desuelle en %s",
	rank = {
		[8615] = "Aprendiz de desuelle",
		[8619] = "Oficial de desuelle",
		[8620] = "Desuelle experto",
		[10769] = "Artesano de desuelle",
	},

	-- Lo que dice de sí mismo y de la zona el botón del mapa.
	button = {
		click = "Clic: las opciones del addon.",
		rightClick = "Clic derecho: activa o desactiva los iconos del mapa.",
		controlClick = "Ctrl+clic: un marcador en el área más cercana de tu zona.",
		yourSkill = "Tu Desuelle: %d",
		zoneAreas = "%s: %d de %d áreas a tu alcance",
		zoneAreasUnlearned = "%s: %d áreas, para cuando aprendas Desuelle",
	},

	-- La página del addon en las opciones del juego: tres partes, y qué hace cada opción.
	options = {
		map = "Mapa",
		route = "Ruta",
		messages = "Mensajes",
		icons = "Iconos en el mapa",
		onlySkinnable = "Solo lo que puedo desuellar",
		iconSize = "Tamaño de los iconos",
		opacity = "Opacidad de los iconos",
		minimap = "Iconos en el minimapa",
		zoomedOut = "También en continentes y mapa mundial",
		routeOff = "No",
		routeSkill = "Para subir tu habilidad",
		routeLeather = "Hacia un cuero",
		leather = "Cuero",
		leatherAuto = "El mejor disponible",
		announce = "Decir las áreas de una zona al entrar",
		hints = {
			icons = "Un icono por cada área de desuelle de la zona.\nEl color del anillo es el cuero que puedes desuellar allí:\nclaro, Cuero ligero; verde, Cuero medio; azul, Cuero pesado;\nnaranja, Cuero grueso; rojo, Cuero basto.\nApagado, no se dibuja nada en el mapa ni en el minimapa.",
			onlySkinnable = "Oculta las áreas cuyas bestias necesitan más Desuelle del que tienes.\nApagado, también se muestran, en gris.",
			iconSize = "Cuánto ocupan los iconos, en el mapa y en el minimapa.",
			opacity = "Cuán opacos son los iconos, en el mapa y en el minimapa.",
			minimap = "Las áreas de desuelle de la zona en la que estás.",
			zoomedOut = "En el mapa de un continente y en el mapa mundial,\nlas mismas áreas como puntos pequeños de color.",
			route = "Una línea en el mapa por las áreas de una zona.\nPara subir tu habilidad une las bestias más duras que puedes desuellar.\nHacia un cuero une las áreas de un cuero.",
			leather = "El cuero que sigue la ruta cuando es Hacia un cuero.",
			announce = "Una línea en el chat al entrar en una zona con áreas de desuelle:\ncuántas están a tu alcance y qué cuero hay.",
		},
	},
	noOptions = "Este cliente no tiene ventana de opciones para los addons. Los comandos son:",
	routeNone = "Nada en esta zona coincide con la ruta actual.",

	find = {
		heading = "Dónde da un desuelle %s: qué parte de los desuellos lo dan y en cuántas áreas",
		line = "%d. %s   %d%%   niveles %s   %s",
		more = "... y %d zonas más",
		oneBeast = "Dónde vive %s: primero las zonas con más áreas",
		beasts = '%d bestias con "%s" en el nombre: primero las zonas con más áreas',
		andMore = "y %d más",
		zoneHeading = 'Zonas con "%s" en el nombre: sus áreas, y cuántas están a tu alcance',
		placeLine = "%d. %s   niveles %s   %s, %d a tu alcance",
		areaOne = "1 área",
		areas = "%d áreas",
		none = 'Nada se llama "%s". Di una bestia, una zona, un cuero (ligero, medio, pesado, grueso, basto), "habilidad" para saber dónde subir la tuya, o parte del nombre de un objeto.',
		ask = 'Di una bestia, una zona, un cuero (ligero, medio, pesado, grueso, basto), "habilidad" para saber dónde subir la tuya, o parte del nombre de un objeto.',
		showing = "Mostrando %s en el mapa.",
		elites = "Solo lo dan bestias élite y raras, así que aquí se cuentan.",
		locked = "Ninguna bestia que lo dé está aún a tu alcance, así que se cuentan todas.",
		nowhere = "Ninguna bestia de los mapas da %s.",
		several = '%d objetos con "%s" en el nombre',
		skillHeading = "Dónde subir tu Desuelle, ahora %d: primero las áreas cuyas bestias más te enseñan",
		skillLine = "%d. %s   niveles %s   %s",
		skillSome = " (%d a tu nivel)",
		beyond = "Desde %d de habilidad, también: %s (niveles %s)",
		noSkill = "Todavía no has aprendido Desuelle.",
		trainerFirst = "Un instructor enseña %s.",
		trainerNextSkill = "Tu Desuelle es %d. %s está aprendido; %s necesita %d de habilidad.",
		trainerNextLevel = "Tu Desuelle es %d. %s está aprendido; %s necesita %d de habilidad y nivel %d.",
		trainerAll = "Tu Desuelle es %d y ya sabes todos los rangos: ningún instructor tiene más que enseñar.",
		trainerList = "Instructores de Desuelle, uno por línea. Haz clic en uno para abrir el mapa donde está.",
		trainerLine = "%d. %s",
		trainerHidden = "... y %d del otro bando, que no se listan.",
		trainerNoZone = 'Ningún instructor de Desuelle está en una zona llamada "%s".',
	},

	chat = {
		shown = "iconos activados.",
		hidden = "iconos ocultos.",
		filterSkinnable = "Mostrando solo criaturas que puedes desuellar.",
		filterAll = "Mostrando todas las criaturas.",
		mapShown = "Iconos del mapa activados.",
		mapHidden = "Iconos del mapa ocultos.",
		minimapOn = "Iconos del minimapa activados.",
		minimapOff = "Iconos del minimapa ocultos.",
		refreshed = "Mapa actualizado.",
		inCombat = "En combate el juego no deja que un addon abra sus ventanas, el mapa y las opciones entre ellas. Pídelo otra vez al terminar el combate.",
		canTrain = "Ya puedes aprender %s. Lo enseña un instructor: /skinf donde instructor dice dónde.",
		routeOff = "Ruta desactivada.",
		routeSkill = "Ruta para subir activada: las bestias más duras que puedes desuellar en esta zona. /skinf ruta no la quita.",
		routeLeather = "Ruta por cuero activada: %s. /skinf ruta no la quita.",

		imported = "Importadas %d criaturas descubiertas de Skinning Forever.",
		worldMapUnavailable = "El cliente no ha dicho cómo está dibujado su mapa mundial, así que las áreas solo se muestran en zonas y continentes.",
		errorsNone = "No hay errores guardados.",
		errorsCleared = "Registro de errores borrado.",
	},

	zone = {
		entered = "%s: %d de %d áreas a tu alcance",
		enteredNone = "%s: %d áreas de desuelle, ninguna aún a tu alcance",
		enteredUnlearned = "%s: %d áreas de desuelle, para cuando aprendas Desuelle",
	},

	status = {
		version = "Versión %s, idioma del cliente %s",
		skill = "Tu habilidad de Desuelle: %d",
		noSkill = "Desuelle: no aprendido",
		zones = "Zonas: %d cargadas con %d áreas, %d no encontradas en este cliente",
		spots = "Este mapa: %d de %d áreas visibles",
		libraries = "Bibliotecas: %s",
		statusMissing = "no cargada",
		discoveries = "Criaturas descubiertas guardadas: %d",
		errors = "Errores guardados: %d. /skinf errores los muestra.",
	},

	help = {
		"|cff6ed1ff/skinf|r a secas abre las opciones del addon; /skinforever es lo mismo. Haz clic en el nombre de una zona en el chat para abrir su mapa.",
		H("mostrar | ocultar", "iconos del mapa, sí o no"),
		H("filtro todos | disponibles", "todas las bestias, o solo las que puedes desuellar"),
		H("ruta nivel | cuero | no", "una ruta por las áreas de esta zona"),
		H("cuero ligero | medio | pesado | grueso | basto | auto", "qué cuero sigue esa ruta"),
		H("donde habilidad | instructor", "dónde subir tu habilidad o aprender el siguiente rango"),
		H("donde basto | jabalí | Durotar", "de dónde sale un cuero, dónde vive una bestia o las áreas de una zona"),
		H("minimapa", "iconos del minimapa, sí o no"),
		H("marcador", "un marcador en el área más cercana de tu zona"),
		H("descubrir", "pon en el mapa la bestia que tienes seleccionada"),
		H("estado | errores", "qué se cargó y qué falló"),
		H("actualizar", "vuelve a leerlo todo"),
		H("opciones", "abrir las opciones del addon"),
		H("ayuda", "esta lista. Las palabras en inglés también valen"),
	},

	unknownCommand = "Comando desconocido. Escribe |cff6ed1ff/skinf|r ayuda para ver la lista.",
}
