--[[
    Tuyenmod2194 | Raid + Movement
    Source reference: tuyENmodscript.lua (Raid / movement sections)
    Standalone UI: native Roblox ScreenGui, no external UI library required.
    Notes: game remotes and executor click support can change; see status labels.
]]

if _G.BFRM_Cleanup then pcall(_G.BFRM_Cleanup) end
_G.BFRM_Running = true
_G.BFRM_Connections = {}
_G.BFRM_Cleanup = function()
    _G.BFRM_Running = false
    for _, c in ipairs(_G.BFRM_Connections) do pcall(function() c:Disconnect() end) end
    _G.BFRM_Connections = {}
    pcall(function() if _G.BFRM_GUI then _G.BFRM_GUI:Destroy() end end)
    pcall(function() if _G.BFRM_MoveCleanup then _G.BFRM_MoveCleanup() end end)
    pcall(function()
        if _G.BFRM_MovePosition then _G.BFRM_MovePosition:Destroy() end
        if _G.BFRM_MoveGyro then _G.BFRM_MoveGyro:Destroy() end
    end)
    pcall(function()
        local p = game:GetService("Players").LocalPlayer
        local ch = p and p.Character
        local h = ch and ch:FindFirstChildOfClass("Humanoid")
        if h and _G.BFRM_OldJump then h.JumpPower = _G.BFRM_OldJump end
        if ch then
            local r = ch:FindFirstChild("HumanoidRootPart")
            if r then
                local old = _G.BFRM_OldSpeedMultiplier
                if old ~= nil then r:SetAttribute("SpeedMultiplier", old) end
            end
        end
        local water = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("WaterBase-Plane")
        if water and _G.BFRM_OldWaterSize then water.Size = _G.BFRM_OldWaterSize end
    end)
end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")
local LocalPlayer = Players.LocalPlayer
-- Do not block UI creation indefinitely while waiting for the character.
if not game:IsLoaded() then
    pcall(function() game.Loaded:Wait() end)
end
local Character = LocalPlayer and LocalPlayer.Character
local function getCharacter() return LocalPlayer.Character end
local function getHumanoid()
    local c = getCharacter(); return c and c:FindFirstChildOfClass("Humanoid")
end
local function getRoot()
    local c = getCharacter(); return c and c:FindFirstChild("HumanoidRootPart")
end
local function alive(model)
    local h = model and model:FindFirstChildOfClass("Humanoid")
    return h and h.Health > 0 and model:FindFirstChild("HumanoidRootPart") ~= nil
end

-- Resolve remotes without an unbounded WaitForChild that can prevent the menu loading.
local Remotes = ReplicatedStorage:FindFirstChild("Remotes")
local CommF = Remotes and Remotes:FindFirstChild("CommF_")
local CommE = Remotes and Remotes:FindFirstChild("CommE")
local Net = ReplicatedStorage:FindFirstChild("Modules") and ReplicatedStorage.Modules:FindFirstChild("Net")
local RegisterAttack = Net and (Net:FindFirstChild("RE/RegisterAttack") or Net:FindFirstChild("RegisterAttack"))
local RegisterHit = Net and (Net:FindFirstChild("RE/RegisterHit") or Net:FindFirstChild("RegisterHit"))

local PlaceId = game.PlaceId
local Sea = (PlaceId == 2753915549 or PlaceId == 85211729168715) and 1
    or (PlaceId == 4442272183 or PlaceId == 79091703265657) and 2
    or (PlaceId == 7449423635 or PlaceId == 100117331123089) and 3 or 0

-- Exact Raid lab locations and chip list from the supplied source.
local RaidSpots = {
    [2] = {Map = "CircleIsland", Position = Vector3.new(-6438.7354, 250.64536, -4501.507)},
    [3] = {Map = "Boat Castle", Position = Vector3.new(-5034.163, 314.9664, -2948.15)},
}
local Chips = {"Flame", "Ice", "Quake", "Light", "Dark", "Spider", "Magma", "Buddha", "Sand", "Phoenix", "Dough"}
local Config = {
    AutoRaid = false, Chip = "Flame", RaidKillAura = true,
    AutoRaceV3 = false, AutoRaceV4 = false, AutoBuso = true,
    JumpHigh = false, JumpPower = 200,
    FastRun = false, SpeedMultiplier = 5,
    WalkOnWater = false,
}
-- USER CONFIG: leave ACCESS_KEY empty for free access. Fill links / key before distributing.
local ACCESS_KEY = "tuyenmod"
local GET_KEY_URL = "key_free_1tuan=tuyenmod"
local TIKTOK_URL = "https://www.tiktok.com/@minhtuyen523?"
local DISCORD_URL = "https://discord.gg/dvYVwNTY2"
local Raid = {StartedAt = -math.huge, WasInRaid = false, OutSince = nil, BuyFails = 0, LastAction = 0, Target = nil}
local oldWaterSize, oldJump, oldSpeedMultiplier
local lastBusoAt, lastV3At, lastV4At = 0, 0, 0

local function notify(msg)
    if _G.BFRM_Status then _G.BFRM_Status.Text = tostring(msg) end
    print("[Tuyenmod2194] " .. tostring(msg))
end
local function invoke(...)
    if not CommF or not CommF.Parent then
        local remotes = ReplicatedStorage:FindFirstChild("Remotes")
        CommF = remotes and remotes:FindFirstChild("CommF_")
    end
    if not CommF or not CommF:IsA("RemoteFunction") then
        notify("Chưa tìm thấy Remotes/CommF_ · menu vẫn hoạt động")
        return nil
    end
    local ok, result = pcall(function(...) return CommF:InvokeServer(...) end, ...)
    if not ok then notify("Remote error: " .. tostring(result)) end
    return ok and result or nil
end
local function findTool(name)
    local c = getCharacter()
    return (LocalPlayer:FindFirstChild("Backpack") and LocalPlayer.Backpack:FindFirstChild(name)) or (c and c:FindFirstChild(name))
end
local function hasChip() return findTool("Special Microchip") ~= nil end
local function equipMelee()
    local c = getCharacter(); local h = getHumanoid()
    if not c or not h then return end
    local equipped = c:FindFirstChildOfClass("Tool")
    if equipped and equipped.ToolTip == "Melee" then return end
    local bag = LocalPlayer:FindFirstChild("Backpack")
    if not bag then return end
    for _, tool in ipairs(bag:GetChildren()) do
        if tool:IsA("Tool") and tool.ToolTip == "Melee" then pcall(function() h:EquipTool(tool) end); return end
    end
end

-- Source-style smooth teleport controller (LinearVelocity + AlignOrientation).
-- Uses a smoothed target, per-frame capped movement, zeroes residual physics,
-- and temporarily disables character collisions just like the source mover.
local moveAttachment, moveVelocity, moveAlign
local savedHumanoid, savedAutoRotate, savedPlatformStand, savedStates = nil, nil, nil, {}
local moveStates = {Enum.HumanoidStateType.Freefall, Enum.HumanoidStateType.FallingDown, Enum.HumanoidStateType.Ragdoll, Enum.HumanoidStateType.Swimming, Enum.HumanoidStateType.Seated, Enum.HumanoidStateType.Jumping}
local moveGoal, moveSpeed, moveHeight, smoothTarget, lastMovePosition
local noclipStates = {}
local function restoreNoclip()
    for part, canCollide in pairs(noclipStates) do
        if part and part.Parent then pcall(function() part.CanCollide = canCollide end) end
    end
    table.clear(noclipStates)
end
local function ensureMoveControllers()
    local root = getRoot(); local char = getCharacter()
    if not root or not char then return nil end
    if not moveAttachment or moveAttachment.Parent ~= root then
        if moveAttachment then pcall(function() moveAttachment:Destroy() end) end
        moveAttachment = Instance.new("Attachment"); moveAttachment.Name = "_BFRM_TeleportAttachment"; moveAttachment.Parent = root
        moveVelocity = Instance.new("LinearVelocity"); moveVelocity.Name = "_BFRM_LinearVelocity"
        moveVelocity.Attachment0 = moveAttachment; moveVelocity.RelativeTo = Enum.ActuatorRelativeTo.World
        moveVelocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
        moveVelocity.ForceLimitsEnabled = false; moveVelocity.VectorVelocity = Vector3.zero; moveVelocity.Parent = root
        moveAlign = Instance.new("AlignOrientation"); moveAlign.Name = "_BFRM_AlignOrientation"
        moveAlign.Attachment0 = moveAttachment; moveAlign.Mode = Enum.OrientationAlignmentMode.OneAttachment
        moveAlign.RigidityEnabled = true; moveAlign.CFrame = root.CFrame.Rotation; moveAlign.Parent = root
    end
    local hum = getHumanoid()
    if hum and savedHumanoid ~= hum then
        savedHumanoid, savedAutoRotate, savedPlatformStand = hum, hum.AutoRotate, hum.PlatformStand
        table.clear(savedStates)
        for _, state in ipairs(moveStates) do
            savedStates[state] = hum:GetStateEnabled(state)
            hum:SetStateEnabled(state, false)
        end
        hum.AutoRotate = false; hum.PlatformStand = false
    end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") and noclipStates[part] == nil then
            noclipStates[part] = part.CanCollide
            part.CanCollide = false
        end
    end
    return root
end
local function moveTo(position, speed, height)
    if typeof(position) ~= "Vector3" then return false end
    local root = ensureMoveControllers(); if not root then return false end
    moveGoal = position; moveSpeed = math.clamp(tonumber(speed) or 200, 1, 500)
    moveHeight = tonumber(height) or 0
    return (root.Position - (position + Vector3.new(0, moveHeight, 0))).Magnitude <= 8
end
local function stopMove()
    moveGoal, smoothTarget, lastMovePosition = nil, nil, nil
    if moveVelocity then pcall(function() moveVelocity:Destroy() end); moveVelocity = nil end
    if moveAlign then pcall(function() moveAlign:Destroy() end); moveAlign = nil end
    if moveAttachment then pcall(function() moveAttachment:Destroy() end); moveAttachment = nil end
    restoreNoclip()
    if savedHumanoid and savedHumanoid.Parent then
        pcall(function()
            if savedAutoRotate ~= nil then savedHumanoid.AutoRotate = savedAutoRotate end
            if savedPlatformStand ~= nil then savedHumanoid.PlatformStand = savedPlatformStand end
            for state, enabled in pairs(savedStates) do savedHumanoid:SetStateEnabled(state, enabled) end
        end)
    end
    savedHumanoid, savedAutoRotate, savedPlatformStand = nil, nil, nil
    table.clear(savedStates)
end
_G.BFRM_MoveCleanup = stopMove
local function sourceMoveStep(dt)
    if not moveGoal then return end
    local root, hum = getRoot(), getHumanoid()
    if not root or not hum or hum.Health <= 0 or hum.SeatPart or root.Anchored then stopMove(); return end
    if not moveVelocity or moveVelocity.Parent ~= root or not moveAlign or moveAlign.Parent ~= root then stopMove(); return end
    -- Keep noclip enforced every frame while teleport movement is active.
    -- Preserve each part's original collision state for stopMove()/cleanup.
    local char = getCharacter()
    if char then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                if noclipStates[part] == nil then
                    noclipStates[part] = part.CanCollide
                end
                if part.CanCollide then
                    part.CanCollide = false
                end
            end
        end
    end
    dt = math.min(math.max(dt, 0), 0.1)
    local target = moveGoal + Vector3.new(0, moveHeight, 0)
    smoothTarget = smoothTarget and smoothTarget:Lerp(target, 1 - math.exp(-dt / 0.18)) or target
    local delta = smoothTarget - root.Position
    local distance = delta.Magnitude
    if distance < 0.8 then
        moveVelocity.VectorVelocity = Vector3.zero
    else
        local step = math.min(distance, moveSpeed * dt)
        local nextPosition = root.Position + delta.Unit * step
        local flat = Vector3.new(delta.X, 0, delta.Z)
        if flat.Magnitude > 1 then
            moveAlign.CFrame = CFrame.lookAt(Vector3.zero, flat.Unit, Vector3.yAxis).Rotation
        end
        moveVelocity.VectorVelocity = Vector3.zero
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        root.CFrame = CFrame.new(nextPosition) * root.CFrame.Rotation
        lastMovePosition = nextPosition
    end
    hum.AutoRotate = false
    hum.PlatformStand = false
    if hum:GetState() ~= Enum.HumanoidStateType.Running then hum:ChangeState(Enum.HumanoidStateType.Running) end
end

-- Raid state detection follows the source's IslandRaiding / CurrentLocation checks.
local function raidLevel()
    local loc = tostring(LocalPlayer:GetAttribute("CurrentLocation") or "")
    return tonumber(string.match(loc, "^Island (%d)$"))
end
local function topIsland(position)
    local locations = workspace:FindFirstChild("_WorldOrigin") and workspace._WorldOrigin:FindFirstChild("Locations")
    if not locations then return nil, nil end
    local level = raidLevel()
    local best, bestNum, bestDist = nil, nil, math.huge
    for _, part in ipairs(locations:GetChildren()) do
        local num = tonumber(string.match(part.Name, "^Island (%d)$"))
        if num and part:IsA("BasePart") then
            local dist = (part.Position - position).Magnitude
            local eligible = (not level or num == level or num == level + 1) and dist < 3500
            if eligible and (not best or num > bestNum or (num == bestNum and dist < bestDist)) then
                best, bestNum, bestDist = part, num, dist
            end
        end
    end
    return best, bestNum
end
local function inRaid()
    if LocalPlayer:GetAttribute("IslandRaiding") ~= true and raidLevel() == nil then return false end
    local root = getRoot()
    if not root then return false end
    local island = topIsland(root.Position)
    if island then return true end
    local enemies = workspace:FindFirstChild("Enemies")
    if enemies then
        for _, mob in ipairs(enemies:GetChildren()) do
            if alive(mob) and (mob.HumanoidRootPart.Position - root.Position).Magnitude < 1000 then return true end
        end
    end
    return false
end
local function nearestEnemy(range)
    local root = getRoot(); local folder = workspace:FindFirstChild("Enemies")
    if not root or not folder then return nil end
    local best, distance = nil, range or 1000
    for _, mob in ipairs(folder:GetChildren()) do
        if alive(mob) and not mob:GetAttribute("IsBoat") then
            local d = (mob.HumanoidRootPart.Position - root.Position).Magnitude
            if d < distance then best, distance = mob, d end
        end
    end
    return best
end
local function attack(mob)
    if not alive(mob) or not RegisterAttack or not RegisterHit then return end
    local tool = getCharacter() and getCharacter():FindFirstChildOfClass("Tool")
    if not tool then equipMelee(); return end
    local root = mob:FindFirstChild("HumanoidRootPart")
    local head = mob:FindFirstChild("Head") or root
    if not root or not head then return end
    pcall(function() RegisterAttack:FireServer(0) end)
    pcall(function() RegisterHit:FireServer(head, {{mob, head}}) end)
end
-- Anti-steal behavior adapted from the source's player inspection/escape logic.
local AntiSteal = {Enabled = true, Flagged = setmetatable({}, {__mode = "k"}), Escape = nil, Hover = {}}
local function playerNearMob(mob)
    if not AntiSteal.Enabled or not alive(mob) then return false end
    local mroot = mob:FindFirstChild("HumanoidRootPart"); if not mroot then return false end
    local now = os.clock()
    for _, other in ipairs(Players:GetPlayers()) do
        if other ~= LocalPlayer and other.Character then
            local ch = other.Character; local hrp = ch:FindFirstChild("HumanoidRootPart"); local hum = ch:FindFirstChildOfClass("Humanoid")
            if hrp and hum and hum.Health > 0 and (hrp.Position - mroot.Position).Magnitude <= 300 then
                local sameTarget = Vector2.new(hrp.Position.X - mroot.Position.X, hrp.Position.Z - mroot.Position.Z).Magnitude <= 5
                local airborne = hum.FloorMaterial == Enum.Material.Air
                local hovering = airborne and math.abs(hrp.AssemblyLinearVelocity.Y) <= 3
                local last = AntiSteal.Hover[other]
                if hovering then
                    AntiSteal.Hover[other] = last or now
                else
                    AntiSteal.Hover[other] = nil
                end
                if sameTarget or (hovering and last and now - last > 0.4) then
                    AntiSteal.Flagged[mob] = now + 20
                    return true, hrp.Position
                end
            else
                AntiSteal.Hover[other] = nil
            end
        end
    end
    if (AntiSteal.Flagged[mob] or 0) > now then return true end
    return false
end
local function antiStealEscape(origin, playerPosition)
    local flat = Vector3.new(origin.X - playerPosition.X, 0, origin.Z - playerPosition.Z)
    if flat.Magnitude < 1 then flat = Vector3.new(1, 0, 0) end
    local goal = origin + flat.Unit * 95
    if (goal - origin).Magnitude > 100 then goal = origin + flat.Unit * 100 end
    AntiSteal.Escape = goal
    return goal
end

local function setRaidSimulationRadius(value)
    if type(sethiddenproperty) == "function" then
        pcall(sethiddenproperty, LocalPlayer, "MaxSimulationRadius", value)
        pcall(sethiddenproperty, LocalPlayer, "SimulationRadius", value)
    end
    if type(setsimulationradius) == "function" then pcall(setsimulationradius, value, value) end
end
local function ownsPart(part)
    if type(isnetworkowner) == "function" then
        local ok, result = pcall(isnetworkowner, part)
        if ok then return result == true end
    end
    local ok, age = pcall(function() return part.ReceiveAge end)
    return ok and age == 0
end
local function raidKillAura(position)
    if not Config.RaidKillAura then return end
    setRaidSimulationRadius(math.huge)
    local enemies = workspace:FindFirstChild("Enemies"); if not enemies then return end
    for _, mob in ipairs(enemies:GetChildren()) do
        local h = mob:FindFirstChildOfClass("Humanoid"); local root = mob:FindFirstChild("HumanoidRootPart")
        if h and h.Health > 0 and root and (root.Position - position).Magnitude < 1500 and ownsPart(root) then
            pcall(function() h.Health = 0; h:ChangeState(Enum.HumanoidStateType.Dead) end)
        end
    end
