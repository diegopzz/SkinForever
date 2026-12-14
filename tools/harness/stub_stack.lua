-- Krowi's World Map Buttons, as the add-ons that have it load it (Questie and RareScanner among
-- them): a stack of round buttons under the map's own pin button, from the top left corner of
-- the map's canvas. It stands in for the real library in what the add-on relies on: Add puts a
-- button in the stack, the stack is laid out again when the map changes, and every button is
-- asked then to refresh itself. The map's pin button and another add-on's button are in it.
local lib = LibStub:NewLibrary("Krowi_WorldMapButtons-1.4", 11)
lib.Buttons = lib.Buttons or {}
lib.AnchorPoint, lib.XOffset, lib.YOffset = "TOPLEFT", 3, 0

function lib.SetPoints()
	local index = 0
	for _, member in ipairs(lib.Buttons) do
		if member:IsShown() then
			index = index + 1
			member:ClearAllPoints()
			member:SetPoint(lib.AnchorPoint, member.relativeFrame, lib.XOffset, lib.YOffset - 32 * (index - 1))
		end
	end
end

function lib:Add(templateName, templateType)
	local member = CreateFrame(templateType, "Krowi_WorldMapButtons" .. (#self.Buttons + 1), WorldMapFrame, templateName)
	member.relativeFrame = WorldMapFrame:GetCanvasContainer()
	self.Buttons[#self.Buttons + 1] = member
	member.added = true
	self.SetPoints()
	return member
end

-- What the library's hook on the map does when the map changes.
function lib.MapChanged()
-- Every button the library was asked to add, and only those.
	for _, member in ipairs(lib.Buttons) do
		if member.added then
			member:Refresh()
		end
	end
	lib.SetPoints()
end

-- The map's own pin button, which the library finds among the map's overlay frames, and one from
-- another add-on, in the stack before this add-on's.
local pin = CreateFrame("Button", "WorldMapTrackingPinButton", WorldMapFrame)
pin.relativeFrame = WorldMapFrame:GetCanvasContainer()
pin.Refresh = function() end
lib.Buttons[#lib.Buttons + 1] = pin
-- Its template gives it what the library asks of every button it adds.
lib:Add("OtherAddonMapButtonTemplate", "Button").Refresh = function() end
