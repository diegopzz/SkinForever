-- 引擎的繁體中文文字：所有採集插件都一樣說的內容。這個語言專用的插件自有檔案會先讀取：
-- 它帶有 L.profession，即該插件專業的用詞，以及對它們的說法。
local ADDON, ns = ...

local L = ns.Locales.zhTW
local p = L.profession
local command = p.command

L.zonesUnresolved = "這些區域在此用戶端上不存在，因此其採集點不會顯示：%s"
L.noLibrary = "地圖函式庫（HereBeDragons-Pins）未載入。在重新安裝插件之前，圖示將保持關閉。"
-- Said on loading while the icons are switched off: the map is empty then, and
-- nothing else on it says why.
L.switchedOff = "圖示已關閉。在地圖上右鍵點擊插件按鈕，或輸入 |cff6ed1ff" .. command .. "|r show，即可重新開啟。"

L.levelUnknown = "?"
L.statusMissing = "未載入"
L.gives = "產出"
L.noLoot = "暫無紀錄"
L.needSkill = "還需 %d 點技能"
L.skillUp = {
	best = "最能提升技能",
	some = "略能提升技能",
	little = "幾乎無法提升",
}

L.spawns = "%d 個出現點"
L.kindsHeading = "此處有"
L.clickKind = "點擊名稱：查看它在哪裡"
L.moreKinds = "還有 %d 種 - 左鍵點擊查看全部"
L.spotHint = "左鍵點擊：詳細資訊    右鍵點擊：導航點    Shift+右鍵點擊：分享"
L.waypoint = "導航點"
L.waypointSet = "導航點已設置：%s (%d, %d)"
L.guideDone = "路線已完成。"
L.guideStopped = "路線導引已停止。"
L.guideIdle = "目前沒有正在導引的路線。"
L.guideWait = "導引已暫停，請稍後再試。"
L.guideUsage = "請選擇 3 到 12 個站點。"
L.waypointArrived = "導航點已移除：你已抵達。"
L.waypointUnavailable = "此用戶端不允許插件在地圖上設置導航點。"

L.discoveredSpot = "滑鼠發現的採集點"
L.showAll = "顯示全部 (%d)"
L.showLess = "顯示較少"

-- 在聊天視窗中提到一個被分享的地點時的說法。
L.place = "%s (%d, %d)"

-- 地圖按鈕對自身和所在區域的說明。
L.button = L.button or {}
L.button.click = "點擊：開啟插件的設定。"
L.button.rightClick = "右鍵點擊：開啟或關閉地圖圖示。"
L.button.off = "已關閉。右鍵點擊：開啟圖示。"
L.button.controlClick = "Ctrl+點擊：在所在區域最近的採集點設置導航點。"
L.button.zoneAreas = "%s：你的技能範圍內有 %d / %d 個採集點"

-- 遊戲設定中的插件頁面：三個部分，以及每項設定的作用。
L.options = L.options or {}
L.options.map = "地圖"
L.options.route = "路線"
L.options.messages = "訊息"
L.options.icons = "地圖上的圖示"
L.options.iconSize = "圖示大小"
L.options.opacity = "圖示透明度"
L.options.minimap = "小地圖上的圖示"
L.options.zoomedOut = "同時顯示於大陸與世界地圖"
L.options.routeOff = "關閉"
L.options.routeSkill = "用來提升技能"
L.options.kindAuto = "最佳可用"
L.options.announce = "進入區域時回報該區的採集點"
L.options.learn = "記住滑鼠發現的採集點"
L.options.hints = L.options.hints or {}
L.options.hints.icons = "區域內的每個採集點各有一個圖示。\n圓環的顏色代表所需的技能等級：\n淡色為技能 1-49，綠色為 50-124，藍色為 125-199，橙色為 200 及以上。\n灰色表示超出你的技能。關閉後，地圖與小地圖都不會繪製任何圖示。"
L.options.hints.onlyWithin = "隱藏需要更高技能的採集點。\n關閉後仍會顯示，但以灰色呈現。"
L.options.hints.iconSize = "圖示在地圖與小地圖上的大小。"
L.options.hints.opacity = "圖示在地圖與小地圖上的不透明程度。"
L.options.hints.minimap = "你所在區域的採集點。"
L.options.hints.zoomedOut = "在大陸地圖與世界地圖上，\n以彩色小點顯示相同的採集點。"
L.options.hints.route = "在地圖上畫出一條經過區域內採集點的路線。\n「用來提升技能」會連結你技能範圍內最難的採集點。\n「只採一種」會連結同一種類的採集點。"
L.options.hints.kind = "路線設為「只採一種」時，路線所追隨的採集點種類。\n最佳可用是該區域中需要技能最高的種類。"
L.options.hints.announce = "進入有採集點的區域時，在聊天視窗顯示一行訊息：\n多少採集點在你的技能範圍內，以及當地有什麼。"
L.options.hints.learn = "滑鼠游標停留在採集點上時，遊戲會顯示它的名稱。如果地圖上該處\n沒有紀錄，就會新增一個並儲存，之後的每次登入都會保留。"
L.noOptions = "此用戶端沒有插件專屬的設定視窗。可用指令如下："
L.routeNone = "這個區域內沒有符合目前路線的採集點。"

