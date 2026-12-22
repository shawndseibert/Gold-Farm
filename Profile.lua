-- Gild/Profile.lua
local _, ns = ...

-- Secret checks must run before any compare. Forever rejects == on a secret number.
function ns:IsSecret(value)
    if issecretvalue then
        local ok, secret = pcall(issecretvalue, value)
        if not ok then
            return true
        end
        if secret then
            return true
        end
    end
    if value ~= nil and canaccessvalue then
        local ok, allowed = pcall(canaccessvalue, value)
        if ok and not allowed then
            return true
        end
    end
    return false
end

function ns:SafeNumber(value)
    if self:IsSecret(value) or value == nil or type(value) ~= "number" then
        return nil
    end
    return value
end

local function ProfessionFromIndex(index)
    if not index then
        return nil
    end
    local name, _, rank, maxRank, _, _, skillLine, rankModifier = GetProfessionInfo(index)
    if not name then
        return nil
    end
    rank = ns:SafeNumber(rank) or 0
    rankModifier = ns:SafeNumber(rankModifier) or 0
    maxRank = ns:SafeNumber(maxRank) or 0
    return {
        name = name,
        rank = rank,
        modifier = rankModifier,
        skill = rank + rankModifier,
        maxRank = maxRank,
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
    profile.level = ns:SafeNumber(UnitLevel("player")) or profile.level or 1
    profile.money = ns:SafeNumber(GetMoney()) or profile.money or 0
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

local function AverageDamage(minDamage, maxDamage)
    minDamage = ns:SafeNumber(minDamage)
    maxDamage = ns:SafeNumber(maxDamage)
    if not minDamage or not maxDamage then
        return nil
    end
    return (minDamage + maxDamage) / 2
end

local function ReadStat(index)
    if C_Secrets and C_Secrets.ShouldUnitStatsBeSecret and C_Secrets.ShouldUnitStatsBeSecret() then
        return nil
    end
    local _, effective = UnitStat("player", index)
    return ns:SafeNumber(effective)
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
            if info and not ns:IsSecret(info.selected) and info.selected and not ns:IsSecret(info.name) and info.name and info.name ~= "" then
                names[#names + 1] = info.name
            end
        end
    end
    return names
end

function ns:ReadBuild(profile)
    profile = profile or self.profile or self:ReadProfile()
    local specIndex = ns:SafeNumber(C_SpecializationInfo.GetSpecialization())
    profile.specIndex = specIndex
    profile.specName = nil
    profile.specRole = nil
    profile.talentPoints = 0
    profile.primaryStat = nil
    if specIndex then
        local _, specName, _, _, role, primaryStat, pointsSpent = C_SpecializationInfo.GetSpecializationInfo(specIndex, false, false)
        if not ns:IsSecret(specName) then
            profile.specName = specName
        end
        if not ns:IsSecret(role) then
            profile.specRole = role
        end
        if not ns:IsSecret(primaryStat) then
            profile.primaryStat = primaryStat
        end
        profile.talentPoints = ns:SafeNumber(pointsSpent) or 0
    end
    profile.talents = ReadTalents(specIndex)
    profile.strength = ReadStat(LE_UNIT_STAT_STRENGTH)
    profile.agility = ReadStat(LE_UNIT_STAT_AGILITY)
    profile.stamina = ReadStat(LE_UNIT_STAT_STAMINA)
    profile.intellect = ReadStat(LE_UNIT_STAT_INTELLECT)
    profile.spirit = ReadStat(LE_UNIT_STAT_SPIRIT)
    local minDamage, maxDamage = UnitDamage("player")
    profile.meleeDamage = AverageDamage(minDamage, maxDamage) or profile.meleeDamage
    local _, rangedMin, rangedMax = UnitRangedDamage("player")
    profile.rangedDamage = AverageDamage(rangedMin, rangedMax) or profile.rangedDamage
    profile.attackPower = ns:SafeNumber(UnitAttackPower("player")) or profile.attackPower or 0
    profile.rangedAttackPower = ns:SafeNumber(UnitRangedAttackPower("player")) or profile.rangedAttackPower or 0
    profile.crit = ns:SafeNumber(GetCritChance()) or profile.crit or 0
    profile.rangedCrit = ns:SafeNumber(GetRangedCritChance()) or profile.rangedCrit or 0
    profile.spellCrit = ns:SafeNumber(GetSpellCritChance()) or profile.spellCrit or 0
    profile.spellHaste = ns:SafeNumber(UnitSpellHaste("player")) or profile.spellHaste or 0
    local _, runSpeed = GetUnitSpeed("player")
    profile.runSpeed = ns:SafeNumber(runSpeed) or profile.runSpeed or 0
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
