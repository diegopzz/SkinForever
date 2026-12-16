-- The window a spot opens into: one row per creature with its model, level, skill and leather.
local ADDON, ns = ...

local L, C = ns.L, ns.C
local WIDTH, ROW_STEP, MAX_ROWS, MAX_BUILT = 500, 82, 5, 40
local frame

local function Row(index)
	local row = frame.rows[index]
	if row then
		return row
	end
	-- A button, so that a click on a beast can say where it lives.
	row = CreateFrame("Button", nil, frame.rowContainer)
	row:SetHeight(78)
	row:RegisterForClicks("LeftButtonUp")
	ns.Script(row, "OnClick", function(self)
		if self.creature then
			-- The window gives way to the map that the lookup opens.
			frame:Hide()
			ns.WhereIs(self.creature)
		end
	end)
	row:SetPoint("TOPLEFT", 0, -((index - 1) * ROW_STEP))
	row:SetPoint("TOPRIGHT", 0, -((index - 1) * ROW_STEP))

	local background = row:CreateTexture(nil, "BACKGROUND")
	background:SetAllPoints(row)
	background:SetColorTexture(0.12, 0.07, 0.02, 0.45)
	local model = CreateFrame("PlayerModel", nil, row)
	model:SetSize(62, 62)
	model:SetPoint("LEFT", 4, 0)
	row.model = model
	-- Shown whenever the model cannot be displayed, instead of leaving the space empty.
	local fallback = row:CreateTexture(nil, "ARTWORK")
	fallback:SetSize(44, 44)
	fallback:SetPoint("LEFT", 13, 0)
	fallback:SetTexture("Interface\\Icons\\INV_Misc_Pelt_Bear_03")
	row.fallback = fallback

	local function Line(anchor, offsetX, offsetY, template)
		local text = row:CreateFontString(nil, "OVERLAY", template)
		text:SetPoint("TOPLEFT", anchor, offsetX, offsetY)
		text:SetWidth(330)
		text:SetJustifyH("LEFT")
		return text
	end
	row.name = Line(model, 10, -7, "GameFontNormal")
	row.level = Line(row.name, 0, -4, "GameFontHighlightSmall")
	row.skinning = Line(row.level, 0, -2, "GameFontHighlightSmall")
	row.material = Line(row.skinning, 0, -2, "GameFontHighlightSmall")

	local separator = row:CreateTexture(nil, "ARTWORK")
	separator:SetPoint("BOTTOMLEFT", 4, 0)
	separator:SetPoint("BOTTOMRIGHT", -4, 0)
	separator:SetHeight(1)
	separator:SetColorTexture(0.82, 0.58, 0.10, 0.72)

	frame.rows[index] = row
	return row
end

local function FillRow(row, entry)
	local creature = entry.creature
	row.creature = creature
	local shown = false
	if creature.model and row.model.SetDisplayInfo then
		-- A display ID the client cannot render throws, which is caught and shown as an icon.
		shown = pcall(row.model.SetDisplayInfo, row.model, creature.model)
	end
	row.model:SetShown(shown)
	row.fallback:SetShown(not shown)

	local name = ns.CreatureName(creature)
	if creature.flags % 2 >= 1 then
		name = name .. " " .. C.gold .. "[" .. L.rare .. "]"
	end
	if math.floor(creature.flags / 2) % 2 >= 1 then
		name = name .. " " .. C.gold .. "[" .. L.elite .. "]"
	end
	row.name:SetText(C.white .. name .. "|r")
	row.level:SetText(C.white .. L.level .. " " .. ns.LevelText(creature) .. "|r")
	if creature.required then
		row.skinning:SetText(C.gold .. ns.SkillName() .. " " .. creature.required .. "|r   " .. ns.StatusText(creature, ns.skill))
		row.material:SetText(C.dim .. L.material .. ":|r " .. C.leather .. ns.SkinText(creature, 2) .. "|r")
	else
		row.skinning:SetText(ns.StatusText(creature, ns.skill))
		row.material:SetText(C.dim .. L.material .. ":|r " .. L.levelUnknown)
	end
end

local function Render()
	local spot = frame.spot
	local rows = spot and spot.rows or {}
	local count = #rows
	-- Collapsed, three rows fit in the window. Expanded, every row is built; the scroll frame
	-- shows MAX_ROWS of them at a time and the rest are reached by scrolling.
	local visible = frame.expanded and math.min(count, MAX_ROWS) or math.min(3, count)
	local built = frame.expanded and math.min(count, MAX_BUILT) or visible
	for index = 1, built do
		local row = Row(index)
		FillRow(row, rows[index])
		row:Show()
	end
	for index = built + 1, #frame.rows do
		frame.rows[index]:Hide()
	end

	frame.rowContainer:SetHeight(math.max(1, built * ROW_STEP))
	frame:SetHeight(math.max(430, 178 + visible * ROW_STEP))
	-- The scroll frame template keys its bar as "ScrollBar"; guard against a client that does not.
	local bar = frame.scrollFrame.ScrollBar or frame.scrollFrame.scrollBar
	if bar then
		bar:SetShown(built > visible)
	end
	frame.scrollFrame:SetVerticalScroll(0)

	local expands = count > 3
	frame.expandButton:SetShown(expands)
	if expands then
		frame.expandButton:SetText(frame.expanded and L.showLess or L.showAll:format(count))
	end