end
local function clickRaidButton()
    local spot = RaidSpots[Sea]
    if not spot then return false end
    local map = workspace:FindFirstChild("Map")
    local root = map and map:FindFirstChild(spot.Map)
    local summon = root and root:FindFirstChild("RaidSummon2", true)
    local button = summon and summon:FindFirstChild("Button", true)
    local main = button and button:FindFirstChild("Main", true)
    local target = main or button or summon
    if not target then return false end
    local detector = target:FindFirstChildWhichIsA("ClickDetector", true) or summon:FindFirstChildWhichIsA("ClickDetector", true)
    local prompt = target:FindFirstChildWhichIsA("ProximityPrompt", true) or summon:FindFirstChildWhichIsA("ProximityPrompt", true)
    if detector and type(fireclickdetector) == "function" then pcall(fireclickdetector, detector); return true end
    if prompt and type(fireproximityprompt) == "function" then pcall(fireproximityprompt, prompt); return true end
    return false
end
local function startRaid()
    local spot = RaidSpots[Sea]
    if not spot then notify("Auto Raid chỉ hỗ trợ Sea 2 / Sea 3"); return end
    if not hasChip() then
        if Raid.BuyFails >= 12 then
            notify("Chưa mua được chip · kiểm tra Beli, fruit và thử chọn chip khác")
            Raid.BuyFails = 0
        end
        Raid.BuyFails += 1
        notify("Đang yêu cầu mua chip " .. Config.Chip .. " (lần " .. Raid.BuyFails .. ")")
        invoke("RaidsNpc", "Select", Config.Chip)
        task.wait(0.15)
        if hasChip() then
            Raid.BuyFails = 0
            notify("Đã nhận Special Microchip")
        end
        return
    end
    Raid.BuyFails = 0
    if not moveTo(spot.Position, 300) then return end
    pcall(function() local h = getHumanoid(); if h then h:UnequipTools() end end)
    local ok = clickRaidButton()
    if ok then
        Raid.StartedAt = os.clock()
        Raid.BuyFails = 0
        notify("Đã gửi thao tác Start Raid: " .. Config.Chip)
    else
        notify("Không tìm thấy RaidSummon2/Button/Main hoặc detector"); Raid.LastAction = os.clock() + 4
    end
end
local function clearRaid()
    local root = getRoot(); if not root then return end
    local island, level = topIsland(root.Position); level = raidLevel() or level
    -- Source behavior for islands 4/5: hold the island center and use wide Kill Aura.
    -- Do not chase individual mobs on these islands.
    if level and level >= 4 then
        if island then
            local center = island.Position + Vector3.new(0, 32, 0)
            moveTo(center, 235, 0)
            raidKillAura(root.Position)
        else
            raidKillAura(root.Position)
        end
        return
    end
    local mob = nearestEnemy(1000)
    if mob then
        local mroot = mob:FindFirstChild("HumanoidRootPart")
        if mroot then
            local stolen, playerPosition = playerNearMob(mob)
            if stolen then
                local escape = antiStealEscape(root.Position, playerPosition or mroot.Position)
                moveTo(escape, 235, 0)
                Raid.Target = nil
                notify("AntiSteal: tránh mục tiêu đang bị người khác farm")
                return
            end
            AntiSteal.Escape = nil
            Raid.Target = mob
            local okSize, extents = pcall(function() return mob:GetExtentsSize() end)
            local hoverAbove = okSize and math.max(20, extents.Y * 0.5 + 13) or 24
            moveTo(mroot.Position + Vector3.new(0, hoverAbove, 0), 235, 0)
            attack(mob)
            return
        end
    end
    Raid.Target = nil
    if island then
        moveTo(island.Position + Vector3.new(0, 80, 0), 235, 0)
    else
        moveTo(Vector3.new(root.Position.X, math.max(root.Position.Y, 120), root.Position.Z), 235, 0)
    end
end
local function raidStep()
    if not Config.AutoRaid then return end
    if not RaidSpots[Sea] then notify("Raid chỉ có ở Sea 2 / Sea 3"); Config.AutoRaid = false; return end
    if inRaid() then
        Raid.WasInRaid = true; Raid.OutSince = nil
        clearRaid()
        return
    end
    if Raid.WasInRaid then
        Raid.OutSince = Raid.OutSince or os.clock()
        if os.clock() - Raid.OutSince < 10 then return end
        Raid.WasInRaid = false; Raid.OutSince = nil
        notify("Raid kết thúc · chờ lượt tiếp theo")
    end
    if os.clock() - Raid.StartedAt < 90 then return end
    if os.clock() - Raid.LastAction < 2.4 then return end
    Raid.LastAction = os.clock()
    startRaid()
end

-- Haki / Race activation adapted from the supplied source.
local function autoBusoStep()
    if not Config.AutoBuso or os.clock() - lastBusoAt < 2 then return end
    local char = getCharacter()
    if not char or char:GetAttribute("BusoEnabled") == true then return end
    lastBusoAt = os.clock()
    invoke("Buso")
end
local function autoRaceV3Step()
    if not Config.AutoRaceV3 or os.clock() - lastV3At < 4 then return end
    local char, hum = getCharacter(), getHumanoid()
    if not char or not hum or hum.Health <= 0 then return end
    if not CommE then return end
    lastV3At = os.clock()
    pcall(function() CommE:FireServer("ActivateAbility") end)
end
local function autoRaceV4Step()
    if not Config.AutoRaceV4 or os.clock() - lastV4At < 3 then return end
    local char, hum = getCharacter(), getHumanoid()
    if not char or not hum or hum.Health <= 0 then return end
    local energy = char:FindFirstChild("RaceEnergy")
    local transformed = char:FindFirstChild("RaceTransformed")
    if not energy or energy.Value < 1 or not transformed or transformed.Value == true then return end
    local awakening = findTool("Awakening")
    local remote = awakening and awakening:FindFirstChild("RemoteFunction")
    if not remote or not remote:IsA("RemoteFunction") then return end
    lastV4At = os.clock()
    pcall(function() remote:InvokeServer(true) end)
end

-- Movement: source's JumpPower hold, SpeedMultiplier + movement extension, WaterBase-Plane resize.
local function updateJump()
    local h = getHumanoid()
    if not h then return end
    if Config.JumpHigh then
        if oldJump == nil then oldJump = h.JumpPower; _G.BFRM_OldJump = oldJump end
        h.UseJumpPower = true; h.JumpPower = Config.JumpPower
    elseif oldJump ~= nil then
        h.JumpPower = oldJump; oldJump = nil; _G.BFRM_OldJump = nil
    end
end
local function updateWater()
    local map = workspace:FindFirstChild("Map")
    local water = map and map:FindFirstChild("WaterBase-Plane")
    if not water then return end
    if Config.WalkOnWater then
        if oldWaterSize == nil then oldWaterSize = water.Size; _G.BFRM_OldWaterSize = oldWaterSize end
        water.Size = Vector3.new(1000, 113, 1000)
    elseif oldWaterSize then
        water.Size = oldWaterSize; oldWaterSize = nil; _G.BFRM_OldWaterSize = nil
    end
end
local function updateSpeed()
    local root = getRoot(); local h = getHumanoid()
    if not root or not h then return end
    if Config.FastRun then
        if oldSpeedMultiplier == nil then oldSpeedMultiplier = root:GetAttribute("SpeedMultiplier"); _G.BFRM_OldSpeedMultiplier = oldSpeedMultiplier end
        root:SetAttribute("SpeedMultiplier", math.min(Config.SpeedMultiplier, 3))
    elseif oldSpeedMultiplier ~= nil then
        root:SetAttribute("SpeedMultiplier", oldSpeedMultiplier); oldSpeedMultiplier = nil; _G.BFRM_OldSpeedMultiplier = nil
    end
end

-- Compact 16:9 neon UI. CoreGui + high DisplayOrder keeps it above normal game HUD.

local NightZ = (function()
local Players: Players = game:GetService("Players")
local TweenService: TweenService = game:GetService("TweenService")
local RunService: RunService = game:GetService("RunService")
local UserInputService: UserInputService = game:GetService("UserInputService")
local CoreGui: CoreGui = game:GetService("CoreGui")
local InsertService: InsertService = game:GetService("InsertService")
local HttpService: HttpService = game:GetService("HttpService")

local NightZSettings = {
    Logo = "rbxassetid://105317736446442",
    Glow = "rbxassetid://127417757716538",
    Topo = "rbxassetid://131358528667987",
    DevicePath = "NightZ/Device.json",
    Size = Vector2.new(960, 660),
    Accent = Color3.fromRGB(255, 210, 0),
    AccentDeep = Color3.fromRGB(120, 85, 0),
    Surface = Color3.fromRGB(17, 17, 20),
    Black = Color3.fromRGB(6, 6, 7),
    White = Color3.fromRGB(250, 250, 250),
    Muted = Color3.fromRGB(165, 165, 172),
    FrontSign = -1,
    SideSign = 1,
    NoGethui = false,
    Folder = "NightZ",
    ToggleKey = Enum.KeyCode.RightControl,
    Icons = {
        ["swords"] = "rbxassetid://121269994906309",
        ["zap"] = "rbxassetid://92903770725027",
        ["eye"] = "rbxassetid://127610307163102",
        ["server"] = "rbxassetid://76014017390530",
        ["save"] = "rbxassetid://85647365869803",
        ["settings"] = "rbxassetid://137160583372151",
        ["message-circle"] = "rbxassetid://140396679292419",
        ["sliders-horizontal"] = "rbxassetid://106956847098135",
        ["crosshair"] = "rbxassetid://96540695322546",
        ["crown"] = "rbxassetid://115037727318634",
        ["globe"] = "rbxassetid://71756905856178",
        ["tag"] = "rbxassetid://92979743806353",
        ["arrow-left"] = "rbxassetid://107407814139868",
        ["chevron-right"] = "rbxassetid://122935920580153",
        ["user"] = "rbxassetid://111882894665866",
    },
    Fonts = {
        Heavy = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Heavy),
        Bold = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold),
        Medium = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium),
    },
    Poses = {
        Home = { Yaw = 28, Pitch = 4, Distance = 3.05, Fov = 17, Lift = 0.07, Shift = 0 },
        Page = { Yaw = 28, Pitch = 10, Distance = 3, Fov = 17, Lift = 0, Shift = 0 },
        About = { Yaw = 84, Pitch = 3, Distance = 2.4, Fov = 17, Lift = 0, Shift = -130 },
        Intro = { Yaw = 90, Pitch = 2, Distance = 2.5, Fov = 17, Lift = 0.02, Shift = 0 },
        IntroNear = { Yaw = 90, Pitch = 3, Distance = 2.2, Fov = 17, Lift = 0.02, Shift = 0 },
    },
    IntroWipe = 2.8,
    IntroHold = 0.9,
    IntroReveal = 2,
    Dim = { Home = 1, Page = 0.72, Tab = 0.36, About = 0.86 },
    Scale = 0.8,
    GhostY = 186,
    BadgeTilt = 29,
    BadgeSpin = 90,
    CarParts = {
        { Name = "Carbon1", Mesh = "rbxassetid://96885118544362", Size = Vector3.new(5.1137, 1.0817, 2.0712), Position = Vector3.new(0.0452, 0.5830, -0.0000) },
        { Name = "Cover1", Mesh = "rbxassetid://128815395666130", Size = Vector3.new(3.6145, 0.5400, 2.0300), Position = Vector3.new(0.0000, 0.3700, 0.0000) },
        { Name = "Dash1", Mesh = "rbxassetid://111741507523362", Size = Vector3.new(0.0120, 0.0420, 1.0013), Position = Vector3.new(-0.9500, 0.8150, 0.0000) },
        { Name = "Glass1", Mesh = "rbxassetid://116142228796539", Size = Vector3.new(3.7597, 0.6063, 1.5593), Position = Vector3.new(-0.0500, 0.7912, 0.0000) },
        { Name = "GlossBlack1", Mesh = "rbxassetid://82937876311316", Size = Vector3.new(4.3215, 0.9579, 2.0071), Position = Vector3.new(0.3758, 0.5739, 0.0000) },
        { Name = "Glow1", Mesh = "rbxassetid://76291700910901", Size = Vector3.new(0.7128, 0.5886, 1.8855), Position = Vector3.new(-1.9336, 0.5589, -0.0000) },
        { Name = "Gun1", Mesh = "rbxassetid://78144924814802", Size = Vector3.new(3.6207, 0.6007, 1.9900), Position = Vector3.new(0.0000, 0.3700, 0.0000) },
        { Name = "Light1", Mesh = "rbxassetid://94558931971558", Size = Vector3.new(0.6913, 0.5621, 1.8365), Position = Vector3.new(-1.9250, 0.5478, -0.0000) },
        { Name = "Logo1", Mesh = "rbxassetid://85676145000940", Size = Vector3.new(0.1310, 0.0731, 0.1500), Position = Vector3.new(-2.2019, 0.6127, 0.0000) },
        { Name = "Paint1", Mesh = "rbxassetid://72456424034231", Size = Vector3.new(1.8256, 0.7764, 2.0420), Position = Vector3.new(1.5063, 0.5218, 0.0000) },
        { Name = "Paint2", Mesh = "rbxassetid://108194475163777", Size = Vector3.new(1.3975, 0.7281, 2.0420), Position = Vector3.new(-1.6946, 0.4548, 0.0000) },
        { Name = "Paint3", Mesh = "rbxassetid://70715501449707", Size = Vector3.new(1.6095, 0.7205, 2.0219), Position = Vector3.new(-0.1985, 0.4863, -0.0000) },
        { Name = "Tail1", Mesh = "rbxassetid://87090353621085", Size = Vector3.new(0.4425, 0.5206, 1.7966), Position = Vector3.new(2.2994, 0.6160, 0.0000) },
        { Name = "TailGlow1", Mesh = "rbxassetid://97875385361027", Size = Vector3.new(0.5050, 0.5831, 1.8586), Position = Vector3.new(2.2992, 0.6162, 0.0000) },
        { Name = "Text1", Mesh = "rbxassetid://123692243246315", Size = Vector3.new(0.0040, 0.0456, 0.1971), Position = Vector3.new(2.5040, 0.5263, -0.0015) },
        { Name = "Tire1", Mesh = "rbxassetid://75032771680899", Size = Vector3.new(3.7600, 0.7400, 2.0080), Position = Vector3.new(0.0000, 0.3700, 0.0000) },
        { Name = "Trim1", Mesh = "rbxassetid://104420356737513", Size = Vector3.new(4.6220, 1.0530, 2.0414), Position = Vector3.new(0.2910, 0.5235, 0.0000) },
    },
    TabTurn = 14,
    SlideTime = 1.05,
    SlideDrop = 34,
    Looks = {
        { Prefix = "TailGlow", Color = Color3.fromRGB(255, 30, 24), Transparency = 0.8 },
        { Prefix = "Glow", Color = Color3.fromRGB(255, 255, 255), Transparency = 0.82 },
        { Prefix = "Tail", Color = Color3.fromRGB(255, 46, 38), Transparency = 0 },
        { Prefix = "Light", Color = Color3.fromRGB(255, 255, 255), Transparency = 0 },
        { Prefix = "Dash", Color = Color3.fromRGB(255, 255, 255), Transparency = 0 },
        { Prefix = "Text", Color = Color3.fromRGB(255, 255, 255), Transparency = 0 },
    },
}

local NightZ = {}
local InstanceUtility = {}
local CardUtility = {}
local CarUtility = {}
local CameraUtility = {}
local PageUtility = {}
local TabUtility = {}
local ControlUtility = {}
local SectionUtility = {}
local WindowUtility = {}
local IntroUtility = {}
local DeviceUtility = {}
local LanguageUtility = { Dropdowns = setmetatable({}, { __mode = "k" }) }
local ConfigUtility = {}
local SearchUtility = {}

InstanceUtility.Junk = function()
    local Chars = {}

    for index = 1, math.random(8, 14) do
        Chars[index] = string.char(if math.random() < 0.5 then math.random(65, 90) else math.random(97, 122))
    end

    return table.concat(Chars)
end

InstanceUtility.Create = function(ClassName: string, Properties: { [string]: any }, Parent: Instance?)
    local Object = Instance.new(ClassName)

    for Name, Value in pairs(Properties) do
        Object[Name] = Value
    end

    if not Properties.Name or ClassName == "ScreenGui" then
        Object.Name = InstanceUtility.Junk()
    end

    Object.Parent = Parent

    return Object
end

InstanceUtility.Tween = function(Object: Instance, Time: number, Goal: { [string]: any })
    TweenService:Create(Object, TweenInfo.new(Time, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), Goal):Play()
end

InstanceUtility.Slide = function(Object: Instance, Goal: { [string]: any })
    TweenService:Create(Object, TweenInfo.new(NightZSettings.SlideTime, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), Goal):Play()
end

InstanceUtility.Text = function(Parent: Instance, Text: string, Size: number, FontFace: Font, Color: Color3, Position: UDim2)
    return InstanceUtility.Create("TextLabel", {
        BackgroundTransparency = 1,
        AutomaticSize = Enum.AutomaticSize.XY,
        Position = Position,
        FontFace = FontFace,
        Text = Text,
        TextSize = Size,
        TextColor3 = Color,
        TextXAlignment = Enum.TextXAlignment.Left,
        RichText = true,
    }, Parent)
end

InstanceUtility.Icon = function(Parent: Instance, Name: string, Size: number, Position: UDim2, Color: Color3)
    return InstanceUtility.Create("ImageLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(Size, Size),
        Position = Position,
        Image = NightZSettings.Icons[Name] or "",
        ImageColor3 = Color,
    }, Parent)
