-- The world side of the fake client: maps laid out in world coordinates, the player, units,
-- the skill list and spells. Values a test may change live in WOW_STUB.world.
local W = {
	zones = {}, names = {},
	player = { mapID = 1411, x = 0.4, y = 0.6, skill = nil, bonus = 0 },
	units = {}, waypoint = nil,
}
WOW_STUB.world = W

Enum = {
	UIMapType = { Cosmic = 0, World = 1, Continent = 2, Zone = 3, Dungeon = 4, Micro = 5, Orphan = 6 },
	TooltipDataType = { Unit = 0 },
}
-- The Forever client has a project ID of its own, which the map library knows from its r35 on.
-- Let a test also pretend to be a client that calls itself Classic instead.
if WOW_STUB_FORCE_CLASSIC then
	WOW_PROJECT_ID, WOW_PROJECT_CLASSIC, WOW_PROJECT_CAMELOT = 1, 1, 99
else
	WOW_PROJECT_ID, WOW_PROJECT_CLASSIC, WOW_PROJECT_CAMELOT = 99, 1, 99
end

-- A zone's rectangle: its top-left corner is (left, top) in world yards, and it is `width` wide
-- and `height` tall. The zones are deliberately not square, so a mix-up of x and y shows.
local function zone(id, mapType, parent, left, top, width, height, instance)
	W.zones[id] = { mapType = mapType, parent = parent, left = left, top = top, width = width, height = height, instance = instance }
end
-- Two continents of ten by five zones each, every zone inside its continent. As on the real
-- client the two lie in different instances, so world coordinates never mix between them.
for id = 1400, 1499 do
	local index = math.floor((id - 1400) / 2)
	local left, top = 40000, 15000
	if id % 2 == 1 then
		left, top = 140000, 15000
	end
	zone(id, Enum.UIMapType.Zone, id % 2 == 0 and 1414 or 1415,
		left - (index % 10) * 4000, top - math.floor(index / 10) * 3000, 4000, 3000, id % 2 == 0 and 1 or 0)
end
-- As the Forever client files them. Alterac Valley is an "Orphan" on the ground of another zone,
-- in a space of its own as a battleground is; Zephras Isle hangs directly under the world map,
-- also in a space of its own.
zone(1459, Enum.UIMapType.Orphan, 1424, 31000, 11000, 2000, 1500, 30)
zone(2521, Enum.UIMapType.Zone, 947, 39000, 14000, 2000, 1500, 2991)
-- Riverglades lies in Kalimdor and Shen'dralas in the Eastern Kingdoms, each in the space of its
-- continent. The map library collects its tables before the add-on loads, so every map the data
-- uses is defined here and not only when a scenario logs in.
zone(2548, Enum.UIMapType.Zone, 1415, 104000, 15000, 4000, 3000, 0)
zone(2652, Enum.UIMapType.Zone, 1414, 38000, 14500, 2000, 1500, 1)
-- Mount Hyjal lies in Kalimdor too, in the strip along its north edge that the zones above leave.
zone(2482, Enum.UIMapType.Zone, 1415, 120000, 3000, 4000, 3000, 0)
-- And one the data knows nothing about; a scenario uses it as a map a later client renumbers to.
zone(2600, Enum.UIMapType.Zone, 1414, 37000, 14000, 2000, 1500, 1)
zone(1414, Enum.UIMapType.Continent, 947, 40000, 15000, 40000, 15000, 1)
zone(1415, Enum.UIMapType.Continent, 947, 140000, 15000, 40000, 15000, 0)
zone(947, Enum.UIMapType.World, 946, 0, 0, 0, 0, -1)
zone(946, Enum.UIMapType.Cosmic, nil, 0, 0, 1, 1, -1)

