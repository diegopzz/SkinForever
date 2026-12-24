-- 這個插件用繁體中文說它自己的東西：它的專業的用詞，以及對它們的說法。
-- 所有採集插件共用的引擎文字在 src\Strings-zhTW.lua 中。
local ADDON, ns = ...

-- 指令列表的一行：單字，然後是空格，然後是作用，全部排成一列。
local function H(words, what)
	return "|cff6ed1ff/oref|r " .. words .. string.rep(" ", math.max(3, 48 - #words)) .. "- " .. what
end
ns.Locales = ns.Locales or {}

local L = {}
ns.Locales.zhTW = L

-- 這個語言中專業的用詞。
L.profession = {
	command = "/oref", -- 在聊天行中以自己的顏色顯示
	skill = "採礦", -- 技能列表對它的稱呼，用於用戶端沒有說明的地方
	canGather = "你可以開採",
	onlyWithin = "只顯示我能挖的",
	kindOne = "1 種礦脈",
	kinds = "%d 種礦脈",
	kindLabel = "礦脈", -- 設定中路線所追隨的種類
	routeKind = "只採一種礦脈",
}

L.title = "Ore Forever"
L.loaded = "%s 已就緒：共有 %d 個礦脈採集點，分布於 %d 個區域。輸入 /oref 查看選項。"
L.firstRun = "第一次使用：開啟地圖，點擊位於其左側邊緣的礦石按鈕即可開啟設定；單獨輸入 |cff6ed1ff/oref|r 也可以。/oref where 錫礦 可告訴你礦脈在哪裡。"
-- 對上次使用舊版本的玩家說一次。每個版本都會重寫。
L.updated = "已更新至 %s。使用 /oref guide 5 查看各站編號，抵達後會自動標記下一站。"
L.zonesUnresolved = "這些區域在此用戶端上不存在，因此其採集點不會顯示：%s"

L.noSkill = "尚未學習採礦"
L.spot = "礦脈採集點"
L.discovered = "已儲存：%s，位於 %s，該處地圖上原本沒有。"
L.discoverNothing = "請先將滑鼠游標停在一條礦脈上。"
L.discoverKnown = "那條礦脈已記錄在這一帶的地圖上了。"
L.noSpot = "這個區域內沒有可設置導航點的礦脈採集點。"
L.share = "礦脈位於 %s：%s"
L.sharePlain = "礦脈位於 %s"

-- 採礦的各個階級，以學習每個階級的法術區分。
L.rank = {
	[2575] = "初級採礦",
	[2576] = "中級採礦",
	[3564] = "高級採礦",
	[10248] = "專家級採礦",
}

L.button = {
	yourSkill = "你的採礦技能：%d",
	zoneAreasUnlearned = "%s：%d 個採集點，學會採礦後即可使用",
}

L.options = {
	onlyWithin = "只顯示我能挖的",
	kind = "礦脈",
}

L.find = {
	heading = "開採取得 %s 的地點，產出最多的區域在前：產出它的比例，以及採集點的數量",
	oneKind = "%s 的所在地：採集點最多的區域排在前面",
	kinds = "%d 種名稱含「%s」的礦脈：採集點最多的區域排在前面",
	none = '沒有名為「%s」的東西。可輸入礦脈、區域或物品名稱的一部分，或輸入 "skill" 查詢提升技能的地點。',
	ask = '可輸入礦脈、區域或物品名稱的一部分，或輸入 "skill" 查詢提升技能的地點。',
	skillHeading = "提升採礦技能的地點（目前為 %d）：最能讓你提升的採集點排在前面",
	noSkill = "你還沒有學會採礦。",
	trainerFirst = "訓練師可以教導 %s。",
	trainerList = "採礦訓練師列表，每位一行。點擊即可開啟該訓練師所在地點的地圖。",
	trainerListRank = "傳授%s的採礦訓練師列表，每位一行。點擊即可開啟該訓練師所在地點的地圖。",
	trainerNoZone = "沒有採礦訓練師位於名稱含「%s」的區域。",
	trainerNoRankZone = "區域「%s」中沒有採礦訓練師傳授%s：/oref where trainer 會列出傳授的訓練師。",
}

L.chat = {
	canTrain = "你現在可以學習 %s 了。訓練師可以教導：輸入 /oref where trainer 可查看地點。",
	filterWithin = "只顯示你能開採的礦脈。",
	filterAll = "顯示所有礦脈。",
	routeSkill = "提升技能路線已開啟：這個區域中你能開採的最難礦脈。輸入 /oref route off 可結束。",
	routeKind = "礦脈路線已開啟：%s。輸入 /oref route off 可結束。",
}

L.zone = {
	enteredNone = "%s：%d 個礦脈採集點，目前都不在你的技能範圍內",
	enteredUnlearned = "%s：%d 個礦脈採集點，學會採礦後即可使用",
}

L.status = {
	noSkill = "採礦：尚未學習",
}

L.help = {
	"|cff6ed1ff/oref|r 單獨輸入即可開啟插件的設定；/oreforever 也是一樣。點擊聊天視窗中的區域名稱即可開啟該區域的地圖。",
	H("show | hide", "開啟或關閉地圖圖示"),
	H("filter all | within", "所有礦脈，或只顯示你能挖的"),
	H("route skill | kind | off", "一條經過此區域採集點的路線"),
	H("kind 錫礦 | auto", "路線所追隨的礦脈"),
	H("where skill | trainer", "提升技能或學習下一階級的地點"),
	H("where 錫礦 | Durotar", "礦脈或物品在哪裡，或一個區域的採集點"),
	H("minimap", "開啟或關閉小地圖圖示"),
	H("waypoint | next", "標記最近的地點或路線上的下一站"),
	H("save", "把滑鼠下的礦脈標到地圖上"),
	H("status | errors", "載入了什麼，哪裡出了問題"),
	H("options | refresh", "開啟插件的設定 / 重新讀取全部資料"),
	H("guide [3-12] | skip | stop", "開始路線導引、略過一站或結束導引"),
	H("help", "這份列表。西班牙語的單字同樣有效"),
}