end

InstanceUtility.GetHost = function(NoGethui: boolean?)
    if not NoGethui and not NightZSettings.NoGethui and typeof(gethui) == "function" then
        local ok, Host = pcall(gethui)
        if ok and Host then return Host end
    end

    local ok = pcall(function()
        return CoreGui.Name
    end)
    if ok then return CoreGui end

    return Players.LocalPlayer:WaitForChild("PlayerGui")
end

CardUtility.Create = function(Parent: Instance, Size: UDim2, Position: UDim2)
    local Card = InstanceUtility.Create("TextButton", {
        Size = Size,
        Position = Position,
        BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 0.07,
        AutoButtonColor = false,
        Text = "",
    }, Parent)

    InstanceUtility.Create("UICorner", { CornerRadius = UDim.new(0, 22) }, Card)

    InstanceUtility.Create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, NightZSettings.AccentDeep),
            ColorSequenceKeypoint.new(0.8, NightZSettings.Surface),
            ColorSequenceKeypoint.new(1, NightZSettings.Surface),
        }),
    }, Card)

    local Stroke = InstanceUtility.Create("UIStroke", {
        Color = Color3.new(1, 1, 1),
        Thickness = 1.5,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, Card)

    InstanceUtility.Create("UIGradient", {
        Color = ColorSequence.new(Color3.fromRGB(255, 210, 0)),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.15),
            NumberSequenceKeypoint.new(0.82, 1),
            NumberSequenceKeypoint.new(1, 1),
        }),
    }, Stroke)

    Card.MouseEnter:Connect(function()
        InstanceUtility.Tween(Stroke, 0.25, { Thickness = 2.4 })
    end)

    Card.MouseLeave:Connect(function()
        InstanceUtility.Tween(Stroke, 0.25, { Thickness = 1.5 })
    end)

    return Card
end

CardUtility.Tile = function(Card: Instance, Icon: string, Position: UDim2)
    local Tile = InstanceUtility.Create("Frame", {
        Size = UDim2.fromOffset(50, 50),
        Position = Position,
        BackgroundColor3 = NightZSettings.Accent,
        BackgroundTransparency = 0.82,
    }, Card)

    InstanceUtility.Create("UICorner", { CornerRadius = UDim.new(0, 16) }, Tile)
    InstanceUtility.Create("UIStroke", { Color = Color3.fromRGB(255, 210, 0), Transparency = 0.55 }, Tile)
    InstanceUtility.Icon(Tile, Icon, 26, UDim2.fromOffset(12, 12), NightZSettings.White)

    return Tile
end

CarUtility.GetLook = function(Part: BasePart)
    for _, Look in ipairs(NightZSettings.Looks) do
        if string.sub(Part.Name, 1, #Look.Prefix) == Look.Prefix then return Look end
    end
end

CarUtility.Paint = function(Part: BasePart)
    local Look = CarUtility.GetLook(Part)

    Part.Color = Look and Look.Color or Color3.new(1, 1, 1)
    Part.Material = Look and Enum.Material.Neon or Enum.Material.SmoothPlastic
    Part.Transparency = Look and Look.Transparency or 0
    Part.Anchored = true
    Part.CastShadow = false
end

CarUtility.AddBadge = function(Model: Model, Info: { [string]: any })
    local Plate = InstanceUtility.Create("Part", {
        Name = "Badge",
        Size = Vector3.new(0.125, 0.002, 0.125),
        CFrame = CFrame.new(Info.Position + Vector3.new(0, 0.006, 0)) * CFrame.Angles(0, 0, math.rad(NightZSettings.BadgeTilt)) * CFrame.Angles(0, math.rad(NightZSettings.BadgeSpin), 0),
        Transparency = 1,
        Anchored = true,
        CastShadow = false,
    }, Model)

    InstanceUtility.Create("Decal", { Face = Enum.NormalId.Top, Texture = NightZSettings.Logo }, Plate)
end

CarUtility.Build = function(Model: Model, Info: { [string]: any })
    local ok, Part = pcall(function()
        return InsertService:CreateMeshPartAsync(Info.Mesh, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Performance)
    end)
    if not ok then return end

    Part.Name = Info.Name
    Part.Size = Info.Size
    Part.CFrame = CFrame.new(Info.Position)
    CarUtility.Paint(Part)
    Part.Parent = Model

    if string.sub(Info.Name, 1, 4) ~= "Logo" then return end

    CarUtility.AddBadge(Model, Info)
end

CarUtility.Load = function(Window: { [string]: any })
    local Model = Instance.new("Model")
    local left = #NightZSettings.CarParts
    local start = os.clock()

    for _, Info in ipairs(NightZSettings.CarParts) do
        task.spawn(function()
            CarUtility.Build(Model, Info)
            left -= 1
        end)
    end

    while left > 0 and os.clock() - start < 25 do
        task.wait(0.1)
    end

    if #Model:GetChildren() == 0 then return end

    Model.Parent = Window.Viewport

    local cf, size = Model:GetBoundingBox()
    local front = size.X > size.Z and cf.XVector or cf.ZVector

    Window.Car = {
        Model = Model,
        Center = cf.Position,
        Length = math.max(size.X, size.Z),
        Front = front * NightZSettings.FrontSign,
        Up = cf.YVector,
        Side = front:Cross(cf.YVector) * NightZSettings.SideSign * NightZSettings.FrontSign,
    }
end

CameraUtility.Copy = function(Pose: { [string]: number })
    local out = {}

    for Name, Value in pairs(Pose) do
        out[Name] = Value
    end

    return out
end

CameraUtility.Go = function(Window: { [string]: any }, Queue: { { [string]: number } })
    Window.Queue = Queue
    Window.Goal = table.remove(Queue, 1)
    Window.Speed = 1.5
end

CameraUtility.GetGap = function(Window: { [string]: any })
    local Pose = Window.Pose
    local Goal = Window.Goal

    return math.abs(Pose.Yaw - Goal.Yaw) / 60 + math.abs(Pose.Pitch - Goal.Pitch) / 40 + math.abs(Pose.Distance - Goal.Distance)
end

CameraUtility.Step = function(Window: { [string]: any }, dt: number)
    local Car = Window.Car
    if not Car then return end

    local Pose = Window.Pose
    local Goal = Window.Goal
    local moving = #Window.Queue > 0

    for Name, Value in pairs(Goal) do
        moving = moving or math.abs(Pose[Name] - Value) > 0.01
    end

    Window.Viewport.Visible = not Window.Lite and Window.Open ~= false and not Window.Sliding
    if Window.Lite then return end
    if not moving and Window.Settled == Goal then return end

    Window.Settled = if moving then nil else Goal
    Window.Speed = math.min(7, Window.Speed + dt * 9)

    local k = 1 - math.exp(-dt * Window.Speed)

    for Name, Value in pairs(Goal) do
        Pose[Name] = Pose[Name] + (Value - Pose[Name]) * k
    end

    if #Window.Queue > 0 and CameraUtility.GetGap(Window) < 0.12 then
        Window.Goal = table.remove(Window.Queue, 1)
        Window.Speed = 1.5
    end

    local yaw = math.rad(Pose.Yaw)
    local pitch = math.rad(Pose.Pitch)
    local dir = Car.Front * math.sin(yaw) * math.cos(pitch) + Car.Side * math.cos(yaw) * math.cos(pitch) + Car.Up * math.sin(pitch)
    local target = Car.Center + Car.Up * Pose.Lift * Car.Length
    local up = Pose.Pitch > 75 and Car.Front or Car.Up

    Window.Camera.FieldOfView = Pose.Fov
    Window.Camera.CFrame = CFrame.lookAt(target + dir * Pose.Distance * Car.Length, target, up)
    Window.Viewport.Position = UDim2.fromOffset(Pose.Shift, 0)
end

PageUtility.GetSlot = function(Name: string)
    if Name == "Home" then return 0 end
    if Name == "Page" then return 1 end
    if Name == "About" then return 3 end

    return 2
end

PageUtility.Create = function(Window: { [string]: any }, Name: string)
    local Page = InstanceUtility.Create("Frame", {
        Name = Name,
        Size = UDim2.fromScale(1, 1),
        Position = UDim2.fromScale(PageUtility.GetSlot(Name), 0),
        BackgroundTransparency = 1,
    }, Window.Layout)

    Window.Pages[Name] = Page

    return Page
end



PageUtility.GetPose = function(Window: { [string]: any }, Name: string)
    local Poses = NightZSettings.Poses
    local Tab = Window.TabByPage[Name]
    if not Tab and Name ~= "Page" then return Poses[Name] end

    local Pose = CameraUtility.Copy(Poses.Page)
    local step = 180 / math.max(1, #Window.Tabs)

    Pose.Yaw = Poses.Page.Yaw + step * ((Tab and Tab.Index or Window.Hover) - 1) + (Tab and NightZSettings.TabTurn or 0)

    return Pose
end

PageUtility.Show = function(Window: { [string]: any }, Name: string)
    if Window.Current == Name then return end

    local New = Window.Pages[Name]
    local Section = Window.TabByPage[Name] and "Page" or Name

    for _, Tab in ipairs(Window.Tabs) do
        Tab.Page.Visible = Tab.Page == New or Tab.PageName == Window.Current
    end

    local Old = Window.Pages[Window.Current]

    CameraUtility.Go(Window, { PageUtility.GetPose(Window, Name) })
    Window.Current = Name

    New.Position = UDim2.new(PageUtility.GetSlot(Name), 0, 0, NightZSettings.SlideDrop)
    InstanceUtility.Slide(New, { Position = UDim2.fromScale(PageUtility.GetSlot(Name), 0) })
    InstanceUtility.Slide(Old, { Position = UDim2.new(PageUtility.GetSlot(Old.Name), 0, 0, NightZSettings.SlideDrop) })
    InstanceUtility.Slide(Window.Layout, { Position = UDim2.fromScale(-PageUtility.GetSlot(Name), 0) })

    if Window.TabByPage[Old.Name] and PageUtility.GetSlot(Old.Name) == PageUtility.GetSlot(Name) then
        Old.Visible = false
    end

    task.delay(0.6, function()
        if Window.TabByPage[Old.Name] and Window.Current ~= Old.Name then
            Old.Visible = false
        end
    end)
    InstanceUtility.Tween(Window.Dim, 0.45, { BackgroundTransparency = NightZSettings.Dim[Name] or NightZSettings.Dim.Tab })
    InstanceUtility.Tween(Window.Ghost, 0.45, { TextTransparency = Name == "Home" and 0.74 or 1 })
    InstanceUtility.Tween(Window.GlowImage, 0.45, { ImageTransparency = Name == "Home" and 0.35 or 0.6 })

    for Key, Button in pairs(Window.NavButtons) do
        InstanceUtility.Tween(Button, 0.3, { TextColor3 = Key == Section and Color3.new(1, 1, 1) or NightZSettings.Muted })
    end

    WindowUtility.MovePill(Window, Section)
end

PageUtility.BuildHome = function(Window: { [string]: any })
    local Page = PageUtility.Create(Window, "Home")
    local Fonts = NightZSettings.Fonts

    InstanceUtility.Text(Page, "W E L C O M E   T O", 13, Fonts.Bold, NightZSettings.Muted, UDim2.fromOffset(46, 114))

    local Row = InstanceUtility.Create("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(40, 132),
        AutomaticSize = Enum.AutomaticSize.XY,
    }, Page)

    InstanceUtility.Create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 16), SortOrder = Enum.SortOrder.LayoutOrder }, Row)
    InstanceUtility.Text(Row, "TUYENMOD", 68, Fonts.Heavy, NightZSettings.White, UDim2.new()).LayoutOrder = 1
    InstanceUtility.Text(Row, "Z", 68, Fonts.Heavy, NightZSettings.Accent, UDim2.new()).LayoutOrder = 2
    InstanceUtility.Text(Row, "RAID", 68, Fonts.Heavy, NightZSettings.White, UDim2.new()).LayoutOrder = 3

    InstanceUtility.Create("Frame", {
        Size = UDim2.fromOffset(50, 3),
        Position = UDim2.fromOffset(46, 238),
        BackgroundColor3 = NightZSettings.Accent,
        BorderSizePixel = 0,
    }, Page)

    InstanceUtility.Text(Page, '<font color="#FFD200">BEST</font>  ROBLOX SCRIPT IN  <font color="#FFD200">2026</font>', 15, Fonts.Bold, Color3.fromRGB(205, 205, 210), UDim2.fromOffset(110, 230))
    InstanceUtility.Text(Page, "Q U I C K   T A B S", 11, Fonts.Bold, NightZSettings.Muted, UDim2.fromOffset(44, 494))

    Window.Quick = InstanceUtility.Create("ScrollingFrame", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(36, 514),
        Size = UDim2.fromOffset(888, 104),
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.X,
        ScrollingDirection = Enum.ScrollingDirection.X,
        ScrollBarThickness = 0,
        ScrollBarImageTransparency = 1,
    }, Page)

    InstanceUtility.Create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder }, Window.Quick)
    InstanceUtility.Create("UIPadding", { PaddingLeft = UDim.new(0, 4), PaddingTop = UDim.new(0, 4), PaddingRight = UDim.new(0, 4) }, Window.Quick)

    PageUtility.BuildBanner(Window, Page)
end

PageUtility.BuildBanner = function(Window: { [string]: any }, Page: Instance)
    local Fonts = NightZSettings.Fonts

    local Banner = InstanceUtility.Create("Frame", {
        Position = UDim2.fromOffset(40, 278),
        Size = UDim2.fromOffset(880, 196),
        BackgroundColor3 = NightZSettings.Surface,
        BackgroundTransparency = 0.25,
        ClipsDescendants = true,
        Visible = false,
    }, Page)

    InstanceUtility.Create("UICorner", { CornerRadius = UDim.new(0, 30) }, Banner)

    local Stroke = InstanceUtility.Create("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 1.5 }, Banner)
    InstanceUtility.Create("UIGradient", {
        Color = ColorSequence.new(NightZSettings.Accent),
        Rotation = 20,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.2),
            NumberSequenceKeypoint.new(0.6, 0.95),
            NumberSequenceKeypoint.new(1, 0.6),
        }),
    }, Stroke)

    local Glyph = InstanceUtility.Text(Banner, "Z", 300, Fonts.Heavy, NightZSettings.Accent, UDim2.fromOffset(640, -70))
    Glyph.TextTransparency = 0.86

    InstanceUtility.Text(Banner, "B L O X   F R U I T S", 12, Fonts.Bold, NightZSettings.Accent, UDim2.fromOffset(34, 30))
    InstanceUtility.Text(Banner, "Everything. One RAID.", 38, Fonts.Heavy, NightZSettings.White, UDim2.fromOffset(32, 50))
    InstanceUtility.Text(Banner, "Farm  ·  Raid  ·  Kill Aura  ·  1 Tính Năng  ·  V2 Fruits", 15, Fonts.Medium, NightZSettings.Muted, UDim2.fromOffset(34, 100))

    local Chips = InstanceUtility.Create("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(32, 134),
        AutomaticSize = Enum.AutomaticSize.XY,
    }, Banner)

    InstanceUtility.Create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }, Chips)

    for Order, Label in ipairs({ "SEA 1 - 3", "AUTO SAVE", "LITE MODE" }) do
        local Chip = InstanceUtility.Create("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.X,
            Size = UDim2.fromOffset(0, 32),
            BackgroundColor3 = if Order == 3 then NightZSettings.Accent else Color3.new(1, 1, 1),
            BackgroundTransparency = if Order == 3 then 0.15 else 0.92,
            FontFace = Fonts.Bold,
            Text = Label,
            TextSize = 12,
            TextColor3 = NightZSettings.White,
            LayoutOrder = Order,
        }, Chips)

        InstanceUtility.Create("UICorner", { CornerRadius = UDim.new(1, 0) }, Chip)
        InstanceUtility.Create("UIPadding", { PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16) }, Chip)
    end

    Window.Banner = Banner
end

SearchUtility.GetPath = function(Holder: { [string]: any })
    local Path = {}
    local Node = Holder

    while Node do
        local Label = Node.Title or (Node.Pill and Node.Pill.Text) or (Node.PageName and Node.Name)

        if Label then
            table.insert(Path, 1, Label)
        end

        Node = Node.Parent
    end

    return table.concat(Path, "  >  ")
end

SearchUtility.Go = function(Window: { [string]: any }, Entry: { [string]: any })
    local Node = Entry.Holder
    local SubTab = nil

    while Node and not Node.PageName do
        if Node.Pill then
            SubTab = Node
        end

        Node = Node.Parent
    end

    if not Node then return end

    PageUtility.Show(Window, Node.PageName)

    if SubTab then
        TabUtility.Select(Node, SubTab)
    end

    task.delay(NightZSettings.SlideTime, function()
        local Container = SubTab and SubTab.Container or Node.Container
        local y = (Entry.Row.AbsolutePosition.Y - Container.AbsolutePosition.Y) / Window.Scale.Scale

        Container.CanvasPosition = Vector2.new(0, math.max(0, Container.CanvasPosition.Y + y - 130))
        Entry.Row.BackgroundColor3 = NightZSettings.Accent
        Entry.Row.BackgroundTransparency = 0.55
        InstanceUtility.Tween(Entry.Row, 1.6, { BackgroundTransparency = 1 })
    end)
end

SearchUtility.Match = function(Entry: { [string]: any }, Query: string)
    local Title = Entry.Row:FindFirstChild("Title")
    local Text = string.lower((Title and Title.Text or "") .. " " .. Entry.Name .. " " .. Entry.Desc .. " " .. SearchUtility.GetPath(Entry.Holder))

    return string.find(Text, Query, 1, true) ~= nil
end

