-- 引擎的简体中文文本：所有采集插件都一样说的内容。这个语言专用的插件自有文件会先读取：
-- 它带有 L.profession，即该插件专业的用词，以及对它们的说法。
local ADDON, ns = ...

local L = ns.Locales.zhCN
local p = L.profession
local command = p.command

L.zonesUnresolved = "这些区域在此客户端上不存在，因此其采集点不会显示：%s"
L.noLibrary = "地图库（HereBeDragons-Pins）未加载。在重新安装插件之前，图标将保持关闭。"
-- Said on loading while the icons are switched off: the map is empty then, and
-- nothing else on it says why.
L.switchedOff = "图标已关闭。在地图上右键点击插件按钮，或输入 |cff6ed1ff" .. command .. "|r show，即可重新开启。"

L.levelUnknown = "?"
L.statusMissing = "未加载"
L.gives = "产出"
L.noLoot = "暂无记录"
L.needSkill = "还需 %d 点技能"
L.skillUp = {
	best = "最能提升技能",
	some = "略能提升技能",
	little = "几乎无法提升",
}

L.spawns = "%d 个刷新点"
L.kindsHeading = "此处有"
L.clickKind = "点击名称：查看它在哪里"
L.moreKinds = "还有 %d 种 - 左键点击查看全部"
L.spotHint = "左键点击：详细信息    右键点击：路径点    Shift+右键点击：分享"
L.waypoint = "路径点"
L.waypointSet = "路径点已设置：%s (%d, %d)"
L.guideDone = "路线已完成。"
L.guideStopped = "路线指引已停止。"
L.guideIdle = "当前没有正在指引的路线。"
L.guideWait = "指引已暂停，请稍后重试。"
L.guideUsage = "请选择 3 到 12 个站点。"
L.waypointArrived = "路径点已移除：你已到达。"
L.waypointUnavailable = "此客户端不允许插件在地图上设置路径点。"

L.discoveredSpot = "鼠标发现的采集点"
L.showAll = "显示全部 (%d)"
L.showLess = "显示更少"

-- 在聊天窗口中提到一个被分享的地点时的说法。
L.place = "%s (%d, %d)"

-- 地图按钮对自身和所在区域的说明。
L.button = L.button or {}
L.button.click = "点击：打开插件的设置。"
L.button.rightClick = "右键点击：开启或关闭地图图标。"
L.button.off = "已关闭。右键点击：开启图标。"
L.button.controlClick = "Ctrl+点击：在所在区域最近的采集点设置路径点。"
L.button.zoneAreas = "%s：你的技能范围内有 %d / %d 个采集点"

-- 游戏设置中的插件页面：三个部分，以及每项设置的作用。
L.options = L.options or {}
L.options.map = "地图"
L.options.route = "路线"
L.options.messages = "消息"
L.options.icons = "地图上的图标"
L.options.iconSize = "图标大小"
L.options.opacity = "图标透明度"
L.options.minimap = "小地图上的图标"
L.options.zoomedOut = "同时显示于大陆与世界地图"
L.options.routeOff = "关闭"
L.options.routeSkill = "用来提升技能"
L.options.kindAuto = "最佳可用"
L.options.announce = "进入区域时报告该区的采集点"
L.options.learn = "记住鼠标发现的采集点"
L.options.hints = L.options.hints or {}
L.options.hints.icons = "区域内的每个采集点各有一个图标。\n圆环的颜色代表所需的技能等级：\n淡色为技能 1-49，绿色为 50-124，蓝色为 125-199，橙色为 200 及以上。\n灰色表示超出你的技能。关闭后，地图与小地图都不会绘制任何图标。"
L.options.hints.onlyWithin = "隐藏需要更高技能的采集点。\n关闭后仍会显示，但以灰色呈现。"
L.options.hints.iconSize = "图标在地图与小地图上的大小。"
L.options.hints.opacity = "图标在地图与小地图上的不透明程度。"
L.options.hints.minimap = "你所在区域的采集点。"
L.options.hints.zoomedOut = "在大陆地图与世界地图上，\n以彩色小点显示相同的采集点。"
L.options.hints.route = "在地图上画出一条经过区域内采集点的路线。\n“用来提升技能”会连接你技能范围内最难的采集点。\n“只采一种”会连接同一种类的采集点。"
L.options.hints.kind = "路线设为“只采一种”时，路线所追随的采集点种类。\n最佳可用是该区域中需要技能最高的种类。"
L.options.hints.announce = "进入有采集点的区域时，在聊天窗口显示一行消息：\n多少采集点在你的技能范围内，以及当地有什么。"
L.options.hints.learn = "鼠标悬停在采集点上时，游戏会显示它的名称。如果地图上该处\n没有记录，就会添加一个并保存，之后的每次登录都会保留。"
L.noOptions = "此客户端没有插件专用的设置窗口。可用命令如下："
L.routeNone = "这个区域内没有符合当前路线的采集点。"

