-- Skinning maths: the skill a creature needs, the leather it gives and how the character compares.
local ADDON, ns = ...

-- Every rank of the skinning spell shares a name per locale but keeps its own spell ID, so the
-- IDs work on clients of any language. The names cover the two locales the add-on translates.
local SKINNING_SPELLS = { [8613] = true, [8617] = true, [8618] = true, [10768] = true, [10769] = true }
local SKINNING_NAMES = { skinning = true, desuello = true }
local SKINNING_SKILL_LINE = 393

-- Leather tiers from lowest to highest, and the highest creature level that mostly gives each.
-- The ranges overlap in game; these boundaries pick the tier that dominates around that level.
ns.TIERS = { "light", "medium", "heavy", "thick", "rugged" }
local TIER_MAX_LEVEL = { light = 20, medium = 30, heavy = 40, thick = 50 }

-- The lowest skill that can skin a creature of `level`: 1 up to level 10, then (level - 10) * 10
-- up to level 20 and level * 5 from there on.
function ns.RequiredSkill(level)
	if level <= 10 then
		return 1
	end
	if level <= 20 then
		return (level - 10) * 10
	end
	return level * 5
end

function ns.TierForLevel(level)
	-- The top tier has no upper level, so only the tiers below it are checked.
	for index = 1, #ns.TIERS - 1 do
		local tier = ns.TIERS[index]
		if level <= TIER_MAX_LEVEL[tier] then
			return tier
		end
	end
	return "rugged"
end

function ns.TierIndex(tier)
	for index = 1, #ns.TIERS do
		if ns.TIERS[index] == tier then
			return index
		end
	end
	return 0
end

-- The character's skinning skill including bonuses from knives and gloves, or nil when the
-- profession has not been learned.
function ns.GetSkinningSkill()
	if not C_SkillInfo then
		return nil
	end
	if C_SkillInfo.GetSkillLineInfoByID then
		local info = C_SkillInfo.GetSkillLineInfoByID(SKINNING_SKILL_LINE)
		if info then
			return (info.rank or 0) + (info.modifier or 0)
		end
	end
	if C_SkillInfo.GetNumSkillLines and C_SkillInfo.GetSkillLineInfo then
		for index = 1, C_SkillInfo.GetNumSkillLines() do
			local line = C_SkillInfo.GetSkillLineInfo(index)
			local name = line and not line.isHeader and line.name
			if name and SKINNING_NAMES[ns.Lower(name)] then
				return (line.rank or 0) + (line.modifier or 0)
			end
		end
	end
	return nil
end

-- How likely skinning a creature is to raise the skill, by how far the skill is above the
-- requirement: under 25 is "best", under 75 "some", beyond that "little".
function ns.SkillUp(required, skill)
	local margin = skill - required
	if margin < 25 then
		return "best"
	end
	if margin < 75 then
		return "some"
	end
	return "little"
end

function ns.SpellName(spellID)
	if C_Spell and C_Spell.GetSpellName then
		return C_Spell.GetSpellName(spellID)
	end
	if GetSpellInfo then
		return (GetSpellInfo(spellID))
	end
	return nil
end

function ns.IsSkinningSpell(spellID)
	if SKINNING_SPELLS[spellID] then
		return true
	end
	local name = ns.SpellName(spellID)
	return name ~= nil and SKINNING_NAMES[ns.Lower(name)] or false
end
