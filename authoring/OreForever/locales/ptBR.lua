-- O que este addon diz do que é seu, em português: as palavras da profissão dele e o que se diz
-- delas. Os textos do motor, comuns a todos os addons de coleta, estão em src\Strings-ptBR.lua.
local ADDON, ns = ...

-- Uma linha da lista de comandos: as palavras, depois espaço, depois o que fazem, tudo numa coluna.
local function H(words, what)
	return "|cff6ed1ff/oref|r " .. words .. string.rep(" ", math.max(3, 48 - #words)) .. "- " .. what
end
ns.Locales = ns.Locales or {}

local L = {}
ns.Locales.ptBR = L

-- As palavras da profissão, neste idioma.
L.profession = {
	command = "/oref", -- mostrado com sua cor nas linhas do chat
	skill = "Mineração", -- como a lista de habilidades o chama, onde o cliente não diz nada
	canGather = "Você pode minerar",
	onlyWithin = "Só o que posso minerar",
	kindOne = "1 filão",
	kinds = "%d filões",
	kindLabel = "Filão", -- o tipo que uma rota segue, nas opções
	routeKind = "Até um filão",
}

L.title = "Ore Forever"
L.loaded = "%s pronto: %d nós de minério em %d zonas. Digite /oref para ver as opções."
L.firstRun = "Primeira vez: abra o mapa e clique no botão de minério na borda esquerda dele para ver as opções; só |cff6ed1ff/oref|r também as abre. /oref where Filão de estanho diz onde fica um filão."
-- Dito uma vez a quem jogou por último com uma versão anterior. Reescrito a cada versão.
L.updated = "Atualizado para %s. Use /oref guide 5 para numerar as paradas e atualizar o marcador automaticamente."
L.zonesUnresolved = "Estas zonas não existem neste cliente, então seus nós não aparecem: %s"

L.noSkill = "Mineração não aprendida"
L.spot = "Nó de minério"
L.discovered = "Guardado: %s encontrado em %s, onde o mapa não tinha nenhum."
L.discoverNothing = "Antes, passe o mouse sobre um filão."
L.discoverKnown = "Esse já está no mapa desta região."
L.noSpot = "Não há nesta zona nenhum nó de minério para marcar."
L.share = "Minério em %s: %s"
L.sharePlain = "Minério em %s"

-- Os níveis da Mineração pelo feitiço com que cada um é aprendido.
L.rank = {
	[2575] = "Mineração de Aprendiz",
	[2576] = "Mineração Profissional",
	[3564] = "Mineração de Perito",
	[10248] = "Mineração Artífice",
}

L.button = {
	yourSkill = "Sua Mineração: %d",
	zoneAreasUnlearned = "%s: %d nós, para quando você aprender Mineração",
}

L.options = {
	onlyWithin = "Só o que posso minerar",
	kind = "Filão",
}

L.find = {
	heading = "Onde uma extração dá %s, primeiro as zonas que mais o dão: que parte das extrações o dá, e em quantos nós",
	oneKind = "Onde fica %s: primeiro as zonas com mais nós",
	kinds = '%d filões com "%s" no nome: primeiro as zonas com mais nós',
	none = 'Nada se chama "%s". Diga um filão, uma zona, "skill" para saber onde subir sua habilidade, ou parte do nome de um item.',
	ask = 'Diga um filão, uma zona, "skill" para saber onde subir sua habilidade, ou parte do nome de um item.',
	skillHeading = "Onde subir sua Mineração, agora %d: primeiro os nós cujos filões mais lhe ensinam",
	noSkill = "Você ainda não aprendeu Mineração.",
	trainerFirst = "Um instrutor ensina %s.",
	trainerList = "Instrutores de Mineração, um por linha. Clique em um para abrir o mapa onde ele está.",
	trainerListRank = "Instrutores de Mineração que ensinam %s, um por linha. Clique em um para abrir o mapa onde ele está.",
	trainerNoZone = 'Nenhum instrutor de Mineração está numa zona chamada "%s".',
	trainerNoRankZone = 'Nenhum instrutor de Mineração da zona "%s" ensina %s: /oref where trainer mostra quem ensina.',
}

L.chat = {
	canTrain = "Você já pode aprender %s. Um instrutor ensina: /oref where trainer diz onde.",
	filterWithin = "Mostrando só os filões que você pode minerar.",
	filterAll = "Mostrando todos os filões.",
	routeSkill = "Rota de habilidade ligada: os filões mais difíceis que você minera nesta zona. /oref route off a desliga.",
	routeKind = "Rota de filão ligada: %s. /oref route off a desliga.",
}

L.zone = {
	enteredNone = "%s: %d nós de minério, nenhum ainda ao seu alcance",
	enteredUnlearned = "%s: %d nós de minério, para quando você aprender Mineração",
}

L.status = {
	noSkill = "Mineração: não aprendida",
}

L.help = {
	"|cff6ed1ff/oref|r sozinho abre as opções do addon; /oreforever é o mesmo. Clique no nome de uma zona no chat para abrir o mapa dela.",
	H("show | hide", "ícones do mapa, liga ou desliga"),
	H("filter all | within", "todos os filões, ou só os que você pode minerar"),
	H("route skill | kind | off", "uma rota pelos nós desta zona"),
	H("kind Filão de estanho | auto", "que filão a rota segue"),
	H("where skill | trainer", "onde subir sua habilidade ou aprender o próximo nível"),
	H("where Filão de estanho | Durotar", "onde fica um filão ou um item, ou os nós de uma zona"),
	H("minimap", "ícones do minimapa, liga ou desliga"),
	H("waypoint | next", "marcar o local mais próximo ou a próxima parada da rota"),
	H("save", "ponha no mapa o filão sob o mouse"),
	H("status | errors", "o que carregou e o que deu errado"),
	H("options | refresh", "abrir as opções do addon / leia tudo de novo"),
	H("guide [3-12] | skip | stop", "iniciar a rota guiada, pular uma parada ou encerrar"),
	H("help", "esta lista. As palavras em espanhol também funcionam"),
}
