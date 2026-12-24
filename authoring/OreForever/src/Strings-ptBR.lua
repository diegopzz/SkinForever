-- Os textos do motor, em português: o que todos os addons de coleta dizem igual. O arquivo próprio
-- do addon para este idioma é lido primeiro: ele traz L.profession, as palavras da profissão dele,
-- e o que se diz delas.
local ADDON, ns = ...

local L = ns.Locales.ptBR
local p = L.profession
local command = p.command

L.zonesUnresolved = "Estas zonas não existem neste cliente, então seus nós não aparecem: %s"
L.noLibrary = "A biblioteca de mapas (HereBeDragons-Pins) não foi carregada. Os ícones ficam desligados até reinstalar o addon."
-- Said on loading while the icons are switched off: the map is empty then, and
-- nothing else on it says why.
L.switchedOff = "Os ícones estão desligados. Clique com o direito no botão do addon no mapa, ou digite |cff6ed1ff" .. command .. "|r show, e eles voltam."

L.levelUnknown = "?"
L.statusMissing = "não carregado"
L.gives = "Dá"
L.noLoot = "sem dados"
L.needSkill = "Faltam %d de habilidade"
L.skillUp = {
	best = "Melhor para subir",
	some = "Sobe um pouco",
	little = "Sobe pouco ou nada",
}

L.spawns = "%d pontos de aparecimento"
L.kindsHeading = "O QUE HÁ LÁ"
L.clickKind = "Clique num nome: onde fica"
L.moreKinds = "e mais %d - clique com o esquerdo para ver todos"
L.spotHint = "Clique esquerdo: ficha    Clique direito: marcador    Shift + clique direito: compartilhar"
L.waypoint = "Marcador"
L.waypointSet = "Marcador colocado: %s (%d, %d)"
L.guideDone = "Rota concluída."
L.guideStopped = "Navegação encerrada."
L.guideIdle = "Nenhuma rota guiada ativa."
L.guideWait = "Navegação pausada. Tente de novo em instantes."
L.guideUsage = "Escolha de 3 a 12 paradas."
L.waypointArrived = "Marcador removido: você chegou."
L.waypointUnavailable = "Este cliente não deixa os addons colocarem marcadores no mapa."

L.discoveredSpot = "Encontrado com o mouse"
L.showAll = "Mostrar todas (%d)"
L.showLess = "Mostrar menos"

-- O que se diz no chat de um lugar compartilhado.
L.place = "%s (%d, %d)"

-- O que o botão do mapa diz de si e da zona.
L.button = L.button or {}
L.button.click = "Clique: as opções do addon."
L.button.rightClick = "Clique direito: liga ou desliga os ícones do mapa."
L.button.off = "Desligado. Clique direito: liga os ícones."
L.button.controlClick = "Ctrl+clique: um marcador no nó mais próximo da sua zona."
L.button.zoneAreas = "%s: %d de %d nós ao seu alcance"

-- A página do addon nas opções do jogo: três partes, e o que faz cada ajuste.
L.options = L.options or {}
L.options.map = "Mapa"
L.options.route = "Rota"
L.options.messages = "Mensagens"
L.options.icons = "Ícones no mapa"
L.options.iconSize = "Tamanho dos ícones"
L.options.opacity = "Opacidade dos ícones"
L.options.minimap = "Ícones no minimapa"
L.options.zoomedOut = "Também em mapas de continente e no mapa-múndi"
L.options.routeOff = "Desligada"
L.options.routeSkill = "Para subir sua habilidade"
L.options.kindAuto = "O melhor disponível"
L.options.announce = "Ao entrar numa zona, dizer os nós dela"
L.options.learn = "Lembrar os nós que o mouse encontra"
L.options.hints = L.options.hints or {}
L.options.hints.icons = "Um ícone para cada nó da zona.\nA cor do anel é a classe que ele exige:\nclaro, habilidade 1-49; verde, 50-124; azul, 125-199;\nlaranja, 200 ou mais.\nCinza está acima da sua habilidade. Desligado, nada é desenhado\nno mapa nem no minimapa."
L.options.hints.onlyWithin = "Esconde os nós que exigem mais habilidade que a sua.\nDesligado, eles também aparecem, em cinza."
L.options.hints.iconSize = "Quanto os ícones ocupam, no mapa e no minimapa."
L.options.hints.opacity = "Quão opacos são os ícones, no mapa e no minimapa."
L.options.hints.minimap = "Os nós da zona em que você está."
L.options.hints.zoomedOut = "No mapa de um continente e no mapa-múndi,\nos mesmos nós como pontinhos coloridos."
L.options.hints.route = "Uma linha no mapa pelos nós de uma zona.\nPara subir sua habilidade, liga os mais difíceis ao seu alcance.\nAté um só tipo, liga os nós desse tipo."
L.options.hints.kind = "O tipo de nó que a rota segue quando é Até um só tipo.\nO melhor disponível é o que exige mais habilidade na zona."
L.options.hints.announce = "Uma linha no chat ao entrar numa zona com nós:\nquantos estão ao seu alcance e o que há lá."
L.options.hints.learn = "O jogo mostra o nome de um nó quando o mouse passa por cima.\nOnde o mapa não tem nenhum ali, um é posto e guardado,\nem todas as sessões seguintes."
L.noOptions = "Este cliente não tem janela de opções para addons. Os comandos são:"
L.routeNone = "Nada nesta zona combina com a rota atual."