end

local function GetFrame()
	if frame then
		return frame
	end
	local f = CreateFrame("Frame", "SkinForeverDetails", UIParent, "BackdropTemplate")
	f:SetSize(WIDTH, 430)
	f:SetPoint("CENTER", UIParent, "CENTER", 0, 80)
	f:SetFrameStrata("DIALOG")
	f:SetToplevel(true)
	f:SetClampedToScreen(true)
	f:EnableMouse(true)
	f:SetMovable(true)
	f:RegisterForDrag("LeftButton")
	f:SetScript("OnDragStart", f.StartMoving)
	f:SetScript("OnDragStop", f.StopMovingOrSizing)
	f:SetBackdrop({
		bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background-Dark",
		edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
		tile = true, tileSize = 16, edgeSize = 16,
		insets = { left = 5, right = 5, top = 5, bottom = 5 },
	})
	f:SetBackdropColor(0.035, 0.025, 0.012, 0.97)
	f:SetBackdropBorderColor(0.88, 0.65, 0.18, 1)
	f:Hide()
	-- Escape closes it, as it closes any of the client's windows, before it closes the map.
	if UISpecialFrames then
		UISpecialFrames[#UISpecialFrames + 1] = f:GetName()
	end

	local header = f:CreateTexture(nil, "BACKGROUND")
	header:SetPoint("TOPLEFT", 9, -9)
	header:SetPoint("TOPRIGHT", -9, -9)
	header:SetHeight(72)
	header:SetColorTexture(0.18, 0.11, 0.025, 0.92)
	local divider = f:CreateTexture(nil, "ARTWORK")
	divider:SetPoint("TOPLEFT", 18, -82)
	divider:SetPoint("TOPRIGHT", -18, -82)
	divider:SetHeight(1)
	divider:SetColorTexture(0.86, 0.61, 0.13, 0.75)

	f.title = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
	f.title:SetPoint("TOPLEFT", 22, -20)
	f.title:SetWidth(410)
	f.title:SetJustifyH("LEFT")
	f.subtitle = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	f.subtitle:SetPoint("TOPLEFT", f.title, "BOTTOMLEFT", 0, -7)
	f.subtitle:SetWidth(410)
	f.subtitle:SetJustifyH("LEFT")
	f.subtitle:SetTextColor(1, 0.82, 0.24)
	local section = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	section:SetPoint("TOPLEFT", 22, -100)
	section:SetText(L.creaturesHeading)
	section:SetTextColor(1, 0.78, 0.25)
	local clickHint = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	clickHint:SetPoint("TOPRIGHT", -36, -100)
	clickHint:SetText(L.clickBeast)
	f.clickHint = clickHint
	clickHint:SetTextColor(0.82, 0.82, 0.82)

	f.scrollFrame = CreateFrame("ScrollFrame", nil, f, "UIPanelScrollFrameTemplate")
	f.scrollFrame:SetPoint("TOPLEFT", 20, -120)
	f.scrollFrame:SetPoint("BOTTOMRIGHT", -36, 44)
	f.rowContainer = CreateFrame("Frame", nil, f.scrollFrame)
	f.rowContainer:SetWidth(430)
	f.rowContainer:SetHeight(1)
	f.scrollFrame:SetScrollChild(f.rowContainer)
	f.rows = {}

	local waypointButton = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
	waypointButton:SetSize(120, 22)
	waypointButton:SetPoint("BOTTOMLEFT", 22, 11)
	waypointButton:SetText(L.waypoint)
	ns.Script(waypointButton, "OnClick", function()
		if frame.spot then
			ns.SetWaypoint(frame.spot)
		end
	end)
	local expand = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
	expand:SetSize(156, 22)
	expand:SetPoint("BOTTOMRIGHT", -22, 11)
	ns.Script(expand, "OnClick", function()
		frame.expanded = not frame.expanded
		Render()
	end)
	f.expandButton = expand
	CreateFrame("Button", nil, f, "UIPanelCloseButton"):SetPoint("TOPRIGHT", f, "TOPRIGHT", -4, -4)

	frame = f
	return f
end

-- Opens the details of a spot, or closes the window when that spot is already open.
function ns.ShowDetails(spot)
	local f = GetFrame()
	if f:IsShown() and f.spot == spot then
		f:Hide()
		return
	end
	local summary = { L.spot }
	if not ns.skill then
		summary[#summary + 1] = C.dim .. L.noSkill .. "|r"
	end
	local skins = ns.SpotSkinText(spot)
	if skins then
		summary[#summary + 1] = C.leather .. skins .. "|r"
	elseif spot.best then
		summary[#summary + 1] = C.leather .. ns.LeatherName(spot.best.tier) .. "|r"
	end
	summary[#summary + 1] = L.spawns:format(spot.count)
	f.spot = spot
	f.expanded = false
	f.title:SetText(ns.ZoneDisplayName(spot.mapID))
	f.subtitle:SetText(table.concat(summary, "   "))
	Render()
	f:Show()
end
