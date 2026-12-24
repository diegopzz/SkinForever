-- Adds level, required skill and likely leather to the tooltip of beasts in the world.
local ADDON, ns = ...

local L, C = ns.L, ns.C
local LAST_GUID = "SkinForeverGUID"
local hooked = false

local function Append(tooltip, data)
	local guid = data and data.guid
	if not ns.Readable(guid) then
		-- One the client keeps secret (see ns.Readable) is as good as none.
		guid = nil
	end
	if not guid and tooltip and tooltip.GetUnit then
		local _, unit = tooltip:GetUnit()
		if unit and ns.UnitKnown(unit) then
			guid = UnitGUID and UnitGUID(unit)
		end
	end
	local creatureID = ns.CreatureIDFromGUID(guid)
	local creature = creatureID and ns.creatures[creatureID]
	-- The tooltip can report the same unit more than once; add the block only the first time.
	if not creature or tooltip[LAST_GUID] == guid then
		return
	end
	tooltip[LAST_GUID] = guid
	tooltip:AddLine(" ")
	tooltip:AddLine(C.accent .. L.title .. "|r")
	tooltip:AddDoubleLine(L.level, ns.LevelText(creature), 1, 0.82, 0.24, 1, 1, 1)
	if creature.required then
		tooltip:AddDoubleLine(ns.SkillName(), tostring(creature.required), 1, 0.82, 0.24, 1, 1, 1)
		tooltip:AddDoubleLine(L.material, ns.SkinText(creature, 3), 1, 0.82, 0.24, 1, 0.83, 0.42)
	end
	tooltip:AddLine(ns.StatusText(creature, ns.skill))
end

function ns.SetupCreatureTooltips()
	if hooked then
		return
	end
	hooked = true
	if GameTooltip and GameTooltip.HookScript then
		ns.Hook(GameTooltip, "OnTooltipCleared", function(tooltip)
			tooltip[LAST_GUID] = nil
		end)
	end
	-- Current clients hand the tooltip's data to a post-processing callback. The older
	-- "OnTooltipSetUnit" script is the fallback for a client without that.
	if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType
		and Enum.TooltipDataType.Unit then
		TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, ns.Guard("tooltip", Append))
	elseif GameTooltip and GameTooltip.HookScript then
		ns.Hook(GameTooltip, "OnTooltipSetUnit", Append)
	end
end
