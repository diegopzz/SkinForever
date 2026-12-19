-- The character's skill in the profession, and how a node compares with it.
local ADDON, ns = ...

-- The character's skill in the profession, bonuses of gloves and tools included, or nil when
-- the profession has not been learned.
function ns.GetSkill()
	if not C_SkillInfo then
		return nil
	end
	if C_SkillInfo.GetSkillLineInfoByID then
		local info = C_SkillInfo.GetSkillLineInfoByID(ns.profession.skillLine)
		if info then
			return (info.rank or 0) + (info.modifier or 0)
		end
	end
	if C_SkillInfo.GetNumSkillLines and C_SkillInfo.GetSkillLineInfo then
		-- A client that has no question by number: the line is found by the name the strings
		-- give the profession, or by the one the client has for the spells of its ranks.
		local wanted = { [ns.Lower(ns.L.profession.skill)] = true }
		for _, rank in ipairs(ns.Ranks) do
			local name = ns.SpellName(rank.spell)
			if type(name) == "string" and name ~= "" then
				wanted[ns.Lower(name)] = true
			end
		end
		for index = 1, C_SkillInfo.GetNumSkillLines() do
			local line = C_SkillInfo.GetSkillLineInfo(index)
			if line and not line.isHeader and line.name and wanted[ns.Lower(line.name)] then
				return (line.rank or 0) + (line.modifier or 0)
			end
		end
	end
	return nil
end

-- How likely gathering a node is to raise the skill, by how far the skill is above what the node
-- takes: under 25 is "best", under 75 "some", beyond that "little".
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

-- The texture the client gives a spell, or nothing.
function ns.SpellTexture(spellID)
	if C_Spell and C_Spell.GetSpellTexture then
		return C_Spell.GetSpellTexture(spellID)
	end
	if GetSpellTexture then
		return GetSpellTexture(spellID)
	end
	return nil
end
