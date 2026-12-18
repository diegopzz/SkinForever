-- The window a patch opens into: one row for each kind of node with the icon of what it gives,
-- the skill it takes and whether the character has it.
local ADDON, ns = ...

local L, C = ns.L, ns.C
local WIDTH, ROW_STEP, MAX_ROWS, MAX_BUILT, ROW_HEIGHT = 500, 72, 6, 40, 68
local frame

-- The icon of what gathering `node` gives, as the client has it, or the add-on's own.
local function NodeIcon(node)
	local results = ns.Loot and ns.Loot[node.id]
	local icon = results and results[1] and ns.ItemIcon(results[1][1])
	return icon or "Interface\\AddOns\\" .. ADDON .. "\\assets\\icon.tga"
end

local function Row(index)
	local row = frame.rows[index]
	if row then
		return row
	end
	-- A button, so that a click on a kind of node can say where it lives.
	row = CreateFrame("Button", nil, frame.rowContainer)
	row:SetHeight(ROW_HEIGHT)
	row:RegisterForClicks("LeftButtonUp")
	ns.Script(row, "OnClick", function(self)
		if self.node then
			-- The window gives way to the map that the lookup opens.
			frame:Hide()
			ns.WhereIs(self.node)
		end
	end)
	row:SetPoint("TOPLEFT", 0, -((index - 1) * ROW_STEP))
	row:SetPoint("TOPRIGHT", 0, -((index - 1) * ROW_STEP))

	local background = row:CreateTexture(nil, "BACKGROUND")
	background:SetAllPoints(row)
	background:SetColorTexture(0.12, 0.07, 0.02, 0.45)
	row.icon = row:CreateTexture(nil, "ARTWORK")
	row.icon:SetSize(44, 44)
	row.icon:SetPoint("LEFT", 10, 0)
	row.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)

	local function Line(anchor, offsetX, offsetY, template)
		local text = row:CreateFontString(nil, "OVERLAY", template)
		text:SetPoint("TOPLEFT", anchor, offsetX, offsetY)
		text:SetWidth(380)
		text:SetJustifyH("LEFT")
		return text
	end
	row.name = Line(row.icon, 12, -2, "GameFontNormal")
	row.skill = Line(row.name, 0, -4, "GameFontHighlightSmall")
	row.gives = Line(row.skill, 0, -2, "GameFontHighlightSmall")

	local separator = row:CreateTexture(nil, "ARTWORK")
	separator:SetPoint("BOTTOMLEFT", 4, 0)
	separator:SetPoint("BOTTOMRIGHT", -4, 0)
	separator:SetHeight(1)
	separator:SetColorTexture(0.82, 0.58, 0.10, 0.72)

	frame.rows[index] = row
	return row
end

local function FillRow(row, entry)
	local node = entry.node
	row.node = node
	row.icon:SetTexture(NodeIcon(node))
	row.name:SetText((entry.status == "locked" and C.bad or C.white) .. ns.NodeName(node) .. "|r")
	if node.required then
		row.skill:SetText(C.gold .. ns.SkillName() .. " " .. node.required .. "|r   " .. ns.StatusText(node, ns.skill))
		row.gives:SetText(C.dim .. L.gives .. ":|r " .. C.loot .. ns.LootText(node, 3) .. "|r")
	else
		row.skill:SetText(ns.StatusText(node, ns.skill))
		row.gives:SetText(C.dim .. L.gives .. ":|r " .. L.noLoot)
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
	frame:SetHeight(math.max(380, 170 + visible * ROW_STEP))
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
	local f = CreateFrame("Frame", ADDON .. "Details", UIParent, "BackdropTemplate")
	f:SetSize(WIDTH, 380)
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
	section:SetText(L.kindsHeading)
	section:SetTextColor(1, 0.78, 0.25)
	local clickHint = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	clickHint:SetPoint("TOPRIGHT", -36, -100)
	clickHint:SetText(L.clickKind)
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

-- Opens the details of a patch, or closes the window when that patch is already open.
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
	summary[#summary + 1] = L.spawns:format(spot.count)
	f.spot = spot
	f.expanded = false
	f.title:SetText(ns.ZoneDisplayName(spot.mapID))
	f.subtitle:SetText(table.concat(summary, "   "))
	Render()
	f:Show()
end
