-- rTooltip: core
-- zork, 2018

-----------------------------
-- Variables
-----------------------------

local A, L = ...

local unpack, type = unpack, type
local issecretvalue = issecretvalue or function() return false end
local RAID_CLASS_COLORS, FACTION_BAR_COLORS, ICON_LIST = RAID_CLASS_COLORS, FACTION_BAR_COLORS, ICON_LIST
local GameTooltip, GameTooltipStatusBar = GameTooltip, GameTooltipStatusBar
local GameTooltipTextRight1, GameTooltipTextRight2, GameTooltipTextRight3, GameTooltipTextRight4, GameTooltipTextRight5, GameTooltipTextRight6, GameTooltipTextRight7, GameTooltipTextRight8 = GameTooltipTextRight1, GameTooltipTextRight2, GameTooltipTextRight3, GameTooltipTextRight4, GameTooltipTextRight5, GameTooltipTextRight6, GameTooltipTextRight7, GameTooltipTextRight8
local GameTooltipTextLeft1, GameTooltipTextLeft2, GameTooltipTextLeft3, GameTooltipTextLeft4, GameTooltipTextLeft5, GameTooltipTextLeft6, GameTooltipTextLeft7, GameTooltipTextLeft8 = GameTooltipTextLeft1, GameTooltipTextLeft2, GameTooltipTextLeft3, GameTooltipTextLeft4, GameTooltipTextLeft5, GameTooltipTextLeft6, GameTooltipTextLeft7, GameTooltipTextLeft8
local classColorHex, factionColorHex = {}, {}

-----------------------------
-- Config
-----------------------------

local cfg = {}
cfg.textColor = {0.4,0.4,0.4}
cfg.bossColor = {1,0,0}
cfg.eliteColor = {1,0,0.5}
cfg.rareeliteColor = {1,0.5,0}
cfg.rareColor = {1,0.5,0}
cfg.levelColor = {0.8,0.8,0.5}
cfg.deadColor = {0.5,0.5,0.5}
cfg.targetColor = {1,0.5,0.5}
cfg.guildColor = {1,0,1}
cfg.afkColor = {0,1,1}
cfg.scale = 0.95
cfg.fontFamily = STANDARD_TEXT_FONT
cfg.backdrop = {
  bgFile = "Interface\\Buttons\\WHITE8x8",
  bgColor = {0.08,0.08,0.1,0.92},
  edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
  borderColor = {0.1,0.1,0.1,0.6},
  itemBorderColorAlpha = 0.9,
  tile = false,
  tileEdge = false,
  tileSize = 16,
  edgeSize = 16,
  insets = {left=3, right=3, top=3, bottom=3}
}

-----------------------------
-- Functions
-----------------------------

local function GetHexColor(color)
  if color.r then
    return ("%.2x%.2x%.2x"):format(color.r*255, color.g*255, color.b*255)
  else
    local r,g,b,a = unpack(color)
    return ("%.2x%.2x%.2x"):format(r*255, g*255, b*255)
  end
end

local function GetTarget(unit)
  if not unit or issecretvalue(unit) then return "Unknown" end
  local isPlayerUnit = UnitIsUnit(unit, "player")
  if issecretvalue(isPlayerUnit) then return "Unknown" end
  if isPlayerUnit then
    return ("|cffff0000%s|r"):format("<YOU>")
  end
  local isPlayer = UnitIsPlayer(unit)
  if issecretvalue(isPlayer) then return "Unknown" end
  if isPlayer then
    local _, class = UnitClass(unit)
    local name = UnitName(unit)
    if issecretvalue(class) or issecretvalue(name) then return "Unknown" end
    return ("|cff%s%s|r"):format(classColorHex[class] or "ffffff", name)
  end
  local reaction = UnitReaction(unit, "player")
  local name = UnitName(unit)
  if issecretvalue(reaction) or issecretvalue(name) then return "Unknown" end
  if reaction then
    return ("|cff%s%s|r"):format(factionColorHex[reaction] or "ffffff", name)
  end
  return ("|cffffffff%s|r"):format(name or "Unknown")
end

