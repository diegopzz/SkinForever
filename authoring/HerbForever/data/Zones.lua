-- GENERATED FILE: do not edit by hand. Produced by tools/build_nodes.py for Herb Forever 1.0.2.
-- Where each node stands, the skill it takes and what gathering it gives: players' own counts as
-- Wowhead's WoW Forever database keeps them, every object of a node's, with what the table the
-- GatherLite add-on ships (MIT) adds; where no page was read, pfQuest (MIT) and the classic
-- database of cMaNGOS (GPL-3.0). Map IDs and names: WoW Forever client tables, build
-- 1.60.1.70205. See THIRD_PARTY_NOTICES.md.
local ADDON, ns = ...
-- Names straight from the client tables. Used only if a later client renumbers a map:
-- the add-on then re-matches the zone by the name it shows in the current locale.
ns.ZoneNames = {
	[1411] = { enUS = "Durotar", deDE = "Durotar", esES = "Durotar", esMX = "Durotar", frFR = "Durotar", itIT = "Durotar", koKR = "듀로타", ptBR = "Durotar", ruRU = "Дуротар", zhCN = "杜隆塔尔", zhTW = "杜洛塔" },
	[1412] = { enUS = "Mulgore", deDE = "Mulgore", esES = "Mulgore", esMX = "Mulgore", frFR = "Mulgore", itIT = "Mulgore", koKR = "멀고어", ptBR = "Mulgore", ruRU = "Мулгор", zhCN = "莫高雷", zhTW = "莫高雷" },
	[1413] = { enUS = "The Barrens", deDE = "Brachland", esES = "Los Baldíos", esMX = "Los Baldíos", frFR = "Les Tarides", itIT = "The Barrens", koKR = "불모의 땅", ptBR = "Sertões", ruRU = "Степи", zhCN = "贫瘠之地", zhTW = "貧瘠之地" },
	[1416] = { enUS = "Alterac Mountains", deDE = "Alteracgebirge", esES = "Montañas de Alterac", esMX = "Montañas de Alterac", frFR = "Montagnes d'Alterac", itIT = "Montagne d'Alterac", koKR = "알터랙 산맥", ptBR = "Montanhas de Alterac", ruRU = "Альтеракские горы", zhCN = "奥特兰克山脉", zhTW = "奧特蘭克山脈" },
	[1417] = { enUS = "Arathi Highlands", deDE = "Arathihochland", esES = "Tierras Altas de Arathi", esMX = "Tierras Altas de Arathi", frFR = "Hautes-terres d'Arathi", itIT = "Altopiani d'Arathi", koKR = "아라시 고원", ptBR = "Planalto Arathi", ruRU = "Нагорье Арати", zhCN = "阿拉希高地", zhTW = "阿拉希高地" },
	[1418] = { enUS = "Badlands", deDE = "Ödland", esES = "Tierras Inhóspitas", esMX = "Tierras Inhóspitas", frFR = "Terres ingrates (Badlands)", itIT = "Maleterre", koKR = "황야의 땅", ptBR = "Ermos", ruRU = "Бесплодные земли", zhCN = "荒芜之地", zhTW = "荒蕪之地" },
	[1419] = { enUS = "Blasted Lands", deDE = "Verwüstete Lande", esES = "Las Tierras Devastadas", esMX = "Las Tierras Devastadas", frFR = "Terres foudroyées", itIT = "Terre Devastate", koKR = "저주받은 땅", ptBR = "Barreira do Inferno", ruRU = "Выжженные земли", zhCN = "诅咒之地", zhTW = "詛咒之地" },
	[1420] = { enUS = "Tirisfal Glades", deDE = "Tirisfal", esES = "Claros de Tirisfal", esMX = "Claros de Tirisfal", frFR = "Clairières de Tirisfal", itIT = "Radure di Tirisfal", koKR = "티리스팔 숲", ptBR = "Clareiras de Tirisfal", ruRU = "Тирисфальские леса", zhCN = "提瑞斯法林地", zhTW = "提里斯法林地" },
	[1421] = { enUS = "Silverpine Forest", deDE = "Silberwald", esES = "Bosque de Argénteos", esMX = "Bosque de Argénteos", frFR = "Forêt des Pins argentés (Silverpine Forest)", itIT = "Selva Pinargento", koKR = "은빛소나무 숲", ptBR = "Floresta de Pinhaprata", ruRU = "Серебряный бор", zhCN = "银松森林", zhTW = "銀松森林" },
	[1422] = { enUS = "Western Plaguelands", deDE = "Westliche Pestländer", esES = "Tierras de la Peste del Oeste", esMX = "Tierras de la Peste del Oeste", frFR = "Maleterres de l’ouest", itIT = "Terre Infette Occidentali", koKR = "서부 역병지대", ptBR = "Terras Pestilentas Ocidentais", ruRU = "Западные Чумные земли", zhCN = "西瘟疫之地", zhTW = "西瘟疫之地" },
	[1423] = { enUS = "Eastern Plaguelands", deDE = "Östliche Pestländer", esES = "Tierras de la Peste del Este", esMX = "Tierras de la Peste del Este", frFR = "Maleterres de l'est (Eastern Plaguelands)", itIT = "Terre Infette Orientali", koKR = "동부 역병지대", ptBR = "Terras Pestilentas Orientais", ruRU = "Восточные Чумные земли", zhCN = "东瘟疫之地", zhTW = "東瘟疫之地" },
	[1424] = { enUS = "Hillsbrad Foothills", deDE = "Vorgebirge von Hillsbrad", esES = "Laderas de Trabalomas", esMX = "Laderas de Trabalomas", frFR = "Contreforts de Hautebrande", itIT = "Alture di Colletorto", koKR = "힐스브래드 구릉지", ptBR = "Contraforte de Eira dos Montes", ruRU = "Предгорья Хилсбрада", zhCN = "希尔斯布莱德丘陵", zhTW = "希爾斯布萊德丘陵" },
	[1425] = { enUS = "The Hinterlands", deDE = "Hinterland", esES = "Tierras del Interior", esMX = "Tierras del Interior", frFR = "Les Hinterlands", itIT = "Entroterre", koKR = "동부 내륙지", ptBR = "Terras Agrestes", ruRU = "Внутренние земли", zhCN = "辛特兰", zhTW = "辛特蘭" },
	[1426] = { enUS = "Dun Morogh", deDE = "Dun Morogh", esES = "Dun Morogh", esMX = "Dun Morogh", frFR = "Dun Morogh", itIT = "Dun Morogh", koKR = "던 모로", ptBR = "Dun Morogh", ruRU = "Дун Морог", zhCN = "丹莫罗", zhTW = "丹莫洛" },
	[1427] = { enUS = "Searing Gorge", deDE = "Sengende Schlucht", esES = "La Garganta de Fuego", esMX = "La Garganta de Fuego", frFR = "Gorge des Vents brûlants", itIT = "Gorgia Rovente", koKR = "이글거리는 협곡", ptBR = "Garganta Abrasadora", ruRU = "Тлеющее ущелье", zhCN = "灼热峡谷", zhTW = "灼熱峽谷" },
	[1428] = { enUS = "Burning Steppes", deDE = "Brennende Steppe", esES = "Las Estepas Ardientes", esMX = "Las Estepas Ardientes", frFR = "Steppes ardentes", itIT = "Steppe Ardenti", koKR = "불타는 평원", ptBR = "Estepes Ardentes", ruRU = "Пылающие степи", zhCN = "燃烧平原", zhTW = "燃燒平原" },
	[1429] = { enUS = "Elwynn Forest", deDE = "Wald von Elwynn", esES = "Bosque de Elwynn", esMX = "Bosque de Elwynn", frFR = "Forêt d'Elwynn", itIT = "Foresta di Elwynn", koKR = "엘윈 숲", ptBR = "Floresta de Elwynn", ruRU = "Элвиннский лес", zhCN = "艾尔文森林", zhTW = "艾爾文森林" },
	[1431] = { enUS = "Duskwood", deDE = "Dämmerwald", esES = "Bosque del Ocaso", esMX = "Bosque del Ocaso", frFR = "Bois de la Pénombre (Duskwood)", itIT = "Boscovespro", koKR = "그늘숲", ptBR = "Floresta do Crepúsculo", ruRU = "Сумеречный лес", zhCN = "暮色森林", zhTW = "暮色森林" },
	[1432] = { enUS = "Loch Modan", deDE = "Loch Modan", esES = "Loch Modan", esMX = "Loch Modan", frFR = "Loch Modan", itIT = "Loch Modan", koKR = "모단 호수", ptBR = "Loch Modan", ruRU = "Лок Модан", zhCN = "洛克莫丹", zhTW = "洛克莫丹" },
	[1433] = { enUS = "Redridge Mountains", deDE = "Rotkammgebirge", esES = "Montañas Crestagrana", esMX = "Montañas Crestagrana", frFR = "Les Carmines", itIT = "Montagne Crestarossa", koKR = "붉은마루 산맥", ptBR = "Montanhas Cristarrubra", ruRU = "Красногорье", zhCN = "赤脊山", zhTW = "赤脊山" },
	[1434] = { enUS = "Stranglethorn Vale", deDE = "Schlingendorntal", esES = "Vega de Tuercespina", esMX = "Vega de Tuercespina", frFR = "Vallée de Strangleronce", itIT = "Stranglethorn Vale", koKR = "가시덤불 골짜기", ptBR = "Selva do Espinhaço", ruRU = "Тернистая долина", zhCN = "荆棘谷", zhTW = "荊棘谷" },
	[1435] = { enUS = "Swamp of Sorrows", deDE = "Sümpfe des Elends", esES = "Pantano de las Penas", esMX = "Pantano de las Penas", frFR = "Marais des Chagrins", itIT = "Palude del Dolore", koKR = "슬픔의 늪", ptBR = "Pântano das Mágoas", ruRU = "Болото Печали", zhCN = "悲伤沼泽", zhTW = "悲傷沼澤" },
	[1436] = { enUS = "Westfall", deDE = "Westfall", esES = "Páramos de Poniente", esMX = "Páramos de Poniente", frFR = "Marche de l'Ouest (Westfall)", itIT = "Marche Occidentali", koKR = "서부 몰락지대", ptBR = "Cerro Oeste", ruRU = "Западный Край", zhCN = "西部荒野", zhTW = "西部荒野" },
	[1437] = { enUS = "Wetlands", deDE = "Sumpfland", esES = "Los Humedales", esMX = "Los Humedales", frFR = "Les Paluns (Wetlands)", itIT = "Paludi Grigie", koKR = "저습지", ptBR = "Pantanal", ruRU = "Болотина", zhCN = "湿地", zhTW = "濕地" },
	[1438] = { enUS = "Teldrassil", deDE = "Teldrassil", esES = "Teldrassil", esMX = "Teldrassil", frFR = "Teldrassil", itIT = "Teldrassil", koKR = "텔드랏실", ptBR = "Teldrassil", ruRU = "Тельдрассил", zhCN = "泰达希尔", zhTW = "泰達希爾" },
	[1439] = { enUS = "Darkshore", deDE = "Dunkelküste", esES = "Costa Oscura", esMX = "Costa Oscura", frFR = "Sombrivage (Darkshore)", itIT = "Rivafosca", koKR = "어둠의 해안", ptBR = "Costa Negra", ruRU = "Темные берега", zhCN = "黑海岸", zhTW = "黑海岸" },
	[1440] = { enUS = "Ashenvale", deDE = "Ashenvale", esES = "Vallefresno", esMX = "Vallefresno", frFR = "Ashenvale", itIT = "Valtetra", koKR = "잿빛 골짜기", ptBR = "Vale Gris", ruRU = "Ясеневый лес", zhCN = "灰谷", zhTW = "梣谷" },
	[1441] = { enUS = "Thousand Needles", deDE = "Tausend Nadeln", esES = "Las Mil Agujas", esMX = "Las Mil Agujas", frFR = "Mille pointes", itIT = "Millepicchi", koKR = "버섯구름 봉우리", ptBR = "Mil Agulhas", ruRU = "Тысяча Игл", zhCN = "千针石林", zhTW = "千針石林" },
	[1442] = { enUS = "Stonetalon Mountains", deDE = "Steinkrallengebirge", esES = "Sierra Espolón", esMX = "Sierra Espolón", frFR = "Les Serres-Rocheuses", itIT = "Vette di Petrartiglio", koKR = "돌발톱 산맥", ptBR = "Cordilheira das Torres de Pedra", ruRU = "Когтистые горы", zhCN = "石爪山脉", zhTW = "石爪山脈" },
	[1443] = { enUS = "Desolace", deDE = "Desolace", esES = "Desolace", esMX = "Desolace", frFR = "Désolace", itIT = "Desolanda", koKR = "잊혀진 땅", ptBR = "Desolação", ruRU = "Пустоши", zhCN = "凄凉之地", zhTW = "淒涼之地" },
	[1444] = { enUS = "Feralas", deDE = "Feralas", esES = "Feralas", esMX = "Feralas", frFR = "Feralas", itIT = "Feralas", koKR = "페랄라스", ptBR = "Feralas", ruRU = "Фералас", zhCN = "菲拉斯", zhTW = "菲拉斯" },
	[1445] = { enUS = "Dustwallow Marsh", deDE = "Marschen von Dustwallow", esES = "Marjal Revolcafango", esMX = "Marjal Revolcafango", frFR = "Marécage d'Âprefange", itIT = "Acquemorte", koKR = "먼지진흙 습지대", ptBR = "Pântano Vadeoso", ruRU = "Пылевые топи", zhCN = "尘泥沼泽", zhTW = "塵泥沼澤" },
	[1446] = { enUS = "Tanaris", deDE = "Tanaris", esES = "Tanaris", esMX = "Tanaris", frFR = "Tanaris", itIT = "Tanaris", koKR = "타나리스", ptBR = "Tanaris", ruRU = "Танарис", zhCN = "塔纳利斯", zhTW = "塔納利斯" },
	[1447] = { enUS = "Azshara", deDE = "Azshara", esES = "Azshara", esMX = "Azshara", frFR = "Azshara", itIT = "Azshara", koKR = "아즈샤라", ptBR = "Azshara", ruRU = "Азшара", zhCN = "艾萨拉", zhTW = "艾薩拉" },
	[1448] = { enUS = "Felwood", deDE = "Teufelswald", esES = "Frondavil", esMX = "Frondavil", frFR = "Gangrebois (Felwood)", itIT = "Vilbosco", koKR = "악령의 숲", ptBR = "Selva Maleva", ruRU = "Оскверненный лес", zhCN = "费伍德森林", zhTW = "費伍德森林" },
	[1449] = { enUS = "Un'Goro Crater", deDE = "Un'Goro-Krater", esES = "Cráter de Un'Goro", esMX = "Cráter de Un'Goro", frFR = "Cratère d'Un'Goro", itIT = "Cratere di Un'Goro", koKR = "운고로 분화구", ptBR = "Cratera Un'Goro", ruRU = "Кратер Ун'Горо", zhCN = "安戈洛环形山", zhTW = "安戈洛環形山" },
	[1451] = { enUS = "Silithus", deDE = "Silithus", esES = "Silithus", esMX = "Silithus", frFR = "Silithus", itIT = "Silitus", koKR = "실리더스", ptBR = "Silithus", ruRU = "Силитус", zhCN = "希利苏斯", zhTW = "希利蘇斯" },
	[1452] = { enUS = "Winterspring", deDE = "Winterspring", esES = "Cuna del Invierno", esMX = "Cuna del Invierno", frFR = "Berceau-de-l’Hiver", itIT = "Fontefredda", koKR = "여명의 설원", ptBR = "Hibérnia", ruRU = "Зимние Ключи", zhCN = "冬泉谷", zhTW = "冬泉谷" },
	[1453] = { enUS = "Stormwind City", deDE = "Stormwind", esES = "Ciudad de Ventormenta", esMX = "Ciudad de Ventormenta", frFR = "Cité de Stormwind", itIT = "Roccavento", koKR = "스톰윈드", ptBR = "Ventobravo", ruRU = "Штормград", zhCN = "暴风城", zhTW = "暴風城" },
	[1454] = { enUS = "Orgrimmar", deDE = "Orgrimmar", esES = "Orgrimmar", esMX = "Orgrimmar", frFR = "Orgrimmar", itIT = "Orgrimmar", koKR = "오그리마", ptBR = "Orgrimmar", ruRU = "Оргриммар", zhCN = "奥格瑞玛", zhTW = "奧格瑪" },
	[1455] = { enUS = "Ironforge", deDE = "Ironforge", esES = "Forjaz", esMX = "Forjaz", frFR = "Ironforge", itIT = "Forgiardente", koKR = "아이언포지", ptBR = "Altaforja", ruRU = "Стальгорн", zhCN = "铁炉堡", zhTW = "鐵爐堡" },
	[1456] = { enUS = "Thunder Bluff", deDE = "Thunder Bluff", esES = "Cima del Trueno", esMX = "Cima del Trueno", frFR = "Thunder Bluff", itIT = "Picco del Tuono", koKR = "썬더 블러프", ptBR = "Penhasco do Trovão", ruRU = "Громовой Утес", zhCN = "雷霆崖", zhTW = "雷霆崖" },
	[1457] = { enUS = "Darnassus", deDE = "Darnassus", esES = "Darnassus", esMX = "Darnassus", frFR = "Darnassus", itIT = "Darnassus", koKR = "다르나서스", ptBR = "Darnassus", ruRU = "Дарнасс", zhCN = "达纳苏斯", zhTW = "達納蘇斯" },
	[1458] = { enUS = "Undercity", deDE = "Undercity", esES = "Entrañas", esMX = "Entrañas", frFR = "Undercity", itIT = "Sepulcra", koKR = "언더시티", ptBR = "Cidade Baixa", ruRU = "Подгород", zhCN = "幽暗城", zhTW = "幽暗城" },
	[2482] = { enUS = "Mount Hyjal", deDE = "Hyjal", esES = "Monte Hyjal", esMX = "Monte Hyjal", frFR = "Mont Hyjal", itIT = "Mount Hyjal", koKR = "하이잘 산", ptBR = "Monte Hyjal", ruRU = "Гора Хиджал", zhCN = "海加尔山", zhTW = "海加爾山" },
	[2521] = { enUS = "Zephras Isle", deDE = "Die Insel Zephras", esES = "Isla de Zephras", esMX = "Isla Zephras", frFR = "Île de Zéphras", itIT = "Zephras Isle", koKR = "제프라스 섬", ptBR = "Ilha de Zefras", ruRU = "Остров Зефрис", zhCN = "泽风岛", zhTW = "微風島" },
	[2548] = { enUS = "Riverglades", deDE = "Flusslande", esES = "Clarofluvial", esMX = "Claros del Río", frFR = "Rives Claires", itIT = "Valle di Norlanda", koKR = "강물터", ptBR = "Sendas do Rio", ruRU = "Лесоречье", zhCN = "河林", zhTW = "大河林地" },
	[2652] = { enUS = "Shen'dralas", deDE = "Shen'dralas", esES = "Shen'dralas", esMX = "Shen'dralas", frFR = "Shen’dralas", itIT = "Valle delle Ossa", koKR = "셴드랄라스", ptBR = "Shen'dralas", ruRU = "Шен'дралас", zhCN = "辛德拉", zhTW = "申德拉斯" },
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
