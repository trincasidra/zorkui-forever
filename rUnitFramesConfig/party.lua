
-- rUnitFramesConfig: party
-- zork, 2016

-----------------------------
-- Variables
-----------------------------

local A, L = ...

-----------------------------
-- Party Config
-----------------------------

L.C.party = {
  enabled = true,
  size = {180,26},
  point = {"CENTER",-800,200},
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
        {"TOPLEFT",2,10},
        {"TOPRIGHT",-2,10},
      },
      size = 17,
      tag = "[rUnitFramesConfig:pvpStatus<$ ][rUnitFrames:firstName][rUnitFrames:leader][rUnitFrames:role]",
    },
    health = {
      enabled = false,
      point = {"RIGHT",-2,0},
      size = 16,
      tag = "[rUnitFrames:health]",
    },
    debuffHighlight = false,
  },
  --powerbar
  powerbar = {
    enabled = true,
    size = {180,5},
    point = {"TOP","BOTTOM",0,-4}, --if no relativeTo is given the frame base will be the relativeTo reference
    colorPower = true,
  },
  --raidmark
  raidmark = {
    enabled = true,
    size = {18,18},
    point = {"CENTER","TOP",0,0},
  },
  --debuffs
  debuffs = {
    enabled = true,
    point = {"LEFT","RIGHT",10,-4},
    num = 5,
    cols = 5,
    size = 36,
    spacing = 5,
    initialAnchor = "TOPLEFT",
    growthX = "RIGHT",
    growthY = "DOWN",
    disableCooldown = false,
    showDuration = false,
    showDebuffBorder = true,
    showDebuffIndicator = true,
    dispelBorderStyle = Enum.CustomAuraButtonDispelTypeTextureStyle.Border
  },
  setup = {
    template = nil,
    visibility = "custom [group:raid] hide;show",
    showPlayer = true,
    showParty = true,
    showRaid = false,
    point = "TOP",
    xOffset = 0,
    yOffset = -28,
  },
  auraTrackers = {
    enabled = true,
    size = 18,
    shape = "CIRCLE",
    filter = "HELPFUL|PLAYER",
    indicators = {
      {name = "Prayer of Mending", point = {"TOPRIGHT", -23, 8}, color = {1, 0.62, 0}, spellIDs = {[401877] = true, [1240848] = true, [1240849] = true}},
      {name = "Power Word: Shield", point = {"TOPRIGHT", -1, 8}, color = {0.52, 0.52, 0.52}, spellIDs = {[17] = true, [592] = true, [600] = true, [3747] = true, [6065] = true, [6066] = true, [10898] = true, [10899] = true, [10900] = true, [10901] = true}},
      {name = "Power Infusion", point = {"TOPRIGHT", -23, 8}, color = {0.59, 0.22, 0.37}, spellIDs = {[10060] = true}},
      {name = "Rejuvenation", point = {"TOPRIGHT", -1, 8}, color = {0.58, 0.31, 0.66}, spellIDs = {[774] = true, [1058] = true, [1430] = true, [2090] = true, [2091] = true, [3627] = true, [8910] = true, [9839] = true, [9840] = true, [9841] = true, [25299] = true}},
      {name = "Regrowth", point = {"TOPRIGHT", -23, 8}, color = {0.39, 0.73, 0.42}, spellIDs = {[8936] = true, [8938] = true, [8939] = true, [8940] = true, [8941] = true, [9750] = true, [9856] = true, [9857] = true, [9858] = true}},
      {name = "Wild Growth", point = {"TOPRIGHT", -45, 8}, color = {0.72, 0.58, 0.26}, spellIDs = {[408120] = true, [1238214] = true, [1238215] = true}},
      {name = "Tranquility", point = {"TOPRIGHT", -67, 8}, color = {0.52, 0.52, 0.52}, spellIDs = {[740] = true, [8918] = true, [9862] = true, [9863] = true}},
      {name = "Riptide", point = {"TOPRIGHT", -1, 8}, color = {0.31, 0.42, 0.72}, spellIDs = {[408521] = true, [1239242] = true, [1239243] = true}},
    },
  },
}