L.find = L.find or {}
L.find.line = "%d. %s   %d%%   %s"
L.find.more = "... 还有 %d 个区域"
L.find.andMore = "以及其他 %d 个"
L.find.zoneHeading = "名称含“%s”的区域：其采集点，以及其中多少个在你的技能范围内"
L.find.placeLine = "%d. %s   %s，%d 个在你的技能范围内"
L.find.patchOne = "1 个采集点"
L.find.patches = "%d 个采集点"
L.find.showing = "已在地图上显示 %s。"
L.find.locked = "产出它的采集点目前都不在你的技能范围内，因此全部计入。"
L.find.several = "%d 件名称含“%s”的物品"
L.find.skillLine = "%d. %s   %s"
L.find.skillSome = "（%d 个最适合你的等级）"
L.find.beyond = "技能达到 %d 之后还有：%s，位于 %s"
L.find.trainerNextSkill = "你的%s技能为 %d。已学会 %s；%s 需要 %d 点技能。"
L.find.trainerNextLevel = "你的%s技能为 %d。已学会 %s；%s 需要 %d 点技能与等级 %d。"
L.find.trainerAll = "你的%s技能为 %d，且所有等级都已学会：没有训练师能教你更多了。"
L.find.trainerHidden = "... 另有 %d 位对立阵营的训练师，未列出。"
L.find.trainerLine = "%d. %s"

L.chat = L.chat or {}
L.chat.shown = "图标已启用。"
L.chat.hidden = "图标已停用。"
L.chat.mapShown = "地图图标已开启。"
L.chat.mapHidden = "地图图标已关闭。地图与小地图上都不会绘制任何图标。"
L.chat.minimapOn = "小地图图标已开启。"
L.chat.minimapUnseen = "小地图图标已开启，但图标已关闭，所以小地图上不会显示任何内容。 " .. command .. " map 可重新开启。"
L.chat.minimapOff = "小地图图标已关闭。"
L.chat.refreshed = "已刷新。"
L.chat.inCombat = "战斗中，游戏会阻止插件打开窗口，地图与设置也在其中。请在战斗结束后再试一次。"
L.chat.routeOff = "路线已关闭。"
L.chat.routeUnseen = "路线已开启，但图标已关闭，所以不会绘制任何内容。 " .. command .. " map 可重新开启。"
L.chat.kindChosen = "“只采一种”的路线将追随 %s。"
L.chat.worldMapUnavailable = "客户端未提供世界地图的布局信息，因此采集点仅显示于区域与大陆地图上。"
L.chat.errorsNone = "没有错误记录。"
L.chat.errorsCleared = "错误记录已清除。"

L.zone = L.zone or {}
L.zone.entered = "%s：你的技能范围内有 %d / %d 个采集点"

L.status = L.status or {}
L.status.version = "版本 %s，客户端语言 %s"
L.status.skill = "你的%s技能：%d"
L.status.zones = "区域：已加载 %d 个，共 %d 个采集点，%d 个在此客户端上找不到"
L.status.spots = "当前地图：显示 %d / %d 个采集点"
L.status.switches = "地图图标：%s   小地图图标：%s   大陆与世界地图上的点：%s"
L.status.on = "开"
L.status.off = "关"
L.status.libraries = "库：%s"
L.status.discoveries = "已保存的发现记录：%d"
L.status.errors = "错误记录：%d 条，其中 %d 条来自本版本。输入 " .. command .. " errors 可查看。"

L.unknownCommand = "未知的命令。输入 |cff6ed1ff" .. command .. "|r help 以查看命令列表。"