L.find = L.find or {}
L.find.line = "%d. %s   %d%%   %s"
L.find.more = "... 還有 %d 個區域"
L.find.andMore = "以及其他 %d 個"
L.find.zoneHeading = "名稱含「%s」的區域：其採集點，以及其中多少個在你的技能範圍內"
L.find.placeLine = "%d. %s   %s，%d 個在你的技能範圍內"
L.find.patchOne = "1 個採集點"
L.find.patches = "%d 個採集點"
L.find.showing = "已在地圖上顯示 %s。"
L.find.locked = "產出它的採集點目前都不在你的技能範圍內，因此全部計入。"
L.find.several = "%d 件名稱含「%s」的物品"
L.find.skillLine = "%d. %s   %s"
L.find.skillSome = "（%d 個最適合你的等級）"
L.find.beyond = "技能達到 %d 之後還有：%s，位於 %s"
L.find.trainerNextSkill = "你的%s技能為 %d。已學會 %s；%s 需要 %d 點技能。"
L.find.trainerNextLevel = "你的%s技能為 %d。已學會 %s；%s 需要 %d 點技能與等級 %d。"
L.find.trainerAll = "你的%s技能為 %d，且所有階級都已學會：沒有訓練師能教你更多了。"
L.find.trainerHidden = "... 另有 %d 位對立陣營的訓練師，未列出。"
L.find.trainerLine = "%d. %s"

L.chat = L.chat or {}
L.chat.shown = "圖示已啟用。"
L.chat.hidden = "圖示已停用。"
L.chat.mapShown = "地圖圖示已開啟。"
L.chat.mapHidden = "地圖圖示已關閉。地圖與小地圖上都不會繪製任何圖示。"
L.chat.minimapOn = "小地圖圖示已開啟。"
L.chat.minimapUnseen = "小地圖圖示已開啟，但圖示已關閉，所以小地圖上不會顯示任何內容。 " .. command .. " map 可重新開啟。"
L.chat.minimapOff = "小地圖圖示已關閉。"
L.chat.refreshed = "已重新整理。"
L.chat.inCombat = "戰鬥中，遊戲會阻止插件開啟視窗，地圖與設定也在其中。請在戰鬥結束後再試一次。"
L.chat.routeOff = "路線已關閉。"
L.chat.routeUnseen = "路線已開啟，但圖示已關閉，所以不會繪製任何內容。 " .. command .. " map 可重新開啟。"
L.chat.kindChosen = "「只採一種」的路線將追隨 %s。"
L.chat.worldMapUnavailable = "用戶端未回報世界地圖的版面資訊，因此採集點僅顯示於區域與大陸地圖上。"
L.chat.errorsNone = "沒有錯誤紀錄。"
L.chat.errorsCleared = "錯誤紀錄已清除。"

L.zone = L.zone or {}
L.zone.entered = "%s：你的技能範圍內有 %d / %d 個採集點"

L.status = L.status or {}
L.status.version = "版本 %s，用戶端語言 %s"
L.status.skill = "你的%s技能：%d"
L.status.zones = "區域：已載入 %d 個，共 %d 個採集點，%d 個在此用戶端上找不到"
L.status.spots = "目前地圖：顯示 %d / %d 個採集點"
L.status.switches = "地圖圖示：%s   小地圖圖示：%s   大陸與世界地圖上的點：%s"
L.status.on = "開"
L.status.off = "關"
L.status.libraries = "函式庫：%s"
L.status.discoveries = "已儲存的發現紀錄：%d"
L.status.errors = "錯誤紀錄：%d 筆，其中 %d 筆來自本版本。輸入 " .. command .. " errors 可查看。"

L.unknownCommand = "未知的指令。輸入 |cff6ed1ff" .. command .. "|r help 以查看指令列表。"
