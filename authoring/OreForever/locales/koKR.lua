-- 이 애드온이 자기 것에 대해 하는 말, 한국어: 그 전문 기술의 단어와 그것에 대해 하는 말.
-- 모든 채집 애드온이 공유하는 엔진의 텍스트는 src\Strings-koKR.lua에 있습니다.
local ADDON, ns = ...

-- 명령어 목록의 한 줄: 단어, 다음 공백, 다음 그 단어가 하는 일, 모두 한 열에.
local function H(words, what)
	return "|cff6ed1ff/oref|r " .. words .. string.rep(" ", math.max(3, 48 - #words)) .. "- " .. what
end
ns.Locales = ns.Locales or {}

local L = {}
ns.Locales.koKR = L

-- 이 언어의 전문 기술 단어.
L.profession = {
	command = "/oref", -- 채팅 줄에서 자기 색으로 표시
	skill = "채광", -- 클라이언트가 아무것도 말하지 않는 곳에서 숙련도 목록이 부르는 이름
	canGather = "채굴 가능",
	onlyWithin = "내가 채굴할 수 있는 것만",
	kindOne = "광맥 1개",
	kinds = "광맥 %d개",
	kindLabel = "광맥", -- 설정에서 경로가 따르는 종류
	routeKind = "특정 광맥",
}

L.title = "Ore Forever"
L.loaded = "%s 준비 완료: 광맥 채집 장소 %d개, 지역 %d개. /oref를 입력하면 설정이 열립니다."
L.firstRun = "처음이신가요? 설정은 /oref로 열 수 있습니다. 지도 왼쪽 가장자리의 광석 버튼도 같은 역할입니다. /oref where 주석 광맥은 광맥이 있는 곳을 알려 줍니다."
-- 지난 버전으로 마지막에 플레이한 사람에게 한 번 말합니다. 버전마다 다시 씁니다.
L.updated = "%s 버전으로 업데이트되었습니다. /oref guide 5 명령어로 지점 번호를 표시하고 다음 지점으로 표식을 자동 이동하세요."
L.zonesUnresolved = "이 지역들은 이 클라이언트에 없어서 해당 채집 장소가 표시되지 않습니다: %s"

L.noSkill = "채광 미습득"
L.spot = "광맥 채집 장소"
L.discovered = "저장했습니다: %s, 지역: %s(지도에 없던 곳)."
L.discoverNothing = "먼저 마우스를 광맥 위에 올려 놓으세요."
L.discoverKnown = "그 광맥은 이미 이 지역 지도에 있습니다."
L.noSpot = "이 지역에는 표시할 광맥 채집 장소가 없습니다."
L.share = "광석, %s: %s"
L.sharePlain = "광석, %s"

-- 채광의 단계, 각 단계를 배우는 주문으로.
L.rank = {
	[2575] = "채광 (초급)",
	[2576] = "채광 (수습)",
	[3564] = "채광 (숙련)",
	[10248] = "전문 채광",
}

L.button = {
	yourSkill = "내 채광 숙련도: %d",
	zoneAreasUnlearned = "%s: 채집 장소 %d개, 채광을 배우면 사용 가능",
}

L.options = {
	onlyWithin = "내가 채굴할 수 있는 것만",
	kind = "광맥",
}

L.find = {
	heading = "광석 %s을(를) 주는 채굴, 가장 많이 주는 지역부터: 주는 비율과 장소 수",
	oneKind = "%s 있는 곳: 장소가 많은 지역부터",
	kinds = '%d개의 광맥(이름에 "%s" 포함): 장소가 많은 지역부터',
	none = '"%s"? 그런 이름은 없습니다. 광맥, 지역, "skill", 아이템 이름 일부.',
	ask = '광맥, 지역, "skill", 아이템 이름 일부.',
	skillHeading = "채광 숙련도를 올리는 곳, 현재 %d: 가장 많이 올려 주는 장소부터",
	noSkill = "아직 채광을 배우지 않았습니다.",
	trainerFirst = "전문 기술 교육관이 %s을(를) 가르칩니다.",
	trainerList = "채광 교육관 목록입니다. 클릭하면 교육관이 있는 지도가 열립니다.",
	trainerListRank = "%s을(를) 가르치는 채광 교육관 목록입니다. 클릭하면 교육관이 있는 지도가 열립니다.",
	trainerNoZone = '"%s"(이)라는 지역에는 채광 교육관이 없습니다.',
	trainerNoRankZone = '"%s"(이)라는 지역에는 %s을(를) 가르치는 채광 교육관이(가) 없습니다. /oref where trainer가 있는 곳을 알려 줍니다.',
}

L.chat = {
	canTrain = "이제 %s을(를) 배울 수 있습니다. 전문 기술 교육관이 가르칩니다: /oref where trainer로 위치를 확인하세요.",
	filterWithin = "채굴할 수 있는 광맥만 표시합니다.",
	filterAll = "모든 광맥을 표시합니다.",
	routeSkill = "숙련도 경로 설정: 이 지역에서 내가 채굴할 수 있는 가장 어려운 광맥. /oref route off로 끕니다.",
	routeKind = "광맥 경로 설정: %s. /oref route off로 끕니다.",
}

L.zone = {
	enteredNone = "%s: 광맥 채집 장소 %d개, 아직 내 범위에 없음",
	enteredUnlearned = "%s: 광맥 채집 장소 %d개, 채광을 배우면 사용 가능",
}

L.status = {
	noSkill = "채광: 미습득",
}

L.help = {
	"|cff6ed1ff/oref|r만 입력하면 애드온 설정이 열립니다; /oreforever도 같습니다. 채팅에서 지역 이름을 클릭하면 해당 지도가 열립니다.",
	H("show | hide", "지도 아이콘 켜기 또는 끄기"),
	H("filter all | within", "모든 광맥 또는 내가 채굴할 수 있는 광맥만"),
	H("route skill | kind | off", "이 지역의 채집 장소를 잇는 경로"),
	H("kind 주석 광맥 | auto", "경로가 따르는 광맥"),
	H("where skill | trainer", "숙련도를 올리거나 다음 단계를 배울 곳"),
	H("where 주석 광맥 | Durotar", "광맥이나 아이템이 있는 곳, 또는 지역의 채집 장소"),
	H("minimap", "미니맵 아이콘 켜기 또는 끄기"),
	H("waypoint | next", "가장 가까운 지점 또는 경로의 다음 지점 표시"),
	H("save", "마우스 아래 광맥을 지도에 표시"),
	H("status | errors", "로드된 것과 잘못된 것"),
	H("options | refresh", "애드온 설정 열기 / 모두 다시 읽기"),
	H("guide [3-12] | skip | stop", "경로 안내 시작, 지점 건너뛰기 또는 안내 종료"),
	H("help", "이 목록. 스페인어 단어도 사용할 수 있습니다"),
}
