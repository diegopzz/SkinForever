-- 这个插件用简体中文说它自己的东西：它的专业的用词，以及对它们的说法。
-- 所有采集插件共用的引擎文本在 src\Strings-zhCN.lua 中。
local ADDON, ns = ...

-- 命令列表的一行：单词，然后是空格，然后是作用，全部排成一列。
local function H(words, what)
	return "|cff6ed1ff/herbf|r " .. words .. string.rep(" ", math.max(3, 48 - #words)) .. "- " .. what
end
ns.Locales = ns.Locales or {}

local L = {}
ns.Locales.zhCN = L

-- 这个语言中专业的用词。
L.profession = {
	command = "/herbf", -- 在聊天行中以自己的颜色显示
	skill = "草药学", -- 技能列表对它的称呼，用于客户端没有说明的地方
	canGather = "你可以采集",
	onlyWithin = "只显示我能采的",
	kindOne = "1 种草药",
	kinds = "%d 种草药",
	kindLabel = "草药", -- 设置中路线所追随的种类
	routeKind = "只采一种草药",
}

L.title = "Herb Forever"
L.loaded = "%s 已就绪：共有 %d 个草药采集点，分布于 %d 个区域。输入 /herbf 查看选项。"
L.firstRun = "第一次使用：打开地图，点击其左侧边缘的草药按钮即可打开设置；单独输入 |cff6ed1ff/herbf|r 也可以。/herbf where 宁神花 可告诉你草药在哪里。"
-- 对上次使用旧版本的玩家说一次。每个版本都会重写。
L.updated = "已更新至 %s。使用 /herbf guide 5 查看各站编号，并在到达后自动标记下一站。"
L.zonesUnresolved = "这些区域在此客户端上不存在，因此其采集点不会显示：%s"

L.noSkill = "尚未学习草药学"
L.spot = "草药采集点"
L.discovered = "已保存：%s，位于 %s，该处地图上原本没有。"
L.discoverNothing = "请先将鼠标悬停在一株草药上。"
L.discoverKnown = "那株草药已记录在这一带的地图上了。"
L.noSpot = "这个区域内没有可设置路径点的草药采集点。"
L.share = "草药位于 %s：%s"
L.sharePlain = "草药位于 %s"

-- 草药学的各个等级，以学习每个等级的法术区分。
L.rank = {
	[2366] = "初级草药学",
	[2368] = "中级草药学",
	[3570] = "高级草药学",
	[11993] = "大师级草药学",
}

L.button = {
	yourSkill = "你的草药学技能：%d",
	zoneAreasUnlearned = "%s：%d 个采集点，学会草药学后即可使用",
}

L.options = {
	onlyWithin = "只显示我能采的",
	kind = "草药",
}

L.find = {
	heading = "采集获得 %s 的地点，产出最多的区域在前：产出它的比例，以及采集点的数量",
	oneKind = "%s 的所在地：采集点最多的区域排在前面",
	kinds = "%d 种名称含“%s”的草药：采集点最多的区域排在前面",
	none = '没有名为“%s”的东西。可输入草药、区域或物品名称的一部分，或输入 "skill" 查询提升技能的地点。',
	ask = '可输入草药、区域或物品名称的一部分，或输入 "skill" 查询提升技能的地点。',
	skillHeading = "提升草药学技能的地点（目前为 %d）：最能让你提升的采集点排在前面",
	noSkill = "你还没有学会草药学。",
	trainerFirst = "训练师可以教你 %s。",
	trainerList = "草药学训练师列表，每位一行。点击即可打开该训练师所在地点的地图。",
	trainerListRank = "教授%s的草药学训练师列表，每位一行。点击即可打开该训练师所在地点的地图。",
	trainerNoZone = "没有草药学训练师位于名称含“%s”的区域。",
	trainerNoRankZone = "区域“%s”中没有草药学训练师教授%s：/herbf where trainer 会列出教授的训练师。",
}

L.chat = {
	canTrain = "你现在可以学习 %s 了。训练师可以教你：输入 /herbf where trainer 可查看地点。",
	filterWithin = "只显示你能采集的草药。",
	filterAll = "显示所有草药。",
	routeSkill = "提升技能路线已开启：这个区域中你能采集的最难草药。输入 /herbf route off 可结束。",
	routeKind = "草药路线已开启：%s。输入 /herbf route off 可结束。",
}

L.zone = {
	enteredNone = "%s：%d 个草药采集点，目前都不在你的技能范围内",
	enteredUnlearned = "%s：%d 个草药采集点，学会草药学后即可使用",
}

L.status = {
	noSkill = "草药学：尚未学习",
}

L.help = {
	"|cff6ed1ff/herbf|r 单独输入即可打开插件的设置；/herbforever 也是一样。点击聊天窗口中的区域名称即可打开该区域的地图。",
	H("show | hide", "开启或关闭地图图标"),
	H("filter all | within", "所有草药，或只显示你能采的"),
	H("route skill | kind | off", "一条经过此区域采集点的路线"),
	H("kind 宁神花 | auto", "路线所追随的草药"),
	H("where skill | trainer", "提升技能或学习下一等级的地点"),
	H("where 宁神花 | Durotar", "草药或物品在哪里，或一个区域的采集点"),
	H("minimap", "开启或关闭小地图图标"),
	H("waypoint | next", "标记最近的地点或路线上的下一站"),
	H("save", "把鼠标下的草药标到地图上"),
	H("status | errors", "加载了什么，哪里出了问题"),
	H("options | refresh", "打开插件的设置 / 重新读取全部数据"),
	H("guide [3-12] | skip | stop", "开始路线指引、跳过一站或结束指引"),
	H("help", "这份列表。西班牙语的单词同样有效"),
}
