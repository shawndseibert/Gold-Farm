-- Gild/Catalog.lua
-- Farm catalog. Item IDs are Forever trade goods confirmed from local client data.
-- Yields are conservative hourly estimates, not measured drop tables.
-- Scarce items keep the catalog hourly count. Node counts overstate rare herbs.
local _, ns = ...

ns.AH_CUT = 0.05

-- skillLine IDs used by GetProfessionInfo on Forever's professions book.
ns.SKILL = {
    HERBALISM = 182,
    MINING = 186,
    SKINNING = 393,
}

-- Black Lotus stays scarce after the 17 Dec 2026 herb hotfix.
ns.SCARCE_ITEMS = {
    [13468] = true,
}

-- Each yield is units per hour at a steady pace. The advisor multiplies by
-- the mixed farm price after the faction house cut, then by how readily
-- that item sells. Yields stay estimates. Fishing uses the Fishing rank from
-- GetProfessions, not a guessed skill line id.
-- Fish zones come from OneForAll reagent sources. Zone fishing floors come
-- from Leatrix Maps minFish. Nightfin and Redgill use the OneForAll fishing
-- guide band that lists those fish.
ns.CATALOG = {
    {
        id = "herb-lotus-epl",
        kind = "gather",
        title = "Black Lotus circuit",
        zone = "Eastern Plaguelands",
        skillLine = 182,
        minSkill = 300,
        minLevel = 50,
        items = {
            { id = 13468, perHour = 6 },
            { id = 13466, perHour = 28 },
        },
    },
    {
        id = "herb-lotus-bs",
        kind = "gather",
        title = "Black Lotus circuit",
        zone = "Burning Steppes",
        skillLine = 182,
        minSkill = 300,
        minLevel = 50,
        items = {
            { id = 13468, perHour = 6 },
            { id = 13463, perHour = 26 },
        },
    },
    {
        id = "herb-dreamfoil-ungoro",
        kind = "gather",
        title = "Dreamfoil loop",
        zone = "Un'Goro Crater",
        skillLine = 182,
        minSkill = 270,
        minLevel = 48,
        items = {
            { id = 13463, perHour = 36 },
            { id = 13464, perHour = 24 },
        },
    },
    {
        id = "herb-plaguebloom",
        kind = "gather",
        title = "Plaguebloom loop",
        zone = "Eastern Plaguelands",
        skillLine = 182,
        minSkill = 285,
        minLevel = 50,
        items = {
            { id = 13466, perHour = 40 },
        },
    },
    {
        id = "herb-icecap",
        kind = "gather",
        title = "Icecap loop",
        zone = "Winterspring",
        skillLine = 182,
        minSkill = 290,
        minLevel = 53,
        items = {
            { id = 13467, perHour = 34 },
        },
    },
    {
        id = "herb-gromsblood",
        kind = "gather",
        title = "Gromsblood loop",
        zone = "Felwood",
        skillLine = 182,
        minSkill = 250,
        minLevel = 48,
        items = {
            { id = 8846, perHour = 32 },
        },
    },
    {
        id = "herb-gromsblood-blasted",
        kind = "gather",
        title = "Gromsblood loop",
        zone = "Blasted Lands",
        skillLine = 182,
        minSkill = 250,
        minLevel = 50,
        items = {
            { id = 8846, perHour = 32 },
        },
    },
    {
        id = "herb-hyjal",
        kind = "gather",
        title = "Hyjal herb circuit",
        zone = "Mount Hyjal",
        skillLine = 182,
        minSkill = 300,
        minLevel = 60,
        items = {
            { id = 248823, perHour = 34 },
            { id = 248821, perHour = 34 },
        },
    },
    {
        id = "herb-wintersbite",
        kind = "gather",
        title = "Wintersbite loop",
        zone = "Alterac Mountains",
        skillLine = 182,
        minSkill = 195,
        minLevel = 39,
        items = {
            { id = 3819, perHour = 36 },
        },
    },
    {
        id = "herb-grave-moss-duskwood",
        kind = "gather",
        title = "Grave Moss loop",
        zone = "Duskwood",
        skillLine = 182,
        minSkill = 120,
        minLevel = 24,
        items = {
            { id = 3369, perHour = 28 },
        },
    },
    {
        id = "herb-blindweed",
        kind = "gather",
        title = "Blindweed loop",
        zone = "Swamp of Sorrows",
        skillLine = 182,
        minSkill = 235,
        minLevel = 40,
        items = {
            { id = 8839, perHour = 42 },
        },
    },
    {
        id = "herb-sungrass",
        kind = "gather",
        title = "Sungrass loop",
        zone = "The Hinterlands",
        skillLine = 182,
        minSkill = 230,
        minLevel = 40,
        items = {
            { id = 8838, perHour = 40 },
        },
    },
    {
        id = "herb-fadeleaf",
        kind = "gather",
        title = "Fadeleaf loop",
        zone = "Swamp of Sorrows",
        skillLine = 182,
        minSkill = 160,
        minLevel = 32,
        items = {
            { id = 3818, perHour = 36 },
        },
    },
    {
        id = "herb-kingsblood",
        kind = "gather",
        title = "Kingsblood loop",
        zone = "Hillsbrad Foothills",
        skillLine = 182,
        minSkill = 125,
        minLevel = 20,
        items = {
            { id = 3356, perHour = 40 },
        },
    },
    {
        id = "herb-mageroyal",
        kind = "gather",
        title = "Mageroyal loop",
        zone = "The Barrens",
        skillLine = 182,
        minSkill = 50,
        minLevel = 10,
        items = {
            { id = 785, perHour = 40 },
            { id = 2449, perHour = 18 },
        },
    },
    {
        id = "herb-briarthorn",
        kind = "gather",
        title = "Briarthorn loop",
        zone = "The Barrens",
        skillLine = 182,
        minSkill = 70,
        minLevel = 12,
        items = {
            { id = 2450, perHour = 44 },
            { id = 2453, perHour = 20 },
        },
    },
    {
        id = "mine-thorium-winterspring",
        kind = "gather",
        title = "Thorium loop",
        zone = "Winterspring",
        skillLine = 186,
        minSkill = 250,
        minLevel = 50,
        items = {
            { id = 10620, perHour = 48 },
            { id = 12363, perHour = 2 },
        },
    },
    {
        id = "mine-thorium-ungoro",
        kind = "gather",
        title = "Thorium loop",
        zone = "Un'Goro Crater",
        skillLine = 186,
        minSkill = 250,
        minLevel = 48,
        items = {
            { id = 10620, perHour = 52 },
            { id = 12363, perHour = 2 },
        },
    },
    {
        id = "mine-thorium-bs",
        kind = "gather",
        title = "Thorium loop",
        zone = "Burning Steppes",
        skillLine = 186,
        minSkill = 245,
        minLevel = 50,
        items = {
            { id = 10620, perHour = 52 },
            { id = 12363, perHour = 2 },
        },
    },
    {
        id = "mine-heavy-thorium-hyjal",
        kind = "gather",
        title = "Heavy Thorium loop",
        zone = "Mount Hyjal",
        skillLine = 186,
        minSkill = 300,
        minLevel = 60,
        items = {
            { id = 248815, perHour = 48 },
        },
    },
    {
        id = "mine-truesilver-alterac",
        kind = "gather",
        title = "Truesilver loop",
        zone = "Alterac Mountains",
        skillLine = 186,
        minSkill = 230,
        minLevel = 40,
        items = {
            { id = 7911, perHour = 18 },
        },
    },
    {
        id = "mine-gold-arathi",
        kind = "gather",
        title = "Gold Ore loop",
        zone = "Arathi Highlands",
        skillLine = 186,
        minSkill = 155,
        minLevel = 30,
        items = {
            { id = 2776, perHour = 28 },
        },
    },
    {
        id = "mine-mithril",
        kind = "gather",
        title = "Mithril loop",
        zone = "Badlands",
        skillLine = 186,
        minSkill = 175,
        minLevel = 35,
        items = {
            { id = 3858, perHour = 50 },
        },
    },
    {
        id = "mine-iron",
        kind = "gather",
        title = "Iron loop",
        zone = "Arathi Highlands",
        skillLine = 186,
        minSkill = 125,
        minLevel = 30,
        items = {
            { id = 2772, perHour = 54 },
        },
    },
    {
        id = "mine-tin",
        kind = "gather",
        title = "Tin loop",
        zone = "Hillsbrad Foothills",
        skillLine = 186,
        minSkill = 65,
        minLevel = 15,
        items = {
            { id = 2771, perHour = 56 },
        },
    },
    {
        id = "skin-rugged",
        kind = "gather",
        title = "Rugged leather camp",
        zone = "Un'Goro Crater",
        skillLine = 393,
        minSkill = 250,
        minLevel = 48,
        kill = true,
        mobMin = 48,
        mobMax = 55,
        items = {
            { id = 8170, perHour = 40 },
        },
    },
    {
        id = "skin-thick",
        kind = "gather",
        title = "Thick leather camp",
        zone = "Feralas",
        skillLine = 393,
        minSkill = 200,
        minLevel = 40,
        kill = true,
        mobMin = 40,
        mobMax = 50,
        items = {
            { id = 4304, perHour = 42 },
        },
    },
    {
        id = "skin-wetlands-raptors",
        kind = "gather",
        title = "Wetlands raptor circuit",
        zone = "Wetlands",
        skillLine = 393,
        minSkill = 145,
        minLevel = 22,
        kill = true,
        mobMin = 22,
        mobMax = 29,
        items = {
            { id = 2319, perHour = 36 },
            { id = 3685, perHour = 12 },
        },
    },
    {
        id = "skin-heavy",
        kind = "gather",
        title = "Heavy leather camp",
        zone = "Stranglethorn Vale",
        skillLine = 393,
        minSkill = 150,
        minLevel = 30,
        kill = true,
        mobMin = 30,
        mobMax = 45,
        items = {
            { id = 4234, perHour = 44 },
        },
    },
    {
        id = "cloth-runecloth",
        kind = "farm",
        title = "Farm Runecloth",
        zone = "Western Plaguelands",
        minLevel = 50,
        kill = true,
        mobMin = 51,
        mobMax = 58,
        items = {
            { id = 14047, perHour = 80 },
        },
    },
    {
        id = "cloth-felcloth-azshara",
        kind = "farm",
        title = "Farm Felcloth",
        zone = "Azshara",
        minLevel = 45,
        kill = true,
        mobMin = 45,
        mobMax = 53,
        items = {
            { id = 14256, perHour = 18 },
        },
    },
    {
        id = "farm-air-desolace",
        kind = "farm",
        title = "Farm Elemental Air",
        zone = "Desolace",
        minLevel = 30,
        kill = true,
        mobMin = 32,
        mobMax = 37,
        items = {
            { id = 7069, perHour = 12 },
        },
    },
    {
        id = "cloth-mageweave",
        kind = "farm",
        title = "Farm Mageweave",
        zone = "Tanaris",
        minLevel = 40,
        kill = true,
        mobMin = 40,
        mobMax = 50,
        items = {
            { id = 4338, perHour = 70 },
        },
    },
    {
        id = "cloth-silk",
        kind = "farm",
        title = "Farm Silk Cloth",
        zone = "Desolace",
        minLevel = 30,
        kill = true,
        mobMin = 30,
        mobMax = 40,
        items = {
            { id = 4306, perHour = 64 },
        },
    },
    {
        id = "cloth-wool",
        kind = "farm",
        title = "Farm Wool Cloth",
        zone = "Hillsbrad Foothills",
        minLevel = 18,
        kill = true,
        mobMin = 20,
        mobMax = 30,
        items = {
            { id = 2592, perHour = 60 },
        },
    },
    {
        id = "fish-blackmouth",
        kind = "fish",
        title = "Fish Oily Blackmouth",
        zone = "Westfall",
        profession = "Fishing",
        minSkill = 1,
        minLevel = 10,
        items = {
            { id = 6358, perHour = 28 },
        },
    },
    {
        id = "fish-deviate",
        kind = "fish",
        title = "Fish Deviate Fish",
        zone = "The Barrens",
        profession = "Fishing",
        minSkill = 1,
        minLevel = 10,
        items = {
            { id = 6522, perHour = 24 },
        },
    },
    {
        id = "fish-sagefish",
        kind = "fish",
        title = "Fish Raw Sagefish",
        zone = "Hillsbrad Foothills",
        profession = "Fishing",
        minSkill = 55,
        minLevel = 20,
        items = {
            { id = 21071, perHour = 22 },
        },
    },
    {
        id = "fish-firefin",
        kind = "fish",
        title = "Fish Firefin Snapper",
        zone = "Wetlands",
        profession = "Fishing",
        minSkill = 55,
        minLevel = 20,
        items = {
            { id = 6359, perHour = 26 },
        },
    },
    {
        id = "fish-greatersage",
        kind = "fish",
        title = "Fish Raw Greater Sagefish",
        zone = "Alterac Mountains",
        profession = "Fishing",
        minSkill = 130,
        minLevel = 30,
        items = {
            { id = 21153, perHour = 18 },
        },
    },
    {
        id = "fish-stonescale",
        kind = "fish",
        title = "Fish Stonescale Eel",
        zone = "Tanaris",
        profession = "Fishing",
        minSkill = 205,
        minLevel = 40,
        items = {
            { id = 13422, perHour = 20 },
        },
    },
    {
        id = "fish-squid",
        kind = "fish",
        title = "Fish Raw Winter Squid",
        zone = "Tanaris",
        profession = "Fishing",
        minSkill = 205,
        minLevel = 40,
        items = {
            { id = 13755, perHour = 16 },
        },
    },
    {
        id = "fish-nightfin",
        kind = "fish",
        title = "Fish Raw Nightfin Snapper",
        zone = "Western Plaguelands",
        profession = "Fishing",
        minSkill = 255,
        minLevel = 51,
        items = {
            { id = 13759, perHour = 16 },
        },
    },
    {
        id = "fish-redgill",
        kind = "fish",
        title = "Fish Raw Redgill",
        zone = "Western Plaguelands",
        profession = "Fishing",
        minSkill = 255,
        minLevel = 51,
        items = {
            { id = 13758, perHour = 18 },
        },
    },
    {
        id = "fish-sunscale",
        kind = "fish",
        title = "Fish Raw Sunscale Salmon",
        zone = "Eastern Plaguelands",
        profession = "Fishing",
        minSkill = 330,
        minLevel = 53,
        items = {
            { id = 13760, perHour = 16 },
        },
    },
}

function ns:CatalogItemIDs()
    local seen = ns.catalogIDs
    if seen then
        return seen
    end
    seen = {}
    for i = 1, #ns.CATALOG do
        local items = ns.CATALOG[i].items
        for j = 1, #items do
            seen[items[j].id] = true
        end
    end
    if ns.LOOT then
        for _, extras in pairs(ns.LOOT) do
            for i = 1, #extras do
                seen[extras[i].id] = true
            end
        end
    end
    if ns.GRINDS then
        for _, grind in pairs(ns.GRINDS) do
            local npcs = grind.npcs or {}
            for i = 1, #npcs do
                local loot = npcs[i].loot or {}
                for j = 1, #loot do
                    seen[loot[j][1]] = true
                end
            end
        end
    end
    ns.catalogIDs = seen
    return seen
end
