-- rTooltip: item level cache and inspection

local A, L = ...
local type, pairs, ipairs = type, pairs, ipairs
local issecretvalue = issecretvalue or function() return false end

local ITEM_LEVEL_CACHE_TTL = 7 * 24 * 60 * 60
local itemLevelCache = _G.rTooltipItemLevelCache
if type(itemLevelCache) ~= "table" then
  itemLevelCache = {}
  _G.rTooltipItemLevelCache = itemLevelCache
end
if type(itemLevelCache.entries) ~= "table" then itemLevelCache.entries = {} end

local function WallTime()
  if type(time) == "function" then return time() end
  return 0
end

local savedAtLoad = WallTime()
for guid, entry in pairs(itemLevelCache.entries) do
  if type(guid) ~= "string" or type(entry) ~= "table" or type(entry.savedAt) ~= "number"
      or savedAtLoad - entry.savedAt < 0 or savedAtLoad - entry.savedAt >= ITEM_LEVEL_CACHE_TTL then
    itemLevelCache.entries[guid] = nil
  end
end

local function MonotonicTime()
  if type(GetTime) == "function" then return GetTime() end
  return 0
end

local function GetUnitGUIDSafe(unit)
  if type(unit) ~= "string" or issecretvalue(unit) then return end
  local ok, guid = pcall(UnitGUID, unit)
  if ok and type(guid) == "string" and not issecretvalue(guid) then return guid end
end

local function GetCachedItemLevel(guid)
  if type(guid) ~= "string" or issecretvalue(guid) then return end
  local entry = itemLevelCache.entries[guid]
  if type(entry) ~= "table" or type(entry.level) ~= "number" or issecretvalue(entry.level)
      or type(entry.savedAt) ~= "number" or issecretvalue(entry.savedAt) then
    itemLevelCache.entries[guid] = nil
    return
  end
  local age = WallTime() - entry.savedAt
  if age < 0 or age >= ITEM_LEVEL_CACHE_TTL then
    itemLevelCache.entries[guid] = nil
    return
  end
  return entry.level
end

local function StoreItemLevel(guid, level)
  if type(guid) ~= "string" or issecretvalue(guid) or type(level) ~= "number"
      or issecretvalue(level) or level <= 0 then return end
  itemLevelCache.entries[guid] = {level = level, savedAt = WallTime()}
end

local function CalculateEquippedItemLevel(unit)
  local getInventoryLink = GetInventoryItemLink
  local getItemInfo = C_Item and C_Item.GetItemInfo or GetItemInfo
  local getDetailedItemLevel = C_Item and C_Item.GetDetailedItemLevelInfo or GetDetailedItemLevelInfo
  if type(getInventoryLink) ~= "function" or type(getItemInfo) ~= "function" then return end

  local totalItemLevel, itemCount = 0, 0
  for slot = 1, 18 do
    if slot ~= 4 then
      local okLink, itemLink = pcall(getInventoryLink, unit, slot)
      if not okLink or issecretvalue(itemLink) then return end
      if type(itemLink) == "string" and itemLink ~= "" then
        local itemLevel
        if type(getDetailedItemLevel) == "function" then
          local okDetailed, detailedLevel = pcall(getDetailedItemLevel, itemLink)
          if okDetailed and not issecretvalue(detailedLevel) and type(detailedLevel) == "number" and detailedLevel > 0 then
            itemLevel = detailedLevel
          end
        end
        if not itemLevel then
          local okInfo, itemName, _, _, baseLevel = pcall(getItemInfo, itemLink)
          if not okInfo or issecretvalue(itemName) or issecretvalue(baseLevel)
              or type(baseLevel) ~= "number" then return end
          itemLevel = baseLevel
        end
        totalItemLevel = totalItemLevel + itemLevel
        itemCount = itemCount + 1
      end
    end
  end
  if itemCount == 0 then return end
  return totalItemLevel / itemCount
end

local inspectQueue, queuedGUIDs = {}, {}
local activeInspect
local nextInspectAt = 0
local GetItemLevel

local function RemoveQueuedInspect(guid)
  queuedGUIDs[guid] = nil
  for index = #inspectQueue, 1, -1 do
    if inspectQueue[index].guid == guid then table.remove(inspectQueue, index) end
  end
end

