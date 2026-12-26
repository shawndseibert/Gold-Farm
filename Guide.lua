-- Step-by-step farm guidance and map pins.
-- Map ids and coordinates come from Forever client data used by local addons on this install.
local _, ns = ...

local ITEM_NAMES = {
    [2592] = "Wool Cloth",
    [4306] = "Silk Cloth",
    [4338] = "Mageweave Cloth",
    [14047] = "Runecloth",
    [4234] = "Heavy Leather",
    [4304] = "Thick Leather",
    [8170] = "Rugged Leather",
    [2450] = "Briarthorn",
    [2453] = "Bruiseweed",
    [3356] = "Kingsblood",
    [3818] = "Fadeleaf",
    [8838] = "Sungrass",
    [8839] = "Blindweed",
    [8846] = "Gromsblood",
    [13463] = "Dreamfoil",
    [13464] = "Golden Sansam",
    [13466] = "Plaguebloom",
    [13467] = "Icecap",
    [13468] = "Black Lotus",
    [2771] = "Tin Ore",
    [2772] = "Iron Ore",
    [3858] = "Mithril Ore",
    [10620] = "Thorium Ore",
    [12363] = "Arcane Crystal",
    [785] = "Mageroyal",
    [2449] = "Earthroot",
    [6358] = "Oily Blackmouth",
    [6359] = "Firefin Snapper",
    [6522] = "Deviate Fish",
    [21071] = "Raw Sagefish",
    [21153] = "Raw Greater Sagefish",
    [13422] = "Stonescale Eel",
    [13755] = "Raw Winter Squid",
    [13758] = "Raw Redgill",
    [13759] = "Raw Nightfin Snapper",
    [2319] = "Medium Leather",
    [3685] = "Raptor Egg",
    [13760] = "Raw Sunscale Salmon",
    [3369] = "Grave Moss",
    [3819] = "Wintersbite",
    [2776] = "Gold Ore",
    [7911] = "Truesilver Ore",
    [14256] = "Felcloth",
    [7069] = "Elemental Air",
    [248823] = "Marefoil",
    [248821] = "Demonsage",
    [248815] = "Heavy Thorium Ore",
}