SearchUtility.AddResult = function(Window: { [string]: any }, Entry: { [string]: any }, Order: number)
    local Title = Entry.Row:FindFirstChild("Title")

    local Result = InstanceUtility.Create("TextButton", {
        Size = UDim2.new(1, -8, 0, 58),
        BackgroundColor3 = NightZSettings.Surface,
        BackgroundTransparency = 0.1,
        AutoButtonColor = false,
        Text = "",
        LayoutOrder = Order,
    }, Window.Results)

    InstanceUtility.Create("UICorner", { CornerRadius = UDim.new(0, 16) }, Result)
    InstanceUtility.Create("UIStroke", { Color = NightZSettings.Accent, Transparency = 0.7 }, Result)
    InstanceUtility.Text(Result, Title and Title.Text or "", 16, NightZSettings.Fonts.Bold, NightZSettings.White, UDim2.fromOffset(20, 10))
    InstanceUtility.Text(Result, SearchUtility.GetPath(Entry.Holder), 12, NightZSettings.Fonts.Medium, NightZSettings.Accent, UDim2.fromOffset(20, 33))
    InstanceUtility.Icon(Result, "chevron-right", 18, UDim2.new(1, -40, 0.5, -9), NightZSettings.Accent)

    Result.MouseButton1Click:Connect(function()
        SearchUtility.Go(Window, Entry)
    end)
end

SearchUtility.Refresh = function(Window: { [string]: any })
    local Query = string.lower(Window.SearchBox.Text)

    for _, Child in ipairs(Window.Results:GetChildren()) do
        if Child:IsA("GuiObject") then
            Child:Destroy()
        end
    end

    Window.Results.Visible = Query ~= ""
    Window.Grid.Visible = Query == ""

    if Query == "" then return end

    local found = 0

    for _, Entry in ipairs(Window.Index) do
        if found < 40 and Entry.Row.Parent and SearchUtility.Match(Entry, Query) then
            found += 1
            SearchUtility.AddResult(Window, Entry, found)
        end
    end
end

SearchUtility.Build = function(Window: { [string]: any }, Page: Instance)
    Window.SearchBox = InstanceUtility.Create("TextBox", {
        Position = UDim2.fromOffset(548, 150),
        Size = UDim2.fromOffset(380, 46),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 0.93,
        FontFace = NightZSettings.Fonts.Medium,
        PlaceholderText = "Search any feature...",
        PlaceholderColor3 = Color3.fromRGB(120, 120, 128),
        Text = "",
        TextSize = 15,
        TextColor3 = NightZSettings.White,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
    }, Page)

    InstanceUtility.Create("UICorner", { CornerRadius = UDim.new(1, 0) }, Window.SearchBox)
    InstanceUtility.Create("UIPadding", { PaddingLeft = UDim.new(0, 46), PaddingRight = UDim.new(0, 18) }, Window.SearchBox)
    InstanceUtility.Create("UIStroke", { Color = NightZSettings.Accent, Transparency = 0.6, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, Window.SearchBox)
    InstanceUtility.Icon(Window.SearchBox, "eye", 18, UDim2.new(0, -30, 0.5, -9), NightZSettings.Accent)

    Window.Results = InstanceUtility.Create("ScrollingFrame", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(36, 216),
        Size = UDim2.fromOffset(892, 420),
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = NightZSettings.Accent,
        Visible = false,
    }, Page)

    InstanceUtility.Create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, Window.Results)
    InstanceUtility.Create("UIPadding", { PaddingLeft = UDim.new(0, 4), PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 12) }, Window.Results)

    Window.SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
        SearchUtility.Refresh(Window)
    end)
end

PageUtility.BuildPage = function(Window: { [string]: any })
    local Page = PageUtility.Create(Window, "Page")
    local Fonts = NightZSettings.Fonts

    InstanceUtility.Text(Page, "A L L   T A B S", 12, Fonts.Bold, NightZSettings.Accent, UDim2.fromOffset(46, 128))
    InstanceUtility.Text(Page, "Page", 40, Fonts.Heavy, NightZSettings.White, UDim2.fromOffset(42, 146))

    Window.Grid = InstanceUtility.Create("ScrollingFrame", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(36, 216),
        Size = UDim2.fromOffset(892, 420),
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 0,
        ScrollBarImageTransparency = 1,
    }, Page)

    InstanceUtility.Create("UIGridLayout", { CellSize = UDim2.fromOffset(284, 102), CellPadding = UDim2.fromOffset(14, 16), SortOrder = Enum.SortOrder.LayoutOrder }, Window.Grid)
    InstanceUtility.Create("UIPadding", { PaddingLeft = UDim.new(0, 4), PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 12) }, Window.Grid)

    SearchUtility.Build(Window, Page)
end

PageUtility.AddInfo = function(Parent: Instance, y: number, Icon: string, Label: string, Value: string)
    local Card = CardUtility.Create(Parent, UDim2.fromOffset(362, 90), UDim2.fromOffset(558, y))

    CardUtility.Tile(Card, Icon, UDim2.fromOffset(18, 20))
    InstanceUtility.Text(Card, Label, 11, NightZSettings.Fonts.Bold, Color3.fromRGB(255, 210, 0), UDim2.fromOffset(86, 22))
    InstanceUtility.Text(Card, Value, 18, NightZSettings.Fonts.Bold, NightZSettings.White, UDim2.fromOffset(86, 42))

    return Card
end

PageUtility.BuildAbout = function(Window: { [string]: any }, Config: { [string]: any })
    local Page = PageUtility.Create(Window, "About")
    local Fonts = NightZSettings.Fonts
    local Subscription = Config.Subscription or {}
    local now = os.time()
    local started = Subscription.Started or now
    local expires = Subscription.Expires or now
    local left = math.max(0, math.ceil((expires - now) / 86400))
    local used = math.clamp((now - started) / math.max(1, expires - started), 0, 1)

    InstanceUtility.Text(Page, "O W N E R", 12, Fonts.Bold, NightZSettings.Accent, UDim2.fromOffset(562, 140))
    local Head = InstanceUtility.Create("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(558, 156),
        AutomaticSize = Enum.AutomaticSize.XY,
    }, Page)

    InstanceUtility.Create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 14), VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, Head)
    local OwnerLabel = InstanceUtility.Text(Head, Config.Owner or "Tuyenmod", 54, Fonts.Heavy, NightZSettings.White, UDim2.new())
    OwnerLabel.LayoutOrder = 1

    local Version = InstanceUtility.Create("TextLabel", {
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 26),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 0.9,
        FontFace = Fonts.Bold,
        Text = Config.Version or "",
        TextSize = 13,
        TextColor3 = Color3.fromRGB(220, 220, 226),
        LayoutOrder = 2,
    }, Head)

    InstanceUtility.Create("UICorner", { CornerRadius = UDim.new(1, 0) }, Version)
    InstanceUtility.Create("UIPadding", { PaddingLeft = UDim.new(0, 13), PaddingRight = UDim.new(0, 13) }, Version)

    local FitOwner = function()
        local Params = Instance.new("GetTextBoundsParams")
        Params.Text = OwnerLabel.Text
        Params.Font = Fonts.Heavy
        Params.Size = 54
        Params.Width = math.huge

        local ok, Bounds = pcall(game:GetService("TextService").GetTextBoundsAsync, game:GetService("TextService"), Params)
        local room = 362 - (if Version.Text ~= "" then #Version.Text * 8 + 40 else 0)
        if not ok then return end

        OwnerLabel.TextSize = if Bounds.X <= room then 54 else math.max(22, math.floor(54 * room / Bounds.X))
    end

    task.spawn(FitOwner)
    OwnerLabel:GetPropertyChangedSignal("Text"):Connect(function()
        task.spawn(FitOwner)
    end)

    InstanceUtility.Text(Page, Config.About or "", 15, Fonts.Medium, Color3.fromRGB(170, 170, 178), UDim2.fromOffset(562, 226))

    local Card = CardUtility.Create(Page, UDim2.fromOffset(362, 128), UDim2.fromOffset(558, 270))

    CardUtility.Tile(Card, "crown", UDim2.fromOffset(18, 20))
    InstanceUtility.Text(Card, "S U B S C R I P T I O N", 11, Fonts.Bold, Color3.fromRGB(255, 210, 0), UDim2.fromOffset(86, 20))
    InstanceUtility.Text(Card, Subscription.Plan or "Free", 21, Fonts.Bold, NightZSettings.White, UDim2.fromOffset(86, 40))
    InstanceUtility.Text(Card, "Expires in " .. left .. " days", 13, Fonts.Medium, Color3.fromRGB(175, 175, 182), UDim2.fromOffset(20, 84))

    local Date = InstanceUtility.Text(Card, os.date("%d %b %Y", expires), 13, Fonts.Bold, Color3.fromRGB(225, 225, 230), UDim2.new(1, -20, 0, 84))
    Date.AnchorPoint = Vector2.new(1, 0)

    local Badge = InstanceUtility.Create("TextLabel", {
        Size = UDim2.fromOffset(72, 26),
        Position = UDim2.new(1, -92, 0, 22),
        BackgroundColor3 = NightZSettings.Accent,
        FontFace = Fonts.Bold,
        Text = Subscription.Status or "ACTIVE",
        TextSize = 12,
        TextColor3 = Color3.new(1, 1, 1),
    }, Card)

    InstanceUtility.Create("UICorner", { CornerRadius = UDim.new(1, 0) }, Badge)

    local Track = InstanceUtility.Create("Frame", {
        Size = UDim2.new(1, -40, 0, 5),
        Position = UDim2.fromOffset(20, 108),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 0.9,
        BorderSizePixel = 0,
    }, Card)

    InstanceUtility.Create("UICorner", { CornerRadius = UDim.new(1, 0) }, Track)

    local Fill = InstanceUtility.Create("Frame", {
        Size = UDim2.fromScale(used, 1),
        BackgroundColor3 = NightZSettings.Accent,
        BorderSizePixel = 0,
    }, Track)

    InstanceUtility.Create("UICorner", { CornerRadius = UDim.new(1, 0) }, Fill)

    PageUtility.AddInfo(Page, 412, "message-circle", "D I S C O R D", Config.Discord or "")
    PageUtility.AddInfo(Page, 516, "globe", "W E B S I T E", Config.Website or "")
end

SectionUtility.GetColumns = function(Tab: { [string]: any })
    if Tab.Columns then return Tab.Columns end

    local Holder = InstanceUtility.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
    }, Tab.Container)

    Tab.Columns = {}

    for Index = 0, 1 do
        local Column = InstanceUtility.Create("Frame", {
            Size = UDim2.new(0.5, -7, 0, 0),
            Position = UDim2.new(Index * 0.5, Index * 7, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
        }, Holder)

        InstanceUtility.Create("UIListLayout", { Padding = UDim.new(0, 14), SortOrder = Enum.SortOrder.LayoutOrder }, Column)
        table.insert(Tab.Columns, Column)
    end

    return Tab.Columns
end

SectionUtility.AddSection = function(Tab: { [string]: any }, Config: { [string]: any })
    local Columns = SectionUtility.GetColumns(Tab)
    local Fonts = NightZSettings.Fonts

    Tab.SectionCount = (Tab.SectionCount or 0) + 1

    local Card = InstanceUtility.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = NightZSettings.Surface,
        BackgroundTransparency = 0.12,
        LayoutOrder = Tab.SectionCount,
    }, Columns[(Tab.SectionCount - 1) % 2 + 1])

    InstanceUtility.Create("UICorner", { CornerRadius = UDim.new(0, 22) }, Card)
    InstanceUtility.Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, Card)
    InstanceUtility.Create("UIPadding", { PaddingBottom = UDim.new(0, 10) }, Card)

    local Stroke = InstanceUtility.Create("UIStroke", {
        Color = Color3.new(1, 1, 1),
        Thickness = 1.2,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, Card)

    InstanceUtility.Create("UIGradient", {
        Color = ColorSequence.new(Color3.fromRGB(255, 210, 0)),
        Rotation = 35,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.3),
            NumberSequenceKeypoint.new(0.7, 1),
            NumberSequenceKeypoint.new(1, 1),
        }),
    }, Stroke)

    local Head = InstanceUtility.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 80),
        BackgroundTransparency = 1,
    }, Card)

    InstanceUtility.Text(Head, string.upper(Config.Name), 18, Fonts.Heavy, NightZSettings.White, UDim2.fromOffset(22, 20))

    local Desc = InstanceUtility.Text(Head, Config.Desc or "", 13, Fonts.Medium, Color3.fromRGB(160, 160, 168), UDim2.fromOffset(22, 45))
    Desc.AutomaticSize = Enum.AutomaticSize.None
    Desc.Size = UDim2.new(1, -110, 0, 30)
    Desc.TextWrapped = true
    Desc.TextYAlignment = Enum.TextYAlignment.Top

    CardUtility.Tile(Head, Config.Icon or "settings", UDim2.new(1, -72, 0, 15))

    local Body = InstanceUtility.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = 1,
    }, Card)

    InstanceUtility.Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, Body)

    return {
        Window = Tab.Window,
        Parent = Tab,
        Title = Config.Name,
        Container = Body,
        Compact = true,
        AddToggle = ControlUtility.AddToggle,
        AddButton = ControlUtility.AddButton,
        AddSlider = ControlUtility.AddSlider,
        AddDropdown = ControlUtility.AddDropdown,
        AddInput = ControlUtility.AddInput,
        AddColor = ControlUtility.AddColor,
        AddKeybind = ControlUtility.AddKeybind,
        AddLabel = ControlUtility.AddLabel,
    }
end

ControlUtility.Row = function(Tab: { [string]: any }, Name: string, Desc: string?)
    local h = (Tab.Compact and 46 or 64) + (Desc and 16 or 0)
    local y = Tab.Compact and 15 or 22

    local Row = InstanceUtility.Create("TextButton", {
        Size = UDim2.new(1, 0, 0, h),
        BackgroundColor3 = NightZSettings.Surface,
        BackgroundTransparency = Tab.Compact and 1 or 0.12,
        AutoButtonColor = false,
        Text = "",
    }, Tab.Container)

    InstanceUtility.Create("UICorner", { CornerRadius = UDim.new(0, 20) }, Row)
    InstanceUtility.Create("UIStroke", { Color = Color3.new(1, 1, 1), Transparency = Tab.Compact and 1 or 0.9, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, Row)
    InstanceUtility.Text(Row, Name, Tab.Compact and 15 or 17, Tab.Compact and NightZSettings.Fonts.Medium or NightZSettings.Fonts.Bold, NightZSettings.White, UDim2.fromOffset(22, y)).Name = "Title"

    if Desc then
        InstanceUtility.Text(Row, Desc, 12, NightZSettings.Fonts.Medium, Color3.fromRGB(130, 130, 138), UDim2.fromOffset(22, y + 21))
    end

    if Tab.Window then
        table.insert(Tab.Window.Index, { Row = Row, Name = Name, Desc = Desc or "", Holder = Tab })
    end

    return Row
end

ControlUtility.Register = function(Tab: { [string]: any }, Config: { [string]: any }, Control: { [string]: any })
    Control.SetName = function(Text: string)
        Control.Row.Title.Text = Text
    end

    if not Config.Flag then return end

    Control.Default = Config.Default
    Tab.Window.Flags[Config.Flag] = Control
end

ControlUtility.AddToggle = function(Tab: { [string]: any }, Config: { [string]: any })
    local Row = ControlUtility.Row(Tab, Config.Name, Config.Desc)
    local Toggle = { Value = Config.Default == true }

    local Track = InstanceUtility.Create("Frame", {
        Size = UDim2.fromOffset(52, 28),
        Position = UDim2.new(1, -74, 0.5, -14),
        BackgroundColor3 = Color3.fromRGB(58, 58, 64),
    }, Row)

    InstanceUtility.Create("UICorner", { CornerRadius = UDim.new(1, 0) }, Track)

    local Knob = InstanceUtility.Create("Frame", {
        Size = UDim2.fromOffset(22, 22),
        Position = UDim2.fromOffset(3, 3),
        BackgroundColor3 = Color3.new(1, 1, 1),
    }, Track)

    InstanceUtility.Create("UICorner", { CornerRadius = UDim.new(1, 0) }, Knob)

    Toggle.Set = function(Value: boolean)
        Toggle.Value = Value

        InstanceUtility.Tween(Track, 0.25, { BackgroundColor3 = Value and NightZSettings.Accent or Color3.fromRGB(58, 58, 64) })
        InstanceUtility.Tween(Knob, 0.25, { Position = UDim2.fromOffset(Value and 27 or 3, 3) })

        if Config.Callback then
            task.spawn(Config.Callback, Value)
        end
    end

    Row.MouseButton1Click:Connect(function()
        Toggle.Set(not Toggle.Value)
    end)

    if Toggle.Value then
        Toggle.Set(true)
    end

    Toggle.Row = Row
    ControlUtility.Register(Tab, Config, Toggle)

    return Toggle
end

ControlUtility.AddButton = function(Tab: { [string]: any }, Config: { [string]: any })
    local Row = ControlUtility.Row(Tab, Config.Name, Config.Desc)

    InstanceUtility.Icon(Row, "chevron-right", 20, UDim2.new(1, -44, 0.5, -10), NightZSettings.Accent)

    Row.MouseButton1Click:Connect(function()
        if not Config.Callback then return end

        task.spawn(Config.Callback)
    end)

    return Row
end

ControlUtility.GetAlpha = function(Target: GuiObject, Position: Vector3)
    local x = (Position.X - Target.AbsolutePosition.X) / Target.AbsoluteSize.X
    local y = (Position.Y - Target.AbsolutePosition.Y) / Target.AbsoluteSize.Y

    return math.clamp(x, 0, 1), math.clamp(y, 0, 1)
end

ControlUtility.IsPress = function(Input: InputObject)
    if Input.UserInputType == Enum.UserInputType.MouseButton1 then return true end
    if Input.UserInputType == Enum.UserInputType.Touch then return true end
end

ControlUtility.IsMove = function(Input: InputObject)
    if Input.UserInputType == Enum.UserInputType.MouseMovement then return true end
    if Input.UserInputType == Enum.UserInputType.Touch then return true end
end

ControlUtility.Drag = function(Target: GuiObject, Move: (number, number) -> ())
    Target.Active = true

    Target.InputBegan:Connect(function(Input: InputObject)
        if not ControlUtility.IsPress(Input) then return end

        local Changed
        local Ended

        Move(ControlUtility.GetAlpha(Target, Input.Position))

        Changed = UserInputService.InputChanged:Connect(function(Other: InputObject)
            if not ControlUtility.IsMove(Other) then return end

            Move(ControlUtility.GetAlpha(Target, Other.Position))
        end)

        Ended = UserInputService.InputEnded:Connect(function(Other: InputObject)
            if not ControlUtility.IsPress(Other) then return end

            Changed:Disconnect()
            Ended:Disconnect()
        end)
    end)
end

ControlUtility.Head = function(Row: Instance, Height: number)
    return InstanceUtility.Create("TextButton", {
        Size = UDim2.new(1, 0, 0, Height),
        BackgroundTransparency = 1,
        AutoButtonColor = false,
        Text = "",
    }, Row)
end

ControlUtility.AddSlider = function(Tab: { [string]: any }, Config: { [string]: any })
    local Row = ControlUtility.Row(Tab, Config.Name, Config.Desc)
    local Min = Config.Min or 0
    local Max = Config.Max or 100
    local Step = Config.Step or 1
    local Slider = { Value = Min }
    local top = Row.Size.Y.Offset

    Row.Size = UDim2.new(1, 0, 0, top + 20)

    local Label = InstanceUtility.Text(Row, "", 14, NightZSettings.Fonts.Bold, NightZSettings.Accent, UDim2.new(1, -22, 0, top / 2 - 8))
    Label.AnchorPoint = Vector2.new(1, 0)

    local Bar = InstanceUtility.Create("Frame", {
        Size = UDim2.new(1, -44, 0, 22),
        Position = UDim2.fromOffset(22, top - 10),
        BackgroundTransparency = 1,
    }, Row)

    local Track = InstanceUtility.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 6),
        Position = UDim2.new(0, 0, 0.5, -3),
        BackgroundColor3 = Color3.fromRGB(58, 58, 64),
        BorderSizePixel = 0,
    }, Bar)

    InstanceUtility.Create("UICorner", { CornerRadius = UDim.new(1, 0) }, Track)

    local Fill = InstanceUtility.Create("Frame", {
        Size = UDim2.fromScale(0, 1),
        BackgroundColor3 = NightZSettings.Accent,
        BorderSizePixel = 0,
    }, Track)

    InstanceUtility.Create("UICorner", { CornerRadius = UDim.new(1, 0) }, Fill)

    local Knob = InstanceUtility.Create("Frame", {
        Size = UDim2.fromOffset(16, 16),
        Position = UDim2.new(0, -8, 0.5, -8),
        BackgroundColor3 = Color3.new(1, 1, 1),
    }, Track)

    InstanceUtility.Create("UICorner", { CornerRadius = UDim.new(1, 0) }, Knob)

    Slider.Set = function(Value: number)
        local v = math.clamp(Min + math.floor((Value - Min) / Step + 0.5) * Step, Min, Max)
        local alpha = (v - Min) / (Max - Min)

        Label.Text = string.format("%." .. (Config.Decimals or 0) .. "f", v) .. (Config.Suffix or "")
        InstanceUtility.Tween(Fill, 0.15, { Size = UDim2.fromScale(alpha, 1) })
        InstanceUtility.Tween(Knob, 0.15, { Position = UDim2.new(alpha, -8, 0.5, -8) })

        if v == Slider.Value then return end

        Slider.Value = v

        if Config.Callback then
            task.spawn(Config.Callback, v)
        end
    end

    ControlUtility.Drag(Bar, function(x: number)
        Slider.Set(Min + (Max - Min) * x)
    end)

    Slider.Set(Config.Default or Min)

    Slider.Row = Row
    ControlUtility.Register(Tab, Config, Slider)

    return Slider
