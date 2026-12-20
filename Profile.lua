-- Gild/Profile.lua
local _, ns = ...

local function ProfessionFromIndex(index)
    if not index then
        return nil
    end
    local name, _, rank, maxRank, _, _, skillLine, rankModifier = GetProfessionInfo(index)
    if not name then
        return nil
    end
    rank = rank or 0
    rankModifier = rankModifier or 0
    return {
        name = name,
        rank = rank,
        modifier = rankModifier,
        skill = rank + rankModifier,
        maxRank = maxRank or 0,
        skillLine = skillLine,
    }
end

function ns:ReadProfile()
    local profile = self.profile
    if not profile then
        profile = {}
        self.profile = profile
    end

    local factionTag, factionName = UnitFactionGroup("player")
    local raceName, raceFile, raceID = UnitRace("player")
    local className, classFile, classID = UnitClass("player")
    local prof1, prof2, _, fishing, cooking = GetProfessions()

    profile.region = GetCurrentRegionName() or tostring(GetCurrentRegion() or "")
    local realm = GetNormalizedRealmName()
    if not realm or realm == "" then
        realm = GetRealmName() or ""
    end
    profile.realm = realm
    profile.factionTag = factionTag or ""
    profile.factionName = factionName or factionTag or ""
    profile.raceName = raceName or raceFile or ""
    profile.raceFile = raceFile or ""
    profile.raceID = raceID
    profile.className = className or ""
    profile.classFile = classFile or ""
    profile.classID = classID
    profile.level = UnitLevel("player") or 1
    profile.money = GetMoney() or 0
    profile.gameMode = C_GameRules.GetActiveGameMode()
    profile.professions = profile.professions or {}
    wipe(profile.professions)

    local primary1 = ProfessionFromIndex(prof1)
    local primary2 = ProfessionFromIndex(prof2)
    if primary1 then
        profile.professions[#profile.professions + 1] = primary1
    end
    if primary2 then
        profile.professions[#profile.professions + 1] = primary2
    end
    local fish = ProfessionFromIndex(fishing)
    local cook = ProfessionFromIndex(cooking)
    profile.fishingRank = fish and (fish.skill or fish.rank) or 0
    if fish then
        profile.professions[#profile.professions + 1] = fish
    end
    if cook then
        profile.professions[#profile.professions + 1] = cook
    end

    profile.marketKey = string.format("%s:%s:%s", profile.region, profile.realm, profile.factionTag)
    self:ReadBuild(profile)
    return profile
end

local function ReadStat(index)
    if C_Secrets and C_Secrets.ShouldUnitStatsBeSecret and C_Secrets.ShouldUnitStatsBeSecret() then
        return nil
    end
    local _, effective = UnitStat("player", index)
    return effective
end

local function ReadTalents(specIndex)
    local names = {}
    if not specIndex then
        return names
    end
    for tier = 1, 7 do
        for column = 1, 3 do
            local info = C_SpecializationInfo.GetTalentInfo({
                tier = tier,
                column = column,
                specializationIndex = specIndex,
            })
            if info and info.selected and info.name and info.name ~= "" then
                names[#names + 1] = info.name
            end
        end
    end
    return names
end

function ns:ReadBuild(profile)
    profile = profile or self.profile or self:ReadProfile()
    local specIndex = C_SpecializationInfo.GetSpecialization()
    profile.specIndex = specIndex
    profile.specName = nil
    profile.specRole = nil
    profile.talentPoints = 0
    profile.primaryStat = nil
    if specIndex then
        local _, specName, _, _, role, primaryStat, pointsSpent = C_SpecializationInfo.GetSpecializationInfo(specIndex, false, false)
        profile.specName = specName
        profile.specRole = role
        profile.primaryStat = primaryStat
        profile.talentPoints = pointsSpent or 0
    end
    profile.talents = ReadTalents(specIndex)
    profile.strength = ReadStat(LE_UNIT_STAT_STRENGTH)
    profile.agility = ReadStat(LE_UNIT_STAT_AGILITY)
    profile.stamina = ReadStat(LE_UNIT_STAT_STAMINA)
    profile.intellect = ReadStat(LE_UNIT_STAT_INTELLECT)
    profile.spirit = ReadStat(LE_UNIT_STAT_SPIRIT)
    local minDamage, maxDamage = UnitDamage("player")
    profile.meleeDamage = ((minDamage or 0) + (maxDamage or 0)) / 2
    local _, rangedMin, rangedMax = UnitRangedDamage("player")
    profile.rangedDamage = ((rangedMin or 0) + (rangedMax or 0)) / 2
    profile.attackPower = UnitAttackPower("player") or 0
    profile.rangedAttackPower = UnitRangedAttackPower("player") or 0
    profile.crit = GetCritChance() or 0
    profile.rangedCrit = GetRangedCritChance() or 0
    profile.spellCrit = GetSpellCritChance() or 0
    profile.spellHaste = UnitSpellHaste("player") or 0
    local _, runSpeed = GetUnitSpeed("player")
    profile.runSpeed = runSpeed or 0
    return profile
end

function ns:ProfessionRank(skillLine)
    local profile = self.profile or self:ReadProfile()
    for i = 1, #profile.professions do
        local prof = profile.professions[i]
        if prof.skillLine == skillLine then
            return prof.skill or prof.rank or 0
        end
    end
    return 0
end

function ns:ProfessionRankByName(name)
    local profile = self.profile or self:ReadProfile()
    for i = 1, #profile.professions do
        local prof = profile.professions[i]
        if prof.name == name then
            return prof.skill or prof.rank or 0
        end
    end
    return 0
end

function ns:ClassPace()
    local classFile = (self.profile and self.profile.classFile) or ""
    if classFile == "HUNTER" then
        return 1.08
    elseif classFile == "DRUID" then
        return 1.06
    elseif classFile == "MAGE" then
        return 1.05
    elseif classFile == "ROGUE" then
        return 1.03
    end
    return 1
end