local function OnTooltipSetUnit(self)
  local unitName, unit = self:GetUnit()
  if not unit or issecretvalue(unit) then return end
  rLib:setBackdropStyle(self, cfg.backdrop)
  --color tooltip textleft2..8
  GameTooltipTextLeft2:SetTextColor(unpack(cfg.textColor))
  local isPlayer = UnitIsPlayer(unit)
  if issecretvalue(isPlayer) then return end
  if not isPlayer then
    --unit is not a player
    --color textleft1 and statusbar by faction color
    local reaction = UnitReaction(unit, "player")
    if not issecretvalue(reaction) and reaction then
      local color = FACTION_BAR_COLORS[reaction]
      if color then
        cfg.barColor = color
        GameTooltipStatusBar:SetStatusBarColor(color.r,color.g,color.b)
        GameTooltipTextLeft1:SetTextColor(color.r,color.g,color.b)
      end
    end
    --color textleft2 by classificationcolor
    local unitClassification = UnitClassification(unit)
    if issecretvalue(unitClassification) then unitClassification = nil end
    local levelLine
    if string.find(GameTooltipTextLeft2:GetText() or "empty", "%a%s%d") then
      levelLine = GameTooltipTextLeft2
    elseif GameTooltipTextLeft3 ~= nil and string.find(GameTooltipTextLeft3:GetText() or "empty", "%a%s%d") then
      GameTooltipTextLeft2:SetTextColor(unpack(cfg.guildColor)) --seems like the npc has a description, use the guild color for this
      levelLine = GameTooltipTextLeft3
    end
    if levelLine then
      local l = UnitLevel(unit)
      if not issecretvalue(l) then
        local color = GetCreatureDifficultyColor((l > 0) and l or 999)
        levelLine:SetTextColor(color.r,color.g,color.b)
      end
    end
    local level = UnitLevel(unit)
    if unitClassification == "worldboss" or (not issecretvalue(level) and level == -1) then
      self:AppendText(" |cffff0000{B}|r")
      GameTooltipTextLeft2:SetTextColor(unpack(cfg.bossColor))
    elseif unitClassification == "rare" then
      self:AppendText(" |cffff9900{R}|r")
    elseif unitClassification == "rareelite" then
      self:AppendText(" |cffff0000{R+}|r")
    elseif unitClassification == "elite" then
      self:AppendText(" |cffff6666{E}|r")
    end
  else
    --unit is any player
    local _, unitClass = UnitClass(unit)
    if issecretvalue(unitClass) then return end
    --color textleft1 and statusbar by class color
    local color = RAID_CLASS_COLORS[unitClass]
    cfg.barColor = color
    GameTooltipStatusBar:SetStatusBarColor(color.r,color.g,color.b)
    GameTooltipTextLeft1:SetTextColor(color.r,color.g,color.b)
    --color textleft2 by guildcolor
    local unitGuild = GetGuildInfo(unit)
    if issecretvalue(unitGuild) then unitGuild = nil end
    if unitGuild then
      GameTooltipTextLeft2:SetText("<"..unitGuild..">")
      GameTooltipTextLeft2:SetTextColor(unpack(cfg.guildColor))
    end
    local levelLine = unitGuild and GameTooltipTextLeft3 or GameTooltipTextLeft2
    local l = UnitLevel(unit)
    if not issecretvalue(l) then
      local color = GetCreatureDifficultyColor((l > 0) and l or 999)
      levelLine:SetTextColor(color.r,color.g,color.b)
    end
    --afk?
    local isAFK = UnitIsAFK(unit)
    if not issecretvalue(isAFK) and isAFK then
      self:AppendText((" |cff%s<AFK>|r"):format(cfg.afkColorHex))
    end
    local itemLevel = L.GetItemLevel(unit)
    if itemLevel then
      self:AddLine(("iLvl %.1f"):format(itemLevel), 0.9, 0.9, 0.9)
    end
  end
  --dead?
  local isDead = UnitIsDeadOrGhost(unit)
  if not issecretvalue(isDead) and isDead then
    GameTooltipTextLeft1:SetTextColor(unpack(cfg.deadColor))
  end
  --target line
  local targetUnit = unit .. "target"
  local hasTarget = UnitExists(targetUnit)
  if not issecretvalue(hasTarget) and hasTarget then
    GameTooltip:AddDoubleLine(("|cff%s%s|r"):format(cfg.targetColorHex, "Target"),GetTarget(targetUnit) or "Unknown")
  end
end

local function OnTooltipSetItem(self)
  if self.TopOverlay then self.TopOverlay:Hide() end
  if self.BottomOverlay then self.BottomOverlay:Hide() end
  if not self.GetItem then return end
  rLib:setBackdropStyle(frame, cfg.backdrop)
  local _, itemLink = self:GetItem()
  if itemLink then
    local _, _, itemRarity = C_Item.GetItemInfo(itemLink)
    local r,g,b = 1,1,1
    if itemRarity then
      r,g,b = C_Item.GetItemQualityColor(itemRarity)
    end
    if self.backdrop then
      self.backdrop:SetBackdropBorderColor(r,g,b,cfg.backdrop.itemBorderColorAlpha)
    end
  end
end

local function SetStatusBarColor(self,r,g,b)
  if not cfg.barColor then return end
  if r == cfg.barColor.r and g == cfg.barColor.g and b == cfg.barColor.b then return end
  self:SetStatusBarColor(cfg.barColor.r,cfg.barColor.g,cfg.barColor.b)