end

ControlUtility.GetChoice = function(Dropdown: { [string]: any }, Values: { string })
    if not Dropdown.Multi then return Dropdown.Value or "None" end

    local out = {}

    for _, Name in ipairs(Values) do
        if Dropdown.Picked[Name] then
            table.insert(out, Name)
        end
    end

    if #out == 0 then return "None" end

    return table.concat(out, ", ")
end

ControlUtility.AddDropdown = function(Tab: { [string]: any }, Config: { [string]: any })
    local Row = ControlUtility.Row(Tab, Config.Name, Config.Desc)
    local Values = Config.Values or {}
    local Dropdown = { Value = Config.Default, Multi = Config.Multi == true, Open = false, Options = {} }
    local top = Row.Size.Y.Offset

    if Dropdown.Multi then
        Dropdown.Value = {}
    end

    Row.ClipsDescendants = true

    local Label = InstanceUtility.Text(Row, "", 14, NightZSettings.Fonts.Medium, NightZSettings.Muted, UDim2.new(1, -50, 0, top / 2 - 8))
    Label.AnchorPoint = Vector2.new(1, 0)
    Label.AutomaticSize = Enum.AutomaticSize.None
    Label.Size = UDim2.fromOffset(170, 16)
    Label.TextXAlignment = Enum.TextXAlignment.Right
    Label.TextTruncate = Enum.TextTruncate.AtEnd

    local Arrow = InstanceUtility.Icon(Row, "chevron-right", 18, UDim2.new(1, -40, 0, top / 2 - 9), NightZSettings.Accent)
    Arrow.Rotation = 90

    local List = InstanceUtility.Create("ScrollingFrame", {
        Size = UDim2.new(1, -24, 0, math.min(#Values, 6) * 36),
        CanvasSize = UDim2.fromOffset(0, #Values * 36),
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = NightZSettings.Accent,
        Position = UDim2.fromOffset(12, top),
        BackgroundTransparency = 1,
    }, Row)

    InstanceUtility.Create("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, List)

    Dropdown.Refresh = function()
        Label:SetAttribute("En", nil)
        Label.Text = LanguageUtility.Say(ControlUtility.GetChoice(Dropdown, Values))
        LanguageUtility.Dropdowns[Dropdown] = true

        for Name, Option in pairs(Dropdown.Options) do
            local on = Dropdown.Multi and Dropdown.Picked[Name] or Dropdown.Value == Name

            InstanceUtility.Tween(Option, 0.2, { BackgroundTransparency = on and 0.84 or 1, TextColor3 = on and NightZSettings.White or NightZSettings.Muted })
        end
    end

    Dropdown.Toggle = function(Open: boolean)
        Dropdown.Open = Open

        InstanceUtility.Tween(Row, 0.4, { Size = UDim2.new(1, 0, 0, Open and top + math.min(#Values, 6) * 36 + 8 or top) })
        InstanceUtility.Tween(Arrow, 0.4, { Rotation = Open and 270 or 90 })
    end

    Dropdown.Set = function(Value: any)
        if Dropdown.Multi then
            local picked, list = {}, {}

            for Key, On in pairs(type(Value) == "table" and Value or {}) do
                picked[if type(Key) == "number" then On else Key] = true
            end

            for _, Name in ipairs(Values) do
                if picked[Name] then
                    table.insert(list, Name)
                end
            end

            for Name in pairs(picked) do
                if not table.find(list, Name) then
                    table.insert(list, Name)
                end
            end

            Dropdown.Picked, Value = picked, list
        end

        Dropdown.Value = Value
        Dropdown.Refresh()

        if Config.Callback then
            task.spawn(Config.Callback, Value)
        end
    end

    Dropdown.Pick = function(Name: string)
        if not Dropdown.Multi then
            Dropdown.Toggle(false)
            Dropdown.Set(Name)

            return
        end

        Dropdown.Picked[Name] = not Dropdown.Picked[Name] or nil
        Dropdown.Set(Dropdown.Picked)
    end

    Dropdown.AddOption = function(Order: number, Name: string)
        local Option = InstanceUtility.Create("TextButton", {
            Size = UDim2.new(1, 0, 0, 34),
            BackgroundColor3 = NightZSettings.Accent,
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            FontFace = NightZSettings.Fonts.Medium,
            Text = Name,
            TextSize = 14,
            TextColor3 = NightZSettings.Muted,
            TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = Order,
        }, List)

        InstanceUtility.Create("UICorner", { CornerRadius = UDim.new(0, 10) }, Option)
        InstanceUtility.Create("UIPadding", { PaddingLeft = UDim.new(0, 12) }, Option)

        Option.MouseButton1Click:Connect(function()
            Dropdown.Pick(Name)
        end)

        Dropdown.Options[Name] = Option
    end

    Dropdown.SetValues = function(New: { string })
        for _, Option in pairs(Dropdown.Options) do
            Option:Destroy()
        end

        Values = New
        Dropdown.Options = {}
        List.Size = UDim2.new(1, -24, 0, math.min(#Values, 6) * 36)
        List.CanvasSize = UDim2.fromOffset(0, #Values * 36)

        for Order, Name in ipairs(Values) do
            Dropdown.AddOption(Order, Name)
        end

        Dropdown.Toggle(Dropdown.Open)
        Dropdown.Refresh()
    end

    for Order, Name in ipairs(Values) do
        Dropdown.AddOption(Order, Name)
    end

    ControlUtility.Head(Row, top).MouseButton1Click:Connect(function()
        Dropdown.Toggle(not Dropdown.Open)
    end)

    if Dropdown.Multi then
        Dropdown.Picked = {}
        Dropdown.Value = {}

        for _, Name in ipairs(Config.Default or {}) do
            Dropdown.Picked[Name] = true
            table.insert(Dropdown.Value, Name)
        end
    end

    Dropdown.Refresh()

    Dropdown.Row = Row
    ControlUtility.Register(Tab, Config, Dropdown)

    return Dropdown
end

ControlUtility.AddInput = function(Tab: { [string]: any }, Config: { [string]: any })
    local Row = ControlUtility.Row(Tab, Config.Name, Config.Desc)
    local Input = { Value = Config.Default or "" }

    local Box = InstanceUtility.Create("TextBox", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -22, 0.5, 0),
        Size = UDim2.fromOffset(170, 32),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 0.93,
        FontFace = NightZSettings.Fonts.Medium,
        Text = Input.Value,
        PlaceholderText = Config.Placeholder or "Type here",
        PlaceholderColor3 = Color3.fromRGB(110, 110, 118),
        TextSize = 14,
        TextColor3 = NightZSettings.White,
        ClearTextOnFocus = false,
        ClipsDescendants = true,
    }, Row)

    InstanceUtility.Create("UICorner", { CornerRadius = UDim.new(0, 10) }, Box)
    InstanceUtility.Create("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, Box)

    local Stroke = InstanceUtility.Create("UIStroke", {
        Color = Color3.new(1, 1, 1),
        Transparency = 0.88,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, Box)

    Input.Set = function(Value: string)
        Input.Value = Value
        Box.Text = Value

        if Config.Callback then
            task.spawn(Config.Callback, Config.Numeric and tonumber(Value) or Value)
        end
    end

    Input.SetPlaceholder = function(Text: string)
        Box.PlaceholderText = Text
    end

    Box.Focused:Connect(function()
        InstanceUtility.Tween(Stroke, 0.2, { Color = NightZSettings.Accent, Transparency = 0.2 })
    end)

    Box.FocusLost:Connect(function()
        InstanceUtility.Tween(Stroke, 0.2, { Color = Color3.new(1, 1, 1), Transparency = 0.88 })

        if Config.Numeric and not tonumber(Box.Text) then
            Box.Text = Input.Value

            return
        end

        Input.Set(Box.Text)
    end)

    Row.MouseButton1Click:Connect(function()
        Box:CaptureFocus()
    end)

    Input.Row = Row
    ControlUtility.Register(Tab, Config, Input)

    return Input
end

ControlUtility.AddColor = function(Tab: { [string]: any }, Config: { [string]: any })
    local Row = ControlUtility.Row(Tab, Config.Name, Config.Desc)
    local Picker = { Value = Config.Default or NightZSettings.Accent, Open = false }
    local top = Row.Size.Y.Offset
    local h, s, v = Picker.Value:ToHSV()

    Row.ClipsDescendants = true

    local Swatch = InstanceUtility.Create("Frame", {
        Size = UDim2.fromOffset(44, 24),
        Position = UDim2.new(1, -66, 0, top / 2 - 12),
        BackgroundColor3 = Picker.Value,
    }, Row)

    InstanceUtility.Create("UICorner", { CornerRadius = UDim.new(0, 8) }, Swatch)
    InstanceUtility.Create("UIStroke", { Color = Color3.new(1, 1, 1), Transparency = 0.7 }, Swatch)

    local Square = InstanceUtility.Create("Frame", {
        Size = UDim2.new(1, -84, 0, 120),
        Position = UDim2.fromOffset(22, top + 10),
        BackgroundColor3 = Color3.fromHSV(h, 1, 1),
    }, Row)

    InstanceUtility.Create("UICorner", { CornerRadius = UDim.new(0, 10) }, Square)

    local Light = InstanceUtility.Create("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1) }, Square)

    InstanceUtility.Create("UICorner", { CornerRadius = UDim.new(0, 10) }, Light)
    InstanceUtility.Create("UIGradient", { Transparency = NumberSequence.new(0, 1) }, Light)

    local Dark = InstanceUtility.Create("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0) }, Square)

    InstanceUtility.Create("UICorner", { CornerRadius = UDim.new(0, 10) }, Dark)
    InstanceUtility.Create("UIGradient", { Transparency = NumberSequence.new(1, 0), Rotation = 90 }, Dark)

    local Dot = InstanceUtility.Create("Frame", {
        Size = UDim2.fromOffset(12, 12),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        ZIndex = 2,
    }, Square)

    InstanceUtility.Create("UICorner", { CornerRadius = UDim.new(1, 0) }, Dot)
    InstanceUtility.Create("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2 }, Dot)

    local Hue = InstanceUtility.Create("Frame", {
        Size = UDim2.fromOffset(18, 120),
        Position = UDim2.new(1, -40, 0, top + 10),
        BackgroundColor3 = Color3.new(1, 1, 1),
    }, Row)

    InstanceUtility.Create("UICorner", { CornerRadius = UDim.new(0, 9) }, Hue)

    local Keys = {}

    for Index = 0, 6 do
        table.insert(Keys, ColorSequenceKeypoint.new(Index / 6, Color3.fromHSV(Index / 6, 1, 1)))
    end

    InstanceUtility.Create("UIGradient", { Color = ColorSequence.new(Keys), Rotation = 90 }, Hue)

    local Mark = InstanceUtility.Create("Frame", {
        Size = UDim2.new(1, 6, 0, 4),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
    }, Hue)

    InstanceUtility.Create("UICorner", { CornerRadius = UDim.new(1, 0) }, Mark)

    Picker.Refresh = function()
        Picker.Value = Color3.fromHSV(h, s, v)
        Swatch.BackgroundColor3 = Picker.Value
        Square.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
        Dot.Position = UDim2.fromScale(s, 1 - v)
        Mark.Position = UDim2.fromScale(0.5, h)

        if Config.Callback then
            task.spawn(Config.Callback, Picker.Value)
        end
    end

    Picker.Set = function(Value: Color3)
        h, s, v = Value:ToHSV()
        Picker.Refresh()
    end

    ControlUtility.Drag(Square, function(x: number, y: number)
        s = x
        v = 1 - y
        Picker.Refresh()
    end)

    ControlUtility.Drag(Hue, function(x: number, y: number)
        h = y
        Picker.Refresh()
    end)

    Picker.Toggle = function(Open: boolean)
        Picker.Open = Open
        InstanceUtility.Tween(Row, 0.4, { Size = UDim2.new(1, 0, 0, Open and top + 144 or top) })
    end

    ControlUtility.Head(Row, top).MouseButton1Click:Connect(function()
        Picker.Toggle(not Picker.Open)
    end)

    Dot.Position = UDim2.fromScale(s, 1 - v)
    Mark.Position = UDim2.fromScale(0.5, h)

    Picker.Row = Row
    ControlUtility.Register(Tab, Config, Picker)

    return Picker
end

ControlUtility.AddLabel = function(Tab: { [string]: any }, Text: string)
    local Label = InstanceUtility.Text(Tab.Container, Text, 13, NightZSettings.Fonts.Medium, NightZSettings.Muted, UDim2.new())

    Label.AutomaticSize = Enum.AutomaticSize.Y
    Label.Size = UDim2.new(1, 0, 0, 0)
    Label.TextWrapped = true

    InstanceUtility.Create("UIPadding", { PaddingLeft = UDim.new(0, 22), PaddingRight = UDim.new(0, 22), PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8) }, Label)

    return Label
end

ControlUtility.AddKeybind = function(Tab: { [string]: any }, Config: { [string]: any })
    local Row = ControlUtility.Row(Tab, Config.Name, Config.Desc)
    local Keybind = { Value = Config.Default, Listening = false }

    local Pill = InstanceUtility.Create("TextLabel", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -22, 0.5, 0),
        Size = UDim2.fromOffset(0, 28),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 0.9,
        FontFace = NightZSettings.Fonts.Bold,
        Text = "",
        TextSize = 13,
        TextColor3 = NightZSettings.White,
    }, Row)

    InstanceUtility.Create("UICorner", { CornerRadius = UDim.new(0, 8) }, Pill)
    InstanceUtility.Create("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, Pill)

    Keybind.Set = function(Value: Enum.KeyCode?)
        Keybind.Value = Value
        Keybind.Listening = false
        Pill.Text = Value and Value.Name or "None"
    end

    Keybind.Press = function(Input: InputObject, Processed: boolean)
        if Input.UserInputType ~= Enum.UserInputType.Keyboard then return end

        if Keybind.Listening then
            Keybind.Set(Input.KeyCode ~= Enum.KeyCode.Escape and Input.KeyCode or nil)

            return
        end

        if Processed then return end
        if Input.KeyCode ~= Keybind.Value then return end
        if not Config.Callback then return end

        task.spawn(Config.Callback)
    end

    Row.MouseButton1Click:Connect(function()
        Keybind.Listening = true
        Pill.Text = "..."
    end)

    table.insert(Tab.Window.Connections, UserInputService.InputBegan:Connect(Keybind.Press))

    Keybind.Set(Config.Default)
    Keybind.Row = Row
    ControlUtility.Register(Tab, Config, Keybind)

    return Keybind
end

TabUtility.CreateContainer = function(Parent: Instance, Slot: number)
    local Container = InstanceUtility.Create("ScrollingFrame", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromScale(Slot, 0),
        Size = UDim2.fromScale(1, 1),
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 0,
        ScrollBarImageTransparency = 1,
    }, Parent)

    InstanceUtility.Create("UIListLayout", { Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder }, Container)
    InstanceUtility.Create("UIPadding", { PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 2), PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 12) }, Container)

    return Container
end

TabUtility.Select = function(Tab: { [string]: any }, SubTab: { [string]: any })
    InstanceUtility.Slide(Tab.Slides, { Position = UDim2.fromScale(-SubTab.Slot, 0) })

    for _, Other in ipairs(Tab.SubTabs) do
        InstanceUtility.Slide(Other.Container, { Position = UDim2.new(Other.Slot, 0, 0, Other == SubTab and 0 or NightZSettings.SlideDrop) })
    end

    for _, Other in ipairs(Tab.SubTabs) do
        InstanceUtility.Tween(Other.Pill, 0.25, { BackgroundTransparency = Other == SubTab and 0 or 0.9, BackgroundColor3 = Other == SubTab and NightZSettings.Accent or Color3.new(1, 1, 1) })
    end
end

TabUtility.AddSubTab = function(Tab: { [string]: any }, Name: string)
    local Pill = InstanceUtility.Create("TextButton", {
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 40),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 0.9,
        AutoButtonColor = false,
        FontFace = NightZSettings.Fonts.Bold,
        Text = Name,
        TextSize = 15,
        TextColor3 = Color3.new(1, 1, 1),
    }, Tab.Pills)

    InstanceUtility.Create("UICorner", { CornerRadius = UDim.new(1, 0) }, Pill)
    InstanceUtility.Create("UIPadding", { PaddingLeft = UDim.new(0, 22), PaddingRight = UDim.new(0, 22) }, Pill)

    local SubTab = {
        Window = Tab.Window,
        Parent = Tab,
        Pill = Pill,
        Slot = #Tab.SubTabs,
        Container = TabUtility.CreateContainer(Tab.Slides, #Tab.SubTabs),
        AddSection = SectionUtility.AddSection,
        AddToggle = ControlUtility.AddToggle,
        AddButton = ControlUtility.AddButton,
        AddSlider = ControlUtility.AddSlider,
        AddDropdown = ControlUtility.AddDropdown,
        AddInput = ControlUtility.AddInput,
        AddColor = ControlUtility.AddColor,
        AddKeybind = ControlUtility.AddKeybind,
        AddLabel = ControlUtility.AddLabel,
    }

    table.insert(Tab.SubTabs, SubTab)
    Tab.HasSubTabs = true
    Tab.Container.Visible = false
    Tab.Clip.Visible = true

    Pill.MouseButton1Click:Connect(function()
        TabUtility.Select(Tab, SubTab)
    end)

    if #Tab.SubTabs == 1 then
        TabUtility.Select(Tab, SubTab)
    end

    return SubTab
end

TabUtility.AddCard = function(Window: { [string]: any }, Tab: { [string]: any }, Parent: Instance, Wide: boolean)
    local Card = CardUtility.Create(Parent, Wide and UDim2.fromOffset(284, 102) or UDim2.fromOffset(211, 96), UDim2.new())
    local Fonts = NightZSettings.Fonts

    Card.LayoutOrder = Tab.Index

    if Wide then
        CardUtility.Tile(Card, Tab.Icon, UDim2.fromOffset(18, 26))
        InstanceUtility.Text(Card, Tab.Name, 19, Fonts.Bold, NightZSettings.White, UDim2.fromOffset(84, 27))
        InstanceUtility.Text(Card, Tab.Desc, 13, Fonts.Medium, Color3.fromRGB(160, 160, 168), UDim2.fromOffset(84, 56))
        InstanceUtility.Text(Card, string.format("%02d", Tab.Index), 10, Fonts.Bold, Color3.fromRGB(120, 120, 128), UDim2.new(1, -36, 0, 14))
    else
        InstanceUtility.Text(Card, Tab.Name, 23, Fonts.Heavy, NightZSettings.White, UDim2.fromOffset(20, 15))

        local Desc = InstanceUtility.Text(Card, Tab.Desc, 13, Fonts.Medium, Color3.fromRGB(175, 165, 168), UDim2.fromOffset(21, 46))
        Desc.AutomaticSize = Enum.AutomaticSize.None
        Desc.Size = UDim2.fromOffset(112, 40)
        Desc.TextWrapped = true
        Desc.TextYAlignment = Enum.TextYAlignment.Top

        InstanceUtility.Icon(Card, Tab.Icon, 36, UDim2.new(1, -56, 0.5, -18), NightZSettings.Accent)
    end

    Card.MouseButton1Click:Connect(function()
        PageUtility.Show(Window, Tab.PageName)
    end)

    Card.MouseEnter:Connect(function()
        if not Wide then return end
        if Window.Current ~= "Page" then return end

        Window.Hover = Tab.Index
        CameraUtility.Go(Window, { PageUtility.GetPose(Window, "Page") })
    end)

    return Card
end

WindowUtility.AddTab = function(Window: { [string]: any }, Config: { [string]: any })
    local Fonts = NightZSettings.Fonts
    local Index = #Window.Tabs + 1
    local PageName = "Tab" .. Index
    local Page = PageUtility.Create(Window, PageName)

    local Tab = {
        Window = Window,
        Name = string.upper(Config.Name),
        Desc = Config.Desc or "",
        Icon = Config.Icon or "settings",
        Index = Index,
        PageName = PageName,
        Page = Page,
        SubTabs = {},
        HasSubTabs = false,
        AddSubTab = TabUtility.AddSubTab,
        AddSection = SectionUtility.AddSection,
        AddToggle = ControlUtility.AddToggle,
        AddButton = ControlUtility.AddButton,
        AddSlider = ControlUtility.AddSlider,
        AddDropdown = ControlUtility.AddDropdown,
        AddInput = ControlUtility.AddInput,
        AddColor = ControlUtility.AddColor,
        AddKeybind = ControlUtility.AddKeybind,
        AddLabel = ControlUtility.AddLabel,
    }

    local Back = InstanceUtility.Create("TextButton", {
        Size = UDim2.fromOffset(44, 44),
        Position = UDim2.fromOffset(42, 132),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 0.9,
        AutoButtonColor = false,
        Text = "",
    }, Page)

    InstanceUtility.Create("UICorner", { CornerRadius = UDim.new(1, 0) }, Back)
    InstanceUtility.Icon(Back, "arrow-left", 22, UDim2.fromOffset(11, 11), NightZSettings.White)
    InstanceUtility.Text(Page, "P A G E   /   " .. Tab.Name, 11, Fonts.Bold, NightZSettings.Accent, UDim2.fromOffset(102, 132))
    InstanceUtility.Text(Page, Tab.Name, 32, Fonts.Heavy, NightZSettings.White, UDim2.fromOffset(100, 146))

    Tab.Pills = InstanceUtility.Create("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(42, 204),
        Size = UDim2.fromOffset(880, 40),
    }, Page)

    InstanceUtility.Create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }, Tab.Pills)

    Tab.Container = TabUtility.CreateContainer(Page, 0)
    Tab.Container.Position = UDim2.fromOffset(40, 204)
    Tab.Container.Size = UDim2.fromOffset(880, 430)

    Tab.Clip = InstanceUtility.Create("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(40, 262),
        Size = UDim2.fromOffset(880, 372),
        ClipsDescendants = true,
        Visible = false,
    }, Page)

    Tab.Slides = InstanceUtility.Create("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, Tab.Clip)
    Page.Visible = false

    Back.MouseButton1Click:Connect(function()
        PageUtility.Show(Window, "Page")
    end)

    table.insert(Window.Tabs, Tab)
    Window.TabByPage[PageName] = Tab

    TabUtility.AddCard(Window, Tab, Window.Quick, false)
    TabUtility.AddCard(Window, Tab, Window.Grid, true)

    return Tab
end

WindowUtility.Dialog = function(Window: { [string]: any }, Config: { [string]: any })
    local Fonts = NightZSettings.Fonts
    local Dialog = {}

    local Shade = InstanceUtility.Create("TextButton", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 1,
        AutoButtonColor = false,
        Text = "",
        ZIndex = 40,
    }, Window.Main)

    InstanceUtility.Create("UICorner", { CornerRadius = UDim.new(0, 56) }, Shade)

    local Card = InstanceUtility.Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 1.5),
        Size = UDim2.fromOffset(460, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = NightZSettings.Surface,
    }, Shade)

    InstanceUtility.Create("UICorner", { CornerRadius = UDim.new(0, 26) }, Card)
    InstanceUtility.Create("UIListLayout", { Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder }, Card)
    InstanceUtility.Create("UIPadding", { PaddingLeft = UDim.new(0, 28), PaddingRight = UDim.new(0, 28), PaddingTop = UDim.new(0, 26), PaddingBottom = UDim.new(0, 24) }, Card)

    local Stroke = InstanceUtility.Create("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 1.5 }, Card)

    InstanceUtility.Create("UIGradient", {
        Color = ColorSequence.new(Color3.fromRGB(255, 210, 0)),
        Rotation = 35,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.15),
            NumberSequenceKeypoint.new(0.8, 1),
            NumberSequenceKeypoint.new(1, 1),
        }),
    }, Stroke)

    local title = Config.Title or "TUYENMOD"
    InstanceUtility.Text(Card, if string.find(title, "[\128-\255]") then title else string.upper(title), 22, Fonts.Heavy, NightZSettings.White, UDim2.new())

    local Content = InstanceUtility.Text(Card, Config.Content or "", 15, Fonts.Medium, NightZSettings.Muted, UDim2.new())
    Content.AutomaticSize = Enum.AutomaticSize.Y
    Content.Size = UDim2.new(1, 0, 0, 0)
    Content.TextWrapped = true
    Content.LayoutOrder = 1

    local Buttons = InstanceUtility.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 54),
        BackgroundTransparency = 1,
        LayoutOrder = 2,
    }, Card)

    InstanceUtility.Create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        VerticalAlignment = Enum.VerticalAlignment.Bottom,
        Padding = UDim.new(0, 10),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, Buttons)

    Dialog.Close = function()
        InstanceUtility.Slide(Card, { Position = UDim2.fromScale(0.5, 1.5) })
        InstanceUtility.Tween(Shade, 0.5, { BackgroundTransparency = 1 })
        task.delay(0.6, Shade.Destroy, Shade)
    end

    for Order, Info in ipairs(Config.Buttons or { { Name = "OK", Primary = true } }) do
        local Button = InstanceUtility.Create("TextButton", {
            AutomaticSize = Enum.AutomaticSize.X,
            Size = UDim2.fromOffset(0, 42),
            BackgroundColor3 = Info.Primary and NightZSettings.Accent or Color3.new(1, 1, 1),
            BackgroundTransparency = Info.Primary and 0 or 0.9,
            AutoButtonColor = false,
            FontFace = Fonts.Bold,
            Text = Info.Name,
            TextSize = 15,
            TextColor3 = NightZSettings.White,
            LayoutOrder = Order,
        }, Buttons)

        InstanceUtility.Create("UICorner", { CornerRadius = UDim.new(1, 0) }, Button)
        InstanceUtility.Create("UIPadding", { PaddingLeft = UDim.new(0, 24), PaddingRight = UDim.new(0, 24) }, Button)

        Button.MouseButton1Click:Connect(function()
            Dialog.Close()

            if Info.Callback then
                task.spawn(Info.Callback)
            end
        end)
    end

    InstanceUtility.Tween(Shade, 0.5, { BackgroundTransparency = 0.3 })
    InstanceUtility.Slide(Card, { Position = UDim2.fromScale(0.5, 0.5) })

    return Dialog
