-- Lo que este addon dice de lo suyo, en español: las palabras de su profesión y lo que se dice
-- de ellas. Los textos del motor, comunes a todos los addons de recolección, están en
-- src\Strings-esES.lua.
local ADDON, ns = ...

-- One line of the list of commands: the words, then room, then what they do, all at one column.
local function H(words, what)
	return "|cff6ed1ff/herbf|r " .. words .. string.rep(" ", math.max(3, 48 - #words)) .. "- " .. what
end
ns.Locales = ns.Locales or {}

local L = {}
ns.Locales.esES = L

-- Las palabras de la profesión, en este idioma.
L.profession = {
	command = "/herbf", -- se muestra con su color en las líneas del chat
	skill = "Herboristería", -- como la nombra la lista de habilidades, donde el cliente no dice nada
	canGather = "Puedes recolectarla",
	onlyWithin = "Solo lo que puedo recolectar",
	kindOne = "1 hierba",
	kinds = "%d hierbas",
	kindLabel = "Hierba", -- la clase que sigue una ruta, en los ajustes
	routeKind = "Hacia una hierba",
}

L.title = "Herb Forever"
L.loaded = "%s listo: %d nodos de hierbas en %d zonas. Escribe /herbf para ver las opciones."
L.firstRun = "Primera vez: abre el mapa y pulsa el botón de hierbas de su borde izquierdo para ver los ajustes; |cff6ed1ff/herbf|r a secas también los abre. /herbf donde flor de paz dice dónde sale una hierba."
-- Se dice una vez a quien jugó por última vez con una versión anterior. Se reescribe en cada versión.
L.updated = "Actualizado a %s. Prueba /herbf guia 5 para ver las paradas numeradas y actualizar el marcador al llegar."
L.zonesUnresolved = "Estas zonas no existen en este cliente, así que no se muestran sus nodos: %s"

L.noSkill = "Herboristería no aprendida"
L.spot = "Nodo de hierbas"
L.discovered = "Guardado: %s encontrado en %s, donde el mapa no tenía ninguno."
L.discoverNothing = "Pon antes el ratón sobre una hierba."
L.discoverKnown = "Esa ya está en el mapa por esta zona."
L.noSpot = "No hay ningún nodo de hierbas al que apuntar en esta zona."
L.share = "Hierbas en %s: %s"
L.sharePlain = "Hierbas en %s"

-- Los rangos de Herboristería por el hechizo con el que se aprende cada uno.
L.rank = {
	[2366] = "Aprendiz de herboristería",
	[2368] = "Oficial de herboristería",
	[3570] = "Experto en herboristería",
	[11993] = "Herboristería artesanal",
}

L.button = {
	yourSkill = "Tu Herboristería: %d",
	zoneAreasUnlearned = "%s: %d nodos, para cuando aprendas Herboristería",
}

L.options = {
	onlyWithin = "Solo lo que puedo recolectar",
	kind = "Hierba",
}

L.find = {
	heading = "Dónde da una recolección %s, primero las zonas que más lo dan: qué parte de las recolecciones lo da y en cuántos nodos",
	oneKind = "Dónde sale %s: primero las zonas con más nodos",
	kinds = '%d hierbas con "%s" en el nombre: primero las zonas con más nodos',
	none = 'Nada se llama "%s". Di una hierba, una zona, "habilidad" para saber dónde subir la tuya, o parte del nombre de un objeto.',
	ask = 'Di una hierba, una zona, "habilidad" para saber dónde subir la tuya, o parte del nombre de un objeto.',
	skillHeading = "Dónde subir tu Herboristería, ahora %d: primero los nodos cuyas hierbas más te enseñan",
	noSkill = "Todavía no has aprendido Herboristería.",
	trainerFirst = "Un instructor enseña %s.",
	trainerList = "Instructores de Herboristería, uno por línea. Pulsa en uno para abrir el mapa donde está.",
	trainerListRank = "Instructores de Herboristería que enseñan %s, uno por línea. Pulsa en uno para abrir el mapa donde está.",
	trainerNoZone = 'Ningún instructor de Herboristería está en una zona llamada "%s".',
	trainerNoRankZone = 'Ningún instructor de Herboristería de la zona "%s" enseña %s: /herbf where trainer indica quién lo enseña.',
}

L.chat = {
	canTrain = "Ya puedes aprender %s. Lo enseña un instructor: /herbf donde instructor dice dónde.",
	filterWithin = "Mostrando solo hierbas que puedes recolectar.",
	filterAll = "Mostrando todas las hierbas.",
	routeSkill = "Ruta para subir activada: las hierbas más difíciles que puedes recolectar en esta zona. Para quitarla: /herbf ruta no.",
	routeKind = "Ruta por hierba activada: %s. Para quitarla: /herbf ruta no.",
}

L.zone = {
	enteredNone = "%s: %d nodos de hierbas, ninguno aún a tu alcance",
	enteredUnlearned = "%s: %d nodos de hierbas, para cuando aprendas Herboristería",
}

L.status = {
	noSkill = "Herboristería: no aprendida",
}

L.help = {
	"|cff6ed1ff/herbf|r a secas abre los ajustes del addon; /herbforever es lo mismo. Pulsa el nombre de una zona en el chat para abrir su mapa.",
	H("mostrar | ocultar", "iconos del mapa, sí o no"),
	H("filtro todos | disponibles", "todas las hierbas, o solo las que puedes recolectar"),
	H("ruta nivel | tipo | no", "una ruta por los nodos de esta zona"),
	H("tipo flor de paz | auto", "qué hierba sigue esa ruta"),
	H("donde habilidad | instructor", "dónde subir tu habilidad o aprender el siguiente rango"),
	H("donde flor de paz | Durotar", "dónde sale una hierba o un objeto, o los nodos de una zona"),
	H("minimapa", "iconos del minimapa, sí o no"),
	H("marcador | siguiente", "marca el punto más cercano o la siguiente parada de la ruta"),
	H("guardar", "pon en el mapa la hierba bajo el ratón"),
	H("estado | errores", "qué se cargó y qué falló"),
	H("opciones | actualizar", "abrir los ajustes del addon / vuelve a leerlo todo"),
	H("guia [3-12] | saltar | parar", "inicia una ruta guiada, salta una parada o termina la guía"),
	H("ayuda", "esta lista. Las palabras en inglés también valen"),
}