L.find = L.find or {}
L.find.line = "%d. %s   %d%%   %s"
L.find.more = "... e mais %d zonas"
L.find.andMore = "e mais %d"
L.find.zoneHeading = 'Zonas com "%s" no nome: seus nós, e quantos estão ao seu alcance'
L.find.placeLine = "%d. %s   %s, %d ao seu alcance"
L.find.patchOne = "1 nó"
L.find.patches = "%d nós"
L.find.showing = "Mostrando %s no mapa."
L.find.locked = "Nenhum nó que o dá está ao seu alcance ainda, por isso todos contam aqui."
L.find.several = '%d itens com "%s" no nome'
L.find.skillLine = "%d. %s   %s"
L.find.skillSome = " (%d no seu nível)"
L.find.beyond = "A partir de %d de habilidade, também: %s em %s"
L.find.trainerNextSkill = "Seu %s é %d. %s está aprendido; %s precisa de %d de habilidade."
L.find.trainerNextLevel = "Seu %s é %d. %s está aprendido; %s precisa de %d de habilidade e nível %d."
L.find.trainerAll = "Seu %s é %d e você já aprendeu tudo: nenhum instrutor tem mais para ensinar."
L.find.trainerHidden = "... e %d da outra facção, não listados."
L.find.trainerLine = "%d. %s"

L.chat = L.chat or {}
L.chat.shown = "ícones ativados."
L.chat.hidden = "ícones ocultos."
L.chat.mapShown = "Ícones do mapa ativados."
L.chat.mapHidden = "Ícones do mapa ocultos. Nada é desenhado no mapa nem no minimapa."
L.chat.minimapOn = "Ícones do minimapa ativados."
L.chat.minimapUnseen = "Os ícones do minimapa estão ativados, mas os ícones estão ocultos, então não há nada no minimapa. " .. command .. " map os traz de volta."
L.chat.minimapOff = "Ícones do minimapa ocultos."
L.chat.refreshed = "Atualizado."
L.chat.inCombat = "Em combate o jogo não deixa um addon abrir suas janelas, entre elas o mapa e as opções. Peça de novo quando o combate acabar."
L.chat.routeOff = "Rota desligada."
L.chat.routeUnseen = "A rota está ativada, mas os ícones estão ocultos, então nada é desenhado. " .. command .. " map os traz de volta."
L.chat.kindChosen = "As rotas até um só tipo vão seguir %s."
L.chat.worldMapUnavailable = "O cliente não disse como seu mapa-múndi é montado, então os nós aparecem só em mapas de zona e de continente."
L.chat.errorsNone = "Nenhum erro guardado."
L.chat.errorsCleared = "Registro de erros apagado."

L.zone = L.zone or {}
L.zone.entered = "%s: %d de %d nós ao seu alcance"

L.status = L.status or {}
L.status.version = "Versão %s, idioma do cliente %s"
L.status.skill = "Sua habilidade de %s: %d"
L.status.zones = "Zonas: %d carregadas com %d nós, %d não encontradas neste cliente"
L.status.spots = "Este mapa: %d de %d nós visíveis"
L.status.switches = "Ícones do mapa: %s   Ícones do minimapa: %s   Pontos nos continentes e no mapa-múndi: %s"
L.status.on = "ligados"
L.status.off = "desligados"
L.status.libraries = "Bibliotecas: %s"
L.status.discoveries = "Nós descobertos guardados: %d"
L.status.errors = "Erros guardados: %d, %d desta versão. " .. command .. " errors os mostra."

L.unknownCommand = "Comando desconhecido. |cff6ed1ff" .. command .. "|r help mostra a lista."