end

WindowUtility.Notify = function(Window: { [string]: any }, Config: { [string]: any })
    local Slot = InstanceUtility.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 82),
        BackgroundTransparency = 1,
    }, Window.Toasts)

    local Card = InstanceUtility.Create("Frame", {
        Size = UDim2.fromScale(1, 1),
        Position = UDim2.fromScale(1.3, 0),
        BackgroundColor3 = NightZSettings.Surface,
    }, Slot)

    InstanceUtility.Create("UICorner", { CornerRadius = UDim.new(0, 20) }, Card)

    local Stroke = InstanceUtility.Create("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 1.5 }, Card)

    InstanceUtility.Create("UIGradient", {
        Color = ColorSequence.new(Color3.fromRGB(255, 210, 0)),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.15),
            NumberSequenceKeypoint.new(0.8, 1),
            NumberSequenceKeypoint.new(1, 1),
        }),
    }, Stroke)

    InstanceUtility.Text(Card, string.upper(Config.Title or "TUYENMOD"), 16, NightZSettings.Fonts.Heavy, NightZSettings.White, UDim2.fromOffset(20, 16))

    local Content = InstanceUtility.Text(Card, Config.Content or "", 13, NightZSettings.Fonts.Medium, NightZSettings.Muted, UDim2.fromOffset(20, 40))
    Content.AutomaticSize = Enum.AutomaticSize.None
    Content.Size = UDim2.new(1, -40, 0, 32)
    Content.TextWrapped = true
    Content.TextYAlignment = Enum.TextYAlignment.Top
    Content.TextTruncate = Enum.TextTruncate.AtEnd

    InstanceUtility.Slide(Card, { Position = UDim2.new() })

    task.delay(Config.Time or 4, function()
        InstanceUtility.Slide(Card, { Position = UDim2.fromScale(1.3, 0) })
        task.delay(0.8, Slot.Destroy, Slot)
    end)
end

ConfigUtility.Pack = function(Control: { [string]: any })
    local Value = Control.Value

    if typeof(Value) == "Color3" then return { Color = Value:ToHex() } end
    if typeof(Value) == "EnumItem" then return { Key = Value.Name } end

    return Value
end

ConfigUtility.Unpack = function(Value: any)
    if type(Value) ~= "table" then return Value end
    if Value.Color then return Color3.fromHex(Value.Color) end
    if Value.Key then return Enum.KeyCode[Value.Key] end

    return Value
end

ConfigUtility.Save = function(Window: { [string]: any }, Name: string)
    if not writefile then return end

    local out = {}

    for Flag, Control in pairs(Window.Flags) do
        if not Control.NoSave then
            out[Flag] = ConfigUtility.Pack(Control)
        end
    end

    if not isfolder(NightZSettings.Folder) then
        makefolder(NightZSettings.Folder)
    end

    writefile(NightZSettings.Folder .. "/" .. Name .. ".json", HttpService:JSONEncode(out))

    return true
end

ConfigUtility.Load = function(Window: { [string]: any }, Name: string)
    if not readfile then return end
    if not isfile(NightZSettings.Folder .. "/" .. Name .. ".json") then return end

    local ok, data = pcall(HttpService.JSONDecode, HttpService, readfile(NightZSettings.Folder .. "/" .. Name .. ".json"))
    if not ok then return end

    for Flag, Value in pairs(data) do
        if Window.Flags[Flag] and not Window.Flags[Flag].NoSave then
            Window.Flags[Flag].Set(ConfigUtility.Unpack(Value))
        end
    end

    return true
end

WindowUtility.SetOpen = function(Window: { [string]: any }, Open: boolean)
    -- Do not allow the menu to open until the key gate has been passed.
    if Window.Locked and Open then
        Window.Open = false
        Window.Main.Visible = false
        return
    end
    Window.Open = Open
    Window.Home = if Open then Window.Home or Window.Main.Position else Window.Main.Position
    Window.Main.Visible = true

    local Tween = TweenService:Create(Window.Main, TweenInfo.new(0.45, Enum.EasingStyle.Back, Open and Enum.EasingDirection.Out or Enum.EasingDirection.In), {
        Position = Open and Window.Home or Window.Home + UDim2.fromScale(0, 1.2),
    })

    Window.Sliding = true

    Tween.Completed:Connect(function()
        Window.Sliding = false
        if Window.Open then return end

        Window.Main.Visible = false
    end)

    Tween:Play()
    InstanceUtility.Tween(Window.ToggleStroke, 0.3, { Transparency = Open and 0.2 or 0.6 })
end