-- As on the real client, the world map is not one drawing of the world: each continent has a
-- part of the map to itself. The part from (x0, y0) to (x1, y1) of the map shows the rectangle
-- (left, top, width, height) of that instance in world yards. Between and around them is open
-- sea, for which the client has no answer.
W.worldRows = {
	{ instance = 0, x0 = 0.55, y0 = 0.1, x1 = 0.9, y1 = 0.87, left = 139000, top = 14000, width = 38000, height = 12000 },
	{ instance = 1, x0 = 0.04, y0 = 0.085, x1 = 0.41, y1 = 0.92, left = 39000, top = 14000, width = 38000, height = 13000 },
}

function WOW_STUB.AddZone(id)
	if not W.zones[id] then
		zone(id, Enum.UIMapType.Zone, 1415, 0, 0, 4000, 3000, 0)
	end
end

local function mapInfo(id)
	local z = W.zones[id]
	if not z then
		return nil
	end
	return { mapID = id, name = W.names[id] or ("Map " .. id), mapType = z.mapType, parentMapID = z.parent }
end

local function descendsFrom(id, parent)
	local current = W.zones[id]
	while current and current.parent do
		if current.parent == parent then
			return true
		end
		current = W.zones[current.parent]
	end
	return false
end

local function vector(x, y)
	return { x = x, y = y, GetXY = function(self) return self.x, self.y end }
end
CreateVector2D = vector

