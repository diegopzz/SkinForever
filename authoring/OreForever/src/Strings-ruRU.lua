-- Тексты двигателя на русском: то, что все аддоны сбора говорят одинаково. Собственный файл
-- аддона для этого языка читается первым: он приносит L.profession, слова его профессии, и то,
-- что о них говорится.
local ADDON, ns = ...

local L = ns.Locales.ruRU
local p = L.profession
local command = p.command

L.zonesUnresolved = "Этих зон нет в этом клиенте, их места не показываются: %s"
L.noLibrary = "Библиотека карт (HereBeDragons-Pins) не загрузилась. Значки не появятся, пока вы не переустановите аддон."
-- Said on loading while the icons are switched off: the map is empty then, and
-- nothing else on it says why.
L.switchedOff = "Значки выключены. Щелкните правой кнопкой по кнопке аддона на карте или введите |cff6ed1ff" .. command .. "|r show, и они вернутся."

L.levelUnknown = "?"
L.statusMissing = "не загружено"
L.gives = "Дает"
L.noLoot = "нет данных"
L.needSkill = "Не хватает навыка: %d"
L.skillUp = {
	best = "Лучший рост",
	some = "Средний рост",
	little = "Почти без роста",
}

L.spawns = "Точек появления: %d"
L.kindsHeading = "ЧТО ЗДЕСЬ ЕСТЬ"
L.clickKind = "Щелкните по названию: где это находится"
L.moreKinds = "и еще %d - щелкните слева, чтобы увидеть все"
L.spotHint = "ЛКМ: подробности    ПКМ: метка    Shift + ПКМ: поделиться"
L.waypoint = "Метка"
L.waypointSet = "Метка поставлена: %s (%d, %d)"
L.guideDone = "Маршрут пройден."
L.guideStopped = "Навигация остановлена."
L.guideIdle = "Нет активного маршрута с навигацией."
L.guideWait = "Навигация приостановлена. Повторите попытку чуть позже."
L.guideUsage = "Выберите от 3 до 12 точек."
L.waypointArrived = "Метка снята: вы на месте."
L.waypointUnavailable = "Этот клиент не позволяет аддонам ставить метки на карте."

L.discoveredSpot = "Найдено мышью"
L.showAll = "Показать все (%d)"
L.showLess = "Свернуть"

-- Что говорится в чате о месте, которым поделились.
L.place = "%s (%d, %d)"

-- Что кнопка карты говорит о себе и о зоне.
L.button = L.button or {}
L.button.click = "Щелчок: настройки аддона."
L.button.rightClick = "ПКМ: включить или выключить значки карты."
L.button.off = "Выключены. ПКМ: включить значки."
L.button.controlClick = "Ctrl+щелчок: метка на ближайшее место вашей зоны."
L.button.zoneAreas = "%s: в пределах ваших навыков %d из %d мест"

-- Страница аддона в настройках игры: три части и то, что делает каждая настройка.
L.options = L.options or {}
L.options.map = "Карта"
L.options.route = "Маршрут"
L.options.messages = "Сообщения"
L.options.icons = "Значки на карте"
L.options.iconSize = "Размер значков"
L.options.opacity = "Непрозрачность значков"
L.options.minimap = "Значки на мини-карте"
L.options.zoomedOut = "Также на картах континентов и мира"
L.options.routeOff = "Выключен"
L.options.routeSkill = "Для роста вашего навыка"
L.options.kindAuto = "Лучшая из доступных"
L.options.announce = "При входе в зону называть ее места"
L.options.learn = "Запоминать места, которые находит мышь"
L.options.hints = L.options.hints or {}
L.options.hints.icons = "По значку на каждое место зоны.\nЦвет кольца - требуемый навык:\nбледный - 1-49, зеленый - 50-124, синий - 125-199,\nоранжевый - 200 и выше.\nСерый - выше вашего навыка.\nВыключено: на карте и мини-карте не рисуется ничего."
L.options.hints.onlyWithin = "Скрывает места, требующие больше навыка, чем у вас.\nВыключено: они тоже показываются, серым."
L.options.hints.iconSize = "Насколько велики значки на карте и мини-карте."
L.options.hints.opacity = "Насколько непрозрачны значки на карте и мини-карте."
L.options.hints.minimap = "Места зоны, где вы находитесь."
L.options.hints.zoomedOut = "На карте континента и на карте мира -\nте же места маленькими цветными точками."
L.options.hints.route = "Линия на карте через места одной зоны.\nДля роста навыка соединяет самые сложные места,\nкоторые вам по силам.\nЗа одним видом соединяет места этого вида."
L.options.hints.kind = "Вид места, за которым идет маршрут в режиме «За одним видом».\nЛучшая из доступных - та, что требует больше всего навыка в зоне."
L.options.hints.announce = "Строка в чате при входе в зону с местами:\nсколько из них в ваших пределах и что там есть."
L.options.hints.learn = "Игра показывает название места, когда мышь проходит над ним.\nГде на карте его нет, оно добавляется и сохраняется\nна все следующие сеансы."
L.noOptions = "У этого клиента нет окна настроек для аддонов. Команды таковы:"
L.routeNone = "В этой зоне нет ничего, подходящего к текущему маршруту."