WindowUtility.BuildToggle = function(Window: { [string]: any })
    local Button = InstanceUtility.Create("ImageButton", {
        Name = "Toggle",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0, 70, 0, 110),
        Size = UDim2.fromOffset(58, 58),
        BackgroundColor3 = NightZSettings.Black,
        AutoButtonColor = false,
        Image = "",
        ZIndex = 10,
    }, Window.Gui)

    InstanceUtility.Create("UICorner", { CornerRadius = UDim.new(1, 0) }, Button)

    Window.ToggleStroke = InstanceUtility.Create("UIStroke", {
        Color = NightZSettings.Accent,
        Thickness = 2,
        Transparency = 0.2,
    }, Button)

    InstanceUtility.Create("ImageLabel", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(0.72, 0.72),
        BackgroundTransparency = 1,
        Image = NightZSettings.Logo,
        ZIndex = 11,
    }, Button)

    local Scale = InstanceUtility.Create("UIScale", { Scale = 1 }, Button)
    local origin
    local start
    local moved = false

    Button.InputBegan:Connect(function(Input: InputObject)
        if Input.UserInputType ~= Enum.UserInputType.MouseButton1 and Input.UserInputType ~= Enum.UserInputType.Touch then return end

        origin = Input.Position
        start = Button.Position
        moved = false
        InstanceUtility.Tween(Scale, 0.15, { Scale = 0.9 })
    end)

    table.insert(Window.Connections, UserInputService.InputChanged:Connect(function(Input: InputObject)
        if not origin then return end
        if Input.UserInputType ~= Enum.UserInputType.MouseMovement and Input.UserInputType ~= Enum.UserInputType.Touch then return end

        local d = Input.Position - origin

        if d.Magnitude > 6 then
            moved = true
        end

        if not moved then return end

        Button.Position = UDim2.new(start.X.Scale, start.X.Offset + d.X, start.Y.Scale, start.Y.Offset + d.Y)
    end))

    table.insert(Window.Connections, UserInputService.InputEnded:Connect(function(Input: InputObject)
        if not origin then return end
        if Input.UserInputType ~= Enum.UserInputType.MouseButton1 and Input.UserInputType ~= Enum.UserInputType.Touch then return end

        origin = nil
        InstanceUtility.Tween(Scale, 0.2, { Scale = 1 })

        if moved then return end

        WindowUtility.SetOpen(Window, not Window.Open)
    end))

    Window.ToggleButton = Button
end

WindowUtility.Fit = function(Window: { [string]: any })
    local Viewport = workspace.CurrentCamera.ViewportSize
    local Size = NightZSettings.Size

    Window.Scale.Scale = math.min(NightZSettings.Scale, (Viewport.X - 24) / Size.X, (Viewport.Y - 24) / Size.Y)
end

WindowUtility.MovePill = function(Window: { [string]: any }, Name: string)
    local Button = Window.NavButtons[Name]
    local s = Window.Scale.Scale

    InstanceUtility.Tween(Window.NavPill, 0.55, {
        Position = UDim2.fromOffset((Button.AbsolutePosition.X - Window.NavList.AbsolutePosition.X) / s, 0),
        Size = UDim2.fromOffset(Button.AbsoluteSize.X / s, 40),
    })
end

WindowUtility.BuildTop = function(Window: { [string]: any }, Config: { [string]: any })
    local Fonts = NightZSettings.Fonts

    local Top = InstanceUtility.Create("Frame", {
        Name = "Top",
        Size = UDim2.new(1, 0, 0, 104),
        BackgroundTransparency = 1,
        ZIndex = 6,
    }, Window.Main)

    InstanceUtility.Create("ImageLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(64, 64),
        Position = UDim2.fromOffset(30, 26),
        Image = NightZSettings.Logo,
    }, Top)

    InstanceUtility.Text(Top, Config.Title or "TUYENMOD HUB", 25, Fonts.Heavy, NightZSettings.White, UDim2.fromOffset(104, 32))
    InstanceUtility.Text(Top, Config.SubTitle or "Z  S E R I E S", 12, Fonts.Bold, NightZSettings.Accent, UDim2.fromOffset(106, 64))

    local Nav = InstanceUtility.Create("Frame", {
        BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 0.93,
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -40, 0, 30),
        Size = UDim2.fromOffset(0, 52),
        AutomaticSize = Enum.AutomaticSize.X,
    }, Top)

    InstanceUtility.Create("UICorner", { CornerRadius = UDim.new(1, 0) }, Nav)
    InstanceUtility.Create("UIStroke", { Color = Color3.new(1, 1, 1), Transparency = 0.88 }, Nav)
    InstanceUtility.Create("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6), PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6) }, Nav)

    Window.NavPill = InstanceUtility.Create("Frame", {
        Size = UDim2.fromOffset(0, 40),
        BackgroundColor3 = NightZSettings.Accent,
    }, Nav)

    InstanceUtility.Create("UICorner", { CornerRadius = UDim.new(1, 0) }, Window.NavPill)

    Window.NavList = InstanceUtility.Create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(0, 40),
        AutomaticSize = Enum.AutomaticSize.X,
        ZIndex = 2,
    }, Nav)

    InstanceUtility.Create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder }, Window.NavList)

    for Order, Name in ipairs({ "Home", "Page", "About" }) do
        local Button = InstanceUtility.Create("TextButton", {
            AutomaticSize = Enum.AutomaticSize.X,
            Size = UDim2.fromOffset(0, 40),
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            FontFace = Fonts.Bold,
            Text = Name,
            TextSize = 18,
            TextColor3 = Name == "Home" and Color3.new(1, 1, 1) or NightZSettings.Muted,
            LayoutOrder = Order,
        }, Window.NavList)

        InstanceUtility.Create("UIPadding", { PaddingLeft = UDim.new(0, 22), PaddingRight = UDim.new(0, 22) }, Button)

        Button.MouseButton1Click:Connect(function()
            PageUtility.Show(Window, Name)
        end)

        Window.NavButtons[Name] = Button
    end

    task.delay(0.2, WindowUtility.MovePill, Window, "Home")

    local origin
    local start

    Top.InputBegan:Connect(function(Input: InputObject)
        if Input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end

        origin = Input.Position
        start = Window.Main.Position
    end)

    Window.DragEnd = UserInputService.InputEnded:Connect(function(Input: InputObject)
        if Input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end

        origin = nil
    end)

    Window.DragMove = UserInputService.InputChanged:Connect(function(Input: InputObject)
        if not origin then return end
        if Input.UserInputType ~= Enum.UserInputType.MouseMovement then return end

        local d = Input.Position - origin
        Window.Main.Position = UDim2.new(start.X.Scale, start.X.Offset + d.X, start.Y.Scale, start.Y.Offset + d.Y)
    end)
end

WindowUtility.BuildStage = function(Window: { [string]: any })
    local Main = Window.Main

    Window.GlowImage = InstanceUtility.Create("ImageLabel", {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromOffset(480, 380),
        Size = UDim2.fromOffset(1100, 620),
        Image = NightZSettings.Glow,
        ImageColor3 = Color3.fromRGB(200, 16, 18),
        ImageTransparency = 0.35,
        ZIndex = 1,
    }, Main)

    Window.Ghost = InstanceUtility.Create("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(300, 96),
        Position = UDim2.fromOffset(0, NightZSettings.GhostY),
        FontFace = NightZSettings.Fonts.Heavy,
        Text = "TUYENMOD",
        TextSize = 96,
        TextColor3 = Color3.fromRGB(255, 210, 0),
        TextTransparency = 0.74,
        ZIndex = 2,
    }, Main)

    InstanceUtility.Create("UIScale", { Scale = 3.2 }, Window.Ghost)

    Window.Viewport = InstanceUtility.Create("ViewportFrame", {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Ambient = Color3.new(1, 1, 1),
        LightColor = Color3.new(0, 0, 0),
        LightDirection = Vector3.new(0, -1, 0),
        ZIndex = 3,
    }, Main)

    InstanceUtility.Create("UICorner", { CornerRadius = UDim.new(0, 56) }, Window.Viewport)

    Window.Camera = InstanceUtility.Create("Camera", { FieldOfView = 17 }, Window.Viewport)
    Window.Viewport.CurrentCamera = Window.Camera

    Window.Dim = InstanceUtility.Create("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.fromRGB(4, 4, 5),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 4,
    }, Main)

    InstanceUtility.Create("UICorner", { CornerRadius = UDim.new(0, 56) }, Window.Dim)
end

LanguageUtility.Translate = function(Window: { [string]: any }, Item: Instance)
    if not Item:IsA("TextLabel") and not Item:IsA("TextButton") then return end

    local english = Item:GetAttribute("En")
    if not english then
        english = Item.Text
        if not (Window.Dictionary or {})[english] then return end

        Item:SetAttribute("En", english)
    end

    local vietnamese = (Window.Dictionary or {})[english]
    Item.Text = if Window.Language == "Tiếng Việt" and vietnamese then vietnamese else english
end

LanguageUtility.Say = function(Text: string)
    local Window = LanguageUtility.Window
    if not Window or Window.Language ~= "Tiếng Việt" then return Text end

    local parts = {}

    for part in string.gmatch(Text, "[^,]+") do
        part = string.gsub(part, "^%s+", "")
        table.insert(parts, (Window.Dictionary or {})[part] or part)
    end

    return table.concat(parts, ", ")
end

LanguageUtility.Apply = function(Window: { [string]: any })
    for _, Item in Window.Gui:GetDescendants() do
        LanguageUtility.Translate(Window, Item)
    end

    for Dropdown in LanguageUtility.Dropdowns do
        pcall(Dropdown.Refresh)
    end
end

DeviceUtility.Read = function()
    local ok, kind = pcall(function()
        return HttpService:JSONDecode(readfile(NightZSettings.DevicePath)).Device
    end)

    return if ok and (kind == "Strong" or kind == "Weak") then kind else nil
end

DeviceUtility.Apply = function(Window: { [string]: any }, Kind: string)
    pcall(function()
        if not isfolder("NightZ") then
            makefolder("NightZ")
        end

        writefile(NightZSettings.DevicePath, HttpService:JSONEncode({ Device = Kind }))
    end)

    DeviceUtility.Blur(Window, false)
    Window.Lite = Kind == "Weak"
    Window.Banner.Visible = Window.Lite
    Window.Settled = nil
    Window.Queue = {}

    IntroUtility.Prepare(Window)
    task.spawn(IntroUtility.Play, Window)
end

DeviceUtility.Blur = function(Window: { [string]: any }, On: boolean)
    if On and not Window.SetupBlur then
        Window.SetupBlur = Instance.new("BlurEffect")
        Window.SetupBlur.Size = 0
        Window.SetupBlur.Parent = game:GetService("Lighting")
        TweenService:Create(Window.SetupBlur, TweenInfo.new(0.5), { Size = 14 }):Play()
    elseif not On and Window.SetupBlur then
        local Blur = Window.SetupBlur
        Window.SetupBlur = nil
        TweenService:Create(Blur, TweenInfo.new(0.6), { Size = 0 }):Play()
        task.delay(0.7, Blur.Destroy, Blur)
    end
end

DeviceUtility.Ask = function(Window: { [string]: any }, Config: { [string]: any }, Device: string?)
    if (not Config.Language and Config.OnLanguage) or not Device then
        DeviceUtility.Blur(Window, true)
    end

    if not Config.Language and Config.OnLanguage then
        WindowUtility.Dialog(Window, {
            Title = "LANGUAGE / NGÔN NGỮ",
            Content = "Pick the hub language.\nChọn ngôn ngữ cho hub.",
            Buttons = {
                { Name = "English", Callback = function()
                    Config.Language = "English"
                    pcall(Config.OnLanguage, "English")
                    DeviceUtility.Ask(Window, Config, Device)
                end },
                { Name = "Tiếng Việt", Primary = true, Callback = function()
                    Config.Language = "Tiếng Việt"
                    pcall(Config.OnLanguage, "Tiếng Việt")
                    DeviceUtility.Ask(Window, Config, Device)
                end },
            },
        })

        return
    end

    if Device then
        DeviceUtility.Blur(Window, false)
        task.spawn(IntroUtility.Play, Window)

        return
    end

    local isVietnamese = Config.Language == "Tiếng Việt"

    WindowUtility.Dialog(Window, {
        Title = if isVietnamese then "THIẾT BỊ CỦA BẠN" else "YOUR DEVICE",
        Content = if isVietnamese
            then "Máy mạnh: có siêu xe 3D làm nền giao diện, rất đẹp nhưng nặng.\nMáy yếu / điện thoại: bỏ xe, thay bằng banner nhẹ.\nĐổi lại được trong Settings."
            else "Strong PC: a 3D supercar sits behind the interface, looks great but heavy.\nWeak PC / phone: no car, a light banner instead.\nYou can change this later in Settings.",
        Buttons = {
            { Name = if isVietnamese then "Máy Yếu" else "Weak", Callback = function()
                DeviceUtility.Apply(Window, "Weak")
            end },
            { Name = if isVietnamese then "Máy Mạnh" else "Strong", Primary = true, Callback = function()
                DeviceUtility.Apply(Window, "Strong")
            end },
        },
    })
end

IntroUtility.Prepare = function(Window: { [string]: any })
    Window.Pose = CameraUtility.Copy(NightZSettings.Poses.Intro)
    Window.Goal = NightZSettings.Poses.Intro
    Window.Viewport.Ambient = Color3.new(0, 0, 0)
    Window.Viewport.ImageTransparency = 1
    Window.Main.BackgroundColor3 = Color3.new(0, 0, 0)
    Window.Layout.Position = UDim2.fromScale(0, 1)
    Window.Main.Top.Position = UDim2.fromOffset(0, -120)
    Window.Ghost.TextTransparency = 1
    Window.GlowImage.ImageTransparency = 1
    Window.Topo.ImageTransparency = 1
end

IntroUtility.AddCover = function(Window: { [string]: any }, Sign: number)
    local side = if Sign > 0 then 1 else 0

    local Cover = InstanceUtility.Create("Frame", {
        AnchorPoint = Vector2.new(side, 0),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BorderSizePixel = 0,
        Position = UDim2.fromScale(side, 0),
        Size = UDim2.fromScale(0.5, 1),
        ZIndex = 4,
    }, Window.Main)

    InstanceUtility.Create("UICorner", { CornerRadius = UDim.new(0, 56) }, Cover)

    TweenService:Create(Cover, TweenInfo.new(NightZSettings.IntroWipe, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
        Size = UDim2.fromScale(0.17, 1),
    }):Play()

    task.delay(NightZSettings.IntroWipe, function()
        TweenService:Create(Cover, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            Size = UDim2.fromScale(0, 1),
        }):Play()
    end)

    return Cover
end

IntroUtility.Finish = function(Window: { [string]: any })
    InstanceUtility.Slide(Window.Layout, { Position = UDim2.fromScale(-PageUtility.GetSlot(Window.Current), 0) })
    InstanceUtility.Slide(Window.Main.Top, { Position = UDim2.new() })
    InstanceUtility.Tween(Window.Main, 1.2, { BackgroundColor3 = NightZSettings.Black })
    InstanceUtility.Tween(Window.Ghost, 1.2, { TextTransparency = 0.74 })
    InstanceUtility.Tween(Window.GlowImage, 1.2, { ImageTransparency = 0.35 })
    InstanceUtility.Tween(Window.Topo, 1.2, { ImageTransparency = 0.8 })
end

IntroUtility.Play = function(Window: { [string]: any })
    if not Window.Lite and not Window.Car then
        CarUtility.Load(Window)
    end

    if not Window.Car or Window.Lite then
        IntroUtility.Finish(Window)

        return
    end

    local Covers = { IntroUtility.AddCover(Window, 1), IntroUtility.AddCover(Window, -1) }

    Window.Viewport.ImageTransparency = 0
    task.wait(NightZSettings.IntroWipe + NightZSettings.IntroHold)

    for _, Cover in ipairs(Covers) do
        Cover:Destroy()
    end

    CameraUtility.Go(Window, { NightZSettings.Poses.IntroNear })
    InstanceUtility.Tween(Window.Viewport, NightZSettings.IntroReveal, { Ambient = Color3.new(1, 1, 1) })
    task.wait(NightZSettings.IntroReveal * 0.7)

    CameraUtility.Go(Window, { NightZSettings.Poses.Home })
    task.wait(0.55)

    IntroUtility.Finish(Window)
end

NightZ.CreateWindow = function(Config: { [string]: any })
    local Window = {
        Pages = {},
        Tabs = {},
        TabByPage = {},
        NavButtons = {},
        Flags = {},
        Index = {},
        Connections = {},
        Current = "Home",
        Open = true,
        Hover = 1,
        Queue = {},
        Speed = 1.5,
        Pose = CameraUtility.Copy(NightZSettings.Poses.Home),
        Goal = NightZSettings.Poses.Home,
        AddTab = WindowUtility.AddTab,
    }

    LanguageUtility.Window = Window

    Window.Gui = InstanceUtility.Create("ScreenGui", {
        Name = game:GetService("HttpService"):GenerateGUID(false):gsub("-", ""):sub(1, 12),
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 9999,
    }, InstanceUtility.GetHost(Config.NoGethui))

    Window.Toasts = InstanceUtility.Create("Frame", {
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -24, 1, -24),
        Size = UDim2.fromOffset(340, 600),
        BackgroundTransparency = 1,
        ZIndex = 5,
    }, Window.Gui)

    InstanceUtility.Create("UIListLayout", { Padding = UDim.new(0, 10), VerticalAlignment = Enum.VerticalAlignment.Bottom, SortOrder = Enum.SortOrder.LayoutOrder }, Window.Toasts)

    Window.Main = InstanceUtility.Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(NightZSettings.Size.X, NightZSettings.Size.Y),
        BackgroundColor3 = NightZSettings.Black,
        ClipsDescendants = true,
    }, Window.Gui)

    InstanceUtility.Create("UICorner", { CornerRadius = UDim.new(0, 56) }, Window.Main)
    InstanceUtility.Create("UIStroke", { Color = Color3.fromRGB(255, 210, 0), Transparency = 0.72, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, Window.Main)

    Window.Scale = InstanceUtility.Create("UIScale", { Scale = NightZSettings.Scale }, Window.Main)
    WindowUtility.Fit(Window)
    table.insert(Window.Connections, workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
        WindowUtility.Fit(Window)
    end))

    Window.Topo = InstanceUtility.Create("ImageLabel", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Image = NightZSettings.Topo,
        ImageColor3 = Color3.fromRGB(255, 220, 70),
        ImageTransparency = 1,
        ScaleType = Enum.ScaleType.Crop,
    }, Window.Main)

    WindowUtility.BuildStage(Window)
    Window.Layout = InstanceUtility.Create("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 5 }, Window.Main)

    PageUtility.BuildHome(Window)
    PageUtility.BuildPage(Window)
    PageUtility.BuildAbout(Window, Config)
    WindowUtility.BuildTop(Window, Config)

    local device = DeviceUtility.Read()
    Window.Lite = device == "Weak"
    Window.Banner.Visible = Window.Lite

    IntroUtility.Prepare(Window)

    task.defer(DeviceUtility.Ask, Window, Config, device)

    Window.Step = RunService.Heartbeat:Connect(function(dt: number)
        CameraUtility.Step(Window, dt)
    end)

    Window.SetDevice = function(Kind: string)
        DeviceUtility.Apply(Window, Kind)
    end

    Window.Restart = function()
        Config.Language = nil
        pcall(delfile, NightZSettings.DevicePath)
        IntroUtility.Prepare(Window)
        DeviceUtility.Ask(Window, Config, nil)
    end

    Window.SetLanguage = function(Language: string)
        Window.Language = Language
        LanguageUtility.Apply(Window)
    end

    Window.LanguageHook = Window.Gui.DescendantAdded:Connect(function(Item: Instance)
        if Window.Language ~= "Tiếng Việt" then return end

        task.defer(LanguageUtility.Translate, Window, Item)
    end)

    Window.Key = UserInputService.InputBegan:Connect(function(Input: InputObject, Processed: boolean)
        if Processed then return end
        if Input.KeyCode ~= NightZSettings.ToggleKey then return end

        WindowUtility.SetOpen(Window, not Window.Open)
    end)

    WindowUtility.BuildToggle(Window)

    Window.SetOpen = function(Open: boolean)
        WindowUtility.SetOpen(Window, Open)
    end

    Window.Show = function(Name: string)
        PageUtility.Show(Window, Name)
    end

    Window.Notify = function(Info: { [string]: any })
        WindowUtility.Notify(Window, Info)
    end

    Window.Save = function(Name: string)
        return ConfigUtility.Save(Window, Name)
    end

    Window.Load = function(Name: string)
        return ConfigUtility.Load(Window, Name)
    end

    Window.Dialog = function(Info: { [string]: any })
        return WindowUtility.Dialog(Window, Info)
    end

    Window.Destroy = function()
        if Window.SetupBlur then
            Window.SetupBlur:Destroy()
        end

        Window.LanguageHook:Disconnect()
        Window.Step:Disconnect()
        Window.Key:Disconnect()
        Window.DragEnd:Disconnect()
        Window.DragMove:Disconnect()

        for _, Connection in ipairs(Window.Connections) do
            Connection:Disconnect()
        end

        Window.Gui:Destroy()
    end

    return Window
end

return NightZ

end)()