local function QueueInspectUnit(unit, guid)
  guid = guid or GetUnitGUIDSafe(unit)
  if not guid or GetCachedItemLevel(guid) or queuedGUIDs[guid]
      or (activeInspect and activeInspect.guid == guid) then return end
  local okPlayer, isPlayer = pcall(UnitIsPlayer, unit)
  if not okPlayer or issecretvalue(isPlayer) or not isPlayer then return end
  local okSelf, isSelf = pcall(UnitIsUnit, unit, "player")
  if okSelf and not issecretvalue(isSelf) and isSelf then return end
  local entry = {unit = unit, guid = guid, attempts = 0, retryAt = 0}
  inspectQueue[#inspectQueue + 1] = entry
  queuedGUIDs[guid] = entry
end

local function QueueGroupMembers()
  local playerLevel = GetItemLevel and GetItemLevel("player")
  if playerLevel then StoreItemLevel(GetUnitGUIDSafe("player"), playerLevel) end
  local isRaid = IsInRaid()
  local prefix, count = isRaid and "raid" or "party", isRaid and 40 or 4
  for index = 1, count do
    local unit = prefix .. index
    local okExists, exists = pcall(UnitExists, unit)
    if okExists and not issecretvalue(exists) and exists then QueueInspectUnit(unit) end
  end
end

local function RefreshTooltipForGUID(guid)
  local tooltip = GameTooltip
  if not tooltip or not tooltip.IsShown or not tooltip:IsShown()
      or type(tooltip.GetUnit) ~= "function" then return end
  local okUnit, _, unit = pcall(tooltip.GetUnit, tooltip)
  if not okUnit or not unit or GetUnitGUIDSafe(unit) ~= guid then return end
  if type(tooltip.RefreshData) == "function" then
    pcall(tooltip.RefreshData, tooltip)
  elseif type(tooltip.SetUnit) == "function" then
    pcall(tooltip.SetUnit, tooltip, unit)
  end
end

local function ProcessInspectQueue(self, elapsed)
  self.elapsed = (self.elapsed or 0) + elapsed
  if self.elapsed < 0.5 then return end
  self.elapsed = 0
  local now = MonotonicTime()
  if activeInspect then
    if now - activeInspect.started < 15 then return end
    activeInspect.retryAt = now + 15
    activeInspect = nil
  end
  if now < nextInspectAt or InCombatLockdown()
      or (InspectFrame and InspectFrame.IsShown and InspectFrame:IsShown()) then return end

  for index = #inspectQueue, 1, -1 do
    local entry = inspectQueue[index]
    if GetUnitGUIDSafe(entry.unit) ~= entry.guid then RemoveQueuedInspect(entry.guid) end
  end
  for _, entry in ipairs(inspectQueue) do
    if now >= entry.retryAt then
      if type(CanInspect) ~= "function" or type(NotifyInspect) ~= "function" then return end
      local okCan, canInspect = pcall(CanInspect, entry.unit, true)
      if okCan and not issecretvalue(canInspect) and canInspect then
        local okNotify, result = pcall(NotifyInspect, entry.unit)
        if okNotify and result ~= false then
          activeInspect = {unit = entry.unit, guid = entry.guid, started = now}
          nextInspectAt = now + 2.5
          return
        end
      end
      entry.attempts = entry.attempts + 1
      entry.retryAt = now + 15
    end
  end
end

local function OnInspectReady(_, _, guid)
  if not activeInspect or issecretvalue(guid) or guid ~= activeInspect.guid then return end
  local request = activeInspect
  activeInspect = nil
  if GetUnitGUIDSafe(request.unit) == request.guid then
    local itemLevel = CalculateEquippedItemLevel(request.unit)
    if itemLevel then
      StoreItemLevel(request.guid, itemLevel)
      RemoveQueuedInspect(request.guid)
      RefreshTooltipForGUID(request.guid)
    else
      local entry = queuedGUIDs[request.guid]
      if entry then entry.retryAt = MonotonicTime() + 15 end
    end
  else
    RemoveQueuedInspect(request.guid)
  end
end

local inspectFrame = CreateFrame("Frame")
inspectFrame:RegisterEvent("PLAYER_LOGIN")
inspectFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
inspectFrame:RegisterEvent("GROUP_ROSTER_UPDATE")
inspectFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
inspectFrame:RegisterEvent("INSPECT_READY")
inspectFrame:SetScript("OnEvent", function(self, event, ...)
  if event == "INSPECT_READY" then
    OnInspectReady(self, event, ...)
  else
    QueueGroupMembers()
  end
end)
inspectFrame:SetScript("OnUpdate", ProcessInspectQueue)

GetItemLevel = function(unit)
  local guid = GetUnitGUIDSafe(unit)
  if not guid then return end
  local okSelf, isSelf = pcall(UnitIsUnit, unit, "player")
  if okSelf and not issecretvalue(isSelf) and isSelf and type(GetAverageItemLevel) == "function" then
    local okAverage, _, equippedAverage = pcall(GetAverageItemLevel)
    if okAverage and type(equippedAverage) == "number" and not issecretvalue(equippedAverage) then
      StoreItemLevel(guid, equippedAverage)
      return equippedAverage
    end
  end
  local cachedLevel = GetCachedItemLevel(guid)
  if cachedLevel then return cachedLevel end
  QueueInspectUnit(unit, guid)
end

L.GetItemLevel = GetItemLevel