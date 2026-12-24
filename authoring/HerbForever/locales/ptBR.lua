-- O que este addon diz do que é seu, em português: as palavras da profissão dele e o que se diz
-- delas. Os textos do motor, comuns a todos os addons de coleta, estão em src\Strings-ptBR.lua.
local ADDON, ns = ...

-- Uma linha da lista de comandos: as palavras, depois espaço, depois o que fazem, tudo numa coluna.
local function H(words, what)
	return "|cff6ed1ff/herbf|r " .. words .. string.rep(" ", math.max(3, 48 - #words)) .. "- " .. what
end
ns.Locales = ns.Locales or {}

local L = {}
ns.Locales.ptBR = L

-- As palavras da profissão, neste idioma.
L.profession = {
	command = "/herbf", -- mostrado com sua cor nas linhas do chat
	skill = "Herborismo", -- como a lista de habilidades o chama, onde o cliente não diz nada
	canGather = "Você pode colher",
	onlyWithin = "Só o que posso colher",
	kindOne = "1 erva",
	kinds = "%d ervas",
	kindLabel = "Erva", -- o tipo que uma rota segue, nas opções
	routeKind = "Até uma erva",
}

L.title = "Herb Forever"
L.loaded = "%s pronto: %d nós de ervas em %d zonas. Digite /herbf para ver as opções."
L.firstRun = "Primeira vez: abra o mapa e clique no botão de ervas na borda esquerda dele para ver as opções; só |cff6ed1ff/herbf|r também as abre. /herbf where Flor da paz diz onde fica uma erva."
-- Dito uma vez a quem jogou por último com uma versão anterior. Reescrito a cada versão.
L.updated = "Atualizado para %s. Use /herbf guide 5 para numerar as paradas e atualizar o marcador automaticamente."
L.zonesUnresolved = "Estas zonas não existem neste cliente, então seus nós não aparecem: %s"

L.noSkill = "Herborismo não aprendido"
L.spot = "Nó de ervas"
L.discovered = "Guardado: %s encontrado em %s, onde o mapa não tinha nenhum."
L.discoverNothing = "Antes, passe o mouse sobre uma erva."
L.discoverKnown = "Essa já está no mapa desta região."
L.noSpot = "Não há nesta zona nenhum nó de ervas para marcar."
L.share = "Ervas em %s: %s"
L.sharePlain = "Ervas em %s"

-- Os níveis do Herborismo pelo feitiço com que cada um é aprendido.
L.rank = {
	[2366] = "Herborismo de Aprendiz",
	[2368] = "Herborismo Profissional",
	[3570] = "Herborismo de Perito",
	[11993] = "Herborismo de Artífice",
}

L.button = {
	yourSkill = "Seu Herborismo: %d",
	zoneAreasUnlearned = "%s: %d nós, para quando você aprender Herborismo",
}

L.options = {
	onlyWithin = "Só o que posso colher",
	kind = "Erva",
}

L.find = {
	heading = "Onde uma coleta dá %s, primeiro as zonas que mais o dão: que parte das coletas o dá, e em quantos nós",
	oneKind = "Onde fica %s: primeiro as zonas com mais nós",
	kinds = '%d ervas com "%s" no nome: primeiro as zonas com mais nós',
	none = 'Nada se chama "%s". Diga uma erva, uma zona, "skill" para saber onde subir sua habilidade, ou parte do nome de um item.',
	ask = 'Diga uma erva, uma zona, "skill" para saber onde subir sua habilidade, ou parte do nome de um item.',
	skillHeading = "Onde subir seu Herborismo, agora %d: primeiro os nós cujas ervas mais lhe ensinam",
	noSkill = "Você ainda não aprendeu Herborismo.",
	trainerFirst = "Um instrutor ensina %s.",
	trainerList = "Instrutores de Herborismo, um por linha. Clique em um para abrir o mapa onde ele está.",
	trainerListRank = "Instrutores de Herborismo que ensinam %s, um por linha. Clique em um para abrir o mapa onde ele está.",
	trainerNoZone = 'Nenhum instrutor de Herborismo está numa zona chamada "%s".',
	trainerNoRankZone = 'Nenhum instrutor de Herborismo da zona "%s" ensina %s: /herbf where trainer mostra quem ensina.',
}

L.chat = {
	canTrain = "Você já pode aprender %s. Um instrutor ensina: /herbf where trainer diz onde.",
	filterWithin = "Mostrando só as ervas que você pode colher.",
	filterAll = "Mostrando todas as ervas.",
	routeSkill = "Rota de habilidade ligada: as ervas mais difíceis que você colhe nesta zona. /herbf route off a desliga.",
	routeKind = "Rota de erva ligada: %s. /herbf route off a desliga.",
}

L.zone = {
	enteredNone = "%s: %d nós de ervas, nenhum ainda ao seu alcance",
	enteredUnlearned = "%s: %d nós de ervas, para quando você aprender Herborismo",
}

L.status = {
	noSkill = "Herborismo: não aprendido",
}

L.help = {
	"|cff6ed1ff/herbf|r sozinho abre as opções do addon; /herbforever é o mesmo. Clique no nome de uma zona no chat para abrir o mapa dela.",
	H("show | hide", "ícones do mapa, liga ou desliga"),
	H("filter all | within", "todas as ervas, ou só as que você pode colher"),
	H("route skill | kind | off", "uma rota pelos nós desta zona"),
	H("kind Flor da paz | auto", "que erva a rota segue"),
	H("where skill | trainer", "onde subir sua habilidade ou aprender o próximo nível"),
	H("where Flor da paz | Durotar", "onde fica uma erva ou um item, ou os nós de uma zona"),
	H("minimap", "ícones do minimapa, liga ou desliga"),
	H("waypoint | next", "marcar o local mais próximo ou a próxima parada da rota"),
	H("save", "ponha no mapa a erva sob o mouse"),
	H("status | errors", "o que carregou e o que deu errado"),
	H("options | refresh", "abrir as opções do addon / leia tudo de novo"),
	H("guide [3-12] | skip | stop", "iniciar a rota guiada, pular uma parada ou encerrar"),
	H("help", "esta lista. As palavras em espanhol também funcionam"),
}