end

local function ClearBackdropStyle(self,style)
  if self.TopOverlay then self.TopOverlay:Hide() end
  if self.BottomOverlay then self.BottomOverlay:Hide() end
  rLib:setBackdropStyle(frame, cfg.backdrop)
end

-----------------------------
-- Init
-----------------------------

--hex class colors
for class, color in next, RAID_CLASS_COLORS do
  classColorHex[class] = GetHexColor(color)
end
--hex reaction colors
for i = 1, #FACTION_BAR_COLORS do
  factionColorHex[i] = GetHexColor(FACTION_BAR_COLORS[i])
end

cfg.targetColorHex = GetHexColor(cfg.targetColor)
cfg.afkColorHex = GetHexColor(cfg.afkColor)

GameTooltipHeaderText:SetFont(cfg.fontFamily, 16, "")
GameTooltipHeaderText:SetShadowOffset(1,-2)
GameTooltipHeaderText:SetShadowColor(0,0,0,0.75)
GameTooltipText:SetFont(cfg.fontFamily, 14, "")
GameTooltipText:SetShadowOffset(1,-2)
GameTooltipText:SetShadowColor(0,0,0,0.75)
Tooltip_Small:SetFont(cfg.fontFamily, 12, "")
Tooltip_Small:SetShadowOffset(1,-2)
Tooltip_Small:SetShadowColor(0,0,0,0.75)

--gametooltip statusbar
GameTooltipStatusBar:ClearAllPoints()
GameTooltipStatusBar:SetPoint("LEFT",5,0)
GameTooltipStatusBar:SetPoint("RIGHT",-5,0)
GameTooltipStatusBar:SetPoint("TOP",0,-2.5)
GameTooltipStatusBar:SetHeight(4)

--gametooltip statusbar bg
GameTooltipStatusBar.bg = GameTooltipStatusBar:CreateTexture(nil,"BACKGROUND",nil,-8)
GameTooltipStatusBar.bg:SetAllPoints()
GameTooltipStatusBar.bg:SetColorTexture(1,1,1)
GameTooltipStatusBar.bg:SetVertexColor(0,0,0,0.5)

--set backdrop again when clearing tooltip
local tooltips = {
  GameTooltip,
  ShoppingTooltip1,
  ShoppingTooltip2,
  ItemRefTooltip,
  ItemRefShoppingTooltip1,
  ItemRefShoppingTooltip2,
  WorldMapTooltip,
  WorldMapCompareTooltip1,
  WorldMapCompareTooltip2,
  SmallTextTooltip
}

for i, tooltip in next, tooltips do
  if tooltip:HasScript("OnTooltipCleared") then
    tooltip:HookScript("OnTooltipCleared", ClearBackdropStyle)
  end
end

--hide normal borders sothat backdrop is visible
GameTooltip.NineSlice.TopLeftCorner:SetAlpha(0)
GameTooltip.NineSlice.TopEdge:SetAlpha(0)
GameTooltip.NineSlice.TopRightCorner:SetAlpha(0)
GameTooltip.NineSlice.RightEdge:SetAlpha(0)
GameTooltip.NineSlice.BottomRightCorner:SetAlpha(0)
GameTooltip.NineSlice.BottomEdge:SetAlpha(0)
GameTooltip.NineSlice.BottomLeftCorner:SetAlpha(0)
GameTooltip.NineSlice.LeftEdge:SetAlpha(0)

--hook to tooltip text setters
hooksecurefunc(GameTooltipStatusBar,"SetStatusBarColor", SetStatusBarColor)
TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, OnTooltipSetUnit)
TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, OnTooltipSetItem)

local function TooltipAddSpellID(self,spellid)
  if not spellid then return end
  self:AddDoubleLine("|cff0099ffspellid|r",spellid)
  self:Show()
end

hooksecurefunc(GameTooltip, "SetUnitBuff", function(self,...)
  TooltipAddSpellID(self,select(10,UnitBuff(...)))
end)

hooksecurefunc(GameTooltip, "SetUnitDebuff", function(self,...)
  TooltipAddSpellID(self,select(10,UnitDebuff(...)))
end)

hooksecurefunc(GameTooltip, "SetUnitAura", function(self,...)
  TooltipAddSpellID(self,select(10,UnitAura(...)))
end)

hooksecurefunc("SetItemRef", function(link)
  local type, value = link:match("(%a+):(.+)")
  if type == "spell" then
    TooltipAddSpellID(ItemRefTooltip,value:match("([^:]+)"))
  end
end)

TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Spell, function(self)
  rLib:setBackdropStyle(self, cfg.backdrop)
  TooltipAddSpellID(self,select(2,self:GetSpell()))
end)
