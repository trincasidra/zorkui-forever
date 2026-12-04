
-- rUnitFramesConfig: raid
-- zork, 2016

-----------------------------
-- Variables
-----------------------------

local A, L = ...

-----------------------------
-- Raid Config
-----------------------------

L.C.raid = {
  enabled = true,
  size = {125,30},
  points = { --list of 8 points, one for each raid group
    {"CENTER",-800,200},
    {"TOP", "rUnitFramesRaidHeader1", "BOTTOM", 0, -10},
    {"TOPLEFT", "rUnitFramesRaidHeader1", "TOPRIGHT", 10, 0},
    {"TOP", "rUnitFramesRaidHeader3", "BOTTOM", 0, -10},
    {"TOPLEFT", "rUnitFramesRaidHeader3", "TOPRIGHT", 10, 0},
    {"TOP", "rUnitFramesRaidHeader5", "BOTTOM", 0, -10},
    {"TOPLEFT", "rUnitFramesRaidHeader5", "TOPRIGHT", 10, 0},
    {"TOP", "rUnitFramesRaidHeader7", "BOTTOM", 0, -10},
  },
  scale = 1*L.C.globalscale,
  --healthbar
  healthbar = {
    --health and absorb bar cannot be disabled, they match the size of the frame
    colorDisconnected = true,
    colorClass = true,
    colorReaction = true,
    colorHealth = true,
    colorThreat = true,
    frequentUpdates = true,
    name = {
      enabled = true,
      points = {
        {"LEFT",2,0},
        {"RIGHT",-2,0},
      },
      size = 16,
      align = "CENTER",
      tag = "[rUnitFrames:firstName][rUnitFrames:role]",
    },
    debuffHighlight = false,
  },
  --raidmark
  raidmark = {
    enabled = true,
    size = {18,18},
    point = {"CENTER","TOP",0,0},
  },
  setup = {
    template = nil,
    visibility = "custom [group:raid] show;hide",
    showPlayer = false,
    showParty = false,
    showRaid = true,
    point = "TOP",
    xOffset = 0,
    yOffset = -5,
  },
  auraTrackers = {
    enabled = true,
    size = 14,
    shape = "SQUARE",
    filter = "HELPFUL|PLAYER",
    indicators = {
      {name = "Prayer of Mending", point = {"BOTTOMRIGHT", -1, 0}, color = {1, 0.62, 0}, spellIDs = {[401877] = true, [1240848] = true, [1240849] = true}},
      {name = "Power Word: Shield", point = {"TOPRIGHT", -1, 0}, color = {0.58, 0.31, 0.66}, spellIDs = {[17] = true, [592] = true, [600] = true, [3747] = true, [6065] = true, [6066] = true, [10898] = true, [10899] = true, [10900] = true, [10901] = true}},
      {name = "Power Infusion", point = {"BOTTOMRIGHT", -1, 0}, color = {0.59, 0.22, 0.37}, spellIDs = {[10060] = true}},
      {name = "Rejuvenation", point = {"TOPRIGHT", -1, 0}, color = {0.58, 0.31, 0.66}, spellIDs = {[774] = true, [1058] = true, [1430] = true, [2090] = true, [2091] = true, [3627] = true, [8910] = true, [9839] = true, [9840] = true, [9841] = true, [25299] = true}},
      {name = "Regrowth", point = {"TOPRIGHT", -18, 0}, color = {0.39, 0.73, 0.42}, spellIDs = {[8936] = true, [8938] = true, [8939] = true, [8940] = true, [8941] = true, [9750] = true, [9856] = true, [9857] = true, [9858] = true}},
      {name = "Wild Growth", point = {"BOTTOMRIGHT", -1, 0}, color = {0.72, 0.58, 0.26}, spellIDs = {[408120] = true, [1238214] = true, [1238215] = true}},
      {name = "Tranquility", point = {"BOTTOMRIGHT", -18, 0}, color = {0.52, 0.52, 0.52}, spellIDs = {[740] = true, [8918] = true, [9862] = true, [9863] = true}},
      {name = "Riptide", point = {"TOPRIGHT", -1, 0}, color = {0.31, 0.42, 0.72}, spellIDs = {[408521] = true, [1239242] = true, [1239243] = true}},
      -- Other stuff from retail in case we need to add more indicators in the future
      -- {name = "Guardian Spirit", point = {"TOPLEFT", 1, -1}, color = {0.22, 0.55, 0.54}, spellIDs = {[47788] = true}},
      -- {name = "Atonement", point = {"BOTTOMRIGHT", -1, 1}, color = {0.65, 0.62, 0.30}, spellIDs = {[194384] = true}},
      -- {name = "Pain Suppression", point = {"TOPLEFT", 1, -1}, color = {0.22, 0.55, 0.54}, spellIDs = {[33206] = true}},
      -- {name = "Void Shield", point = {"TOPRIGHT", -1, -1}, color = {0.58, 0.31, 0.66}, spellIDs = {[1253593] = true}},
      -- {name = "Lifebloom", point = {"TOPLEFT", 1, -1}, color = {0.14, 0.39, 0.14}, spellIDs = {[33763] = true}},
      -- {name = "Symbiotic Relationship", point = {"BOTTOMLEFT", 1, 1}, color = {0.24, 0.58, 0.55}, spellIDs = {}},
      -- {name = "Renewing Mist", point = {"TOPRIGHT", -1, -1}, color = {0.20, 0.67, 0.54}, spellIDs = {[119611] = true}},
      -- {name = "Enveloping Mist", point = {"BOTTOMRIGHT", -1, 1}, color = {0.70, 0.66, 0.42}, spellIDs = {[124682] = true}},
      -- {name = "Life Cocoon", point = {"TOPLEFT", 1, -1}, color = {0.15, 0.50, 0.45}, spellIDs = {[116849] = true}},
      -- {name = "Soothing Mist", point = {"TOP", 0, -1}, color = {0.31, 0.57, 0.34}, spellIDs = {[115175] = true}},
      -- {name = "Earth Shield", point = {"TOPLEFT", 1, -1}, color = {0.34, 0.28, 0.22}, spellIDs = {[974] = true, [383648] = true}},
      -- {name = "Beacon of Light", point = {"TOPLEFT", 1, -1}, color = {0.40, 0.26, 0.48}, spellIDs = {[53563] = true}},
      -- {name = "Beacon of Faith", point = {"TOPLEFT", 18, -1}, color = {0.40, 0.26, 0.48}, spellIDs = {[156910] = true}},
      -- {name = "Dawnlight", point = {"TOPRIGHT", -1, -1}, color = {0.70, 0.66, 0.42}, spellIDs = {[431377] = true}},
    },
  },
}
