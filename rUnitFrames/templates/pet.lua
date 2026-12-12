
-- rUnitFrames: templates/pet
-- zork, 2016

-----------------------------
-- Variables
-----------------------------

local A, L = ...

-----------------------------
-- CreatePetStyle
-----------------------------

if not L.C.pet or not L.C.pet.enabled then return end

local issecretvalue = issecretvalue or function() return false end

local function UpdateHappiness(self, event, unit)
  if unit ~= self.__unit then return end
  local ok, happiness = pcall(C_PetInfo.GetPetHappiness)
  if not ok or issecretvalue(happiness) then
    self.Happiness:Hide()
  elseif happiness == 1 then
    self.Happiness:SetAtlas("UI-PetMad")
    self.Happiness:Show()
  elseif happiness == 2 then
    self.Happiness:SetAtlas("UI-PetNeutral")
    self.Happiness:Show()
  elseif happiness == 3 then
    self.Happiness:SetAtlas("UI-PetHappiness")
    self.Happiness:Show()
  else
    self.Happiness:Hide()
  end
end

local function CreatePetStyle(self)
  --config
  self.cfg = L.C.pet
  --settings
  self.settings = {}
  self.settings.template = "pet"
  self.settings.setupFrame = true
  self.settings.setupHeader = true
  self.settings.createDrag = true
  --style
  L.F.CreateStyle(self)
  local cfg = self.cfg.happiness
  if cfg and cfg.enabled then
    local parent = self.Health.rTextFrame or self.Health
    local happiness = parent:CreateTexture(nil, "OVERLAY")
    happiness:SetSize(unpack(cfg.size))
    happiness:SetPoint(cfg.point, self.Health, cfg.relativePoint, unpack(cfg.offset))
    happiness:Hide()
    happiness.Override = UpdateHappiness
    self.Happiness = happiness
  end
end
L.F.CreatePetStyle = CreatePetStyle
