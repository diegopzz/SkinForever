-- 모든 채집 애드온이 똑같이 말하는 것, 엔진의 한국어 텍스트. 이 언어용 애드온 고유 파일이 먼저
-- 읽힙니다: L.profession, 그 애드온의 전문 기술 단어, 그것에 대해 하는 말을 담고 있습니다.
local ADDON, ns = ...

local L = ns.Locales.koKR
local p = L.profession
local command = p.command

L.zonesUnresolved = "이 지역들은 이 클라이언트에 없어서 해당 채집 장소가 표시되지 않습니다: %s"
L.noLibrary = "지도 라이브러리(HereBeDragons-Pins)가 로드되지 않았습니다. 애드온을 다시 설치할 때까지 아이콘이 나오지 않습니다."
-- Said on loading while the icons are switched off: the map is empty then, and
-- nothing else on it says why.
L.switchedOff = "아이콘이 꺼져 있습니다. 지도의 애드온 버튼을 오른쪽 클릭하거나 |cff6ed1ff" .. command .. "|r show를 입력하면 다시 켜집니다."

L.levelUnknown = "?"
L.statusMissing = "로드 안 됨"
L.gives = "획득"
L.noLoot = "기록 없음"
L.needSkill = "숙련도 %d 추가 필요"
L.skillUp = {
	best = "숙련도 상승 최고",
	some = "숙련도 상승 보통",
	little = "숙련도 상승 거의 없음",
}

L.spawns = "출현 지점 %d개"
L.kindsHeading = "이곳에 있는 것"
L.clickKind = "이름을 클릭하면 있는 곳을 표시"
L.moreKinds = "외 %d개 - 왼쪽 클릭으로 모두 보기"
L.spotHint = "왼쪽 클릭: 세부 정보    오른쪽 클릭: 표식    Shift + 오른쪽 클릭: 공유"
L.waypoint = "표식"
L.waypointSet = "표식 설정: %s (%d, %d)"
L.guideDone = "경로를 완료했습니다."
L.guideStopped = "경로 안내를 종료했습니다."
L.guideIdle = "안내 중인 경로가 없습니다."
L.guideWait = "경로 안내가 일시 중지되었습니다. 잠시 후 다시 시도하세요."
L.guideUsage = "지점 수를 3~12개로 설정하세요."
L.waypointArrived = "표식 해제됨: 도착했습니다."
L.waypointUnavailable = "이 클라이언트에서는 애드온이 지도에 표식을 설정할 수 없습니다."

L.discoveredSpot = "마우스로 찾은 장소"
L.showAll = "모두 보기 (%d)"
L.showLess = "간략히 보기"

-- 공유한 장소에 대해 채팅에서 하는 말.
L.place = "%s (%d, %d)"

-- 지도 버튼이 자기 자신과 지역에 대해 하는 말.
L.button = L.button or {}
L.button.click = "클릭: 애드온 설정."
L.button.rightClick = "오른쪽 클릭: 지도 아이콘 켜기 또는 끄기."
L.button.off = "꺼짐. 오른쪽 클릭: 아이콘 켜기."
L.button.controlClick = "Ctrl+클릭: 현재 지역에서 가장 가까운 채집 장소에 표식."
L.button.zoneAreas = "%s: 내 범위 %d개 / %d개"

-- 게임 설정 창에 있는 애드온 페이지: 세 부분, 그리고 각 설정이 하는 일.
L.options = L.options or {}
L.options.map = "지도"
L.options.route = "경로"
L.options.messages = "메시지"
L.options.icons = "지도 아이콘"
L.options.iconSize = "아이콘 크기"
L.options.opacity = "아이콘 불투명도"
L.options.minimap = "미니맵 아이콘"
L.options.zoomedOut = "대륙 지도와 세계 지도에도 표시"
L.options.routeOff = "끔"
L.options.routeSkill = "숙련도 올리기"
L.options.kindAuto = "가장 좋은 것 자동 선택"
L.options.announce = "지역에 들어가면 해당 채집 장소 알리기"
L.options.learn = "마우스로 찾은 채집 장소 기억"
L.options.hints = L.options.hints or {}
L.options.hints.icons = "지역의 채집 장소마다 아이콘 하나.\n테두리 색은 필요한 숙련도입니다:\n연한색은 숙련도 1-49, 초록 50-124, 파랑 125-199, 주황 200 이상.\n회색은 내 숙련도보다 높습니다. 끄면 지도와 미니맵에\n아무것도 그리지 않습니다."
L.options.hints.onlyWithin = "내 숙련도보다 높은 숙련도가 필요한 채집 장소를 숨깁니다.\n끄면 회색으로 표시됩니다."
L.options.hints.iconSize = "지도와 미니맵에서 아이콘이 얼마나 큰지."
L.options.hints.opacity = "지도와 미니맵에서 아이콘이 얼마나 불투명한지."
L.options.hints.minimap = "현재 있는 지역의 채집 장소."
L.options.hints.zoomedOut = "대륙 지도와 세계 지도에서는\n같은 채집 장소를 작은 색 점으로 표시합니다."
L.options.hints.route = "지역의 채집 장소를 잇는 지도 위의 선.\n숙련도 올리기는 내 범위에서 가장 어려운 것을 잇습니다.\n특정 종류는 한 종류의 채집 장소를 잇습니다."
L.options.hints.kind = "경로가 특정 종류일 때 따르는 채집 장소의 종류.\n가장 좋은 것 자동 선택은\n그 지역에서 가장 높은 숙련도가 필요한 종류입니다."
L.options.hints.announce = "채집 장소가 있는 지역에 들어가면 채팅에 한 줄 표시:\n내 범위의 장소 수와 그 지역에 있는 것."
L.options.hints.learn = "마우스를 채집 장소 위에 올리면 게임이 이름을 보여 줍니다.\n지도에 그곳이 없을 때 하나를 추가하여 저장합니다,\n이후 모든 세션에서."
L.noOptions = "이 클라이언트에는 애드온용 설정 창이 없습니다. 명령어는 다음과 같습니다:"
L.routeNone = "이 지역에는 현재 경로에 맞는 것이 없습니다."

