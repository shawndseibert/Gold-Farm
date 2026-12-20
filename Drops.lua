-- Generated from local Forever QuestieDB drop tables and NPC records.
-- Mob types come from this client's creature cache, then public NPC tooltips.
-- id is the Questie NPC id. rate is the Questie drop chance when the local table has one.
-- spawns is how many times the NPC appears in the farm zone.
-- rank follows Questie: 1 elite, 2 rare elite, 3 boss, 4 rare. Missing rank means normal.
local _, ns = ...

ns.DROPS = {
    ["cloth-wool"] = {
        source = "Dropped by",
        items = {
            {
                id = 2592,
                name = "Wool Cloth",
                npcs = {
                    { id = 2392, name = "Delia Verana", typeName = "Humanoid", rate = 60, spawns = 1 },
                    { id = 2261, name = "Syndicate Watchman", typeName = "Humanoid", rate = 47.3784, spawns = 52 },
                    { id = 2260, name = "Syndicate Rogue", typeName = "Humanoid", rate = 47.2389, spawns = 16 },
                    { id = 2360, name = "Hillsbrad Farmhand", typeName = "Humanoid", rate = 45.9008, spawns = 23 },
                    { id = 2268, name = "Hillsbrad Footman", typeName = "Humanoid", rate = 42.1508, spawns = 17 },
                    { id = 2244, name = "Syndicate Shadow Mage", typeName = "Humanoid", rate = 40.6514, spawns = 26 },
                    { id = 2264, name = "Hillsbrad Tailor", typeName = "Humanoid", rate = 38.9313, spawns = 2 },
                    { id = 2403, name = "Farmer Getz", typeName = "Humanoid", rate = 37.0424, spawns = 6 },
                    { id = 232, name = "Farmer Ray", typeName = "Humanoid", rate = 33.1052, spawns = 1 },
                    { id = 2427, name = "Jailor Eston", typeName = "Humanoid", rate = 22.144, spawns = 2 },
                    { id = 2304, name = "Captain Ironhill", typeName = "Humanoid", rate = 18.8748, spawns = 3, rank = 1 },
                    { id = 2335, name = "Magistrate Burnside", typeName = "Humanoid", rate = 18.1088, spawns = 1 },
                    { id = 2450, name = "Miner Hackett", typeName = "Humanoid", rate = 17.7015, spawns = 1 },
                },
            },
        },
    },
    ["cloth-silk"] = {
        source = "Dropped by",
        items = {
            {
                id = 4306,
                name = "Silk Cloth",
                npcs = {
                    { id = 4677, name = "Doomwarder", typeName = "Demon", rate = 65.6302, spawns = 4 },
                    { id = 11561, name = "Undead Ravager", typeName = "Undead", rate = 65.4231, spawns = 26 },
                    { id = 4659, name = "Maraudine Marauder", typeName = "Humanoid", rate = 65.3423, spawns = 2 },
                    { id = 5771, name = "Jugkar Grim'rod", typeName = "Humanoid", rate = 64.2431, spawns = 1 },
                    { id = 11686, name = "Ghostly Raider", typeName = "Undead", rate = 63.3661, spawns = 1 },
                    { id = 11685, name = "Maraudine Priest", typeName = "Humanoid", rate = 63.3144, spawns = 2 },
                    { id = 4658, name = "Maraudine Stormer", typeName = "Humanoid", rate = 62.3574, spawns = 4 },
                    { id = 12976, name = "Kolkar Waylayer", typeName = "Humanoid", rate = 61.5152, spawns = 2 },
                    { id = 4653, name = "Gelkis Marauder", typeName = "Humanoid", rate = 61.4495, spawns = 6 },
                    { id = 4656, name = "Maraudine Mauler", typeName = "Humanoid", rate = 61.1398, spawns = 13 },
                    { id = 11559, name = "Outcast Necromancer", typeName = "Humanoid", rate = 60.9562, spawns = 4 },
                    { id = 4657, name = "Maraudine Windchaser", typeName = "Humanoid", rate = 60.0627, spawns = 14 },
                    { id = 4655, name = "Maraudine Wrangler", typeName = "Humanoid", rate = 59.9356, spawns = 15 },
                    { id = 4652, name = "Gelkis Mauler", typeName = "Humanoid", rate = 59.7859, spawns = 7 },
                    { id = 4663, name = "Burning Blade Augur", typeName = "Humanoid", rate = 59.2463, spawns = 23 },
                    { id = 6069, name = "Maraudine Khan Guard", typeName = "Humanoid", rate = 59.0229, spawns = 1 },
                    { id = 6070, name = "Maraudine Khan Advisor", typeName = "Humanoid", rate = 58.9416, spawns = 1 },
                    { id = 4651, name = "Gelkis Earthcaller", typeName = "Humanoid", rate = 58.7286, spawns = 14 },
                    { id = 4649, name = "Gelkis Windchaser", typeName = "Humanoid", rate = 57.9787, spawns = 26 },
                    { id = 4648, name = "Gelkis Stamper", typeName = "Humanoid", rate = 57.1234, spawns = 22 },
                    { id = 4705, name = "Burning Blade Invoker", typeName = "Humanoid", rate = 56.2249, spawns = 6 },
                    { id = 4647, name = "Gelkis Scout", typeName = "Humanoid", rate = 55.8779, spawns = 8 },
                    { id = 4646, name = "Gelkis Outrunner", typeName = "Humanoid", rate = 55.6744, spawns = 7 },
                    { id = 4645, name = "Magram Mauler", typeName = "Humanoid", rate = 53.4878, spawns = 6 },
                    { id = 4643, name = "Magram Pack Runner", typeName = "Humanoid", rate = 53.3294, spawns = 3 },
                    { id = 5760, name = "Lord Azrethoc", typeName = "Demon", rate = 53.1435, spawns = 1, rank = 1 },
                    { id = 4638, name = "Magram Scout", typeName = "Humanoid", rate = 52.9417, spawns = 6 },
                    { id = 6068, name = "Warug's Bodyguard", typeName = "Humanoid", rate = 52.809, spawns = 2 },
                    { id = 4642, name = "Magram Stormer", typeName = "Humanoid", rate = 52.2767, spawns = 10 },
                    { id = 4668, name = "Burning Blade Summoner", typeName = "Humanoid", rate = 49.4499, spawns = 13 },
                    { id = 4682, name = "Nether Sister", typeName = "Demon", rate = 33.9654, spawns = 4 },
                    { id = 5602, name = "Khan Shaka", typeName = "Humanoid", rate = 32.2176, spawns = 1 },
                    { id = 14226, name = "Kaskk", typeName = "Demon", rate = 30.3571, spawns = 1, rank = 4 },
                    { id = 223543, name = "Fel Interloper", rate = 25, spawns = 23 },
                    { id = 14225, name = "Prince Kellen", typeName = "Demon", rate = 24.8062, spawns = 1, rank = 4 },
                },
            },
        },
    },
    ["cloth-mageweave"] = {
        source = "Dropped by",
        items = {
            {
                id = 4338,
                name = "Mageweave Cloth",
                npcs = {
                    { id = 5471, name = "Dunemaul Ogre", typeName = "Humanoid", rate = 76.2028, spawns = 10 },
                    { id = 5473, name = "Dunemaul Ogre Mage", typeName = "Humanoid", rate = 74.7184, spawns = 7 },
                    { id = 5475, name = "Dunemaul Warlock", typeName = "Humanoid", rate = 74.5441, spawns = 17 },
                    { id = 12046, name = "Gor'marok the Ravager", typeName = "Humanoid", rate = 74.2583, spawns = 1 },
                    { id = 5474, name = "Dunemaul Brute", typeName = "Humanoid", rate = 73.4127, spawns = 30 },
                    { id = 5472, name = "Dunemaul Enforcer", typeName = "Humanoid", rate = 73.1701, spawns = 25 },
                    { id = 5467, name = "Deep Dweller", typeName = "Giant", rate = 66.6667, spawns = 1, rank = 1 },
                    { id = 5466, name = "Coast Strider", typeName = "Giant", rate = 52.8926, spawns = 10, rank = 1 },
                    { id = 7899, name = "Treasure Hunting Pirate", typeName = "Humanoid", rate = 41.7706, spawns = 6 },
                    { id = 7902, name = "Treasure Hunting Buccaneer", typeName = "Humanoid", rate = 41.5934, spawns = 6 },
                    { id = 15685, name = "Southsea Kidnapper", typeName = "Humanoid", rate = 40.4851, spawns = 5 },
                    { id = 7901, name = "Treasure Hunting Swashbuckler", typeName = "Humanoid", rate = 38.051, spawns = 6 },
                    { id = 7805, name = "Wastewander Scofflaw", typeName = "Humanoid", rate = 34.4252, spawns = 1 },
                    { id = 8201, name = "Omgorn the Lost", typeName = "Humanoid", rate = 28.9474, spawns = 1, rank = 4 },
                    { id = 5645, name = "Sandfury Hideskinner", typeName = "Humanoid", rate = 27.6763, spawns = 7, rank = 1 },
                    { id = 8203, name = "Kregg Keelhaul", typeName = "Humanoid", rate = 27.3349, spawns = 1, rank = 4 },
                    { id = 8202, name = "Cyclok the Mad", typeName = "Humanoid", rate = 25.7576, spawns = 1, rank = 4 },
                },
            },
        },
    },
    ["cloth-runecloth"] = {
        source = "Dropped by",
        items = {
            {
                id = 14047,
                name = "Runecloth",
                npcs = {
                    { id = 11284, name = "Dark Shade", typeName = "Undead", rate = 76.6444, spawns = 1, rank = 1 },
                    { id = 11611, name = "Cavalier Durgen", typeName = "Humanoid", rate = 75.5874, spawns = 1 },
                    { id = 4494, name = "Scarlet Spellbinder", typeName = "Humanoid", rate = 75.176, spawns = 9 },
                    { id = 11613, name = "Huntsman Radley", typeName = "Humanoid", rate = 74.7948, spawns = 1 },
                    { id = 1845, name = "High Protector Tarsen", typeName = "Humanoid", rate = 71.3886, spawns = 1 },
                    { id = 10608, name = "Scarlet Priest", typeName = "Humanoid", rate = 69.4044, spawns = 4, rank = 1 },
                    { id = 1831, name = "Scarlet Hunter", typeName = "Humanoid", rate = 68.2063, spawns = 11 },
                    { id = 1832, name = "Scarlet Magus", typeName = "Humanoid", rate = 66.8901, spawns = 9, rank = 1 },
                    { id = 1827, name = "Scarlet Sentinel", typeName = "Humanoid", rate = 66.3178, spawns = 24, rank = 1 },
                    { id = 12128, name = "Crimson Elite", typeName = "Humanoid", rate = 63.5121, spawns = 1, rank = 1 },
                    { id = 1836, name = "Scarlet Cavalier", typeName = "Humanoid", rate = 62.4869, spawns = 6, rank = 1 },
                    { id = 10996, name = "Fallen Hero", typeName = "Undead", rate = 60.4233, spawns = 75, rank = 1 },
                    { id = 11873, name = "Spectral Attendant", typeName = "Undead", rate = 44.7239, spawns = 3 },
                    { id = 1844, name = "Foreman Marcrid", typeName = "Humanoid", rate = 36.5217, spawns = 1, rank = 4 },
                    { id = 1843, name = "Foreman Jerris", typeName = "Humanoid", rate = 35.2273, spawns = 1, rank = 2 },
                    { id = 10580, name = "Fetid Zombie", typeName = "Undead", rate = 35.0905, spawns = 3 },
                    { id = 1850, name = "Putridius", typeName = "Undead", rate = 33.6735, spawns = 1, rank = 2 },
                    { id = 1848, name = "Lord Maldazzar", typeName = "Humanoid", rate = 33.0144, spawns = 1, rank = 4 },
                    { id = 1839, name = "Scarlet High Clerist", typeName = "Humanoid", rate = 30.4813, spawns = 3, rank = 2 },
                    { id = 1852, name = "Araj the Summoner", typeName = "Undead", rate = 26.8536, spawns = 1, rank = 1 },
                    { id = 1885, name = "Scarlet Smith", typeName = "Humanoid", rate = 24.9169, spawns = 1, rank = 4 },
                    { id = 1847, name = "Foulmane", typeName = "Undead", rate = 24.2188, spawns = 1, rank = 4 },
                    { id = 228612, name = "Festering Ghoul", rate = 22.2222, spawns = 18 },
                },
            },
        },
    },
    ["skin-wetlands-raptors"] = {
        source = "Skinned or looted from",
        items = {
            {
                id = 2319,
                name = "Medium Leather",
                npcs = {
                    { id = 1018, name = "Highland Razormaw", spawns = 37 },
                    { id = 1020, name = "Mottled Raptor", rate = 0.0897, spawns = 27 },
                    { id = 1019, name = "Elder Razormaw", rate = 1.7857, spawns = 22 },
                    { id = 1017, name = "Highland Scytheclaw", rate = 0.1026, spawns = 20 },
                    { id = 1021, name = "Mottled Screecher", rate = 0.1379, spawns = 16 },
                    { id = 1022, name = "Mottled Scytheclaw", rate = 0.1474, spawns = 14 },
                    { id = 1023, name = "Mottled Razormaw", rate = 0.1863, spawns = 9 },
                },
            },
            {
                id = 3685,
                name = "Raptor Egg",
                npcs = {
                    { id = 1018, name = "Highland Razormaw", spawns = 37 },
                    { id = 1020, name = "Mottled Raptor", spawns = 27 },
                    { id = 1015, name = "Highland Raptor", spawns = 22 },
                    { id = 1019, name = "Elder Razormaw", spawns = 22 },
                    { id = 1017, name = "Highland Scytheclaw", spawns = 20 },
                    { id = 1016, name = "Highland Lashtail", spawns = 18 },
                    { id = 1021, name = "Mottled Screecher", spawns = 16 },
                    { id = 1022, name = "Mottled Scytheclaw", spawns = 14 },
                    { id = 1023, name = "Mottled Razormaw", spawns = 9 },
                },
            },
        },
    },
    ["skin-heavy"] = {
        source = "Skinned or looted from",
        items = {
            {
                id = 4234,
                name = "Heavy Leather",
                npcs = {
                    { id = 1516, name = "Konda", typeName = "Beast", rate = 40, spawns = 1 },
                    { id = 730, name = "Tethis", typeName = "Beast", rate = 4.6512, spawns = 3, rank = 1 },
                    { id = 1514, name = "Mokk the Savage", typeName = "Beast", rate = 1.7857, spawns = 1 },
                    { id = 1511, name = "Enraged Silverback Gorilla", typeName = "Beast", rate = 1.038, spawns = 1 },
                    { id = 976, name = "Kurzen War Tiger", typeID = 1, rate = 0.8313, spawns = 2 },
                    { id = 977, name = "Kurzen War Panther", typeID = 1, rate = 0.546, spawns = 2 },
                    { id = 854, name = "Young Jungle Stalker", typeName = "Beast", rate = 0.4534, spawns = 4 },
                    { id = 856, name = "Young Lashtail Raptor", typeName = "Beast", rate = 0.3835, spawns = 1 },
                    { id = 1114, name = "Jungle Thunderer", typeID = 1, rate = 0.3087, spawns = 42 },
                    { id = 687, name = "Jungle Stalker", typeName = "Beast", rate = 0.2338, spawns = 43 },
                    { id = 1557, name = "Elder Mistvale Gorilla", typeName = "Beast", rate = 0.2248, spawns = 28 },
                    { id = 684, name = "Shadowmaw Panther", typeID = 1, rate = 0.1974, spawns = 77 },
                    { id = 1558, name = "Silverback Patriarch", typeName = "Beast", rate = 0.1962, spawns = 9 },
                    { id = 772, name = "Stranglethorn Tigress", typeID = 1, rate = 0.173, spawns = 77 },
                    { id = 690, name = "Cold Eye Basilisk", typeName = "Beast", rate = 0.1251, spawns = 19 },
                    { id = 689, name = "Crystal Spine Basilisk", typeID = 1, rate = 0.1182, spawns = 16 },
                    { id = 736, name = "Panther", typeID = 1, rate = 0.1111, spawns = 53 },
                    { id = 1550, name = "Thrashtail Basilisk", typeName = "Beast", rate = 0.105, spawns = 13 },
                    { id = 1085, name = "Elder Stranglethorn Tiger", typeName = "Beast", rate = 0.0982, spawns = 14 },
                    { id = 855, name = "Young Stranglethorn Raptor", typeName = "Beast", rate = 0.0883, spawns = 3 },
                    { id = 1152, name = "Snapjaw Crocolisk", typeID = 1, rate = 0.0855, spawns = 27 },
                    { id = 1108, name = "Mistvale Gorilla", typeName = "Beast", rate = 0.0839, spawns = 11 },
                    { id = 682, name = "Stranglethorn Tiger", typeID = 1, rate = 0.0789, spawns = 88 },
                    { id = 1151, name = "Saltwater Crocolisk", typeName = "Beast", rate = 0.0781, spawns = 13 },
                    { id = 685, name = "Stranglethorn Raptor", typeName = "Beast", rate = 0.0748, spawns = 14 },
                    { id = 1551, name = "Ironjaw Basilisk", typeName = "Beast", rate = 0.0745, spawns = 21 },
                    { id = 1713, name = "Elder Shadowmaw Panther", typeID = 1, rate = 0.0737, spawns = 9 },
                    { id = 686, name = "Lashtail Raptor", typeID = 1, rate = 0.0572, spawns = 29 },
                    { id = 683, name = "Young Panther", typeID = 1, rate = 0.0437, spawns = 24 },
                    { id = 688, name = "Stone Maw Basilisk", typeID = 1, rate = 0.0337, spawns = 5 },
                    { id = 681, name = "Young Stranglethorn Tiger", typeID = 1, rate = 0.032, spawns = 50 },
                    { id = 1150, name = "River Crocolisk", typeID = 1, rate = 0.0315, spawns = 13 },
                    { id = 728, name = "Bhag'thera", typeID = 1, rate = 0.0313, spawns = 17, rank = 1 },
                    { id = 2635, name = "Elder Saltwater Crocolisk", typeName = "Beast", rate = 0.0289, spawns = 4, rank = 1 },
                    { id = 729, name = "Sin'Dall", typeName = "Beast", rate = 0.0269, spawns = 2 },
                },
            },
        },
    },
    ["skin-thick"] = {
        source = "Skinned or looted from",
        items = {
            {
                id = 4304,
                name = "Thick Leather",
                npcs = {
                    { id = 223544, name = "Fel Interloper", rate = 17.3913, spawns = 11 },
                    { id = 5276, name = "Sprite Dragon", typeName = "Dragonkin", rate = 15.3846, spawns = 5 },
                    { id = 7875, name = "Hadoken Swiftstrider", typeName = "Humanoid", rate = 8.7912, spawns = 1, rank = 1 },
                    { id = 5349, name = "Arash-ethis", typeName = "Beast", rate = 3.4274, spawns = 1, rank = 4 },
                    { id = 5356, name = "Snarler", typeName = "Beast", rate = 1.5385, spawns = 1, rank = 4 },
                    { id = 221369, name = "Frenzied Whelp", rate = 1.2121, spawns = 29 },
                    { id = 7848, name = "Lurking Feral Scar", typeName = "Humanoid", rate = 1.0735, spawns = 0 },
                    { id = 5296, name = "Rage Scar Yeti", typeName = "Humanoid", rate = 0.4757, spawns = 8 },
                    { id = 8019, name = "Fyldren Moonfeather", typeName = "Humanoid", rate = 0.458, spawns = 1, rank = 1 },
                    { id = 5299, name = "Ferocious Rage Scar", typeName = "Humanoid", rate = 0.4199, spawns = 1 },
                    { id = 5297, name = "Elder Rage Scar", typeName = "Humanoid", rate = 0.4187, spawns = 5 },
                    { id = 5295, name = "Enraged Feral Scar", typeName = "Humanoid", rate = 0.4091, spawns = 12 },
                    { id = 12418, name = "Gordok Hyena", typeName = "Beast", rate = 0.3638, spawns = 13 },
                    { id = 5293, name = "Hulking Feral Scar", typeName = "Humanoid", rate = 0.3581, spawns = 12 },
                    { id = 5292, name = "Feral Scar Yeti", typeName = "Humanoid", rate = 0.2856, spawns = 16 },
                    { id = 5288, name = "Rabid Longtooth", typeName = "Beast", rate = 0.2281, spawns = 27 },
                    { id = 5262, name = "Groddoc Thunderer", typeName = "Beast", rate = 0.2009, spawns = 34 },
                    { id = 5260, name = "Groddoc Ape", typeName = "Beast", rate = 0.1759, spawns = 26 },
                    { id = 5274, name = "Ironfur Patriarch", typeName = "Beast", rate = 0.1645, spawns = 28 },
                    { id = 5307, name = "Vale Screecher", typeName = "Beast", rate = 0.1571, spawns = 4 },
                    { id = 5306, name = "Frayfeather Patriarch", typeName = "Beast", rate = 0.1566, spawns = 8 },
                    { id = 12800, name = "Chimaerok", typeName = "Beast", rate = 0.1342, spawns = 8, rank = 1 },
                    { id = 5268, name = "Ironfur Bear", typeName = "Beast", rate = 0.1241, spawns = 67 },
                    { id = 5287, name = "Longtooth Howler", typeName = "Beast", rate = 0.1232, spawns = 38 },
                    { id = 5272, name = "Grizzled Ironfur Bear", typeName = "Beast", rate = 0.1183, spawns = 32 },
                    { id = 5278, name = "Sprite Darter", typeName = "Dragonkin", rate = 0.088, spawns = 21 },
                    { id = 5304, name = "Frayfeather Stagwing", typeName = "Beast", rate = 0.0745, spawns = 19 },
                },
            },
        },
    },
    ["skin-rugged"] = {
        source = "Skinned or looted from",
        items = {
            {
                id = 8170,
                name = "Rugged Leather",
                npcs = {
                    { id = 6502, name = "Plated Stegodon", typeName = "Beast", rate = 8.3333, spawns = 7, rank = 1 },
                    { id = 6583, name = "Gruff", typeName = "Beast", rate = 2.439, spawns = 1, rank = 2 },
                    { id = 6585, name = "Uhk'loc", typeName = "Beast", rate = 1.9366, spawns = 1, rank = 4 },
                    { id = 6514, name = "Un'Goro Gorilla", typeName = "Beast", rate = 0.1666, spawns = 26 },
                    { id = 6513, name = "Un'Goro Stomper", typeName = "Beast", rate = 0.1581, spawns = 26 },
                    { id = 9622, name = "U'cha", typeName = "Beast", rate = 0.1281, spawns = 1 },
                    { id = 6516, name = "Un'Goro Thunderer", typeName = "Beast", rate = 0.1275, spawns = 26 },
                    { id = 9164, name = "Elder Diemetradon", typeName = "Beast", rate = 0.1264, spawns = 54 },
                    { id = 269206, name = "Venomhide Ravasaur", typeName = "Beast", rate = 0.0963, spawns = 22 },
                    { id = 9167, name = "Frenzied Pterrordax", typeName = "Beast", rate = 0.0901, spawns = 202 },
                    { id = 9165, name = "Fledgling Pterrordax", typeName = "Beast", rate = 0.0255, spawns = 17 },
                    { id = 6506, name = "Ravasaur Runner", typeName = "Beast", rate = 0.0228, spawns = 21 },
                },
            },
        },
    },
    ["herb-briarthorn"] = {
        source = "Gathered",
        items = {
            {
                id = 2450,
                name = "Briarthorn",
                node = "Briarthorn",
                npcs = {
                },
            },
            {
                id = 2453,
                name = "Bruiseweed",
                node = "Bruiseweed",
                npcs = {
                },
            },
        },
    },
    ["herb-kingsblood"] = {
        source = "Gathered",
        items = {
            {
                id = 3356,
                name = "Kingsblood",
                node = "Kingsblood",
                npcs = {
                },
            },
        },
    },
    ["herb-fadeleaf"] = {
        source = "Gathered",
        items = {
            {
                id = 3818,
                name = "Fadeleaf",
                node = "Fadeleaf",
                npcs = {
                },
            },
        },
    },
    ["herb-sungrass"] = {
        source = "Gathered",
        items = {
            {
                id = 8838,
                name = "Sungrass",
                npcs = {
                },
            },
        },
    },
    ["herb-blindweed"] = {
        source = "Gathered",
        items = {
            {
                id = 8839,
                name = "Blindweed",
                npcs = {
                },
            },
        },
    },
    ["herb-gromsblood"] = {
        source = "Gathered",
        items = {
            {
                id = 8846,
                name = "Gromsblood",
                node = "Gromsblood",
                npcs = {
                    { id = 7138, name = "Irontree Wanderer", typeName = "Elemental", rate = 0.9762, spawns = 3 },
                    { id = 7139, name = "Irontree Stomper", typeName = "Elemental", rate = 0.9322, spawns = 26 },
                    { id = 7149, name = "Withered Protector", typeName = "Elemental", rate = 0.6593, spawns = 1 },
                    { id = 7101, name = "Warpwood Shredder", typeName = "Elemental", rate = 0.4892, spawns = 12 },
                    { id = 7100, name = "Warpwood Moss Flayer", typeName = "Elemental", rate = 0.4819, spawns = 18 },
                },
            },
        },
    },
    ["herb-dreamfoil-ungoro"] = {
        source = "Gathered",
        items = {
            {
                id = 13463,
                name = "Dreamfoil",
                npcs = {
                },
            },
            {
                id = 13464,
                name = "Golden Sansam",
                npcs = {
                },
            },
        },
    },
    ["herb-plaguebloom"] = {
        source = "Gathered",
        items = {
            {
                id = 13466,
                name = "Plaguebloom",
                node = "Plaguebloom",
                npcs = {
                },
            },
        },
    },
    ["herb-icecap"] = {
        source = "Gathered",
        items = {
            {
                id = 13467,
                name = "Icecap",
                node = "Icecap",
                npcs = {
                },
            },
        },
    },
    ["herb-lotus-epl"] = {
        source = "Gathered",
        items = {
            {
                id = 13468,
                name = "Black Lotus",
                node = "Black Lotus",
                npcs = {
                },
            },
            {
                id = 13466,
                name = "Plaguebloom",
                node = "Plaguebloom",
                npcs = {
                },
            },
        },
    },
    ["herb-lotus-bs"] = {
        source = "Gathered",
        items = {
            {
                id = 13468,
                name = "Black Lotus",
                node = "Black Lotus",
                npcs = {
                },
            },
            {
                id = 13463,
                name = "Dreamfoil",
                npcs = {
                },
            },
        },
    },
    ["mine-tin"] = {
        source = "Gathered",
        items = {
            {
                id = 2771,
                name = "Tin Ore",
                npcs = {
                },
            },
        },
    },
    ["mine-iron"] = {
        source = "Gathered",
        items = {
            {
                id = 2772,
                name = "Iron Ore",
                node = "Iron Deposit",
                npcs = {
                },
            },
        },
    },
    ["mine-mithril"] = {
        source = "Gathered",
        items = {
            {
                id = 3858,
                name = "Mithril Ore",
                node = "Mithril Deposit",
                npcs = {
                },
            },
        },
    },
    ["mine-thorium-ungoro"] = {
        source = "Gathered",
        items = {
            {
                id = 10620,
                name = "Thorium Ore",
                node = "Small Thorium Vein",
                npcs = {
                },
            },
            {
                id = 12363,
                name = "Arcane Crystal",
                npcs = {
                },
            },
        },
    },
    ["mine-thorium-winterspring"] = {
        source = "Gathered",
        items = {
            {
                id = 10620,
                name = "Thorium Ore",
                node = "Small Thorium Vein",
                npcs = {
                },
            },
            {
                id = 12363,
                name = "Arcane Crystal",
                npcs = {
                },
            },
        },
    },
}
