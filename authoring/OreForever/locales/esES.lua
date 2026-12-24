-- Lo que este addon dice de lo suyo, en español: las palabras de su profesión y lo que se dice
-- de ellas. Los textos del motor, comunes a todos los addons de recolección, están en
-- src\Strings-esES.lua.
local ADDON, ns = ...

-- One line of the list of commands: the words, then room, then what they do, all at one column.
local function H(words, what)
	return "|cff6ed1ff/oref|r " .. words .. string.rep(" ", math.max(3, 48 - #words)) .. "- " .. what
end
ns.Locales = ns.Locales or {}

local L = {}
ns.Locales.esES = L

-- Las palabras de la profesión, en este idioma.
L.profession = {
	command = "/oref", -- se muestra con su color en las líneas del chat
	skill = "Minería", -- como la nombra la lista de habilidades, donde el cliente no dice nada
	canGather = "Puedes minarlo",
	onlyWithin = "Solo lo que puedo minar",
	kindOne = "1 filón",
	kinds = "%d filones",
	kindLabel = "Filón", -- la clase que sigue una ruta, en los ajustes
	routeKind = "Hacia un filón",
}

L.title = "Ore Forever"
L.loaded = "%s listo: %d nodos de mineral en %d zonas. Escribe /oref para ver las opciones."
L.firstRun = "Primera vez: abre el mapa y pulsa el botón de mineral de su borde izquierdo para ver los ajustes; |cff6ed1ff/oref|r a secas también los abre. /oref donde filón de estaño dice dónde sale un filón."
-- Se dice una vez a quien jugó por última vez con una versión anterior. Se reescribe en cada versión.
L.updated = "Actualizado a %s. Prueba /oref guia 5 para ver las paradas numeradas y actualizar el marcador al llegar."
L.zonesUnresolved = "Estas zonas no existen en este cliente, así que no se muestran sus nodos: %s"

L.noSkill = "Minería no aprendida"
L.spot = "Nodo de mineral"
L.discovered = "Guardado: %s encontrado en %s, donde el mapa no tenía ninguno."
L.discoverNothing = "Pon antes el ratón sobre un filón."
L.discoverKnown = "Ese ya está en el mapa por esta zona."
L.noSpot = "No hay ningún nodo de mineral al que apuntar en esta zona."
L.share = "Mineral en %s: %s"
L.sharePlain = "Mineral en %s"

-- Los rangos de Minería por el hechizo con el que se aprende cada uno.
L.rank = {
	[2575] = "Aprendiz de minería",
	[2576] = "Oficial de minería",
	[3564] = "Experto en minería",
	[10248] = "Minería artesanal",
}

L.button = {
	yourSkill = "Tu Minería: %d",
	zoneAreasUnlearned = "%s: %d nodos, para cuando aprendas Minería",
}

L.options = {
	onlyWithin = "Solo lo que puedo minar",
	kind = "Filón",
}

L.find = {
	heading = "Dónde da una extracción %s, primero las zonas que más lo dan: qué parte de las extracciones lo da y en cuántos nodos",
	oneKind = "Dónde sale %s: primero las zonas con más nodos",
	kinds = '%d filones con "%s" en el nombre: primero las zonas con más nodos',
	none = 'Nada se llama "%s". Di un filón, una zona, "habilidad" para saber dónde subir la tuya, o parte del nombre de un objeto.',
	ask = 'Di un filón, una zona, "habilidad" para saber dónde subir la tuya, o parte del nombre de un objeto.',
	skillHeading = "Dónde subir tu Minería, ahora %d: primero los nodos cuyos filones más te enseñan",
	noSkill = "Todavía no has aprendido Minería.",
	trainerFirst = "Un instructor enseña %s.",
	trainerList = "Instructores de Minería, uno por línea. Pulsa en uno para abrir el mapa donde está.",
	trainerListRank = "Instructores de Minería que enseñan %s, uno por línea. Pulsa en uno para abrir el mapa donde está.",
	trainerNoZone = 'Ningún instructor de Minería está en una zona llamada "%s".',
	trainerNoRankZone = 'Ningún instructor de Minería de la zona "%s" enseña %s: /oref where trainer indica quién lo enseña.',
}

L.chat = {
	canTrain = "Ya puedes aprender %s. Lo enseña un instructor: /oref donde instructor dice dónde.",
	filterWithin = "Mostrando solo filones que puedes minar.",
	filterAll = "Mostrando todos los filones.",
	routeSkill = "Ruta para subir activada: los filones más difíciles que puedes minar en esta zona. Para quitarla: /oref ruta no.",
	routeKind = "Ruta por filón activada: %s. Para quitarla: /oref ruta no.",
}

L.zone = {
	enteredNone = "%s: %d nodos de mineral, ninguno aún a tu alcance",
	enteredUnlearned = "%s: %d nodos de mineral, para cuando aprendas Minería",
}

L.status = {
	noSkill = "Minería: no aprendida",
}

L.help = {
	"|cff6ed1ff/oref|r a secas abre los ajustes del addon; /oreforever es lo mismo. Pulsa el nombre de una zona en el chat para abrir su mapa.",
	H("mostrar | ocultar", "iconos del mapa, sí o no"),
	H("filtro todos | disponibles", "todos los filones, o solo los que puedes minar"),
	H("ruta nivel | tipo | no", "una ruta por los nodos de esta zona"),
	H("tipo filón de estaño | auto", "qué filón sigue esa ruta"),
	H("donde habilidad | instructor", "dónde subir tu habilidad o aprender el siguiente rango"),
	H("donde filón de estaño | Durotar", "dónde sale un filón o un objeto, o los nodos de una zona"),
	H("minimapa", "iconos del minimapa, sí o no"),
	H("marcador | siguiente", "marca el punto más cercano o la siguiente parada de la ruta"),
	H("guardar", "pon en el mapa el filón bajo el ratón"),
	H("estado | errores", "qué se cargó y qué falló"),
	H("opciones | actualizar", "abrir los ajustes del addon / vuelve a leerlo todo"),
	H("guia [3-12] | saltar | parar", "inicia una ruta guiada, salta una parada o termina la guía"),
	H("ayuda", "esta lista. Las palabras en inglés también valen"),
}