-- mapID is the Forever uiMapID. x/y are map percentages when a spot is known.
local GUIDES = {
    ["cloth-wool"] = {
        mapID = 1424,
        x = 33.2,
        y = 34.8,
        spot = "Hillsbrad Fields",
        steps = {
            "Follow the pin to Hillsbrad Fields, near Farmer Ray.",
            "Kill the humanoids there and loot Wool Cloth and the other drops that sell. Skin beasts too.",
            "List the cloth. This gold is an hour of farming, not gold already waiting.",
        },
    },
    ["cloth-silk"] = {
        mapID = 1443,
        x = 69.2,
        y = 45.0,
        spot = "Kolkar camps",
        steps = {
            "Follow the pin to the Kolkar camps on the east side of Desolace.",
            "Kill the Kolkar there and loot Silk Cloth and the other drops that sell.",
            "List the silk. This gold is an hour of farming, after the house cut.",
        },
    },
    ["cloth-mageweave"] = {
        mapID = 1446,
        x = 62.7,
        y = 29.3,
        spot = "Wastewander camps",
        steps = {
            "Go to Tanaris and follow the pin to the Wastewander camps northeast of Gadgetzan.",
            "Kill the Wastewander humanoids and loot Mageweave Cloth.",
            "List the cloth on the auction house. The gold figure is an hour of that farm after the house cut.",
        },
    },
    ["cloth-felcloth-azshara"] = {
        mapID = 1447,
        spot = "Legashi camps",
        steps = {
            "Go to Azshara and follow the pin to the Legashi camps.",
            "Kill the satyrs and Fel Interlopers there and loot Felcloth.",
            "List the cloth on the auction house. The gold figure is an hour of that farm after the house cut.",
        },
    },
    ["farm-air-desolace"] = {
        mapID = 1443,
        spot = "Desolace whirlwinds",
        steps = {
            "Go to Desolace and follow the pin to the whirlwind camps.",
            "Kill the Whirlwind elementals and loot Elemental Air.",
            "List the air on the auction house. The gold figure is an hour of that farm after the house cut.",
        },
    },
    ["cloth-runecloth"] = {
        mapID = 1422,
        x = 38.3,
        y = 56.4,
        spot = "Skeletal camps",
        steps = {
            "Go to the Western Plaguelands and follow the pin to the skeletal camps.",
            "Kill the undead humanoids there and loot Runecloth.",
            "List the cloth on the auction house. The gold figure is an hour of that farm after the house cut.",
        },
    },
    ["skin-wetlands-raptors"] = {
        mapID = 1437,
        spot = "Wetlands raptors",
        steps = {
            "Go to the Wetlands and hunt the raptor camps. Highland Razormaw has the most spawns.",
            "Loot Raptor Eggs and skin the raptors for Medium Leather. Skinning 145 covers the level 29 raptors.",
            "List both. The egg count is a conservative estimate because the local drop table has no egg chance.",
        },
    },
    ["skin-heavy"] = {
        mapID = 1434,
        x = 38.6,
        y = 13.4,
        spot = "Stranglethorn tigers",
        steps = {
            "Follow the pin to the tiger camps in northern Stranglethorn Vale.",
            "Kill the tigers and skin them for Heavy Leather.",
            "List the leather. This camp needs Skinning 150 or higher.",
        },
    },
    ["skin-thick"] = {
        mapID = 1444,
        spot = "Feralas beasts",
        steps = {
            "Open the Feralas map and hunt beasts that can be skinned for Thick Leather.",
            "Skin every beast you kill. Thick Leather needs Skinning 200 or higher.",
            "List the leather on the auction house. The gold figure is an hour of that leather after the house cut.",
        },
    },
    ["skin-rugged"] = {
        mapID = 1449,
        x = 79.2,
        y = 40.0,
        spot = "Un'Goro pterrordax",
        steps = {
            "Go to Un'Goro Crater and follow the pin to the pterrordax on the east side.",
            "Kill and skin beasts there for Rugged Leather. Rugged Leather needs Skinning 250 or higher.",
            "List the leather on the auction house. The gold figure is an hour of that leather after the house cut.",
        },
    },
    ["herb-mageroyal"] = {
        mapID = 1413,
        x = 49.4,
        y = 40.1,
        spot = "Barrens Mageroyal",
        steps = {
            "Go to the Barrens, turn on Find Herbs, and follow the pin.",
            "Pick Mageroyal and Earthroot as you loop. Mageroyal needs Herbalism 50.",
            "List the herbs. The gold figure uses the price that sells soon, not the highest listing.",
        },
    },
    ["herb-briarthorn"] = {
        mapID = 1413,
        x = 49.6,
        y = 39.9,
        spot = "Barrens herb loop",
        steps = {
            "Go to the Barrens, turn on Find Herbs, and follow the pin to the Briarthorn area.",
            "Pick Briarthorn and Bruiseweed as you loop. Leave nodes below your herbalism skill.",
            "List the herbs on the auction house. The gold figure is an hour of picking after the house cut.",
        },
    },
    ["herb-kingsblood"] = {
        mapID = 1424,
        spot = "Hillsbrad herbs",
        steps = {
            "Go to Hillsbrad Foothills and turn on Find Herbs.",
            "Loop the zone and pick Kingsblood. Herbalism 125 or higher is required.",
            "List the herbs on the auction house. The gold figure is an hour of picking after the house cut.",
        },
    },
    ["herb-fadeleaf"] = {
        mapID = 1435,
        x = 31.5,
        y = 50.1,
        spot = "Swamp Fadeleaf",
        steps = {
            "Go to the Swamp of Sorrows, turn on Find Herbs, and follow the pin.",
            "Loop the swamp and pick Fadeleaf. Herbalism 160 or higher is required.",
            "List the herbs on the auction house. The gold figure is an hour of picking after the house cut.",
        },
    },
    ["herb-sungrass"] = {
        mapID = 1425,
        spot = "Hinterlands herbs",
        steps = {
            "Go to the Hinterlands and turn on Find Herbs.",
            "Loop the zone and pick Sungrass. Herbalism 230 or higher is required.",
            "List the herbs on the auction house. The gold figure is an hour of picking after the house cut.",
        },
    },
    ["herb-blindweed"] = {
        mapID = 1435,
        spot = "Swamp Blindweed",
        steps = {
            "Go to the Swamp of Sorrows and turn on Find Herbs.",
            "Loop the water edges and pick Blindweed. Herbalism 235 or higher is required.",
            "List the herbs on the auction house. The gold figure is an hour of picking after the house cut.",
        },
    },
    ["herb-gromsblood"] = {
        mapID = 1448,
        x = 45.3,
        y = 46.6,
        spot = "Felwood Gromsblood",
        steps = {
            "Go to Felwood, turn on Find Herbs, and follow the pin.",
            "Loop Felwood and pick Gromsblood. Herbalism 250 or higher is required.",
            "List the herbs on the auction house. The gold figure is an hour of picking after the house cut.",
        },
    },
    ["herb-gromsblood-blasted"] = {
        mapID = 1419,
        spot = "Blasted Lands Gromsblood",
        steps = {
            "Go to the Blasted Lands, turn on Find Herbs, and follow the pin.",
            "Loop the zone and pick Gromsblood. Herbalism 250 or higher is required.",
            "List the herbs on the auction house. The gold figure is an hour of picking after the house cut.",
        },
    },
    ["herb-hyjal"] = {
        mapID = 2482,
        spot = "Mount Hyjal herbs",
        steps = {
            "Go to Mount Hyjal, turn on Find Herbs, and follow the pin.",
            "Loop the fel patches and pick Marefoil and Demonsage. Herbalism 300 or higher is required.",
            "List the herbs on the auction house. The gold figure is an hour of picking after the house cut.",
        },
    },
    ["herb-wintersbite"] = {
        mapID = 1416,
        spot = "Alterac Wintersbite",
        steps = {
            "Go to the Alterac Mountains, turn on Find Herbs, and follow the pin.",
            "Loop the snow and pick Wintersbite. Herbalism 195 or higher is required.",
            "List the herbs on the auction house. The gold figure is an hour of picking after the house cut.",
        },
    },
    ["herb-grave-moss-duskwood"] = {
        mapID = 1431,
        spot = "Duskwood Grave Moss",
        steps = {
            "Go to Duskwood, turn on Find Herbs, and follow the pin to a graveyard.",
            "Pick Grave Moss around the crypts. Herbalism 120 or higher is required.",
            "List the herbs on the auction house. The gold figure is an hour of picking after the house cut.",
        },
    },
    ["herb-dreamfoil-ungoro"] = {
        mapID = 1449,
        spot = "Un'Goro herbs",
        steps = {
            "Go to Un'Goro Crater and turn on Find Herbs.",
            "Loop the crater and pick Dreamfoil and Golden Sansam.",
            "List the herbs on the auction house. The gold figure is an hour of picking after the house cut.",
        },
    },
    ["herb-plaguebloom"] = {
        mapID = 1423,
        x = 41.9,
        y = 43.7,
        spot = "Plaguebloom fields",
        steps = {
            "Go to the Eastern Plaguelands, turn on Find Herbs, and follow the pin.",
            "Loop the zone and pick Plaguebloom. Herbalism 285 or higher is required.",
            "List the herbs on the auction house. The gold figure is an hour of picking after the house cut.",
        },
    },
    ["herb-icecap"] = {
        mapID = 1452,
        x = 55.2,
        y = 48.7,
        spot = "Winterspring Icecap",
        steps = {
            "Go to Winterspring, turn on Find Herbs, and follow the pin.",
            "Loop the snowfields and pick Icecap. Herbalism 290 or higher is required.",
            "List the herbs on the auction house. The gold figure is an hour of picking after the house cut.",
        },
    },
    ["herb-lotus-epl"] = {
        mapID = 1423,
        spot = "Eastern Plaguelands lotus",
        steps = {
            "Go to the Eastern Plaguelands and turn on Find Herbs.",
            "Search the zone for Black Lotus and pick Plaguebloom on the same loop. Lotus needs Herbalism 300.",
            "List the herbs on the auction house. Lotus is rare, so the hourly figure is an estimate.",
        },
    },
    ["herb-lotus-bs"] = {
        mapID = 1428,
        x = 29.2,
        y = 62.9,
        spot = "Burning Steppes lotus",
        steps = {
            "Go to the Burning Steppes, turn on Find Herbs, and follow the pin to a Black Lotus area.",
            "Search for Black Lotus and pick the other herbs on the same loop. Lotus needs Herbalism 300.",
            "List the herbs on the auction house. Lotus is rare, so the hourly figure is an estimate.",
        },
    },
    ["mine-tin"] = {
        mapID = 1424,
        spot = "Hillsbrad tin",
        steps = {
            "Go to Hillsbrad Foothills and turn on Find Minerals.",
            "Loop the hills and mine Tin Veins. Mining 65 or higher is required.",
            "List the ore, or smelt it if bars sell for more. The gold figure is an hour of mining after the house cut.",
        },
    },
    ["mine-iron"] = {
        mapID = 1417,
        x = 49.1,
        y = 58.3,
        spot = "Arathi iron",
        steps = {
            "Go to the Arathi Highlands, turn on Find Minerals, and follow the pin.",
            "Loop the zone and mine Iron Deposits. Mining 125 or higher is required.",
            "List the ore on the auction house. The gold figure is an hour of mining after the house cut.",
        },
    },
    ["mine-mithril"] = {
        mapID = 1418,
        spot = "Badlands mithril",
        steps = {
            "Go to the Badlands and turn on Find Minerals.",
            "Loop the zone and mine Mithril Deposits. Mining 175 or higher is required.",
            "List the ore on the auction house. The gold figure is an hour of mining after the house cut.",
        },
    },
    ["mine-thorium-ungoro"] = {
        mapID = 1449,
        spot = "Un'Goro thorium",
        steps = {
            "Go to Un'Goro Crater and turn on Find Minerals.",
            "Loop the crater and mine Small Thorium Veins. Mining 245 or higher is required. Rich veins need 275.",
            "List the ore and any Arcane Crystals. The gold figure is an hour of mining after the house cut.",
        },
    },
    ["mine-thorium-winterspring"] = {
        mapID = 1452,
        spot = "Winterspring thorium",
        steps = {
            "Go to Winterspring and turn on Find Minerals.",
            "Loop the zone and mine Small Thorium Veins. Mining 245 or higher is required. Rich veins need 275.",
            "List the ore and any Arcane Crystals. The gold figure is an hour of mining after the house cut.",
        },
    },
    ["mine-thorium-bs"] = {
        mapID = 1428,
        spot = "Burning Steppes thorium",
        steps = {
            "Go to the Burning Steppes and turn on Find Minerals.",
            "Loop the zone and mine Thorium Veins. Mining 245 or higher is required. Rich veins need 275.",
            "List the ore and any Arcane Crystals. The gold figure is an hour of mining after the house cut.",
        },
    },
    ["mine-heavy-thorium-hyjal"] = {
        mapID = 2482,
        spot = "Mount Hyjal Heavy Thorium",
        steps = {
            "Go to Mount Hyjal and turn on Find Minerals.",
            "Loop the valley walls and mine Heavy Thorium Veins. Mining 300 or higher is required.",
            "List the ore on the auction house. The gold figure is an hour of mining after the house cut.",
        },
    },
    ["mine-truesilver-alterac"] = {
        mapID = 1416,
        spot = "Alterac Truesilver",
        steps = {
            "Go to the Alterac Mountains and turn on Find Minerals.",
            "Loop the zone and mine Truesilver Deposits. Mining 230 or higher is required.",
            "List the ore on the auction house. The gold figure is an hour of mining after the house cut.",
        },
    },
    ["mine-gold-arathi"] = {
        mapID = 1417,
        spot = "Arathi Gold Veins",
        steps = {
            "Go to the Arathi Highlands and turn on Find Minerals.",
            "Loop the zone and mine Gold Veins. Mining 155 or higher is required.",
            "List the ore on the auction house. The gold figure is an hour of mining after the house cut.",
        },
    },
    ["fish-blackmouth"] = {
        mapID = 1436,
        spot = "Westfall coast",
        steps = {
            "Go to Westfall and fish the coast. Oily Blackmouth schools are the best pools when you see them.",
            "Keep fishing. Alchemy buys this fish for Blackmouth Oil, so it often sells faster than a rare drop.",
            "List the fish at the price that sells soon. The hourly catch is an estimate.",
        },
    },
    ["fish-deviate"] = {
        mapID = 1413,
        x = 45.1,
        y = 22.2,
        spot = "Deviate Fish school",
        steps = {
            "Follow the pin to the Barrens oasis water. Deviate Fish come from inland water, and the schools are the best pools when they are up.",
            "Alchemy and cooking both buy this fish, so check whether it sells faster than a higher listed item.",
            "List the fish at the price that sells soon. The hourly catch is an estimate.",
        },
    },
    ["fish-sagefish"] = {
        mapID = 1424,
        x = 60.5,
        y = 30.3,
        spot = "Sagefish school",
        steps = {
            "Follow the pin to Hillsbrad water and fish for Sagefish. Schools are worth stopping for.",
            "Cooking buys Raw Sagefish. List what you catch at the price that sells soon.",
            "The hourly catch is an estimate, not a measured school route.",
        },
    },
    ["fish-firefin"] = {
        mapID = 1437,
        spot = "Wetlands coast",
        steps = {
            "Go to the Wetlands and fish the coast. Firefin Snapper schools are the best pools when you see them.",
            "Alchemy buys this fish for Fire Oil. A cheaper fish that sells at once can beat a dearer item that sits.",
            "List the fish at the price that sells soon. The hourly catch is an estimate.",
        },
    },
    ["fish-greatersage"] = {
        mapID = 1416,
        spot = "Alterac water",
        steps = {
            "Go to Alterac Mountains and fish for Greater Sagefish.",
            "Cooking buys Raw Greater Sagefish. List it at the price that sells soon.",
            "The hourly catch is an estimate.",
        },
    },
    ["fish-stonescale"] = {
        mapID = 1446,
        spot = "Tanaris coast",
        steps = {
            "Go to Tanaris and fish the coast. Stonescale Eel swarms are the best pools when you see them.",
            "Alchemy buys this fish for Stonescale Oil. Fishing 205 or higher is the Tanaris floor.",
            "List the fish at the price that sells soon. The hourly catch is an estimate.",
        },
    },
    ["fish-squid"] = {
        mapID = 1446,
        spot = "Tanaris coast",
        steps = {
            "Go to Tanaris and fish the coast for Winter Squid.",
            "Cooking buys Raw Winter Squid. Compare the sell speed with Stonescale Eel from the same water.",
            "List the fish at the price that sells soon. The hourly catch is an estimate.",
        },
    },
    ["fish-nightfin"] = {
        mapID = 1422,
        spot = "Western Plaguelands water",
        steps = {
            "Go to the Western Plaguelands and fish for Nightfin Snapper. Nightfin does not bite from 12:00 to 18:00 game time.",
            "Cooking buys Raw Nightfin Snapper for Nightfin Soup. Fishing 255 or higher is required for this band.",
            "List the fish at the price that sells soon. The hourly catch is an estimate.",
        },
    },
    ["fish-redgill"] = {
        mapID = 1422,
        spot = "Western Plaguelands water",
        steps = {
            "Go to the Western Plaguelands and fish for Redgill.",
            "Compare Raw Redgill with Nightfin from the same waters. The faster sale can be the better farm.",
            "List the fish at the price that sells soon. The hourly catch is an estimate.",
        },
    },
    ["fish-sunscale"] = {
        mapID = 1423,
        spot = "Eastern Plaguelands water",
        steps = {
            "Go to the Eastern Plaguelands and fish for Sunscale Salmon. Fishing 330 is the zone floor.",
            "Cooking buys Raw Sunscale Salmon. List it at the price that sells soon.",
            "The hourly catch is an estimate.",
        },
    },
}