local Window = NightZ.CreateWindow({
    Title = "TUYENMOD2194",
    SubTitle = "RAID AUTOMATION  •  MOVEMENT  •  RAID",
    Owner = "Tuyenmod2194",
    Version = "V3",
    About = "Raid automation, raid support and movement controls.",
    NoGethui = false,
})
_G.BFRM_GUI = Window.Gui
Window.Locked = ACCESS_KEY ~= ""
if Window.Locked then
    Window.Open = false
    Window.Main.Visible = false
    Window.ToggleButton.Visible = false
end
local previousCleanup = _G.BFRM_Cleanup
_G.BFRM_Cleanup = function()
    pcall(function() Window.Destroy() end)
    if previousCleanup then pcall(previousCleanup) end
end

local RaidTab = Window.AddTab(Window, {
    Name = "Auto Raid",
    Desc = "Raid automation and combat",
    Icon = "swords",
})
local RaidMain = RaidTab.AddSection(RaidTab, {
    Name = "Raid Automation",
    Desc = "Main raid controls",
    Icon = "swords",
})
RaidMain.AddToggle(RaidMain, {
    Name = "Tự động chạy Raid",
    Default = Config.AutoRaid,
    Callback = function(value)
        Config.AutoRaid = value
        if not value then stopMove() end
    end,
})
RaidMain.AddDropdown(RaidMain, {
    Name = "Chọn Raid Chip",
    Desc = "Chọn trực tiếp loại chip muốn sử dụng",
    Values = Chips,
    Default = Config.Chip,
    Callback = function(value)
        Config.Chip = value
        notify("Đã chọn Raid Chip: " .. tostring(value))
    end,
})
RaidMain.AddToggle(RaidMain, {
    Name = "Kill Aura đảo 4–5",
    Default = Config.RaidKillAura,
    Callback = function(value)
        Config.RaidKillAura = value
    end,
})

local SettingsTab = Window.AddTab(Window, {
    Name = "Settings",
    Desc = "Movement, Haki and race automation",
    Icon = "settings",
})
local RaceSection = SettingsTab.AddSection(SettingsTab, {
    Name = "Auto Haki / Race",
    Desc = "Tất cả tính năng Haki và Race nằm trong Settings",
    Icon = "crown",
})
RaceSection.AddToggle(RaceSection, {
    Name = "Auto Haki tay",
    Default = Config.AutoBuso,
    Callback = function(value)
        Config.AutoBuso = value
    end,
})
RaceSection.AddToggle(RaceSection, {
    Name = "Auto kích hoạt Race V3",
    Default = Config.AutoRaceV3,
    Callback = function(value)
        Config.AutoRaceV3 = value
    end,
})
RaceSection.AddToggle(RaceSection, {
    Name = "Auto kích hoạt Race V4",
    Default = Config.AutoRaceV4,
    Callback = function(value)
        Config.AutoRaceV4 = value
    end,
})

local MovementSection = SettingsTab.AddSection(SettingsTab, {
    Name = "Movement / Player",
    Desc = "Điều chỉnh tốc độ, nhảy và di chuyển trên biển",
    Icon = "zap",
})
MovementSection.AddToggle(MovementSection, {
    Name = "Chạy nhanh",
    Default = Config.FastRun,
    Callback = function(value)
        Config.FastRun = value
        updateSpeed()
    end,
})
MovementSection.AddSlider(MovementSection, {
    Name = "Tốc độ chạy",
    Desc = "Giới hạn 1–20",
    Min = 1,
    Max = 20,
    Step = 1,
    Default = Config.SpeedMultiplier,
    Callback = function(value)
        Config.SpeedMultiplier = value
        updateSpeed()
    end,
})
MovementSection.AddToggle(MovementSection, {
    Name = "Nhảy cao",
    Default = Config.JumpHigh,
    Callback = function(value)
        Config.JumpHigh = value
        updateJump()
    end,
})
MovementSection.AddSlider(MovementSection, {
    Name = "Jump Power",
    Desc = "Giới hạn 50–300",
    Min = 50,
    Max = 300,
    Step = 1,
    Default = Config.JumpPower,
    Callback = function(value)
        Config.JumpPower = value
        updateJump()
    end,
})
MovementSection.AddToggle(MovementSection, {
    Name = "Đứng trên mặt biển",
    Default = Config.WalkOnWater,
    Callback = function(value)
        Config.WalkOnWater = value
    end,
})
local StatusSection = SettingsTab.AddSection(SettingsTab, {
    Name = "Status",
    Desc = "Trạng thái script",
    Icon = "server",
})
local status = StatusSection.AddLabel(StatusSection, "● READY  |  Anti-idle enabled")
_G.BFRM_Status = status

-- Keep the main menu hidden until the key gate succeeds.

-- Save the valid key locally when the executor supports file APIs.
local KEY_SAVE_FILE = "Tuyenmod2194/key.dat"
local function loadSavedKey()
    if type(isfile) ~= "function" or type(readfile) ~= "function" then return "" end
    local ok, value = pcall(function()
        if isfile(KEY_SAVE_FILE) then return readfile(KEY_SAVE_FILE) end
        return ""
    end)
    return ok and type(value) == "string" and value or ""
end
local function saveKey(value)
    if type(writefile) ~= "function" then return false end
    local ok = pcall(function()
        if type(makefolder) == "function" and type(isfolder) == "function" and not isfolder("Tuyenmod2194") then
            makefolder("Tuyenmod2194")
        end
        writefile(KEY_SAVE_FILE, value)
    end)
    return ok
end
local SAVED_KEY = loadSavedKey()

-- Keep the original optional local key gate while using the new library UI.
local function showKeyGate()
    if ACCESS_KEY == "" then
        Window.Locked = false
        Window.Show("Home")
        Window.ToggleButton.Visible = true
        Window.SetOpen(true)
        return
    end

    Window.Main.Visible = false
    Window.ToggleButton.Visible = false

    local gate = Instance.new("Frame")
    gate.Name = "KeyGate"
    gate.Size = UDim2.fromScale(1, 1)
    gate.BackgroundColor3 = Color3.fromRGB(5, 5, 8)
    gate.BackgroundTransparency = 0.08
    gate.ZIndex = 100
    gate.Parent = Window.Gui

    local card = Instance.new("Frame")
    card.AnchorPoint = Vector2.new(0.5, 0.5)
    card.Position = UDim2.fromScale(0.5, 0.5)
    card.Size = UDim2.fromOffset(360, 282)
    card.BackgroundColor3 = Color3.fromRGB(17, 17, 20)
    card.ZIndex = 101
    card.Parent = gate
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 22)
    local outline = Instance.new("UIStroke", card)
    outline.Color = Color3.fromRGB(255, 210, 0)
    outline.Thickness = 2

    local title = Instance.new("TextLabel")
    title.BackgroundTransparency = 1
    title.Position = UDim2.fromOffset(20, 18)
    title.Size = UDim2.new(1, -40, 0, 32)
    title.Font = Enum.Font.GothamBlack
    title.Text = "TUYENMOD KEY"
    title.TextSize = 21
    title.TextColor3 = Color3.new(1, 1, 1)
    title.ZIndex = 102
    title.Parent = card

    local input = Instance.new("TextBox")
    input.Position = UDim2.fromOffset(20, 72)
    input.Size = UDim2.new(1, -40, 0, 42)
    input.BackgroundColor3 = Color3.fromRGB(29, 29, 34)
    input.TextColor3 = Color3.new(1, 1, 1)
    input.PlaceholderText = "Nhập key của bạn"
    input.Text = SAVED_KEY
    input.ClearTextOnFocus = false
    input.Font = Enum.Font.Gotham
    input.TextSize = 14
    input.ZIndex = 102
    input.Parent = card
    Instance.new("UICorner", input).CornerRadius = UDim.new(0, 9)

    local message = Instance.new("TextLabel")
    message.BackgroundTransparency = 1
    message.Position = UDim2.fromOffset(18, 122)
    message.Size = UDim2.new(1, -36, 0, 20)
    message.Font = Enum.Font.Gotham
    message.Text = "Nhập key để mở khóa menu"
    message.TextSize = 11
    message.TextColor3 = Color3.fromRGB(165, 165, 172)
    message.ZIndex = 102
    message.Parent = card

    local function makeGateButton(text, x, callback)
        local button = Instance.new("TextButton")
        button.Position = x
        button.Size = UDim2.fromOffset(150, 38)
        button.BackgroundColor3 = Color3.fromRGB(120, 85, 0)
        button.Text = text
        button.TextColor3 = Color3.new(1, 1, 1)
        button.Font = Enum.Font.GothamBold
        button.TextSize = 12
        button.ZIndex = 102
        button.Parent = card
        Instance.new("UICorner", button).CornerRadius = UDim.new(0, 9)
        button.MouseButton1Click:Connect(callback)
        return button
    end

    local function copyLink(url, label)
        if not url or url == "" then
            message.Text = "Chưa cấu hình " .. label .. "_URL ở đầu code"
            message.TextColor3 = Color3.fromRGB(255, 210, 0)
            return
        end
        local copied = false
        local clipboardFns = {}
        if type(setclipboard) == "function" then table.insert(clipboardFns, setclipboard) end
        if type(toclipboard) == "function" then table.insert(clipboardFns, toclipboard) end
        if type(set_clipboard) == "function" then table.insert(clipboardFns, set_clipboard) end
        for _, fn in ipairs(clipboardFns) do
            local ok = pcall(fn, url)
            if ok then copied = true; break end
        end
        if copied then
            message.Text = "Đã sao chép link " .. label
            message.TextColor3 = Color3.fromRGB(100, 230, 130)
        else
            message.Text = "Executor không hỗ trợ sao chép clipboard"
            message.TextColor3 = Color3.fromRGB(255, 100, 100)
        end
    end

    makeGateButton("GET KEY", UDim2.fromOffset(20, 166), function()
        if GET_KEY_URL ~= "" then
            copyLink(GET_KEY_URL, "GET KEY")
            pcall(function() game:GetService("GuiService"):OpenBrowserWindow(GET_KEY_URL) end)
        else
            message.Text = "Hãy điền GET_KEY_URL trong code"
        end
    end)

    makeGateButton("TIKTOK", UDim2.fromOffset(20, 220), function()
        copyLink(TIKTOK_URL, "TIKTOK")
    end)
    makeGateButton("DISCORD", UDim2.new(1, -170, 0, 220), function()
        copyLink(DISCORD_URL, "DISCORD")
    end)

    local unlocked = false
    makeGateButton("UNLOCK", UDim2.new(1, -170, 0, 166), function()
        if unlocked then return end
        if input.Text == ACCESS_KEY then
            unlocked = true
            saveKey(input.Text)
            gate:Destroy()
            Window.Locked = false

            -- Restore the Home page at the screen center before opening.
            Window.Sliding = false
            Window.Gui.Enabled = true
            Window.Main.Visible = true
            Window.Home = UDim2.fromScale(0.5, 0.5)
            Window.Main.Position = Window.Home
            Window.Layout.Position = UDim2.fromScale(0, 0)
            Window.Current = "Home"
            if Window.Pages and Window.Pages.Home then
                Window.Pages.Home.Visible = true
            end
            Window.ToggleButton.Visible = true
            Window.SetOpen(true)
            notify("Key hợp lệ · đã mở menu")
        else
            message.Text = "Key không đúng, thử lại"
            message.TextColor3 = Color3.fromRGB(255, 75, 75)
        end
    end)
end
showKeyGate()

-- GUI persistence: retain the window state when Roblox chat takes focus.
-- Do not force the panel visible while typing; restore it after focus is released.
task.spawn(function()
    local Players = game:GetService("Players")
    local player = Players.LocalPlayer
    local wasTextFocused = false
    local shouldRestore = false
    local savedHome = nil

    while _G.BFRM_Running and Window do
        task.wait(0.15)
        pcall(function()
            local gui = Window.Gui
            if not gui then return end

            if not gui.Parent then
                local host
                if typeof(gethui) == "function" then
                    local ok, result = pcall(gethui)
                    if ok then host = result end
                end
                if not host then
                    local ok = pcall(function() return CoreGui.Name end)
                    host = ok and CoreGui or player:WaitForChild("PlayerGui")
                end
                gui.Parent = host
            end
            gui.Enabled = true
            gui.DisplayOrder = 1000000

            local focused = UserInputService:GetFocusedTextBox() ~= nil
            if Window.Locked then
                shouldRestore = false
                Window.Main.Visible = false
                Window.ToggleButton.Visible = false
            else
                if focused and not wasTextFocused then
                    shouldRestore = Window.Open == true
                    savedHome = Window.Home or Window.Main.Position
                elseif not focused and wasTextFocused then
                    if shouldRestore then
                        Window.Home = savedHome or UDim2.fromScale(0.5, 0.5)
                        Window.Main.Position = Window.Home
                        Window.Layout.Position = UDim2.fromScale(0, 0)
                        Window.Sliding = false
                        Window.SetOpen(true)
                    end
                    shouldRestore = false
                    savedHome = nil
                end
                Window.ToggleButton.Visible = true
                if not focused and not Window.Sliding then
                    Window.Main.Visible = Window.Open
                end
            end
            wasTextFocused = focused
        end)
    end
end)

local camera = workspace.CurrentCamera
if camera then
    table.insert(_G.BFRM_Connections, camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
        if not Window or not Window.Gui.Parent then return end
        Window.SetOpen(Window.Open)
    end))
end

-- Character respawn restoration / re-apply toggled movement settings.
table.insert(_G.BFRM_Connections, LocalPlayer.CharacterAdded:Connect(function(char)
    task.wait(1); oldJump = nil; oldSpeedMultiplier = nil
    stopMove()
    if Config.JumpHigh then updateJump() end
    if Config.FastRun then updateSpeed() end
end))
-- Anti-idle: source-script method. Roblox commonly raises Idled near the 20-minute idle limit.
table.insert(_G.BFRM_Connections, LocalPlayer.Idled:Connect(function()
    pcall(function()
        VirtualUser:CaptureController()
        local camera = workspace.CurrentCamera
        local cf = camera and camera.CFrame or CFrame.new()
        VirtualUser:Button2Down(Vector2.zero, cf)
        task.wait(1)
        VirtualUser:Button2Up(Vector2.zero, cf)
        if _G.BFRM_Status then _G.BFRM_Status.Text = "● ANTI-IDLE  |  Đã gửi thao tác giữ phiên" end
    end)
end))
table.insert(_G.BFRM_Connections, RunService.Heartbeat:Connect(function(dt)
    if not _G.BFRM_Running then return end
    pcall(function()
        sourceMoveStep(dt)
        updateJump(); updateSpeed(); updateWater()
        if Config.FastRun then
            local root, h = getRoot(), getHumanoid()
            if root and h and not h.SeatPart and h.MoveDirection.Magnitude > 0.05 then
                local multiplier = math.max(1, Config.SpeedMultiplier / 3)
                root.CFrame = root.CFrame + h.MoveDirection * h.WalkSpeed * (multiplier - 1) * dt
            end
        end
    end)
end))

task.spawn(function()
    while _G.BFRM_Running do
        task.wait(0.25)
        if Config.AutoRaid then pcall(raidStep) end
        pcall(autoBusoStep)
        pcall(autoRaceV3Step)
        pcall(autoRaceV4Step)
    end
end)

task.spawn(function()
    task.wait(0.8)
    autoBusoStep()
end)
notify("Đã tải menu · Sea " .. tostring(Sea) .. " · Logo BF để ẩn/hiện menu")
