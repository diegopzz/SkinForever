-- 이 애드온이 자기 것에 대해 하는 말, 한국어: 그 전문 기술의 단어와 그것에 대해 하는 말.
-- 모든 채집 애드온이 공유하는 엔진의 텍스트는 src\Strings-koKR.lua에 있습니다.
local ADDON, ns = ...

-- 명령어 목록의 한 줄: 단어, 다음 공백, 다음 그 단어가 하는 일, 모두 한 열에.
local function H(words, what)
	return "|cff6ed1ff/herbf|r " .. words .. string.rep(" ", math.max(3, 48 - #words)) .. "- " .. what
end
ns.Locales = ns.Locales or {}

local L = {}
ns.Locales.koKR = L

-- 이 언어의 전문 기술 단어.
L.profession = {
	command = "/herbf", -- 채팅 줄에서 자기 색으로 표시
	skill = "약초 채집", -- 클라이언트가 아무것도 말하지 않는 곳에서 숙련도 목록이 부르는 이름
	canGather = "채집 가능",
	onlyWithin = "내가 채집할 수 있는 것만",
	kindOne = "약초 1개",
	kinds = "약초 %d개",
	kindLabel = "약초", -- 설정에서 경로가 따르는 종류
	routeKind = "특정 약초",
}

L.title = "Herb Forever"
L.loaded = "%s 준비 완료: 약초 채집 장소 %d개, 지역 %d개. /herbf를 입력하면 설정이 열립니다."
L.firstRun = "처음이신가요? 설정은 /herbf로 열 수 있습니다. 지도 왼쪽 가장자리의 약초 버튼도 같은 역할입니다. /herbf where 평온초는 약초가 있는 곳을 알려 줍니다."
-- 지난 버전으로 마지막에 플레이한 사람에게 한 번 말합니다. 버전마다 다시 씁니다.
L.updated = "%s 버전으로 업데이트되었습니다. /herbf guide 5 명령어로 지점 번호를 표시하고 다음 지점으로 표식을 자동 이동하세요."
L.zonesUnresolved = "이 지역들은 이 클라이언트에 없어서 해당 채집 장소가 표시되지 않습니다: %s"

L.noSkill = "약초 채집 미습득"
L.spot = "약초 채집 장소"
L.discovered = "저장했습니다: %s, 지역: %s(지도에 없던 곳)."
L.discoverNothing = "먼저 마우스를 약초 위에 올려 놓으세요."
L.discoverKnown = "그 약초는 이미 이 지역 지도에 있습니다."
L.noSpot = "이 지역에는 표시할 약초 채집 장소가 없습니다."
L.share = "약초, %s: %s"
L.sharePlain = "약초, %s"

-- 약초 채집의 단계, 각 단계를 배우는 주문으로.
L.rank = {
	[2366] = "약초채집 (초급)",
	[2368] = "약초채집 (수습)",
	[3570] = "약초채집 (숙련)",
	[11993] = "약초채집 (전문)",
}

L.button = {
	yourSkill = "내 약초 채집 숙련도: %d",
	zoneAreasUnlearned = "%s: 채집 장소 %d개, 약초 채집을 배우면 사용 가능",
}

L.options = {
	onlyWithin = "내가 채집할 수 있는 것만",
	kind = "약초",
}

L.find = {
	heading = "약초 %s을(를) 주는 채집, 가장 많이 주는 지역부터: 주는 비율과 장소 수",
	oneKind = "%s 있는 곳: 장소가 많은 지역부터",
	kinds = '%d개의 약초(이름에 "%s" 포함): 장소가 많은 지역부터',
	none = '"%s"? 그런 이름은 없습니다. 약초, 지역, "skill", 아이템 이름 일부.',
	ask = '약초, 지역, "skill", 아이템 이름 일부.',
	skillHeading = "약초 채집 숙련도를 올리는 곳, 현재 %d: 가장 많이 올려 주는 장소부터",
	noSkill = "아직 약초 채집을 배우지 않았습니다.",
	trainerFirst = "전문 기술 교육관이 %s을(를) 가르칩니다.",
	trainerList = "약초 채집 교육관 목록입니다. 클릭하면 교육관이 있는 지도가 열립니다.",
	trainerListRank = "%s을(를) 가르치는 약초 채집 교육관 목록입니다. 클릭하면 교육관이 있는 지도가 열립니다.",
	trainerNoZone = '"%s"(이)라는 지역에는 약초 채집 교육관이 없습니다.',
	trainerNoRankZone = '"%s"(이)라는 지역에는 %s을(를) 가르치는 약초 채집 교육관이(가) 없습니다. /herbf where trainer가 있는 곳을 알려 줍니다.',
}

L.chat = {
	canTrain = "이제 %s을(를) 배울 수 있습니다. 전문 기술 교육관이 가르칩니다: /herbf where trainer로 위치를 확인하세요.",
	filterWithin = "채집할 수 있는 약초만 표시합니다.",
	filterAll = "모든 약초를 표시합니다.",
	routeSkill = "숙련도 경로 설정: 이 지역에서 내가 채집할 수 있는 가장 어려운 약초. /herbf route off로 끕니다.",
	routeKind = "약초 경로 설정: %s. /herbf route off로 끕니다.",
}

L.zone = {
	enteredNone = "%s: 약초 채집 장소 %d개, 아직 내 범위에 없음",
	enteredUnlearned = "%s: 약초 채집 장소 %d개, 약초 채집을 배우면 사용 가능",
}

L.status = {
	noSkill = "약초 채집: 미습득",
}

L.help = {
	"|cff6ed1ff/herbf|r만 입력하면 애드온 설정이 열립니다; /herbforever도 같습니다. 채팅에서 지역 이름을 클릭하면 해당 지도가 열립니다.",
	H("show | hide", "지도 아이콘 켜기 또는 끄기"),
	H("filter all | within", "모든 약초 또는 내가 채집할 수 있는 약초만"),
	H("route skill | kind | off", "이 지역의 채집 장소를 잇는 경로"),
	H("kind 평온초 | auto", "경로가 따르는 약초"),
	H("where skill | trainer", "숙련도를 올리거나 다음 단계를 배울 곳"),
	H("where 평온초 | Durotar", "약초나 아이템이 있는 곳, 또는 지역의 채집 장소"),
	H("minimap", "미니맵 아이콘 켜기 또는 끄기"),
	H("waypoint | next", "가장 가까운 지점 또는 경로의 다음 지점 표시"),
	H("save", "마우스 아래 약초를 지도에 표시"),
	H("status | errors", "로드된 것과 잘못된 것"),
	H("options | refresh", "애드온 설정 열기 / 모두 다시 읽기"),
	H("guide [3-12] | skip | stop", "경로 안내 시작, 지점 건너뛰기 또는 안내 종료"),
	H("help", "이 목록. 스페인어 단어도 사용할 수 있습니다"),
}