local function InCombat()
    return InCombatLockdown()
end

function ns:ItemLabel(itemID)
    return ITEM_NAMES[itemID] or C_Item.GetItemInfo(itemID) or ("item " .. tostring(itemID))
end

local lootViews = {}
local grindViews = {}
local KILL_DENSITY_REF = 147
local KILLS_AT_WOOL = 60 / 0.438758

local function PlayerLevel()
    local profile = ns.profile
    if profile and profile.level then
        return profile.level
    end
    return 1
end

local function NpcFightable(npc, level)
    local rank = npc.rank or 0
    if rank == 2 or rank == 3 or rank == 4 then
        return false
    end
    if (npc.spawns or 0) <= 1 then
        return false
    end
    if npc.min and level + 2 < npc.min then
        return false
    end
    return true
end

function ns:GrindView(entry)
    if not entry or not entry.grind or not entry.mapID or not ns.GRINDS then
        return nil
    end
    local grind = ns.GRINDS[entry.mapID]
    if not grind then
        return nil
    end
    local level = PlayerLevel()
    local cached = grindViews[entry.mapID]
    if cached and cached.level == level then
        return cached.view
    end

    local itemsByID = {}
    local order = {}
    local spawns = 0
    local mobMin, mobMax = nil, nil
    local npcs = grind.npcs or {}
    for i = 1, #npcs do
        local npc = npcs[i]
        if NpcFightable(npc, level) then
            spawns = spawns + (npc.spawns or 0)
            if npc.min and (not mobMin or npc.min < mobMin) then
                mobMin = npc.min
            end
            if npc.max and (not mobMax or npc.max > mobMax) then
                mobMax = npc.max
            end
            local loot = npc.loot or {}
            for j = 1, #loot do
                local itemID = loot[j][1]
                local rate = loot[j][2]
                local item = itemsByID[itemID]
                if not item then
                    item = {
                        id = itemID,
                        name = self:ItemLabel(itemID),
                        rate = 0,
                        weighted = 0,
                        loot = true,
                        npcs = {},
                    }
                    itemsByID[itemID] = item
                    order[#order + 1] = item
                end
                item.weighted = item.weighted + ((rate or 0) * (npc.spawns or 0))
                item.npcs[#item.npcs + 1] = {
                    id = npc.id,
                    name = npc.name,
                    typeID = npc.typeID,
                    typeName = npc.typeName,
                    rate = rate,
                    spawns = npc.spawns,
                    rank = npc.rank,
                    min = npc.min,
                }
            end
        end
    end
    if spawns <= 0 or #order == 0 then
        grindViews[entry.mapID] = { level = level, view = nil }
        return nil
    end
    for i = 1, #order do
        order[i].rate = order[i].weighted / spawns
        order[i].spawns = spawns
        order[i].weighted = nil
    end
    table.sort(order, function(a, b)
        if a.rate == b.rate then
            return (a.name or "") < (b.name or "")
        end
        return a.rate > b.rate
    end)

    local camps = {}
    local sourceCamps = grind.camps or {}
    for i = 1, #sourceCamps do
        local camp = sourceCamps[i]
        if not camp.min or level + 2 >= camp.min then
            camps[#camps + 1] = camp
        end
    end
    if #camps == 0 then
        camps = sourceCamps
    end

    local view = {
        source = "Dropped by",
        items = order,
        camps = camps,
        spawns = spawns,
        mobMin = mobMin,
        mobMax = mobMax,
    }
    grindViews[entry.mapID] = { level = level, view = view }
    entry.mobMin = mobMin
    entry.mobMax = mobMax
    return view
end

local function KillLootView(entry, drop)
    local extras = ns.LOOT and ns.LOOT[entry.id]
    if not extras or #extras == 0 then
        return drop
    end
    local cached = lootViews[entry.id]
    if cached then
        return cached
    end
    local items = {}
    local sourceItems = drop.items or {}
    for i = 1, #sourceItems do
        items[#items + 1] = sourceItems[i]
    end
    for i = 1, #extras do
        local extra = extras[i]
        items[#items + 1] = {
            id = extra.id,
            name = extra.name,
            rate = extra.rate,
            spawns = extra.spawns,
            loot = true,
            npcs = extra.npcs,
        }
    end
    local view = {
        source = drop.source,
        items = items,
        camps = drop.camps,
    }
    lootViews[entry.id] = view
    return view
end

local function DropData(entry)
    if not entry then
        return nil
    end
    if entry.grind then
        return ns:GrindView(entry)
    end
    if not ns.DROPS then
        return nil
    end
    local drop = ns.DROPS[entry.id]
    if not drop then
        return nil
    end
    if drop.source == "Dropped by" or drop.source == "Skinned or looted from" then
        return KillLootView(entry, drop)
    end
    return drop
end

function ns:FarmSpawnCount(entry)
    local drop = DropData(entry)
    if not drop then
        return 0
    end
    if drop.spawns and drop.spawns > 0 then
        return drop.spawns
    end
    local spawns = 0
    local items = drop.items or {}
    for i = 1, #items do
        local itemSpawns = items[i].spawns
        if itemSpawns and itemSpawns > spawns then
            spawns = itemSpawns
        end
    end
    if spawns > 0 then
        return spawns
    end
    local seen = {}
    for i = 1, #items do
        local npcs = items[i].npcs or {}
        for j = 1, #npcs do
            local npc = npcs[j]
            if npc.id and not seen[npc.id] and (npc.spawns or 0) > 1 then
                local rank = npc.rank or 0
                if rank ~= 2 and rank ~= 3 and rank ~= 4 then
                    seen[npc.id] = true
                    spawns = spawns + npc.spawns
                end
            end
        end
    end
    return spawns
end

function ns:FarmKills(entry, pace)
    local spawns = self:FarmSpawnCount(entry)
    if spawns <= 0 then
        return 0
    end
    local density = spawns / KILL_DENSITY_REF
    if density < 0.5 then
        density = 0.5
    elseif density > 2 then
        density = 2
    end
    return KILLS_AT_WOOL * density * (pace or 1)
end

local function NpcType(npc)
    if not npc then
        return nil
    end
    local learned = ns.db and ns.db.npcTypes and ns.db.npcTypes[npc.name]
    if learned and learned ~= "" then
        return learned
    end
    if npc.typeID and C_CreatureInfo and C_CreatureInfo.GetCreatureTypeInfo then
        local info = C_CreatureInfo.GetCreatureTypeInfo(npc.typeID)
        if info and info.name and info.name ~= "" then
            return info.name
        end
    end
    if npc.typeName and npc.typeName ~= "" then
        return npc.typeName
    end
    return nil
end

function ns:DropNames()
    if self.dropNames then
        return self.dropNames
    end
    local names = {}
    if ns.DROPS then
        for _, farm in pairs(ns.DROPS) do
            local items = farm.items or {}
            for i = 1, #items do
                local npcs = items[i].npcs or {}
                for j = 1, #npcs do
                    names[npcs[j].name] = true
                end
            end
        end
    end
    if ns.GRINDS then
        for _, grind in pairs(ns.GRINDS) do
            local npcs = grind.npcs or {}
            for i = 1, #npcs do
                names[npcs[i].name] = true
            end
        end
    end
    self.dropNames = names
    return names
end

function ns:RememberTargetType()
    if not self.db or not UnitExists("target") or UnitIsPlayer("target") then
        return false
    end
    local name = UnitName("target")
    local typeName = UnitCreatureType("target")
    if not name or not typeName or typeName == "" then
        return false
    end
    if not self:DropNames()[name] then
        return false
    end
    self.db.npcTypes = self.db.npcTypes or {}
    if self.db.npcTypes[name] == typeName then
        return false
    end
    self.db.npcTypes[name] = typeName
    return true
end

local function UniqueTypes(npcs)
    local seen = {}
    local types = {}
    for i = 1, #npcs do
        local typeName = NpcType(npcs[i])
        if typeName and not seen[typeName] then
            seen[typeName] = true
            types[#types + 1] = typeName
        end
    end
    table.sort(types)
    return types
end

local function IsRareRank(npc)
    local rank = npc and npc.rank or 0
    return rank == 2 or rank == 3 or rank == 4
end

local function NpcScore(npc, skinning)
    local spawns = npc.spawns or 0
    local rate = npc.rate or 0
    local score
    if skinning then
        score = (spawns * 1000) + rate
    else
        score = rate * math.max(spawns, 1)
    end
    if IsRareRank(npc) then
        score = score - 1000000
    elseif spawns <= 1 then
        score = score - 100000
    end
    return score
end

local function RankedNpcs(npcs, skinning)
    local ranked = {}
    for i = 1, #npcs do
        ranked[i] = npcs[i]
    end
    table.sort(ranked, function(a, b)
        local scoreA = NpcScore(a, skinning)
        local scoreB = NpcScore(b, skinning)
        if scoreA == scoreB then
            return (a.name or "") < (b.name or "")
        end
        return scoreA > scoreB
    end)
    return ranked
end

local function RateText(rate)
    if not rate then
        return nil
    end
    if rate >= 9.5 then
        return string.format("%.0f%%", rate)
    end
    return string.format("%.1f%%", rate)
end

local SKIN_ITEMS = {
    [2319] = true,
    [4234] = true,
    [4304] = true,
    [8170] = true,
}

local function DropLabel(itemID, rate, skinning)
    if skinning and SKIN_ITEMS[itemID] then
        return "skinned"
    end
    local chance = RateText(rate)
    if chance then
        return chance
    end
    return "unknown"
end

local function MergedTargets(drop)
    local skinning = drop.source == "Skinned or looted from"
    local byName = {}
    local order = {}
    local items = drop.items or {}
    for i = 1, #items do
        local item = items[i]
        local npcs = item.npcs or {}
        for j = 1, #npcs do
            local npc = npcs[j]
            local row = byName[npc.name]
            if not row then
                row = {
                    id = npc.id,
                    name = npc.name,
                    typeID = npc.typeID,
                    typeName = npc.typeName,
                    rank = npc.rank,
                    spawns = npc.spawns or 0,
                    rate = 0,
                    drops = {},
                }
                byName[npc.name] = row
                order[#order + 1] = row
            end
            if npc.id and not row.id then
                row.id = npc.id
            end
            if (npc.spawns or 0) > row.spawns then
                row.spawns = npc.spawns
            end
            if npc.rank and not row.rank then
                row.rank = npc.rank
            end
            local lootRate = npc.rate
            if skinning and SKIN_ITEMS[item.id] then
                lootRate = nil
            end
            if lootRate and lootRate > row.rate then
                row.rate = lootRate
            end
            row.drops[#row.drops + 1] = {
                itemID = item.id,
                label = DropLabel(item.id, npc.rate, skinning),
            }
        end
    end
    if skinning then
        local skinItemID = nil
        for i = 1, #items do
            if SKIN_ITEMS[items[i].id] then
                skinItemID = items[i].id
                break
            end
        end
        if skinItemID then
            for i = 1, #order do
                local row = order[i]
                local hasSkin = false
                for j = 1, #row.drops do
                    if row.drops[j].itemID == skinItemID then
                        hasSkin = true
                        break
                    end
                end
                if not hasSkin then
                    table.insert(row.drops, 1, { itemID = skinItemID, label = "skinned" })
                end
            end
        end
    end
    return order, skinning
end

function ns:DropLines(entry, nameLimit)
    local drop = DropData(entry)
    local lines = {}
    if not drop then
        return lines
    end
    local skinning = drop.source == "Skinned or looted from"
    local items = drop.items or {}
    for i = 1, #items do
        local item = items[i]
        lines[#lines + 1] = "Item: " .. (item.name or self:ItemLabel(item.id))
        if item.node then
            lines[#lines + 1] = "Source: " .. item.node
        elseif drop.source == "Gathered" then
            lines[#lines + 1] = "Source: gathered in this zone"
        end
        local npcs = item.npcs or {}
        local types = UniqueTypes(npcs)
        if #types > 0 then
            lines[#lines + 1] = "Mob type: " .. table.concat(types, ", ")
        elseif #npcs > 0 then
            lines[#lines + 1] = "Mob type: target one of these NPCs to read it"
        end
        if #npcs > 0 then
            lines[#lines + 1] = skinning and "Best skinning targets:" or "Best drops:"
            local ranked = RankedNpcs(npcs, skinning)
            local shown = math.min(nameLimit or 5, #ranked)
            for j = 1, shown do
                local npc = ranked[j]
                lines[#lines + 1] = j .. ". " .. npc.name .. "   " .. DropLabel(item.id, npc.rate, skinning)
            end
            if shown < #ranked then
                lines[#lines + 1] = tostring(#ranked - shown) .. " more in this zone"
            end
        elseif drop.source == "Gathered" then
            lines[#lines + 1] = "No NPC drop list for this item in this zone."
        end
    end
    return lines
end

function ns:FarmCard(entry, limit)
    limit = limit or 5
    if not entry then
        return { note = "", targets = {} }
    end
    if entry.kind == "fish" then
        local item = entry.items and entry.items[1]
        local name = item and self:ItemLabel(item.id) or "this fish"
        return {
            note = "Fish " .. name .. " in " .. (entry.zone or "this zone") .. ".\nSchools beat open water when they are up.\nThe catch rate is an estimate.",
            targets = {},
        }
    end
    local drop = DropData(entry)
    if not drop then
        return { note = entry.kind == "gather" and "Gathered in this zone" or "", targets = {} }
    end
    if drop.source == "Gathered" then
        local notes = {}
        local items = drop.items or {}
        for i = 1, #items do
            local item = items[i]
            if item.nodes then
                notes[#notes + 1] = (item.name or self:ItemLabel(item.id)) .. "  ·  " .. item.nodes .. " nodes"
            elseif item.node then
                notes[#notes + 1] = item.node
            end
        end
        if #notes == 0 then
            notes[1] = "Gathered in this zone"
        end
        return { note = table.concat(notes, "\n"), targets = {} }
    end
    local merged, skinning = MergedTargets(drop)
    if #merged == 0 then
        local notes = {}
        local items = drop.items or {}
        for i = 1, #items do
            local item = items[i]
            if item.node then
                notes[#notes + 1] = item.node
            elseif drop.source == "Gathered" then
                notes[#notes + 1] = "Gathered in this zone"
            end
        end
        return { note = table.concat(notes, "\n"), targets = {} }
    end
    local ranked = RankedNpcs(merged, skinning)
    local targets = {}
    local shown = math.min(limit, #ranked)
    for i = 1, shown do
        targets[i] = ranked[i]
    end
    local note = "Best drops"
    if entry.grind then
        note = "Best grind targets"
    elseif entry.id == "skin-wetlands-raptors" then
        note = "Best raptor camps"
    elseif skinning then
        note = "Best skinning targets"
    end
    if shown < #ranked then
        note = note .. "  ·  " .. tostring(#ranked - shown) .. " more"
    end
    return { note = note, targets = targets }
end

function ns:DropCardText(entry)
    local card = self:FarmCard(entry, 5)
    if #card.targets == 0 then
        return card.note or ""
    end
    local lines = { card.note }
    for i = 1, #card.targets do
        local target = card.targets[i]
        local bits = {}
        for j = 1, #target.drops do
            local drop = target.drops[j]
            bits[#bits + 1] = self:ItemLabel(drop.itemID) .. " " .. drop.label
        end
        lines[#lines + 1] = i .. ". " .. target.name .. "   " .. table.concat(bits, ", ")
    end
    return table.concat(lines, "\n")
end

function ns:GuideFor(entry)
    if not entry then
        return nil
    end
    if entry.grind then
        return {
            mapID = entry.mapID,
            spot = entry.zone,
            steps = {
                "Follow the pin to a camp in " .. (entry.zone or "this zone") .. ".",
                "Kill the listed mobs and loot every drop that sells.",
                "The gold figure adds the recorded Questie drops from those mobs.",
            },
        }
    end
    return GUIDES[entry.id]
end

local function DropItem(entry, itemID)
    local drop = DropData(entry)
    if not drop then
        return nil, nil
    end
    local items = drop.items or {}
    for i = 1, #items do
        if items[i].id == itemID then
            return drop, items[i]
        end
    end
    return drop, nil
end

-- Cloth and other drop farms use the Questie drop chance and farmable spawn count.
-- Wool stays near the old 60-an-hour estimate, and denser or richer camps scale from that.
-- Herb and vein yield uses the Questie node count in that zone, capped so the figure stays an estimate.
-- Common herbs use the 17 Dec 2026 doubling. Black Lotus stays on the catalog count.
-- Skinning leather and fishing keep the catalog estimate. Leather loot chance is not the skinning yield.
function ns:IsScarceItem(itemID)
    return ns.SCARCE_ITEMS and ns.SCARCE_ITEMS[itemID] and true or false
end

function ns:HourlyYield(entry, item, pace)
    pace = pace or 1
    if not entry or not item then
        return 0
    end
    if self:IsScarceItem(item.id) then
        return (item.perHour or 0) * pace
    end
    if item.loot or entry.grind then
        if item.rate then
            return self:FarmKills(entry, pace) * (item.rate / 100)
        end
        return 0
    end
    local drop, data = DropItem(entry, item.id)
    local herbalism = entry.skillLine == ns.SKILL.HERBALISM
    if data and data.nodes and data.nodes > 0 then
        local refNodes = 33
        local refHour = 40
        local cap = 72
        if entry.skillLine == ns.SKILL.MINING then
            refNodes = 87
            refHour = 56
        elseif herbalism then
            refHour = 80
            cap = 144
        end
        local hourly = data.nodes * refHour / refNodes
        if hourly > cap then
            hourly = cap
        end
        return hourly * pace
    end
    if drop and drop.source == "Dropped by" and data and data.rate and data.spawns and data.spawns > 0 then
        local density = data.spawns / 147
        if density < 0.5 then
            density = 0.5
        elseif density > 2 then
            density = 2
        end
        local hourly = 60 * (data.rate / 43.8758) * density
        if hourly > 110 then
            hourly = 110
        end
        return hourly * pace
    end
    local hourly = item.perHour or 0
    if herbalism then
        hourly = hourly * 2
        if hourly > 144 then
            hourly = 144
        end
    end
    return hourly * pace
end

function ns:FarmCamps(entry)
    local drop = DropData(entry)
    if drop and drop.camps and #drop.camps > 0 then
        return drop.camps
    end
    return nil
end

function ns:GuideYieldText(advice)
    if not advice or not advice.entry then
        return ""
    end
    local pace = self:FarmPace(advice.entry, self:ClassPace())
    local parts = {}
    local items = advice.shown or advice.entry.items
    local speed = nil
    for i = 1, #items do
        local row = items[i]
        local hourly = row.hourly or self:HourlyYield(advice.entry, row, pace)
        local count = math.floor(hourly + 0.5)
        parts[#parts + 1] = string.format("%d %s", count, self:ItemLabel(row.id))
        local price = self:ItemPrice(row.id)
        if price and not speed then
            speed = self:SaleSpeedText(price, hourly)
        end
    end
    local text = "About " .. table.concat(parts, " and ") .. " an hour, at a stable auction price after the cut."
    if advice.entry.kill then
        text = text .. " Kill gold adds the recorded drops from those mobs."
    end
    local drop = DropData(advice.entry)
    local first = items[1]
    local item = first and select(2, DropItem(advice.entry, first.id))
    if drop and drop.source == "Dropped by" and item and item.rate then
        text = text .. string.format(" Drop chance %.0f%%.", item.rate)
    elseif item and item.nodes and first and not self:IsScarceItem(first.id) then
        text = text .. string.format(" %d nodes in this zone.", item.nodes)
    end
    if speed then
        text = text .. " It " .. speed .. "."
    end
    return text
end

function ns:TakeMeThere(entry)
    local guide = self:GuideFor(entry)
    if not guide then
        self:Print("No map guide for that farm yet.")
        return false
    end
    if InCombat() then
        self:Print("Leave combat, then use Take me there.")
        return false
    end

    local mapID = guide.mapID
    local info = C_Map.GetMapInfo(mapID)
    if not info then
        self:Print("The map for " .. (entry.zone or "that farm") .. " is not available.")
        return false
    end

    local camps = self:FarmCamps(entry)
    local pinX, pinY, pinName = guide.x, guide.y, guide.spot
    if camps then
        self.campCursor = self.campCursor or {}
        local index = self.campCursor[entry.id] or 1
        if index > #camps then
            index = 1
        end
        local camp = camps[index]
        pinX, pinY, pinName = camp.x, camp.y, camp.name
        self.campCursor[entry.id] = index + 1
        self.activeCamp = { id = entry.id, index = index, name = camp.name, x = camp.x, y = camp.y }
    end

    local pinned = false
    local pinOK, pinErr = pcall(function()
        if pinX and pinY and C_Map.CanSetUserWaypointOnMap and C_Map.CanSetUserWaypointOnMap(mapID) then
            local point
            if UiMapPoint and UiMapPoint.CreateFromCoordinates then
                point = UiMapPoint.CreateFromCoordinates(mapID, pinX / 100, pinY / 100)
            end
            if point and C_Map.SetUserWaypoint then
                pinned = C_Map.SetUserWaypoint(point) and true or false
                if pinned and C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint then
                    C_SuperTrack.SetSuperTrackedUserWaypoint(true)
                end
            end
        elseif C_Map.ClearUserWaypoint then
            C_Map.ClearUserWaypoint()
        end
    end)
    if not pinOK then
        self:Print("Could not set the map pin: " .. tostring(pinErr))
        pinned = false
    end

    local mapOK, mapErr = pcall(C_Map.OpenWorldMap, mapID)
    if not mapOK and OpenWorldMap then
        mapOK, mapErr = pcall(OpenWorldMap, mapID)
    end
    if not mapOK then
        self:Print("Could not open the map: " .. tostring(mapErr))
        return false
    end

    local steps = guide.steps or {}
    self:Print(entry.title .. " in " .. entry.zone .. ".")
    if camps then
        self:Print("Camps from the local spawn data. Take me there again for the next camp.")
        for i = 1, #camps do
            local camp = camps[i]
            local mark = ""
            if self.activeCamp and self.activeCamp.index == i then
                mark = "  (pinned)"
            end
            self:Print(string.format("%d. %s  %.1f, %.1f  %d spawns%s", i, camp.name, camp.x, camp.y, camp.n, mark))
        end
    end
    if pinned then
        self:Print(string.format("Map pin set at %.1f, %.1f (%s). Follow the arrow.", pinX, pinY, pinName or entry.zone))
    else
        self:Print("Opened the " .. entry.zone .. " map. " .. (pinName or "Follow the steps in the Gold Farm window."))
    end
    local dropLines = self:DropLines(entry)
    for i = 1, #dropLines do
        self:Print(dropLines[i])
    end
    for i = 1, #steps do
        self:Print(i .. ". " .. steps[i])
    end
    if self.UI and self.UI.frame and self.UI.frame:IsShown() then
        pcall(self.UI.Refresh, self.UI)
    end
    return true
end
