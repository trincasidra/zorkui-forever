
-- rUnitFrames: templates/nameplate
-- zork, 2016

-----------------------------
-- Variables
-----------------------------

local A, L = ...

-----------------------------
-- CreateNamePlateStyle
-----------------------------

if not L.C.nameplate or not L.C.nameplate.enabled then return end

local issecretvalue = issecretvalue or function() return false end

local function UpdateNamePlateStyle(self, event, unit)
  if unit ~= self.__unit then return end
  local reaction = UnitReaction(unit, "player")
  local nameOnly = false
  if not issecretvalue(reaction) and type(reaction) == "number" then
    if reaction > 4 then
      nameOnly = true
    elseif reaction == 4 then
      local canAttack = UnitCanAttack("player", unit)
      nameOnly = not issecretvalue(canAttack) and canAttack == false
    end
  end
  local alpha = nameOnly and 0 or 1
  self.Health:SetAlpha(alpha)
  if self.Buffs then self.Buffs:SetAlpha(alpha) end
  if self.Debuffs then self.Debuffs:SetAlpha(alpha) end
  if self.Castbar then self.Castbar:SetAlpha(alpha) end
  if self.RaidTargetIndicator then self.RaidTargetIndicator:SetAlpha(alpha) end
  self.FriendlyName:SetShown(nameOnly)
  if not nameOnly then return end

  local isPlayer = UnitIsPlayer(unit)
  local color
  if not issecretvalue(isPlayer) and isPlayer then
    local _, class = UnitClass(unit)
    if issecretvalue(class) then
      color = C_ClassColor.GetClassColor(class)
    elseif class then
      color = self.colors.class[class]
    end
  end
  if color then
    self.FriendlyName:SetTextColor(color:GetRGB())
  elseif reaction == 4 then
    self.FriendlyName:SetTextColor(1, 1, 0)
  else
    self.FriendlyName:SetTextColor(0, 1, 0)
  end
end
L.F.UpdateNamePlateStyle = UpdateNamePlateStyle

local function CreateNamePlateStyle(self)
  --config
  self.cfg = L.C.nameplate
  --settings
  self.settings = {}
  self.settings.template = "nameplate"
  self.settings.setupFrame = true
  self.settings.setupHeader = false
  self.settings.createDrag = false
  --style
  L.F.CreateStyle(self)
  local cfg = self.cfg.healthbar.name
  local name = L.F.CreateText(self, cfg.font, cfg.size, cfg.outline, cfg.align, cfg.noshadow)
  name:SetIgnoreParentAlpha(true)
  name:SetPoint("LEFT", self, "LEFT", 2, 0)
  name:SetPoint("RIGHT", self, "RIGHT", -2, 0)
  self.FriendlyName = name
  self:Tag(name, "[name]")
  self:RegisterEvent("UNIT_FACTION", UpdateNamePlateStyle)
end
L.F.CreateNamePlateStyle = CreateNamePlateStyle