C_Map = {}
function C_Map.GetMapInfo(id) return mapInfo(id) end
function C_Map.GetMapGroupID() return nil end
function C_Map.GetMapGroupMembersInfo() return nil end
function C_Map.GetMapRectOnMap() return nil end
function C_Map.GetMapChildrenInfo(parent, mapType, recursive)
	local children = {}
	for id, z in pairs(W.zones) do
		local related = z.parent == parent or (recursive and descendsFrom(id, parent))
		if related and (not mapType or z.mapType == mapType) then
			children[#children + 1] = mapInfo(id)
		end
	end
	return children
end
-- As in the client, the returned vector's x is the north-south axis and its y the west-east one.
function C_Map.GetWorldPosFromMapPos(id, position)
	if not position then
		return nil
	end
	if id == 947 then
		for _, row in ipairs(W.worldRows) do
			local across, down = (position.x - row.x0) / (row.x1 - row.x0), (position.y - row.y0) / (row.y1 - row.y0)
			if across >= 0 and across <= 1 and down >= 0 and down <= 1 then
				return row.instance, vector(row.top - row.height * down, row.left - row.width * across)
			end
		end
		return nil
	end
	local z = W.zones[id]
	if not z then
		return nil
	end
	return z.instance, vector(z.top - z.height * position.y, z.left - z.width * position.x)
end
function C_Map.GetMapWorldSize(id)
	local z = W.zones[id]
	if z then
		return z.width, z.height
	end
end
function C_Map.GetBestMapForUnit() return W.player.mapID end
function C_Map.GetPlayerMapPosition(mapID)
	if mapID == W.player.mapID then
		return vector(W.player.x, W.player.y)
	end
	return nil
end
-- The client's one waypoint marker, and whether its arrow follows it (W.tracking). As on the
-- Forever client, a marker is not followed until the game is asked to follow it.
function C_Map.SetUserWaypoint(point) W.waypoint = point end
function C_Map.GetUserWaypoint()
	if not W.waypoint then
		return nil
	end
	return { uiMapID = W.waypoint.mapID, position = vector(W.waypoint.x, W.waypoint.y) }
end
function C_Map.ClearUserWaypoint() W.waypoint = nil end
C_SuperTrack = {}
function C_SuperTrack.SetSuperTrackedUserWaypoint(on) W.tracking = on end
function UnitOnTaxi() return W.player.taxi == true end
-- The map opened for an add-on, as this client can: shown on that zone.
function C_Map.OpenWorldMap(mapID)
	WOW_STUB.openedMap = mapID
	WorldMapFrame:Show()
	WorldMapFrame:SetMapID(mapID)
end
UiMapPoint = { CreateFromCoordinates = function(mapID, x, y) return { mapID = mapID, x = x, y = y } end }

function UnitPosition()
	local z = W.zones[W.player.mapID]
	return z.top - z.height * W.player.y, z.left - z.width * W.player.x, 0, z.instance
end
-- On a map where the client restricts add-ons, a dungeon or a battleground (W.restricted), it
-- keeps the identity of a unit outside the character's group (W.group) secret: what it hands
-- back cannot be read, and an add-on that tries is stopped with an error, as 2.5.1 was. The
-- client can say beforehand whether it will (C_Secrets), and of a value in hand (issecretvalue).
local function hidden()
	error("attempt to use a value the client keeps secret, while execution tainted by an add-on", 3)
end
local SECRET = setmetatable({}, {
	__index = hidden, __newindex = hidden, __call = hidden, __len = hidden, __concat = hidden, __tostring = hidden,
	__add = hidden, __sub = hidden, __mul = hidden, __div = hidden, __mod = hidden, __pow = hidden, __unm = hidden,
	__eq = hidden, __lt = hidden, __le = hidden,
})
W.restricted = false
W.group = { player = true, pet = true }
local function secret(unit)
	return W.restricted == true and not W.group[unit]
end
function issecretvalue(value) return value == SECRET end
C_Secrets = { ShouldUnitIdentityBeSecret = secret }
function UnitGUID(unit)
	local u = W.units[unit]
	if not u then
		return nil
	end
	return secret(unit) and SECRET or u.guid
end
function UnitName(unit)
	local u = W.units[unit]
	if not u then
		return nil
	end
	return secret(unit) and SECRET or u.name
end
function UnitLevel(unit)
	if unit == "player" then
		return W.player.level or 60
	end
	local u = W.units[unit]
	return u and u.level or -1
end
function UnitIsDeadOrGhost(unit) local u = W.units[unit]; return u and u.dead end

local SKINNING = { [8613] = true, [8617] = true, [8618] = true, [10768] = true, [10769] = true }
-- The profession as the skill list names it, read like the spells' names below.
WOW_STUB.skillNames = {
	enUS = "Skinning", deDE = "Kürschnerei", esES = "Desollar", esMX = "Desuello", frFR = "Dépeçage",
	itIT = "Scuoiatura", koKR = "무두질", ptBR = "Esfolamento", ruRU = "Снятие шкур", zhCN = "剥皮", zhTW = "剝皮",
}
-- The gathering add-ons ask for their own skill line instead, by the add-on's name.
local GATHER = ({ HerbForever = 182, OreForever = 186 })[ADDON]
local LINE = GATHER or 393
C_SkillInfo = {}
function C_SkillInfo.GetSkillLineInfoByID(id)
	if id == LINE and W.player.skill then
		local names = GATHER and WOW_STUB.gatherSkills[GATHER] or WOW_STUB.skillNames
		local name = names[WOW_STUB.locale or "enUS"] or names.enUS or "Skinning"
		return { name = name, rank = W.player.skill, modifier = W.player.bonus, isHeader = false }
	end
	return nil
end
function C_SkillInfo.GetNumSkillLines() return W.player.skill and 1 or 0 end
function C_SkillInfo.GetSkillLineInfo(index)
	local line = C_SkillInfo.GetSkillLineInfoByID(LINE)
	return index == 1 and line or nil
end
-- The names of spells as the client has them in its language, read from the client's own tables
-- of build 1.60.1.70205: English, and the other languages a session runs in. A test may give
-- others, for another language.
WOW_STUB.spellNames = {
	enUS = {
		[8613] = "Skinning", [8617] = "Skinning", [8618] = "Skinning", [10768] = "Skinning",
		[8615] = "Apprentice Skinning", [8619] = "Journeyman Skinning", [8620] = "Expert Skinning",
		[10769] = "Artisan Skinning",
	},
	esES = {
		[8613] = "Desollando", [8617] = "Desollando", [8618] = "Desollando", [10768] = "Desollando",
		[8615] = "Aprendiz desollador", [8619] = "Oficial desollador", [8620] = "Experto desollador",
		[10769] = "Desuello artesanal",
	},
	esMX = {
		[8613] = "Desuello", [8617] = "Desuello", [8618] = "Desuello", [10768] = "Desuello",
		[8615] = "Aprendiz de desuello", [8619] = "Oficial de desuello", [8620] = "Desuello experto",
		[10769] = "Artesano de desuello",
	},
	deDE = {
		[8613] = "Kürschnerei", [8617] = "Kürschnerei", [8618] = "Kürschnerei", [10768] = "Kürschnerei",
		[8615] = "Kürschnerlehrling", [8619] = "Kürschnergeselle", [8620] = "Kürschnerexperte",
		[10769] = "Kürschnereifachmann",
	},
	frFR = {
		[8613] = "Dépeçage", [8617] = "Dépeçage", [8618] = "Dépeçage", [10768] = "Dépeçage",
		[8615] = "Dépeçage (Apprenti)", [8619] = "Dépeçage (compagnon)", [8620] = "Dépeçage (expert)",
		[10769] = "Artisan dépeceur",
	},
	ptBR = {
		[8613] = "Esfolamento", [8617] = "Esfolamento", [8618] = "Esfolamento", [10768] = "Esfolamento",
		[8615] = "Esfolamento de Aprendiz", [8619] = "Esfolamento Profissional", [8620] = "Esfolamento de Perito",
		[10769] = "Esfolamento de Artífice",
	},
	ruRU = {
		[8613] = "Снятие шкур", [8617] = "Снятие шкур", [8618] = "Снятие шкур", [10768] = "Снятие шкур",
		[8615] = "Снятие шкур (ученик)", [8619] = "Снятие шкур (подмастерье)", [8620] = "Снятие шкур (эксперт)",
		[10769] = "Снятие шкур (искусник)",
	},
	koKR = {
		[8613] = "무두질", [8617] = "무두질", [8618] = "무두질", [10768] = "무두질",
		[8615] = "초급 무두질", [8619] = "수습 무두질", [8620] = "숙련 무두질",
		[10769] = "전문 무두질",
	},
	zhCN = {
		[8613] = "剥皮", [8617] = "剥皮", [8618] = "剥皮", [10768] = "剥皮",
		[8615] = "初级剥皮", [8619] = "中级剥皮", [8620] = "高级剥皮",
		[10769] = "大师级剥皮",
	},
	zhTW = {
		[8613] = "剝皮", [8617] = "剝皮", [8618] = "剝皮", [10768] = "剝皮",
		[8615] = "初級剝皮", [8619] = "中級剝皮", [8620] = "高級剝皮",
		[10769] = "專家級剝皮",
	},
}
-- Herbalism and Mining as the skill list names them, and the spells of their ranks: read
-- as the skinning ones above, from the client's tables of the same build.
WOW_STUB.gatherSkills = {
	[182] = { enUS = "Herbalism", deDE = "Kräuterkunde", esES = "Botánica", esMX = "Herboristería", frFR = "Herboristerie", itIT = "Erbalismo", koKR = "약초 채집", ptBR = "Herborismo", ruRU = "Травничество", zhCN = "草药学", zhTW = "草藥學" },
	[186] = { enUS = "Mining", deDE = "Bergbau", esES = "Minería", esMX = "Minería", frFR = "Minage", itIT = "Estrazione", koKR = "채광", ptBR = "Mineração", ruRU = "Горное дело", zhCN = "采矿", zhTW = "採礦" },
}
WOW_STUB.gatherSpells = {
	enUS = { [2366] = "Herbalism", [2368] = "Herbalism", [3570] = "Herbalism", [11993] = "Herbalism", [2575] = "Mining", [2576] = "Mining", [3564] = "Mining", [10249] = "Artisan Mining" },
	deDE = { [2366] = "Kräuterkunde", [2368] = "Kräuterkunde", [3570] = "Kräuterkunde", [11993] = "Kräuterkunde", [2575] = "Bergbau", [2576] = "Bergbau", [3564] = "Bergbau", [10249] = "Fachmännischer Bergbau" },
	esES = { [2366] = "Herboristería", [2368] = "Herboristería", [3570] = "Herboristería", [11993] = "Herboristería", [2575] = "Minería", [2576] = "Minería", [3564] = "Minería", [10249] = "Minería de artesano" },
	esMX = { [2366] = "Herboristería", [2368] = "Herboristería", [3570] = "Herboristería", [11993] = "Herboristería", [2575] = "Minería", [2576] = "Minería", [3564] = "Minería", [10249] = "Artesano de minería" },
	frFR = { [2366] = "Herboristerie", [2368] = "Herboristerie", [3570] = "Herboristerie", [11993] = "Herboristerie", [2575] = "Minage", [2576] = "Minage", [3564] = "Minage", [10249] = "Minage d’artisan" },
	itIT = { [2366] = "Raccolta Erbe", [2368] = "Raccolta Erbe", [3570] = "Raccolta Erbe", [11993] = "Raccolta Erbe", [2575] = "Estrazione", [2576] = "Estrazione", [3564] = "Estrazione", [10249] = "Minatore Artigiano" },
	koKR = { [2366] = "약초채집", [2368] = "약초채집", [3570] = "약초채집", [11993] = "약초채집", [2575] = "채광", [2576] = "채광", [3564] = "채광", [10249] = "전문 채광" },
	ptBR = { [2366] = "Herborismo", [2368] = "Herborismo", [3570] = "Herborismo", [11993] = "Herborismo", [2575] = "Mineração", [2576] = "Mineração", [3564] = "Mineração", [10249] = "Mineração Artífice" },
	ruRU = { [2366] = "Травничество", [2368] = "Травничество", [3570] = "Травничество", [11993] = "Травничество", [2575] = "Горное дело", [2576] = "Горное дело", [3564] = "Горное дело", [10249] = "Горное дело (искусник)" },
	zhCN = { [2366] = "草药学", [2368] = "草药学", [3570] = "草药学", [11993] = "草药学", [2575] = "采矿", [2576] = "采矿", [3564] = "采矿", [10249] = "大师级采矿" },
	zhTW = { [2366] = "草藥學", [2368] = "草藥學", [3570] = "草藥學", [11993] = "草藥學", [2575] = "採礦", [2576] = "採礦", [3564] = "採礦", [10249] = "專家級採礦" },
}
local GATHER_SPELLS = {
	HerbForever = { [2366] = true, [2368] = true, [3570] = true, [11993] = true },
	OreForever = { [2575] = true, [2576] = true, [3564] = true, [10249] = true },
}
local SKINNING_ICON = "Interface" .. string.char(92) .. "Icons" .. string.char(92) .. "INV_Skinning_Knife"
C_Spell = {
	GetSpellName = function(id)
		local locale = WOW_STUB.locale or "enUS"
		local names = WOW_STUB.spellNames[locale] or WOW_STUB.spellNames.enUS
		-- A test says the client knows no name for a spell by giving false for it.
		if names[id] == false then
			return nil
		end
		local gathered = GATHER and WOW_STUB.gatherSpells[locale] and WOW_STUB.gatherSpells[locale][id]
		return names[id] or gathered or ("Spell " .. id)
	end,
	-- Built, not written with escapes: a path is what it is, with single separators.
	GetSpellTexture = function(id)
		if SKINNING[id] or (GATHER and GATHER_SPELLS[ADDON] and GATHER_SPELLS[ADDON][id]) then
			return SKINNING_ICON
		end
		return nil
	end,
}
-- A creature's name as the client has it, in its language: nothing until a test gives it one,
-- as a client would when asked.
WOW_STUB.creatureNames, WOW_STUB.creatureAsks = {}, 0
C_CreatureInfo = {
	GetCreatureInfo = function(id)
		WOW_STUB.creatureAsks = WOW_STUB.creatureAsks + 1
		local name = WOW_STUB.creatureNames[id]
		return name and { name = name } or nil
	end,
}
-- Items: the client knows an item's name once it has asked the server for it, which GetItemInfo
-- does. A test fills WOW_STUB.itemNames, as the server's answers would. The icon it always has.
WOW_STUB.itemNames, WOW_STUB.itemRequests = {}, {}
C_Item = {
	GetItemNameByID = function(id) return WOW_STUB.itemNames[id] end,
	GetItemIconByID = function(id) return "Interface\\Icons\\Stub" .. id end,
}
function GetItemInfo(id)
	WOW_STUB.itemRequests[#WOW_STUB.itemRequests + 1] = id
	return WOW_STUB.itemNames[id]
end
-- The version the add-on's .toc names, as the runner reads it; a first release where it names none.
C_AddOns = { GetAddOnMetadata = function(addon, field)
	if addon == WOW_STUB.addon and field == "Version" then
		return WOW_STUB.version or "1.0.0"
	end
	return nil
end }
GetSpellInfo = C_Spell.GetSpellName

local CVARS = { rotateMinimap = "0", minimapZoom = "0", minimapInsideZoom = "0" }
function GetCVar(name) return CVARS[name] end
function GetLocale() return WOW_STUB.locale or "enUS" end
function GetTime() return WOW_STUB.clock end
-- In combat, and with Control held: a test sets WOW_STUB.world.inCombat or .controlDown.
function InCombatLockdown() return W.inCombat == true end
function IsControlKeyDown() return W.controlDown == true end
-- With Shift held, the character's side and the spells it has learned: a test sets
-- WOW_STUB.world.shiftDown, .player.faction and .spells.
function IsShiftKeyDown() return W.shiftDown == true end
function IsPlayerSpell(spellID) return (W.spells or {})[spellID] == true end
function UnitFactionGroup() return W.player.faction end
-- What an add-on puts into the chat box, as it gave each line.
W.chatOpened = {}
function ChatFrame_OpenChat(text) W.chatOpened[#W.chatOpened + 1] = text end
-- The clock of the day, as the client names it: one fixed moment, so that a line can be checked.
function date() return "2023-11-14 22:13" end
-- What the game is told of an error, through the error handler an add-on may call.
WOW_STUB.shownErrors = {}
function geterrorhandler()
	return function(message)
		WOW_STUB.shownErrors[#WOW_STUB.shownErrors + 1] = message
	end
end
function time() return 1700000000 end
function IsLoggedIn() return WOW_STUB.loggedIn end
function IsInInstance() return false end
function GetPlayerFacing() return 0 end

function wipe(table)
	for key in pairs(table) do
		table[key] = nil
	end
end
tinsert, tremove = table.insert, table.remove
function Mixin(object, ...)
	for index = 1, select("#", ...) do
		for key, value in pairs((select(index, ...))) do
			object[key] = value
		end
	end
	return object
end
function CreateFromMixins(...) return Mixin({}, ...) end
-- Either a table, the name of its method and the hook, or the name of a global function and the
-- hook, as the client takes both.
function hooksecurefunc(target, method, hook)
	if type(target) == "string" then
		target, method, hook = _G, target, method
	end
	local original = target[method]
	target[method] = function(...)
		local results = { original(...) }
		hook(...)
		return unpack(results)
	end
end
-- The client's protected call, used by the callback library. Unlike the client's, an error
-- is not swallowed here: a test should see it.
function securecallfunction(target, ...)
	if type(target) == "table" then
		local name = ...
		return target[name](target, select(2, ...))
	end
	return target(...)
end
function print(...)
	local parts = {}
	for index = 1, select("#", ...) do
		parts[#parts + 1] = tostring((select(index, ...)))
	end
	local line = table.concat(parts, " ")
	WOW_STUB.chat[#WOW_STUB.chat + 1] = line
	WOW_STUB.log[#WOW_STUB.log + 1] = line
end
SlashCmdList = {}
-- What the client calls when a link in chat is clicked. It knows its own kinds of link; an add-on
-- hooks this for a kind of its own.
function SetItemRef(link)
	WOW_STUB.linksFollowed = WOW_STUB.linksFollowed or {}
	WOW_STUB.linksFollowed[#WOW_STUB.linksFollowed + 1] = link
end
-- The client's list of the windows that close on Escape, by name or by frame.
UISpecialFrames = {}
