-- GENERATED FILE: do not edit by hand. Produced by tools/build_data.py from Skinning Forever 2.5.5.
-- Creature metadata: cMaNGOS classic-db (GPL-3.0). Spawn coordinates: pfQuest (MIT).
-- Map IDs and names: WoW Forever client tables, build 1.60.1.70205. See THIRD_PARTY_NOTICES.md.
-- Skinnable creatures, and what a skin of each gives with how likely each result is: Skin to Win
-- (MIT License, Copyright (c) 2026 T-ayy-lor), from Wowhead's WoW Forever database.
-- Spawn points: pfQuest's own tables as they stand today. Models and ranks of the
-- added creatures: the classic creature table of cMaNGOS. See THIRD_PARTY_NOTICES.md.
-- Spawn points of the creatures whose pages were read in Wowhead's database for WoW Forever:
-- in the zones new in Forever, where else no point of theirs stood, and in the capital cities.
-- What a skin gives where the creature's page was read: the list for its Skinning tab,
-- the counts Skin to Win's tables are built from, as they stand today.

local ADDON, ns = ...
-- Names straight from the client tables. Used only if a later client renumbers a map:
-- the add-on then re-matches the zone by the name it shows in the current locale.
ns.ZoneNames = {
	[1411] = { enUS = "Durotar", esES = "Durotar", deDE = "Durotar", frFR = "Durotar", ptBR = "Durotar", itIT = "Durotar", ruRU = "Дуротар", esMX = "Durotar", zhCN = "杜隆塔尔", zhTW = "杜洛塔", koKR = "듀로타" },
	[1412] = { enUS = "Mulgore", esES = "Mulgore", deDE = "Mulgore", frFR = "Mulgore", ptBR = "Mulgore", itIT = "Mulgore", ruRU = "Мулгор", esMX = "Mulgore", zhCN = "莫高雷", zhTW = "莫高雷", koKR = "멀고어" },
	[1413] = { enUS = "The Barrens", esES = "Los Baldíos", deDE = "Brachland", frFR = "Les Tarides", ptBR = "Sertões", itIT = "The Barrens", ruRU = "Степи", esMX = "Los Baldíos", zhCN = "贫瘠之地", zhTW = "貧瘠之地", koKR = "불모의 땅" },
	[1416] = { enUS = "Alterac Mountains", esES = "Montañas de Alterac", deDE = "Alteracgebirge", frFR = "Montagnes d'Alterac", ptBR = "Montanhas de Alterac", itIT = "Montagne d'Alterac", ruRU = "Альтеракские горы", esMX = "Montañas de Alterac", zhCN = "奥特兰克山脉", zhTW = "奧特蘭克山脈", koKR = "알터랙 산맥" },
	[1417] = { enUS = "Arathi Highlands", esES = "Tierras Altas de Arathi", deDE = "Arathihochland", frFR = "Hautes-terres d'Arathi", ptBR = "Planalto Arathi", itIT = "Altopiani d'Arathi", ruRU = "Нагорье Арати", esMX = "Tierras Altas de Arathi", zhCN = "阿拉希高地", zhTW = "阿拉希高地", koKR = "아라시 고원" },
	[1418] = { enUS = "Badlands", esES = "Tierras Inhóspitas", deDE = "Ödland", frFR = "Terres ingrates (Badlands)", ptBR = "Ermos", itIT = "Maleterre", ruRU = "Бесплодные земли", esMX = "Tierras Inhóspitas", zhCN = "荒芜之地", zhTW = "荒蕪之地", koKR = "황야의 땅" },
	[1419] = { enUS = "Blasted Lands", esES = "Las Tierras Devastadas", deDE = "Verwüstete Lande", frFR = "Terres foudroyées", ptBR = "Barreira do Inferno", itIT = "Terre Devastate", ruRU = "Выжженные земли", esMX = "Las Tierras Devastadas", zhCN = "诅咒之地", zhTW = "詛咒之地", koKR = "저주받은 땅" },
	[1420] = { enUS = "Tirisfal Glades", esES = "Claros de Tirisfal", deDE = "Tirisfal", frFR = "Clairières de Tirisfal", ptBR = "Clareiras de Tirisfal", itIT = "Radure di Tirisfal", ruRU = "Тирисфальские леса", esMX = "Claros de Tirisfal", zhCN = "提瑞斯法林地", zhTW = "提里斯法林地", koKR = "티리스팔 숲" },
	[1421] = { enUS = "Silverpine Forest", esES = "Bosque de Argénteos", deDE = "Silberwald", frFR = "Forêt des Pins argentés (Silverpine Forest)", ptBR = "Floresta de Pinhaprata", itIT = "Selva Pinargento", ruRU = "Серебряный бор", esMX = "Bosque de Argénteos", zhCN = "银松森林", zhTW = "銀松森林", koKR = "은빛소나무 숲" },
	[1422] = { enUS = "Western Plaguelands", esES = "Tierras de la Peste del Oeste", deDE = "Westliche Pestländer", frFR = "Maleterres de l’ouest", ptBR = "Terras Pestilentas Ocidentais", itIT = "Terre Infette Occidentali", ruRU = "Западные Чумные земли", esMX = "Tierras de la Peste del Oeste", zhCN = "西瘟疫之地", zhTW = "西瘟疫之地", koKR = "서부 역병지대" },
	[1423] = { enUS = "Eastern Plaguelands", esES = "Tierras de la Peste del Este", deDE = "Östliche Pestländer", frFR = "Maleterres de l'est (Eastern Plaguelands)", ptBR = "Terras Pestilentas Orientais", itIT = "Terre Infette Orientali", ruRU = "Восточные Чумные земли", esMX = "Tierras de la Peste del Este", zhCN = "东瘟疫之地", zhTW = "東瘟疫之地", koKR = "동부 역병지대" },
	[1424] = { enUS = "Hillsbrad Foothills", esES = "Laderas de Trabalomas", deDE = "Vorgebirge von Hillsbrad", frFR = "Contreforts de Hautebrande", ptBR = "Contraforte de Eira dos Montes", itIT = "Alture di Colletorto", ruRU = "Предгорья Хилсбрада", esMX = "Laderas de Trabalomas", zhCN = "希尔斯布莱德丘陵", zhTW = "希爾斯布萊德丘陵", koKR = "힐스브래드 구릉지" },
	[1425] = { enUS = "The Hinterlands", esES = "Tierras del Interior", deDE = "Hinterland", frFR = "Les Hinterlands", ptBR = "Terras Agrestes", itIT = "Entroterre", ruRU = "Внутренние земли", esMX = "Tierras del Interior", zhCN = "辛特兰", zhTW = "辛特蘭", koKR = "동부 내륙지" },
	[1426] = { enUS = "Dun Morogh", esES = "Dun Morogh", deDE = "Dun Morogh", frFR = "Dun Morogh", ptBR = "Dun Morogh", itIT = "Dun Morogh", ruRU = "Дун Морог", esMX = "Dun Morogh", zhCN = "丹莫罗", zhTW = "丹莫洛", koKR = "던 모로" },
	[1427] = { enUS = "Searing Gorge", esES = "La Garganta de Fuego", deDE = "Sengende Schlucht", frFR = "Gorge des Vents brûlants", ptBR = "Garganta Abrasadora", itIT = "Gorgia Rovente", ruRU = "Тлеющее ущелье", esMX = "La Garganta de Fuego", zhCN = "灼热峡谷", zhTW = "灼熱峽谷", koKR = "이글거리는 협곡" },
	[1428] = { enUS = "Burning Steppes", esES = "Las Estepas Ardientes", deDE = "Brennende Steppe", frFR = "Steppes ardentes", ptBR = "Estepes Ardentes", itIT = "Steppe Ardenti", ruRU = "Пылающие степи", esMX = "Las Estepas Ardientes", zhCN = "燃烧平原", zhTW = "燃燒平原", koKR = "불타는 평원" },
	[1429] = { enUS = "Elwynn Forest", esES = "Bosque de Elwynn", deDE = "Wald von Elwynn", frFR = "Forêt d'Elwynn", ptBR = "Floresta de Elwynn", itIT = "Foresta di Elwynn", ruRU = "Элвиннский лес", esMX = "Bosque de Elwynn", zhCN = "艾尔文森林", zhTW = "艾爾文森林", koKR = "엘윈 숲" },
	[1431] = { enUS = "Duskwood", esES = "Bosque del Ocaso", deDE = "Dämmerwald", frFR = "Bois de la Pénombre (Duskwood)", ptBR = "Floresta do Crepúsculo", itIT = "Boscovespro", ruRU = "Сумеречный лес", esMX = "Bosque del Ocaso", zhCN = "暮色森林", zhTW = "暮色森林", koKR = "그늘숲" },
	[1432] = { enUS = "Loch Modan", esES = "Loch Modan", deDE = "Loch Modan", frFR = "Loch Modan", ptBR = "Loch Modan", itIT = "Loch Modan", ruRU = "Лок Модан", esMX = "Loch Modan", zhCN = "洛克莫丹", zhTW = "洛克莫丹", koKR = "모단 호수" },
	[1433] = { enUS = "Redridge Mountains", esES = "Montañas Crestagrana", deDE = "Rotkammgebirge", frFR = "Les Carmines", ptBR = "Montanhas Cristarrubra", itIT = "Montagne Crestarossa", ruRU = "Красногорье", esMX = "Montañas Crestagrana", zhCN = "赤脊山", zhTW = "赤脊山", koKR = "붉은마루 산맥" },
	[1434] = { enUS = "Stranglethorn Vale", esES = "Vega de Tuercespina", deDE = "Schlingendorntal", frFR = "Vallée de Strangleronce", ptBR = "Selva do Espinhaço", itIT = "Stranglethorn Vale", ruRU = "Тернистая долина", esMX = "Vega de Tuercespina", zhCN = "荆棘谷", zhTW = "荊棘谷", koKR = "가시덤불 골짜기" },
	[1435] = { enUS = "Swamp of Sorrows", esES = "Pantano de las Penas", deDE = "Sümpfe des Elends", frFR = "Marais des Chagrins", ptBR = "Pântano das Mágoas", itIT = "Palude del Dolore", ruRU = "Болото Печали", esMX = "Pantano de las Penas", zhCN = "悲伤沼泽", zhTW = "悲傷沼澤", koKR = "슬픔의 늪" },
	[1436] = { enUS = "Westfall", esES = "Páramos de Poniente", deDE = "Westfall", frFR = "Marche de l'Ouest (Westfall)", ptBR = "Cerro Oeste", itIT = "Marche Occidentali", ruRU = "Западный Край", esMX = "Páramos de Poniente", zhCN = "西部荒野", zhTW = "西部荒野", koKR = "서부 몰락지대" },
	[1437] = { enUS = "Wetlands", esES = "Los Humedales", deDE = "Sumpfland", frFR = "Les Paluns (Wetlands)", ptBR = "Pantanal", itIT = "Paludi Grigie", ruRU = "Болотина", esMX = "Los Humedales", zhCN = "湿地", zhTW = "濕地", koKR = "저습지" },
	[1438] = { enUS = "Teldrassil", esES = "Teldrassil", deDE = "Teldrassil", frFR = "Teldrassil", ptBR = "Teldrassil", itIT = "Teldrassil", ruRU = "Тельдрассил", esMX = "Teldrassil", zhCN = "泰达希尔", zhTW = "泰達希爾", koKR = "텔드랏실" },
	[1439] = { enUS = "Darkshore", esES = "Costa Oscura", deDE = "Dunkelküste", frFR = "Sombrivage (Darkshore)", ptBR = "Costa Negra", itIT = "Rivafosca", ruRU = "Темные берега", esMX = "Costa Oscura", zhCN = "黑海岸", zhTW = "黑海岸", koKR = "어둠의 해안" },
	[1440] = { enUS = "Ashenvale", esES = "Vallefresno", deDE = "Ashenvale", frFR = "Ashenvale", ptBR = "Vale Gris", itIT = "Valtetra", ruRU = "Ясеневый лес", esMX = "Vallefresno", zhCN = "灰谷", zhTW = "梣谷", koKR = "잿빛 골짜기" },
	[1441] = { enUS = "Thousand Needles", esES = "Las Mil Agujas", deDE = "Tausend Nadeln", frFR = "Mille pointes", ptBR = "Mil Agulhas", itIT = "Millepicchi", ruRU = "Тысяча Игл", esMX = "Las Mil Agujas", zhCN = "千针石林", zhTW = "千針石林", koKR = "버섯구름 봉우리" },
	[1442] = { enUS = "Stonetalon Mountains", esES = "Sierra Espolón", deDE = "Steinkrallengebirge", frFR = "Les Serres-Rocheuses", ptBR = "Cordilheira das Torres de Pedra", itIT = "Vette di Petrartiglio", ruRU = "Когтистые горы", esMX = "Sierra Espolón", zhCN = "石爪山脉", zhTW = "石爪山脈", koKR = "돌발톱 산맥" },
	[1443] = { enUS = "Desolace", esES = "Desolace", deDE = "Desolace", frFR = "Désolace", ptBR = "Desolação", itIT = "Desolanda", ruRU = "Пустоши", esMX = "Desolace", zhCN = "凄凉之地", zhTW = "淒涼之地", koKR = "잊혀진 땅" },
	[1444] = { enUS = "Feralas", esES = "Feralas", deDE = "Feralas", frFR = "Feralas", ptBR = "Feralas", itIT = "Feralas", ruRU = "Фералас", esMX = "Feralas", zhCN = "菲拉斯", zhTW = "菲拉斯", koKR = "페랄라스" },
	[1445] = { enUS = "Dustwallow Marsh", esES = "Marjal Revolcafango", deDE = "Marschen von Dustwallow", frFR = "Marécage d'Âprefange", ptBR = "Pântano Vadeoso", itIT = "Acquemorte", ruRU = "Пылевые топи", esMX = "Marjal Revolcafango", zhCN = "尘泥沼泽", zhTW = "塵泥沼澤", koKR = "먼지진흙 습지대" },
	[1446] = { enUS = "Tanaris", esES = "Tanaris", deDE = "Tanaris", frFR = "Tanaris", ptBR = "Tanaris", itIT = "Tanaris", ruRU = "Танарис", esMX = "Tanaris", zhCN = "塔纳利斯", zhTW = "塔納利斯", koKR = "타나리스" },
	[1447] = { enUS = "Azshara", esES = "Azshara", deDE = "Azshara", frFR = "Azshara", ptBR = "Azshara", itIT = "Azshara", ruRU = "Азшара", esMX = "Azshara", zhCN = "艾萨拉", zhTW = "艾薩拉", koKR = "아즈샤라" },
	[1448] = { enUS = "Felwood", esES = "Frondavil", deDE = "Teufelswald", frFR = "Gangrebois (Felwood)", ptBR = "Selva Maleva", itIT = "Vilbosco", ruRU = "Оскверненный лес", esMX = "Frondavil", zhCN = "费伍德森林", zhTW = "費伍德森林", koKR = "악령의 숲" },
	[1449] = { enUS = "Un'Goro Crater", esES = "Cráter de Un'Goro", deDE = "Un'Goro-Krater", frFR = "Cratère d'Un'Goro", ptBR = "Cratera Un'Goro", itIT = "Cratere di Un'Goro", ruRU = "Кратер Ун'Горо", esMX = "Cráter de Un'Goro", zhCN = "安戈洛环形山", zhTW = "安戈洛環形山", koKR = "운고로 분화구" },
	[1450] = { enUS = "Moonglade", esES = "Claro de la Luna", deDE = "Moonglade", frFR = "Reflet-de-Lune", ptBR = "Clareira da Lua", itIT = "Radaluna", ruRU = "Лунная поляна", esMX = "Claro de la Luna", zhCN = "月光林地", zhTW = "月光林地", koKR = "달의 숲" },
	[1451] = { enUS = "Silithus", esES = "Silithus", deDE = "Silithus", frFR = "Silithus", ptBR = "Silithus", itIT = "Silitus", ruRU = "Силитус", esMX = "Silithus", zhCN = "希利苏斯", zhTW = "希利蘇斯", koKR = "실리더스" },
	[1452] = { enUS = "Winterspring", esES = "Cuna del Invierno", deDE = "Winterspring", frFR = "Berceau-de-l’Hiver", ptBR = "Hibérnia", itIT = "Fontefredda", ruRU = "Зимние Ключи", esMX = "Cuna del Invierno", zhCN = "冬泉谷", zhTW = "冬泉谷", koKR = "여명의 설원" },
	[1453] = { enUS = "Stormwind City", esES = "Ciudad de Ventormenta", deDE = "Stormwind", frFR = "Cité de Stormwind", ptBR = "Ventobravo", itIT = "Roccavento", ruRU = "Штормград", esMX = "Ciudad de Ventormenta", zhCN = "暴风城", zhTW = "暴風城", koKR = "스톰윈드" },
	[1454] = { enUS = "Orgrimmar", esES = "Orgrimmar", deDE = "Orgrimmar", frFR = "Orgrimmar", ptBR = "Orgrimmar", itIT = "Orgrimmar", ruRU = "Оргриммар", esMX = "Orgrimmar", zhCN = "奥格瑞玛", zhTW = "奧格瑪", koKR = "오그리마" },
	[1455] = { enUS = "Ironforge", esES = "Forjaz", deDE = "Ironforge", frFR = "Ironforge", ptBR = "Altaforja", itIT = "Forgiardente", ruRU = "Стальгорн", esMX = "Forjaz", zhCN = "铁炉堡", zhTW = "鐵爐堡", koKR = "아이언포지" },
	[1456] = { enUS = "Thunder Bluff", esES = "Cima del Trueno", deDE = "Thunder Bluff", frFR = "Thunder Bluff", ptBR = "Penhasco do Trovão", itIT = "Picco del Tuono", ruRU = "Громовой Утес", esMX = "Cima del Trueno", zhCN = "雷霆崖", zhTW = "雷霆崖", koKR = "썬더 블러프" },
	[1457] = { enUS = "Darnassus", esES = "Darnassus", deDE = "Darnassus", frFR = "Darnassus", ptBR = "Darnassus", itIT = "Darnassus", ruRU = "Дарнасс", esMX = "Darnassus", zhCN = "达纳苏斯", zhTW = "達納蘇斯", koKR = "다르나서스" },
	[1458] = { enUS = "Undercity", esES = "Entrañas", deDE = "Undercity", frFR = "Undercity", ptBR = "Cidade Baixa", itIT = "Sepulcra", ruRU = "Подгород", esMX = "Entrañas", zhCN = "幽暗城", zhTW = "幽暗城", koKR = "언더시티" },
	[1459] = { enUS = "Alterac Valley", esES = "Valle de Alterac", deDE = "Alteractal", frFR = "Vallée d'Alterac", ptBR = "Vale Alterac", itIT = "Valle d'Alterac", ruRU = "Альтеракская долина", esMX = "Valle de Alterac", zhCN = "奥特兰克山谷", zhTW = "奧特蘭克山谷", koKR = "알터랙 계곡" },
	[2482] = { enUS = "Mount Hyjal", esES = "Monte Hyjal", deDE = "Hyjal", frFR = "Mont Hyjal", ptBR = "Monte Hyjal", itIT = "Mount Hyjal", ruRU = "Гора Хиджал", esMX = "Monte Hyjal", zhCN = "海加尔山", zhTW = "海加爾山", koKR = "하이잘 산" },
	[2521] = { enUS = "Zephras Isle", esES = "Isla de Zephras", deDE = "Die Insel Zephras", frFR = "Île de Zéphras", ptBR = "Ilha de Zefras", itIT = "Zephras Isle", ruRU = "Остров Зефрис", esMX = "Isla Zephras", zhCN = "泽风岛", zhTW = "微風島", koKR = "제프라스 섬" },
	[2548] = { enUS = "Riverglades", esES = "Clarofluvial", deDE = "Flusslande", frFR = "Rives Claires", ptBR = "Sendas do Rio", itIT = "Valle di Norlanda", ruRU = "Лесоречье", esMX = "Claros del Río", zhCN = "河林", zhTW = "大河林地", koKR = "강물터" },
	[2652] = { enUS = "Shen'dralas", esES = "Shen'dralas", deDE = "Shen'dralas", frFR = "Shen’dralas", ptBR = "Shen'dralas", itIT = "Valle delle Ossa", ruRU = "Шен'дралас", esMX = "Shen'dralas", zhCN = "辛德拉", zhTW = "申德拉斯", koKR = "셴드랄라스" },
}

-- capitalMapID = { outdoorMapID, x, y }: where a route starts when you are in that city.
ns.CapitalExits = {
	[1457] = { 1438, 0.55, 0.83 }, -- Darnassus -> Teldrassil
	[1455] = { 1426, 0.54, 0.35 }, -- Ironforge -> Dun Morogh
	[1454] = { 1411, 0.52, 0.14 }, -- Orgrimmar -> Durotar
	[1453] = { 1429, 0.32, 0.5 }, -- Stormwind City -> Elwynn Forest
	[1456] = { 1412, 0.47, 0.6 }, -- Thunder Bluff -> Mulgore
	[1458] = { 1420, 0.62, 0.64 }, -- Undercity -> Tirisfal Glades
}