L.find = L.find or {}
L.find.line = "%d. %s   %d%%   %s"
L.find.more = "... и еще зон: %d"
L.find.andMore = "и еще %d"
L.find.zoneHeading = "Зоны с «%s» в названии: их места и сколько из них в ваших пределах"
L.find.placeLine = "%d. %s   %s, %d в ваших пределах"
L.find.patchOne = "1 место"
L.find.patches = "Мест: %d"
L.find.showing = "На карте: %s."
L.find.locked = "Ни одно место, дающее это, пока не в ваших пределах, поэтому посчитаны все."
L.find.several = "Подходящих предметов: %d. Запрос: «%s»"
L.find.skillLine = "%d. %s   %s"
L.find.skillSome = " (%d на вашем уровне)"
L.find.beyond = "После навыка %d также: %s, зона %s"
L.find.trainerNextSkill = "%s: ваш навык %d. %s изучено; %s требует %d навыка."
L.find.trainerNextLevel = "%s: ваш навык %d. %s изучено; %s требует %d навыка и уровень %d."
L.find.trainerAll = "%s: ваш навык %d, изучены все ранги: учителям больше нечему учить."
L.find.trainerHidden = "... и еще, другой фракции: %d. Они не показаны."
L.find.trainerLine = "%d. %s"

L.chat = L.chat or {}
L.chat.shown = "значки включены."
L.chat.hidden = "значки выключены."
L.chat.mapShown = "Значки карты включены."
L.chat.mapHidden = "Значки карты выключены. На карте и на мини-карте ничего не рисуется."
L.chat.minimapOn = "Значки мини-карты включены."
L.chat.minimapUnseen = "Значки мини-карты включены, но значки выключены, поэтому на мини-карте ничего нет. " .. command .. " map вернёт их."
L.chat.minimapOff = "Значки мини-карты выключены."
L.chat.refreshed = "Обновлено."
L.chat.inCombat = "В бою игра не дает аддону открывать окна, включая карту и настройки. Спросите после боя."
L.chat.routeOff = "Маршрут выключен."
L.chat.routeUnseen = "Маршрут включён, но значки выключены, поэтому ничего не рисуется. " .. command .. " map вернёт их."
L.chat.kindChosen = "Маршруты за одним видом пойдут за %s."
L.chat.worldMapUnavailable = "Клиент не сказал, как устроена его карта мира, поэтому места показаны только на картах зон и континентов."
L.chat.errorsNone = "Ошибок не записано."
L.chat.errorsCleared = "Журнал ошибок очищен."

L.zone = L.zone or {}
L.zone.entered = "%s: в пределах ваших навыков %d из %d мест"

L.status = L.status or {}
L.status.version = "Версия %s, язык клиента %s"
L.status.skill = "%s: ваш навык %d"
L.status.zones = "Зон: %d, мест в них: %d, не найдено на этом клиенте: %d"
L.status.spots = "На этой карте показано %d из %d мест"
L.status.switches = "Значки на карте: %s   Значки на мини-карте: %s   Точки на картах континентов и мира: %s"
L.status.on = "включены"
L.status.off = "выключены"
L.status.libraries = "Библиотеки: %s"
L.status.discoveries = "Сохраненных находок: %d"
L.status.errors = "Записано ошибок: %d, из них %d в этой версии. " .. command .. " errors их покажет."

L.unknownCommand = "Неизвестная команда. |cff6ed1ff" .. command .. "|r help покажет список."