L.find = L.find or {}
L.find.line = "%d. %s   %d%%   %s"
L.find.more = "... 외 %d개 지역"
L.find.andMore = "외 %d개"
L.find.zoneHeading = '이름에 "%s"가 든 지역: 해당 채집 장소와 내 범위의 수'
L.find.placeLine = "%d. %s   %s, 내 범위 %d개"
L.find.patchOne = "채집 장소 1개"
L.find.patches = "채집 장소 %d개"
L.find.showing = "지도에 표시: %s."
L.find.locked = "주는 채집 장소가 아직 내 범위에 없으므로 모두 셉니다."
L.find.several = '%d개의 아이템(이름에 "%s" 포함)'
L.find.skillLine = "%d. %s   %s"
L.find.skillSome = " (내 수준에 %d개)"
L.find.beyond = "숙련도 %d부터 추가: %s, 지역 %s"
L.find.trainerNextSkill = "%s 숙련도는 %d입니다. %s을(를) 배웠고, %s에는 숙련도 %d(이)가 필요합니다."
L.find.trainerNextLevel = "%s 숙련도는 %d입니다. %s을(를) 배웠고, %s에는 숙련도 %d(이)가 필요하고 레벨 %d에 도달해야 합니다."
L.find.trainerAll = "%s 숙련도는 %d이며 모든 단계를 배웠습니다: 더 가르칠 교육관이 없습니다."
L.find.trainerHidden = "... 외 상대 진영 교육관 %d명은 표시하지 않습니다."
L.find.trainerLine = "%d. %s"

L.chat = L.chat or {}
L.chat.shown = "아이콘을 켰습니다."
L.chat.hidden = "아이콘을 껐습니다."
L.chat.mapShown = "지도 아이콘을 켰습니다."
L.chat.mapHidden = "지도 아이콘을 껐습니다. 지도와 미니맵에 아무것도 그리지 않습니다."
L.chat.minimapOn = "미니맵 아이콘을 켰습니다."
L.chat.minimapUnseen = "미니맵 아이콘은 켜져 있지만 아이콘이 꺼져 있어 미니맵에 아무것도 표시되지 않습니다. " .. command .. " map으로 다시 켤 수 있습니다."
L.chat.minimapOff = "미니맵 아이콘을 껐습니다."
L.chat.refreshed = "새로 고쳤습니다."
L.chat.inCombat = "전투 중에는 게임이 애드온의 창(지도와 설정 포함)을 열지 못하게 합니다. 전투가 끝나면 다시 시도하세요."
L.chat.routeOff = "경로를 껐습니다."
L.chat.routeUnseen = "경로는 켜져 있지만 아이콘이 꺼져 있어 아무것도 그리지 않습니다. " .. command .. " map으로 다시 켤 수 있습니다."
L.chat.kindChosen = "특정 종류 경로는 %s을(를) 따릅니다."
L.chat.worldMapUnavailable = "클라이언트가 세계 지도의 구성을 알려 주지 않아 지역과 대륙 지도에만 채집 장소가 표시됩니다."
L.chat.errorsNone = "기록된 오류가 없습니다."
L.chat.errorsCleared = "오류 기록을 지웠습니다."

L.zone = L.zone or {}
L.zone.entered = "%s: 내 범위 %d개 / %d개"

L.status = L.status or {}
L.status.version = "버전 %s, 클라이언트 언어 %s"
L.status.skill = "내 %s 숙련도: %d"
L.status.zones = "지역: %d개 로드, 채집 장소 %d개, 이 클라이언트에서 %d개를 찾지 못함"
L.status.spots = "이 지도: 채집 장소 %d개 / %d개 표시"
L.status.switches = "지도 아이콘: %s   미니맵 아이콘: %s   대륙·세계 지도의 점: %s"
L.status.on = "켜짐"
L.status.off = "꺼짐"
L.status.libraries = "라이브러리: %s"
L.status.discoveries = "저장된 발견: %d개"
L.status.errors = "기록된 오류: %d개, 이 버전에서 %d개. " .. command .. " errors로 확인합니다."

L.unknownCommand = "알 수 없는 명령어입니다. |cff6ed1ff" .. command .. "|r help로 목록을 확인하세요."
