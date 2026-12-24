-- 这个插件用简体中文说它自己的东西：它的专业的用词，以及对它们的说法。
-- 所有采集插件共用的引擎文本在 src\Strings-zhCN.lua 中。
local ADDON, ns = ...

-- 命令列表的一行：单词，然后是空格，然后是作用，全部排成一列。
local function H(words, what)
	return "|cff6ed1ff/oref|r " .. words .. string.rep(" ", math.max(3, 48 - #words)) .. "- " .. what
end
ns.Locales = ns.Locales or {}

local L = {}
ns.Locales.zhCN = L

-- 这个语言中专业的用词。
L.profession = {
	command = "/oref", -- 在聊天行中以自己的颜色显示
	skill = "采矿", -- 技能列表对它的称呼，用于客户端没有说明的地方
	canGather = "你可以开采",
	onlyWithin = "只显示我能挖的",
	kindOne = "1 种矿脉",
	kinds = "%d 种矿脉",
	kindLabel = "矿脉", -- 设置中路线所追随的种类
	routeKind = "只采一种矿脉",
}

L.title = "Ore Forever"
L.loaded = "%s 已就绪：共有 %d 个矿脉采集点，分布于 %d 个区域。输入 /oref 查看选项。"
L.firstRun = "第一次使用：打开地图，点击其左侧边缘的矿石按钮即可打开设置；单独输入 |cff6ed1ff/oref|r 也可以。/oref where 锡矿 可告诉你矿脉在哪里。"
-- 对上次使用旧版本的玩家说一次。每个版本都会重写。
L.updated = "已更新至 %s。使用 /oref guide 5 查看各站编号，并在到达后自动标记下一站。"
L.zonesUnresolved = "这些区域在此客户端上不存在，因此其采集点不会显示：%s"

L.noSkill = "尚未学习采矿"
L.spot = "矿脉采集点"
L.discovered = "已保存：%s，位于 %s，该处地图上原本没有。"
L.discoverNothing = "请先将鼠标悬停在一条矿脉上。"
L.discoverKnown = "那条矿脉已记录在这一带的地图上了。"
L.noSpot = "这个区域内没有可设置路径点的矿脉采集点。"
L.share = "矿脉位于 %s：%s"
L.sharePlain = "矿脉位于 %s"

-- 采矿的各个等级，以学习每个等级的法术区分。
L.rank = {
	[2575] = "初级采矿",
	[2576] = "中级采矿",
	[3564] = "高级采矿",
	[10248] = "大师级采矿",
}

L.button = {
	yourSkill = "你的采矿技能：%d",
	zoneAreasUnlearned = "%s：%d 个采集点，学会采矿后即可使用",
}

L.options = {
	onlyWithin = "只显示我能挖的",
	kind = "矿脉",
}

L.find = {
	heading = "开采获得 %s 的地点，产出最多的区域在前：产出它的比例，以及采集点的数量",
	oneKind = "%s 的所在地：采集点最多的区域排在前面",
	kinds = "%d 种名称含“%s”的矿脉：采集点最多的区域排在前面",
	none = '没有名为“%s”的东西。可输入矿脉、区域或物品名称的一部分，或输入 "skill" 查询提升技能的地点。',
	ask = '可输入矿脉、区域或物品名称的一部分，或输入 "skill" 查询提升技能的地点。',
	skillHeading = "提升采矿技能的地点（目前为 %d）：最能让你提升的采集点排在前面",
	noSkill = "你还没有学会采矿。",
	trainerFirst = "训练师可以教你 %s。",
	trainerList = "采矿训练师列表，每位一行。点击即可打开该训练师所在地点的地图。",
	trainerListRank = "教授%s的采矿训练师列表，每位一行。点击即可打开该训练师所在地点的地图。",
	trainerNoZone = "没有采矿训练师位于名称含“%s”的区域。",
	trainerNoRankZone = "区域“%s”中没有采矿训练师教授%s：/oref where trainer 会列出教授的训练师。",
}

L.chat = {
	canTrain = "你现在可以学习 %s 了。训练师可以教你：输入 /oref where trainer 可查看地点。",
	filterWithin = "只显示你能开采的矿脉。",
	filterAll = "显示所有矿脉。",
	routeSkill = "提升技能路线已开启：这个区域中你能开采的最难矿脉。输入 /oref route off 可结束。",
	routeKind = "矿脉路线已开启：%s。输入 /oref route off 可结束。",
}

L.zone = {
	enteredNone = "%s：%d 个矿脉采集点，目前都不在你的技能范围内",
	enteredUnlearned = "%s：%d 个矿脉采集点，学会采矿后即可使用",
}

L.status = {
	noSkill = "采矿：尚未学习",
}

L.help = {
	"|cff6ed1ff/oref|r 单独输入即可打开插件的设置；/oreforever 也是一样。点击聊天窗口中的区域名称即可打开该区域的地图。",
	H("show | hide", "开启或关闭地图图标"),
	H("filter all | within", "所有矿脉，或只显示你能挖的"),
	H("route skill | kind | off", "一条经过此区域采集点的路线"),
	H("kind 锡矿 | auto", "路线所追随的矿脉"),
	H("where skill | trainer", "提升技能或学习下一等级的地点"),
	H("where 锡矿 | Durotar", "矿脉或物品在哪里，或一个区域的采集点"),
	H("minimap", "开启或关闭小地图图标"),
	H("waypoint | next", "标记最近的地点或路线上的下一站"),
	H("save", "把鼠标下的矿脉标到地图上"),
	H("status | errors", "加载了什么，哪里出了问题"),
	H("options | refresh", "打开插件的设置 / 重新读取全部数据"),
	H("guide [3-12] | skip | stop", "开始路线指引、跳过一站或结束指引"),
	H("help", "这份列表。西班牙语的单词同样有效"),
}
