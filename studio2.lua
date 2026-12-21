-- ======================================================================
--  BLOX FRUITS UNIVERSAL AUTO FARM v2026
--  Farm Level · Farm Item · Sea Events · Boss · Raid · Fruit
--  Chạy trên mọi executor (Delta/Xeno/Solara/Codex/Cryptic/AWP/Wave...)
--  Chỉ dùng acc phụ — rủi ro ban vĩnh viễn
-- ======================================================================

-- ==================== COMPAT LAYER ====================
local _E = getfenv()
local function _has(n) local ok,f=pcall(function() return _E[n] end) return ok and f~=nil end

if not _has("isfolder") then _E.isfolder=function() return true end end
if not _has("makefolder") then _E.makefolder=function() return true end end
if not _has("writefile") then _E.writefile=function() return true end end
if not _has("readfile") then _E.readfile=function() return "{}" end end
if not _has("getgenv") then _E.getgenv=function() return _E end end
if not _has("identifyexecutor") then _E.identifyexecutor=function() return "Universal" end end
if not _has("setclipboard") then _E.setclipboard=function() end end
if not _has("getconnections") then _E.getconnections=function() return {} end end
if not _has("getnilinstances") then _E.getnilinstances=function() return {} end end
if not _has("getsenv") then _E.getsenv=function() return nil end end
if not _has("sethiddenproperty") then _E.sethiddenproperty=function(i,p,v) pcall(function() i[p]=v end) return true end end
if not _has("gethiddenproperty") then _E.gethiddenproperty=function(i,p) local ok,v=pcall(function() return i[p] end) return ok and v or 0 end end
if not _has("firetouchinterest") then _E.firetouchinterest=function(a,b,t) pcall(function() if a and b then local o=a.CFrame a.CFrame=b.CFrame task.wait(0.05) a.CFrame=o end end) end end
if not _has("fireproximityprompt") then _E.fireproximityprompt=function(p) pcall(function() p:Fire() end) end end
if not _has("fireclickdetector") then _E.fireclickdetector=function(d) pcall(function() d:Fire() end) end end

-- ==================== INIT ====================
repeat task.wait() until game:IsLoaded()
repeat task.wait() until game:GetService("Players").LocalPlayer
pcall(function()
    for _,v in pairs(getconnections(game.Players.LocalPlayer.PlayerGui["Main (minimal)"].ChooseTeam.Container[(getgenv().Team or "Pirates")].Frame.TextButton.Activated)) do
        v.Function()
    end
end)
repeat task.wait() until game:GetService("Players").LocalPlayer.Team ~= nil

local plr = game:GetService("Players").LocalPlayer
local RS = game:GetService("ReplicatedStorage")
local WS = workspace
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local CS = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local VirtualUser = game:GetService("VirtualUser")
local VIM = game:GetService("VirtualInputManager")
local TweenService = game:GetService("TweenService")
local CommF_ = RS.Remotes:WaitForChild("CommF_")
local Modules = RS:WaitForChild("Modules")
local Net = Modules:WaitForChild("Net")
local Quests = require(RS:WaitForChild("Quests"))
local GuideModule = require(RS:WaitForChild("GuideModule"))

-- Register remote fallback (game đổi tên từ RE/ sang không tiền tố)
local Register_Attack = Net:FindFirstChild("RE/RegisterAttack") or Net:FindFirstChild("RegisterAttack")
local Register_Hit = Net:FindFirstChild("RE/RegisterHit") or Net:FindFirstChild("RegisterHit")

-- World detection
local World = (game.PlaceId == 2753915549 and 1) or (game.PlaceId == 4442272183 and 2) or (game.PlaceId == 7449423635 and 3) or 0
if World == 0 then plr:Kick("[BF Auto] Sai game hoặc sea không hỗ trợ") end
local Sea1, Sea2, Sea3 = World==1, World==2, World==3

-- ==================== SETTINGS ====================
local Settings = {
    ["Farm Mode"] = "Level",
    ["Weapon Type"] = "Melee",
    ["Fast Attack"] = true,
    ["Kill Aura"] = false,
    ["Auto Buso"] = true,
    ["Auto Farm Level"] = false,
    ["Auto Cake"] = false,
    ["Auto Bone"] = false,
    ["Double Quest"] = false,
    ["Auto Material"] = false,
    ["Select Material"] = "",
    ["Auto Chest"] = false,
    ["Chest Count"] = "20",
    ["Auto Chest Hop"] = false,
    ["Auto Berry"] = false,
    ["Auto Boss"] = false,
    ["Select Boss"] = "Cyborg",
    ["Take Quest Boss"] = false,
    ["Auto Elite"] = false,
    ["Auto Cake Prince"] = false,
    ["Auto Dough King"] = false,
    ["Auto Darkbeard"] = false,
    ["Auto Admin"] = false,
    ["Auto Saber"] = false,
    ["Auto Pole"] = false,
    ["Auto Rengoku"] = false,
    ["Auto Yama"] = false,
    ["Auto Tushita"] = false,
    ["Auto Hallow"] = false,
    ["Auto Superhuman"] = false,
    ["Auto Death Step"] = false,
    ["Auto Sharkman"] = false,
    ["Auto Electric Claw"] = false,
    ["Auto Dragon Talon"] = false,
    ["Auto Godhuman"] = false,
    ["Auto Roll Fruit"] = false,
    ["Auto Store Fruit"] = false,
    ["Tween Fruit"] = false,
    ["Auto Raid"] = false,
    ["Kill Raid"] = false,
    ["Next Island"] = false,
    ["Auto Sea Beast"] = false,
    ["Auto Pirate Ship"] = false,
    ["Auto Ghost Ship"] = false,
    ["Auto Terror Shark"] = false,
    ["Auto Piranha"] = false,
    ["Auto Shark"] = false,
    ["Auto Leviathan"] = false,
    ["Find Leviathan"] = false,
    ["Auto Sail Tiki"] = false,
    ["Auto Stats"] = false,
    ["Select Stat"] = "Melee",
    ["WalkSpeed On"] = false,
    ["WalkSpeed"] = 150,
    ["Hop Count"] = "10",
    ["Use Melee Skill"] = false, ["Use Sword Skill"] = false,
    ["Use Gun Skill"] = false, ["Use Fruit Skill"] = false,
    ["Melee Skills"] = "Z X", ["Sword Skills"] = "Z X",
    ["Gun Skills"] = "Z X", ["Fruit Skills"] = "Z X C V",
    ["Hop Options"] = false,
    ["Select Boat"] = "Guardian",
    ["Select Zone"] = "Zone 1",
    ["Chest Counted"] = 0,
}

-- ==================== STATE ====================
local State = {
    ChestCount = 0,
    SpamSkill = false,
    AimTarget = nil,
    AimActive = false,
    MasteryMode = false,
    NoClip = false,
    Running = false,
}
getgenv().BFState = State

-- ==================== HELPERS ====================
local function IsAlive(c)
    return c and c:FindFirstChild("Humanoid") and c.Humanoid.Health > 0 and c:FindFirstChild("HumanoidRootPart") and not c:FindFirstChild("VehicleSeat")
end

local function GetDist(a, b)
    b = b or (plr.Character and plr.Character.HumanoidRootPart and plr.Character.HumanoidRootPart.Position) or Vector3.new(0,0,0)
    if typeof(a)=="CFrame" then return (a.Position-b).Magnitude
    elseif typeof(a)=="Vector3" then return (a-b).Magnitude
    elseif a and a.Position then return (a.Position-b).Magnitude end
    return math.huge
end

local function FireRemotes(...) return CommF_:InvokeServer(...) end

local function EnableBuso()
    if plr.Character and not plr.Character:GetAttribute("BusoEnabled", true) then
        FireRemotes("Buso")
    end
end

local function EquipTool(name)
    local t = plr.Backpack:FindFirstChild(name)
    if not t then t = plr.Character:FindFirstChild(name) end
    if t and plr.Character and plr.Character:FindFirstChild("Humanoid") then
        plr.Character.Humanoid:EquipTool(t)
    end
end

local function GetWeaponByType(wp)
    wp = wp or "Melee"
    local find = function(parent)
        for _,v in ipairs(parent:GetChildren()) do
            if v:IsA("Tool") and v.ToolTip == wp then return v.Name end
        end
    end
    return find(plr.Backpack) or find(plr.Character) or ""
end

local function EquipWeapon()
    local n = GetWeaponByType(Settings["Weapon Type"])
    if n ~= "" then EquipTool(n) end
end

local tween
local function TweenTo(cf)
    pcall(function()
        if not IsAlive(plr.Character) then return end
        if typeof(cf)=="Vector3" then cf = CFrame.new(cf) end
        local dist = GetDist(cf.Position)
        if dist < 30 then
            plr.Character.HumanoidRootPart.CFrame = cf
            return
        end
        if tween then pcall(function() tween:Cancel() end) end
        tween = TweenService:Create(
            plr.Character.HumanoidRootPart,
            TweenInfo.new(dist/300, Enum.EasingStyle.Linear),
            {CFrame = cf}
        )
        tween:Play()
    end)
end

local function TP(cf)
    if typeof(cf)=="Vector3" then cf = CFrame.new(cf) end
    if IsAlive(plr.Character) then
        plr.Character.HumanoidRootPart.CFrame = cf
    end
end

-- ==================== FAST ATTACK ====================
local FastAttack = {
    enemies = WS:FindFirstChild("Enemies"),
    chars = WS:FindFirstChild("Characters"),
    arms = {"RightLowerArm","RightUpperArm","LeftLowerArm","LeftUpperArm","RightHand","LeftHand"},
}

function FastAttack:Swing()
    if not Register_Attack or not Register_Hit then return end
    local char = plr.Character
    if not IsAlive(char) then return end
    local root = char.HumanoidRootPart
    local tool
    for _,c in ipairs(char:GetChildren()) do
        if c:IsA("Tool") then tool=c break end
    end
    if not tool then return end
    local hitData, primary = {}, nil
    for _,list in ipairs({FastAttack.enemies, FastAttack.chars}) do
        if list then
            for _,e in ipairs(list:GetChildren()) do
                if e ~= char and not e:GetAttribute("IsBoat") then
                    local eh = e:FindFirstChild("Humanoid")
                    local eb = e:FindFirstChild("Head") or e.PrimaryPart
                    if eh and eh.Health>0 and eb and (eb.Position-root.Position).Magnitude<=80 then
                        local p = e:FindFirstChild(FastAttack.arms[math.random(#FastAttack.arms)]) or e.PrimaryPart
                        if p then table.insert(hitData, {e,p}); primary=p end
                    end
                end
            end
        end
    end
    if #hitData==0 or not primary then return end
    local lcr = tool:FindFirstChild("LeftClickRemote")
    if lcr then pcall(function() lcr:FireServer((primary.Position-root.Position).Unit, 1) end) end
    pcall(function() Register_Attack:FireServer(0) end)
    pcall(function() Register_Hit:FireServer(primary, hitData) end)
end

-- ==================== BRING ENEMIES ====================
local function BringEnemies(mob)
    if not IsAlive(mob) then return end
    pcall(function() sethiddenproperty(plr, "SimulationRadius", math.huge) end)
    local target = mob.HumanoidRootPart.CFrame
    for _,v in ipairs(WS.Enemies:GetChildren()) do
        if v.Name == mob.Name and IsAlive(v) and GetDist(v.HumanoidRootPart.Position) <= 500 then
            for _,p in ipairs(v:GetChildren()) do
                if p:IsA("BasePart") then p.CanCollide = false end
            end
            if not v.HumanoidRootPart:FindFirstChild("_bfLock") then
                local l = Instance.new("BodyVelocity")
                l.Name = "_bfLock"; l.Parent = v.HumanoidRootPart
                l.Velocity = Vector3.zero; l.MaxForce = Vector3.new(1e4,1e4,1e4)
            end
            v.Humanoid.WalkSpeed = 0
            pcall(function() v:SetPrimaryPartCFrame(target) end)
        end
    end
end

-- ==================== QUEST SYSTEM ====================
local BLACKLIST_QUEST = {"MarineQuest","BartiloQuest","CitizenQuest","Trainees"}

local function GetQuests()
    local lvl = plr.Data.Level.Value
    if lvl < 10 then
        return {Mob="Bandit", NameQuest="BanditQuest1", ID=1, LevelReq=1}
    end
    local best, req = nil, 0
    for qname, qdata in pairs(Quests) do
        if not table.find(BLACKLIST_QUEST, qname) then
            for qid, qinfo in pairs(qdata) do
                if qinfo.LevelReq then
                    for mobName, cnt in pairs(qinfo.Task) do
                        if lvl >= qinfo.LevelReq and qinfo.LevelReq >= req and cnt > 1 then
                            req = qinfo.LevelReq
                            best = {Mob=mobName, NameQuest=qname, ID=qid, LevelReq=qinfo.LevelReq}
                        end
                    end
                end
            end
        end
    end
    return best or {Mob="Bandit", NameQuest="BanditQuest1", ID=1}
end

local function VerifyEnemies(name, distance)
    local tar, max = nil, math.huge
    distance = distance or math.huge
    local match = function(v)
        if type(name)=="string" then return v.Name == name end
        if type(name)=="table" then return table.find(name, v.Name) ~= nil end
        return false
    end
    for _,v in ipairs(WS.Enemies:GetChildren()) do
        if match(v) and IsAlive(v) then
            local d = GetDist(v.HumanoidRootPart.Position)
            if d < max and d <= distance then max=d; tar=v end
        end
    end
    return tar
end

local function GetQuestPoint()
    for _,v in pairs(GuideModule.Data.NPCList) do
        if v.NPCName == GuideModule.Data.LastClosestNPC then
            return v.CFrame
        end
    end
end

-- ==================== CHEST / BERRY ====================
local function GetChest()
    local dist, found = math.huge, nil
    for _,c in ipairs(CS:GetTagged("_ChestTagged")) do
        if c.Parent and not c:GetAttribute("IsDisabled") then
            local d = GetDist(c:GetPivot().Position)
            if d < dist then dist=d; found=c end
        end
    end
    return found
end

local BERRIES = {"Blue Icicle Berry","Green Toad Berry","Orange Berry","Pink Pig Berry"}
local function GetBerry()
    local dist, found = math.huge, nil
    for _,b in ipairs(CS:GetTagged("BerryBush")) do
        local ok, attrs = pcall(function() return b:GetAttributes() end)
        if ok and attrs then
            for _,v in pairs(attrs) do
                if table.find(BERRIES, v) then
                    local d = GetDist(b.Parent:GetPivot().Position)
                    if d < dist then dist=d; found=b end
                end
            end
        end
    end
    return found
end

local function GetFruitSpawn()
    for _,v in ipairs(WS:GetChildren()) do
        if v:IsA("Model") and string.find(v.Name,"Fruit") and v:FindFirstChild("Handle") then
            return v
        end
    end
end

-- ==================== BOSS TABLE ====================
local Bosses = {
    ["Cyborg"] = {Level=675, Quest={"FountainQuest",CFrame.new(5258,39,4052)}, Pos=CFrame.new(6138,10,3939)},
    ["Diamond"] = {Level=750, Quest={"Area1Quest",CFrame.new(-427,73,1835)}, Pos=CFrame.new(-1569,199,-31)},
    ["Jeremy"] = {Level=850, Quest={"Area2Quest",CFrame.new(635,73,919)}, Pos=CFrame.new(2316,449,787)},
    ["Orbitus"] = {Level=925, Quest={"MarineQuest3",CFrame.new(-2441,73,-3219)}, Pos=CFrame.new(-2086,73,-4208)},
    ["Smoke Admiral"] = {Level=1150, Quest={"IceSideQuest",CFrame.new(-6061,16,-4904)}, Pos=CFrame.new(-5078,24,-5352)},
    ["Awakened Ice Admiral"] = {Level=1400, Quest={"FrostQuest",CFrame.new(5668,28,-6484)}, Pos=CFrame.new(6473,297,-6944)},
    ["Tide Keeper"] = {Level=1475, Quest={"ForgottenQuest",CFrame.new(-3056,240,-10145)}, Pos=CFrame.new(-3711,77,-11469)},
    ["Stone"] = {Level=1550, Quest={"PiratePortQuest",CFrame.new(-449,109,5950)}, Pos=CFrame.new(-1049,40,6791)},
    ["Hydra Leader"] = {Level=1675, Quest={"VenomCrewQuest",CFrame.new(5214,1004,761)}, Pos=CFrame.new(5836,1019,-83)},
    ["Kilo Admiral"] = {Level=1750, Quest={"MarineTreeIsland",CFrame.new(2485,74,-6788)}, Pos=CFrame.new(2904,509,-7349)},
    ["Captain Elephant"] = {Level=1875, Quest={"DeepForestIsland",CFrame.new(-13233,332,-7626)}, Pos=CFrame.new(-13393,319,-8423)},
    ["Beautiful Pirate"] = {Level=1950, Quest={"DeepForestIsland2",CFrame.new(-12682,391,-9901)}, Pos=CFrame.new(5370,22,-89)},
    ["Cake Queen"] = {Level=2175, Quest={"IceCreamIslandQuest",CFrame.new(-818,66,-10964)}, Pos=CFrame.new(-710,382,-11150)},
}

-- ==================== MATERIAL TABLE ====================
local Materials = {
    ["Angel Swings"] = {"Shanda","Royal Squad","Royal Soldier"},
    ["Leather"] = function() return Sea1 and {"Brute","Pirate"} or Sea2 and "Marine Captain" or {"Jungle Pirate","Forest Pirate"} end,
    ["Scrap Metal"] = function() return Sea1 and {"Brute","Pirate"} or Sea2 and "Marine Captain" or {"Jungle Pirate","Forest Pirate"} end,
    ["Magma Ore"] = function() return Sea1 and {"Military Soldier","Military Spy"} or {"Magma Ninja","Lava Pirate"} end,
    ["Fish Tail"] = function() return Sea1 and {"Fishman Warrior","Fishman Commando"} or {"Fishman Raider","Fishman Captain"} end,
    ["Ectoplasm"] = {"Ship Deckhand","Ship Engineer","Ship Steward","Ship Officer"},
    ["Mystic Droplet"] = {"Sea Soldier","Water Fighter"},
    ["Radioactive Material"] = "Factory Staff",
    ["Vampire Fang"] = "Vampire",
    ["Conjured Cocoa"] = {"Chocolate Bar Battler","Cocoa Warrior"},
    ["Dragon Scale"] = {"Dragon Crew Archer","Dragon Crew Warrior"},
    ["Gunpowder"] = "Pistol Billionaire",
    ["Mini Tusk"] = "Mythological Pirate",
}

local function GetMaterialMobs(name)
    local m = Materials[name]
    if type(m)=="function" then return m() end
    return m
end

-- ==================== SEA EVENT HELPERS ====================
local function GetLocalBoat()
    for _,v in ipairs(WS.Boats:GetChildren()) do
        if v:FindFirstChild("VehicleSeat") and v:FindFirstChild("Owner") then
            if v.Owner.Value == plr and v:FindFirstChild("Humanoid") and v.Humanoid.Value > 0 then
                return v
            end
        end
    end
end

local function GetSeaBeast()
    local sb = WS:FindFirstChild("SeaBeasts")
    if not sb then return end
    for _,v in ipairs(sb:GetChildren()) do
        if string.find(v.Name,"SeaBeast") and v:FindFirstChild("Health") and v.Health.Value > 0 then
            if GetDist(v.HumanoidRootPart.Position) <= 2500 then
                return v
            end
        end
    end
end

local function GetShipEnemies()
    local list = {"PirateBasic","PirateBrigade"}
    if Settings["Auto Ghost Ship"] then
        table.insert(list, "FishBoat"); table.insert(list, "PirateGrandBrigade")
    end
    for _,v in ipairs(WS.Enemies:GetChildren()) do
        if table.find(list, v.Name) and v:FindFirstChild("Health") and v.Health.Value > 0 then
            if v:FindFirstChild("Engine") and GetDist(v.Engine.Position) <= 2500 then
                return v
            end
        end
    end
end

local function GetLeviathan()
    local sb = WS:FindFirstChild("SeaBeasts")
    if not sb then return end
    local seg = sb:FindFirstChild("Leviathan Segment")
    if seg and seg:FindFirstChild("Health") and seg.Health.Value > 0 then return seg end
    local l = sb:FindFirstChild("Leviathan")
    if l and l:FindFirstChild("Health") and l.Health.Value > 0 then return l end
end

local ZONES = {
    ["Zone 1"] = Vector3.new(-21354.00, 37.187, 656.75),
    ["Zone 2"] = Vector3.new(-25180.49, 37.187, 656.75),
    ["Zone 3"] = Vector3.new(-29086.07, 37.187, 656.75),
    ["Zone 4"] = Vector3.new(-32046.49, 37.187, 656.75),
    ["Zone 5"] = Vector3.new(-36872.72, 37.187, 656.75),
    ["Zone 6"] = Vector3.new(-45061.58, 37.187, 656.75),
    ["Infinity"] = Vector3.new(-99999999.21, 37.187, 656.75),
}

-- ==================== ANTI IDLE ====================
plr.Idled:Connect(function()
    VirtualUser:Button2Down(Vector2.zero, WS.CurrentCamera.CFrame)
    task.wait(1)
    VirtualUser:Button2Up(Vector2.zero, WS.CurrentCamera.CFrame)
end)

-- ==================== UI FLUENT ====================
local Fluent = loadstring(game:HttpGet("https://raw.githubusercontent.com/huyyeuemhihi/Fluent/refs/heads/main/Fluentvip.lua"))()
local Window = Fluent:CreateWindow({
    Title = "BF Auto 2026",
    SubTitle = "Farm Level · Item · Sea Events",
    TabWidth = 160, Size = UDim2.fromOffset(580,460),
    Acrylic = false, Theme = "Dark", MinimizeKey = Enum.KeyCode.LeftControl
})
local function N(t,c,d) Fluent:Notify({Title=t or "BF", Content=c or "...", Duration=d or 5}) end

-- ==================== FARM TAB ====================
local FarmTab = Window:AddTab({Title="Farm", Icon="rbxassetid://127561653320876"})

FarmTab:AddDropdown("WeaponType", {
    Title="Weapon Type", Values={"Melee","Sword","Gun","Blox Fruit"},
    Default="Melee", Callback=function(v) Settings["Weapon Type"]=v end
})

FarmTab:AddDropdown("FarmMode", {
    Title="Farm Mode", Values={"Level","Cake","Bone"},
    Default="Level", Callback=function(v) Settings["Farm Mode"]=v end
})

FarmTab:AddToggle("StartFarm", {
    Title="▶ Start Farm", Default=false,
    Callback=function(v) Settings["Auto Farm Level"]=v end
})

FarmTab:AddToggle("DoubleQuest", {
    Title="Double Quest", Default=false,
    Callback=function(v) Settings["Double Quest"]=v end
})

FarmTab:AddToggle("HopOptions", {
    Title="Hop Khi Không Có Mob", Default=false,
    Callback=function(v) Settings["Hop Options"]=v end
})

FarmTab:AddDivider()
FarmTab:AddSection("Chest & Berry")

FarmTab:AddToggle("AutoChest", {
    Title="Auto Chest", Default=false,
    Callback=function(v) Settings["Auto Chest"]=v end
})

FarmTab:AddDropdown("ChestCount", {
    Title="Số Chest Trước Khi Hop", Values={"10","15","20","25","30","35"},
    Default="20", Callback=function(v) Settings["Chest Count"]=v end
})

FarmTab:AddToggle("AutoChestHop", {
    Title="Auto Chest Hop", Default=false,
    Callback=function(v) Settings["Auto Chest Hop"]=v end
})

FarmTab:AddToggle("AutoBerry", {
    Title="Auto Berry (Sea 3)", Default=false,
    Callback=function(v) Settings["Auto Berry"]=v end
})

FarmTab:AddDivider()
FarmTab:AddSection("Material")

local MaterialList = {"Angel Swings","Leather","Scrap Metal","Magma Ore","Fish Tail","Ectoplasm","Mystic Droplet","Radioactive Material","Vampire Fang","Conjured Cocoa","Dragon Scale","Gunpowder","Mini Tusk"}
FarmTab:AddDropdown("MaterialSel", {
    Title="Chọn Material", Values=MaterialList,
    Default="", Callback=function(v) Settings["Select Material"]=v end
})

FarmTab:AddToggle("AutoMaterial", {
    Title="Auto Material", Default=false,
    Callback=function(v) Settings["Auto Material"]=v end
})

-- ==================== BOSS TAB ====================
local BossTab = Window:AddTab({Title="Boss", Icon="rbxassetid://98870151777863"})

local bossList = {}
for k in pairs(Bosses) do table.insert(bossList, k) end
table.sort(bossList)

BossTab:AddDropdown("BossSel", {
    Title="Select Boss", Values=bossList,
    Default="Cyborg", Callback=function(v) Settings["Select Boss"]=v end
})

BossTab:AddToggle("AutoBoss", {
    Title="Auto Boss", Default=false,
    Callback=function(v) Settings["Auto Boss"]=v end
})

BossTab:AddToggle("TakeQuestBoss", {
    Title="Auto Nhận Quest Boss", Default=false,
    Callback=function(v) Settings["Take Quest Boss"]=v end
})

BossTab:AddDivider()
BossTab:AddToggle("AutoElite", {
    Title="Auto Elite Hunter (Sea 3)", Default=false,
    Callback=function(v) Settings["Auto Elite"]=v end
})

BossTab:AddToggle("AutoCakePrince", {
    Title="Auto Cake Prince (Sea 3)", Default=false,
    Callback=function(v) Settings["Auto Cake Prince"]=v end
})

BossTab:AddToggle("AutoDoughKing", {
    Title="Auto Dough King (Sea 3)", Default=false,
    Callback=function(v) Settings["Auto Dough King"]=v end
})

BossTab:AddToggle("AutoDarkbeard", {
    Title="Auto Darkbeard (Sea 2)", Default=false,
    Callback=function(v) Settings["Auto Darkbeard"]=v end
})

BossTab:AddToggle("AutoAdmin", {
    Title="Auto Admin (rip_indra, Sea 3)", Default=false,
    Callback=function(v) Settings["Auto Admin"]=v end
})

-- ==================== ITEM TAB ====================
local ItemTab = Window:AddTab({Title="Item", Icon="rbxassetid://97087268377873"})

ItemTab:AddSection("Swords")
ItemTab:AddToggle("AutoSaber", {Title="Auto Saber (Sea 1)", Default=false, Callback=function(v) Settings["Auto Saber"]=v end})
ItemTab:AddToggle("AutoPole", {Title="Auto Pole (Sea 1)", Default=false, Callback=function(v) Settings["Auto Pole"]=v end})
ItemTab:AddToggle("AutoRengoku", {Title="Auto Rengoku (Sea 2)", Default=false, Callback=function(v) Settings["Auto Rengoku"]=v end})
ItemTab:AddToggle("AutoYama", {Title="Auto Yama (Sea 3)", Default=false, Callback=function(v) Settings["Auto Yama"]=v end})
ItemTab:AddToggle("AutoTushita", {Title="Auto Tushita (Sea 3)", Default=false, Callback=function(v) Settings["Auto Tushita"]=v end})
ItemTab:AddToggle("AutoHallow", {Title="Auto Hallow Scythe (Sea 3)", Default=false, Callback=function(v) Settings["Auto Hallow"]=v end})

ItemTab:AddSection("Melee")
ItemTab:AddToggle("AutoSuperhuman", {Title="Auto Superhuman", Default=false, Callback=function(v) Settings["Auto Superhuman"]=v end})
ItemTab:AddToggle("AutoDeathStep", {Title="Auto Death Step (Sea 2)", Default=false, Callback=function(v) Settings["Auto Death Step"]=v end})
ItemTab:AddToggle("AutoSharkman", {Title="Auto Sharkman Karate (Sea 2)", Default=false, Callback=function(v) Settings["Auto Sharkman"]=v end})
ItemTab:AddToggle("AutoElectricClaw", {Title="Auto Electric Claw (Sea 3)", Default=false, Callback=function(v) Settings["Auto Electric Claw"]=v end})
ItemTab:AddToggle("AutoDragonTalon", {Title="Auto Dragon Talon (Sea 3)", Default=false, Callback=function(v) Settings["Auto Dragon Talon"]=v end})
ItemTab:AddToggle("AutoGodhuman", {Title="Auto Godhuman", Default=false, Callback=function(v) Settings["Auto Godhuman"]=v end})

-- ==================== FRUIT & RAID TAB ====================
local FruitTab = Window:AddTab({Title="Fruit/Raid", Icon="rbxassetid://119340207028601"})

FruitTab:AddButton({Title="🎲 Roll Fruit Ngẫu Nhiên", Callback=function() FireRemotes("Cousin","Buy") end})
FruitTab:AddToggle("AutoRollFruit", {Title="Auto Roll Fruit", Default=false, Callback=function(v) Settings["Auto Roll Fruit"]=v end})
FruitTab:AddToggle("TweenFruit", {Title="Tween To Fruit Spawn", Default=false, Callback=function(v) Settings["Tween Fruit"]=v end})
FruitTab:AddToggle("AutoStoreFruit", {Title="Auto Store Fruit", Default=false, Callback=function(v) Settings["Auto Store Fruit"]=v end})

FruitTab:AddDivider()
FruitTab:AddSection("Raid")

local RaidList = {"Flame","Ice","Quake","Light","Dark","Spider","Rumble","Magma","Buddha","Sand","Phoenix","Dough"}
FruitTab:AddDropdown("RaidSel", {
    Title="Chọn Raid", Values=RaidList,
    Default="Flame", Callback=function(v) Settings["Select Raid"]=v end
})
FruitTab:AddButton({Title="Mua Chip Raid", Callback=function() FireRemotes("RaidsNpc","Select", Settings["Select Raid"] or "Flame") end})
FruitTab:AddToggle("AutoRaid", {Title="Auto Start Raid", Default=false, Callback=function(v) Settings["Auto Raid"]=v end})
FruitTab:AddToggle("KillRaid", {Title="Auto Kill Raid Mobs", Default=false, Callback=function(v) Settings["Kill Raid"]=v end})
FruitTab:AddToggle("NextIsland", {Title="Auto Next Island Raid", Default=false, Callback=function(v) Settings["Next Island"]=v end})

-- ==================== SEA EVENT TAB ====================
local SeaTab = Window:AddTab({Title="Sea Events", Icon="rbxassetid://96788654458681"})

SeaTab:AddSection("Boat Config")
local BoatList = {"Guardian","Dinghy","PirateSloop","PirateBrigade","PirateGrandBrigade","MarineSloop","MarineBrigade","MarineGrandBrigade","Beast Hunter"}
SeaTab:AddDropdown("BoatSel", {
    Title="Chọn Boat", Values=BoatList,
    Default="Guardian", Callback=function(v) Settings["Select Boat"]=v end
})

local ZoneList = {"Zone 1","Zone 2","Zone 3","Zone 4","Zone 5","Zone 6","Infinity"}
SeaTab:AddDropdown("ZoneSel", {
    Title="Chọn Zone", Values=ZoneList,
    Default="Zone 1", Callback=function(v) Settings["Select Zone"]=v end
})

SeaTab:AddButton({Title="🚤 Mua / Dịch Chuyển Đến Boat", Callback=function()
    if not GetLocalBoat() then
        TweenTo(CFrame.new(-16214.68, 9.10, 406.44))
        task.wait(0.5)
        FireRemotes("BuyBoat", Settings["Select Boat"])
    else
        TweenTo(GetLocalBoat().VehicleSeat.CFrame * CFrame.new(0,2,0))
    end
end})

SeaTab:AddDivider()
SeaTab:AddSection("Sea Events")

SeaTab:AddToggle("AutoSeaBeast", {Title="Auto Sea Beast", Default=false, Callback=function(v) Settings["Auto Sea Beast"]=v end})
SeaTab:AddToggle("AutoPirateShip", {Title="Auto Pirate Ship", Default=false, Callback=function(v) Settings["Auto Pirate Ship"]=v end})
SeaTab:AddToggle("AutoGhostShip", {Title="Auto Ghost Ship", Default=false, Callback=function(v) Settings["Auto Ghost Ship"]=v end})
SeaTab:AddToggle("AutoTerrorShark", {Title="Auto Terror Shark", Default=false, Callback=function(v) Settings["Auto Terror Shark"]=v end})
SeaTab:AddToggle("AutoPiranha", {Title="Auto Piranha", Default=false, Callback=function(v) Settings["Auto Piranha"]=v end})
SeaTab:AddToggle("AutoShark", {Title="Auto Shark & Fish Crew", Default=false, Callback=function(v) Settings["Auto Shark"]=v end})

SeaTab:AddDivider()
SeaTab:AddSection("Leviathan")

SeaTab:AddToggle("FindLeviathan", {Title="Auto Find Leviathan", Default=false, Callback=function(v) Settings["Find Leviathan"]=v end})
SeaTab:AddToggle("AutoLeviathan", {Title="Auto Kill Leviathan", Default=false, Callback=function(v) Settings["Auto Leviathan"]=v end})
SeaTab:AddToggle("AutoSailTiki", {Title="Auto Sail Boat To Tiki", Default=false, Callback=function(v) Settings["Auto Sail Tiki"]=v end})

-- ==================== PLAYER TAB ====================
local PlayerTab = Window:AddTab({Title="Player", Icon="rbxassetid://98870151777863"})

PlayerTab:AddButton({Title="📍 Teleport Sea 1 (Main)", Callback=function()
    if not Sea1 then FireRemotes("TravelMain") end
end})
PlayerTab:AddButton({Title="📍 Teleport Sea 2 (Dressrosa)", Callback=function()
    if not Sea2 then FireRemotes("TravelDressrosa") end
end})
PlayerTab:AddButton({Title="📍 Teleport Sea 3 (Zou)", Callback=function()
    if not Sea3 then FireRemotes("TravelZou") end
end})

PlayerTab:AddDivider()
PlayerTab:AddSection("Stats")

local StatList = {"Melee","Defense","Gun","Demon Fruit"}
PlayerTab:AddDropdown("StatSel", {
    Title="Chọn Stat", Values=StatList,
    Default="Melee", Callback=function(v) Settings["Select Stat"]=v end
})
PlayerTab:AddToggle("AutoStats", {Title="Auto Cộng Stat", Default=false, Callback=function(v) Settings["Auto Stats"]=v end})

PlayerTab:AddDivider()
PlayerTab:AddSection("WalkSpeed")

PlayerTab:AddToggle("WSpeedOn", {Title="Bật WalkSpeed Bypass", Default=false, Callback=function(v) Settings["WalkSpeed On"]=v end})
PlayerTab:AddSlider("WSpeed", {
    Title="WalkSpeed", Min=50, Max=350, Rounding=1,
    Default=150, Callback=function(v) Settings["WalkSpeed"]=v end
})

-- ==================== CONFIG TAB ====================
local ConfigTab = Window:AddTab({Title="Config", Icon="rbxassetid://127147149367603"})

ConfigTab:AddToggle("FastAttack", {Title="Fast Attack", Default=true, Callback=function(v) Settings["Fast Attack"]=v end})
ConfigTab:AddToggle("KillAura", {Title="Kill Aura", Default=false, Callback=function(v) Settings["Kill Aura"]=v end})
ConfigTab:AddToggle("AutoBuso", {Title="Auto Buso Haki", Default=true, Callback=function(v) Settings["Auto Buso"]=v end})

ConfigTab:AddDivider()
ConfigTab:AddSection("Spam Skills (khi auto farm)")

ConfigTab:AddToggle("UseMeleeSkill", {Title="Dùng Melee Skill", Default=false, Callback=function(v) Settings["Use Melee Skill"]=v end})
ConfigTab:AddInput("MeleeSkills", {
    Title="Melee Keys (VD: Z X C)", Placeholder="Z X C",
    Default="Z X", Callback=function(v) Settings["Melee Skills"]=v end
})

ConfigTab:AddToggle("UseSwordSkill", {Title="Dùng Sword Skill", Default=false, Callback=function(v) Settings["Use Sword Skill"]=v end})
ConfigTab:AddInput("SwordSkills", {
    Title="Sword Keys", Placeholder="Z X",
    Default="Z X", Callback=function(v) Settings["Sword Skills"]=v end
})

ConfigTab:AddToggle("UseGunSkill", {Title="Dùng Gun Skill", Default=false, Callback=function(v) Settings["Use Gun Skill"]=v end})
ConfigTab:AddInput("GunSkills", {
    Title="Gun Keys", Placeholder="Z X",
    Default="Z X", Callback=function(v) Settings["Gun Skills"]=v end
})

ConfigTab:AddToggle("UseFruitSkill", {Title="Dùng Fruit Skill", Default=false, Callback=function(v) Settings["Use Fruit Skill"]=v end})
ConfigTab:AddInput("FruitSkills", {
    Title="Fruit Keys", Placeholder="Z X C V",
    Default="Z X C", Callback=function(v) Settings["Fruit Skills"]=v end
})

-- ==================== MISC TAB ====================
local MiscTab = Window:AddTab({Title="Misc", Icon="rbxassetid://91920478152016"})

MiscTab:AddDropdown("HopCount", {
    Title="Hop Khi Player <= ", Values={"5","10","15","20","30"},
    Default="10", Callback=function(v) Settings["Hop Count"]=v end
})

MiscTab:AddButton({Title="🔄 Hop Server (Tìm Server Ít Người)", Callback=function()
    local count = tonumber(Settings["Hop Count"]) or 10
    N("Hop","Đang tìm server ít người...",3)
    local url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"
    local ok, data = pcall(function() return HttpService:JSONDecode(game:HttpGet(url)) end)
    if ok and data and data.data then
        for _,s in ipairs(data.data) do
            if s.playing and s.playing <= count and s.id ~= game.JobId then
                game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, s.id, plr)
                return
            end
        end
        N("Hop","Không có server phù hợp",3)
    end
end})

MiscTab:AddButton({Title="♻️ Rejoin Server", Callback=function()
    game:GetService("TeleportService"):Teleport(game.PlaceId, plr)
end})

MiscTab:AddButton({Title="🎁 Redeem All Codes", Callback=function()
    local codes = {"BANEXPLOIT","NOMOREHACK","WildDares","BossBuild","GetPranked","EARN_FRUITS","KITT_RESET","Bignews","CHANDLER","Fudd10","fudd10_v2","Sub2UncleKizaru","FIGHT4FRUIT","kittgaming","TRIPLEABUSE","Sub2CaptainMaui","Sub2Fer999","Enyu_is_Pro","Magicbus","JCWK","Starcodeheo","Bluxxy","SUB2GAMERROBOT_EXP1","Sub2NoobMaster123","Sub2Daigrock","Axiore","TantaiGaming","StrawHatMaine","Sub2OfficialNoobie","TheGreatAce","JULYUPDATE_RESET","ADMINHACKED","SEATROLLING","24NOADMIN","ADMIN_TROLL","NEWTROLL","SECRET_ADMIN","staffbattle","NOEXPLOIT","NOOB2ADMIN","CODESLIDE","fruitconcepts","krazydares"}
    for _,c in ipairs(codes) do
        pcall(function() RS.Remotes.Redeem:InvokeServer(c) end)
    end
    N("Codes","Đã redeem " .. #codes .. " codes",5)
end})

MiscTab:AddButton({Title="💀 Refund Stats", Callback=function()
    FireRemotes("BlackbeardReward","Refund","1")
    FireRemotes("BlackbeardReward","Refund","2")
end})

-- ==================== MAIN LOGIC LOOPS ====================

-- Anti AFK
task.spawn(function()
    while task.wait(1) do
        pcall(function()
            if Settings["Auto Buso"] and IsAlive(plr.Character) then EnableBuso() end
        end)
    end
end)

-- Fast Attack
task.spawn(function()
    while task.wait(0.05) do
        pcall(function()
            if Settings["Fast Attack"] and IsAlive(plr.Character) then
                EquipWeapon()
                FastAttack:Swing()
            end
        end)
    end
end)

-- Kill Aura
task.spawn(function()
    while task.wait(0.2) do
        pcall(function()
            if Settings["Kill Aura"] then
                for _,v in ipairs(WS.Enemies:GetChildren()) do
                    if IsAlive(v) and GetDist(v.HumanoidRootPart.Position) <= 250 then
                        pcall(function() v.Humanoid.Health = 0 end)
                    end
                end
            end
        end)
    end
end)

-- Farm Level / Cake / Bone
task.spawn(function()
    while task.wait(0.3) do
        pcall(function()
            if not Settings["Auto Farm Level"] then return end
            if not IsAlive(plr.Character) then return end
            
            local mode = Settings["Farm Mode"]
            
            if mode == "Level" then
                local q = GetQuests()
                if not q or not q.Mob then return end
                
                local mob = VerifyEnemies(q.Mob, 5000)
                if mob then
                    BringEnemies(mob)
                    TweenTo(mob.HumanoidRootPart.CFrame * CFrame.new(0,30,0))
                else
                    -- Kiểm tra quest visible
                    if plr.PlayerGui.Main.Quest.Visible then
                        local qp = GetQuestPoint()
                        if qp and GetDist(qp.Position) > 10 then
                            TweenTo(qp)
                        end
                    else
                        local qp = GetQuestPoint()
                        if qp and GetDist(qp.Position) > 10 then
                            TweenTo(qp)
                        else
                            pcall(function() FireRemotes("StartQuest", q.NameQuest, q.ID) end)
                        end
                    end
                    if Settings["Hop Options"] then
                        task.wait(2)
                        if not VerifyEnemies(q.Mob, 5000) then
                            -- Hop
                            local url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"
                            local ok, data = pcall(function() return HttpService:JSONDecode(game:HttpGet(url)) end)
                            if ok and data and data.data then
                                for _,s in ipairs(data.data) do
                                    if s.playing and s.playing <= 10 and s.id ~= game.JobId then
                                        game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, s.id, plr)
                                        return
                                    end
                                end
                            end
                        end
                    end
                end
                
            elseif mode == "Cake" and Sea3 then
                local cp = VerifyEnemies("Cake Prince", 5000)
                if cp then
                    BringEnemies(cp)
                    TweenTo(cp.HumanoidRootPart.CFrame * CFrame.new(0,30,0))
                else
                    local cakeMobs = {"Cookie Crafter","Cake Guard","Baking Staff","Head Baker"}
                    local m = VerifyEnemies(cakeMobs, 5000)
                    if m then
                        BringEnemies(m)
                        TweenTo(m.HumanoidRootPart.CFrame * CFrame.new(0,30,0))
                    else
                        TweenTo(CFrame.new(-2137, 70, -12325))
                    end
                end
                
            elseif mode == "Bone" and Sea3 then
                local boneMobs = {"Reborn Skeleton","Living Zombie","Demonic Soul","Posessed Mummy"}
                local m = VerifyEnemies(boneMobs, 5000)
                if m then
                    BringEnemies(m)
                    TweenTo(m.HumanoidRootPart.CFrame * CFrame.new(0,30,0))
                else
                    TweenTo(CFrame.new(-9496, 172, 6102))
                end
            end
        end)
    end
end)

-- Auto Material
task.spawn(function()
    while task.wait(0.5) do
        pcall(function()
            if not Settings["Auto Material"] then return end
            if not IsAlive(plr.Character) then return end
            local mat = Settings["Select Material"]
            if mat == "" then return end
            local mobs = GetMaterialMobs(mat)
            if not mobs then return end
            local m = VerifyEnemies(mobs, 5000)
            if m then
                BringEnemies(m)
                TweenTo(m.HumanoidRootPart.CFrame * CFrame.new(0,30,0))
            else
                -- Tìm spawn part
                for _,v in ipairs(WS.Enemies:GetChildren()) do
                    local match = false
                    if type(mobs)=="string" then match = v.Name == mobs
                    elseif type(mobs)=="table" then match = table.find(mobs, v.Name) ~= nil end
                    if match and IsAlive(v) then
                        TweenTo(v.HumanoidRootPart.CFrame)
                        break
                    end
                end
            end
        end)
    end
end)

-- Auto Chest
task.spawn(function()
    while task.wait(0.5) do
        pcall(function()
            if not Settings["Auto Chest"] then return end
            if not IsAlive(plr.Character) then return end
            local c = GetChest()
            if c then
                TweenTo(c:GetPivot())
                if GetDist(c:GetPivot().Position) <= 10 then
                    pcall(function()
                        firetouchinterest(c, plr.Character.HumanoidRootPart, 0)
                        firetouchinterest(c, plr.Character.HumanoidRootPart, 1)
                    end)
                end
            else
                if Settings["Auto Chest Hop"] then
                    State.ChestCount = State.ChestCount + 1
                    if State.ChestCount >= tonumber(Settings["Chest Count"] or 20) then
                        State.ChestCount = 0
                        local url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"
                        local ok, data = pcall(function() return HttpService:JSONDecode(game:HttpGet(url)) end)
                        if ok and data and data.data then
                            for _,s in ipairs(data.data) do
                                if s.playing and s.playing <= 10 and s.id ~= game.JobId then
                                    game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, s.id, plr)
                                    return
                                end
                            end
                        end
                    end
                end
            end
        end)
    end
end)

-- Auto Berry
task.spawn(function()
    while task.wait(0.5) do
        pcall(function()
            if not Settings["Auto Berry"] or not Sea3 then return end
            if not IsAlive(plr.Character) then return end
            local b = GetBerry()
            if b then
                TweenTo(b.Parent:GetPivot())
                if GetDist(b.Parent:GetPivot().Position) <= 15 then
                    local model = b:FindFirstChildOfClass("Model")
                    if model and model:FindFirstChild("ProximityPrompt") then
                        pcall(function() fireproximityprompt(model.ProximityPrompt) end)
                    end
                end
            end
        end)
    end
end)

-- Auto Boss
task.spawn(function()
    while task.wait(0.5) do
        pcall(function()
            if not Settings["Auto Boss"] then return end
            if not IsAlive(plr.Character) then return end
            local bossName = Settings["Select Boss"]
            local b = Bosses[bossName]
            if not b then return end
            
            local mob = VerifyEnemies(bossName, 5000)
            if mob then
                if Settings["Take Quest Boss"] and b.Quest and not plr.PlayerGui.Main.Quest.Visible then
                    local qp = b.Quest[2]
                    if GetDist(qp.Position) > 10 then
                        TweenTo(qp)
                    else
                        pcall(function() FireRemotes("StartQuest", b.Quest[1], 3) end)
                    end
                else
                    BringEnemies(mob)
                    TweenTo(mob.HumanoidRootPart.CFrame * CFrame.new(0,30,0))
                end
            else
                if Settings["Hop Options"] then
                    task.wait(2)
                    if not VerifyEnemies(bossName, 5000) then
                        local url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"
                        local ok, data = pcall(function() return HttpService:JSONDecode(game:HttpGet(url)) end)
                        if ok and data and data.data then
                            for _,s in ipairs(data.data) do
                                if s.playing and s.playing <= 10 and s.id ~= game.JobId then
                                    game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, s.id, plr)
                                    return
                                end
                            end
                        end
                    end
                end
            end
        end)
    end
end)

-- Auto Elite Hunter
task.spawn(function()
    while task.wait(0.5) do
        pcall(function()
            if not Settings["Auto Elite"] or not Sea3 then return end
            if not IsAlive(plr.Character) then return end
            local elite = {"Urban","Deandre","Diablo"}
            local m = VerifyEnemies(elite, 5000)
            if m then
                if not plr.PlayerGui.Main.Quest.Visible or not string.find(plr.PlayerGui.Main.Quest.Container.QuestTitle.Title.Text or "", m.Name) then
                    pcall(function() FireRemotes("EliteHunter") end)
                else
                    BringEnemies(m)
                    TweenTo(m.HumanoidRootPart.CFrame * CFrame.new(0,30,0))
                end
            end
        end)
    end
end)

-- Auto Cake Prince
task.spawn(function()
    while task.wait(0.5) do
        pcall(function()
            if not Settings["Auto Cake Prince"] or not Sea3 then return end
            if not IsAlive(plr.Character) then return end
            local cp = VerifyEnemies("Cake Prince", 5000)
            if cp then
                BringEnemies(cp)
                TweenTo(cp.HumanoidRootPart.CFrame * CFrame.new(0,30,0))
            else
                local cakeMobs = {"Cookie Crafter","Cake Guard","Baking Staff","Head Baker"}
                local m = VerifyEnemies(cakeMobs, 5000)
                if m then
                    BringEnemies(m)
                    TweenTo(m.HumanoidRootPart.CFrame * CFrame.new(0,30,0))
                else
                    TweenTo(CFrame.new(-2137, 70, -12325))
                end
            end
        end)
    end
end)

-- Auto Dough King
task.spawn(function()
    while task.wait(0.5) do
        pcall(function()
            if not Settings["Auto Dough King"] or not Sea3 then return end
            if not IsAlive(plr.Character) then return end
            local dk = VerifyEnemies("Dough King", 5000)
            if dk then
                BringEnemies(dk)
                TweenTo(dk.HumanoidRootPart.CFrame * CFrame.new(0,30,0))
            end
        end)
    end
end)

-- Auto Darkbeard
task.spawn(function()
    while task.wait(0.5) do
        pcall(function()
            if not Settings["Auto Darkbeard"] or not Sea2 then return end
            if not IsAlive(plr.Character) then return end
            local db = VerifyEnemies("Darkbeard", 5000)
            if db then
                BringEnemies(db)
                TweenTo(db.HumanoidRootPart.CFrame * CFrame.new(0,30,0))
            end
        end)
    end
end)

-- Auto Admin
task.spawn(function()
    while task.wait(0.5) do
        pcall(function()
            if not Settings["Auto Admin"] or not Sea3 then return end
            if not IsAlive(plr.Character) then return end
            local adm = VerifyEnemies({"rip_indra","rip_indra True Form"}, 5000)
            if adm then
                BringEnemies(adm)
                TweenTo(adm.HumanoidRootPart.CFrame * CFrame.new(0,30,0))
            end
        end)
    end
end)

-- Auto Fruit
task.spawn(function()
    while task.wait(0.5) do
        pcall(function()
            if Settings["Auto Roll Fruit"] then
                FireRemotes("Cousin","Buy")
                task.wait(0.3)
            end
            if Settings["Tween Fruit"] then
                local f = GetFruitSpawn()
                if f then TweenTo(f.Handle.CFrame) end
            end
            if Settings["Auto Store Fruit"] then
                for _,v in ipairs(plr.Backpack:GetChildren()) do
                    if string.find(v.Name,"Fruit") then
                        pcall(function()
                            FireRemotes("StoreFruit", v:GetAttribute("OriginalName"), v)
                        end)
                    end
                end
            end
        end)
    end
end)

-- Auto Raid
task.spawn(function()
    while task.wait(1) do
        pcall(function()
            if Settings["Auto Raid"] then
                local chip = plr.Backpack:FindFirstChild("Special Microchip") or plr.Character:FindFirstChild("Special Microchip")
                if chip then
                    if Sea2 then
                        pcall(function() fireclickdetector(WS.Map.CircleIsland.RaidSummon2.Button.Main.ClickDetector) end)
                    elseif Sea3 then
                        if WS.Map["Boat Castle"] and WS.Map["Boat Castle"].RaidSummon2 and WS.Map["Boat Castle"].RaidSummon2:FindFirstChild("Button") then
                            pcall(function() fireclickdetector(workspace.Map["Boat Castle"].RaidSummon2.Button.Main.ClickDetector) end)
                        end
                    end
                end
            end
            if Settings["Kill Raid"] then
                if plr.PlayerGui.Main.TopHUDList and plr.PlayerGui.Main.TopHUDList.RaidTimer.Visible then
                    for _,v in ipairs(WS.Enemies:GetChildren()) do
                        if IsAlive(v) and GetDist(v.HumanoidRootPart.Position) <= 1500 then
                            BringEnemies(v)
                            TweenTo(v.HumanoidRootPart.CFrame * CFrame.new(0,30,0))
                        end
                    end
                end
            end
        end)
    end
end)

-- ==================== SEA EVENTS LOGIC ====================
task.spawn(function()
    while task.wait(0.5) do
        pcall(function()
            if not IsAlive(plr.Character) then return end
            
            -- Sea Beast
            if Settings["Auto Sea Beast"] then
                local sb = GetSeaBeast()
                if sb then
                    plr.Character.Humanoid.Sit = false
                    State.SpamSkill = true
                    State.AimTarget = sb.HumanoidRootPart.CFrame
                    State.AimActive = true
                    TweenTo(sb.HumanoidRootPart.CFrame * CFrame.new(0,80,0))
                else
                    State.SpamSkill = false
                    State.AimActive = false
                end
            end
            
            -- Pirate / Ghost Ship
            if Settings["Auto Pirate Ship"] or Settings["Auto Ghost Ship"] then
                local sh = GetShipEnemies()
                if sh then
                    plr.Character.Humanoid.Sit = false
                    State.SpamSkill = true
                    State.AimTarget = CFrame.new(sh.Engine.Position.X, -30, sh.Engine.Position.Z)
                    State.AimActive = true
                    TweenTo(sh.Engine.CFrame * CFrame.new(0,-20,0))
                else
                    State.SpamSkill = false
                    State.AimActive = false
                end
            end
            
            -- Terror Shark
            if Settings["Auto Terror Shark"] then
                local ts = VerifyEnemies("Terrorshark", 2000)
                if ts then
                    plr.Character.Humanoid.Sit = false
                    BringEnemies(ts)
                    TweenTo(ts.HumanoidRootPart.CFrame * CFrame.new(0,50,5))
                end
            end
            
            -- Piranha
            if Settings["Auto Piranha"] then
                local p = VerifyEnemies("Piranha", 2000)
                if p then
                    plr.Character.Humanoid.Sit = false
                    BringEnemies(p)
                    TweenTo(p.HumanoidRootPart.CFrame * CFrame.new(0,30,5))
                end
            end
            
            -- Shark & Fish Crew
            if Settings["Auto Shark"] then
                local s = VerifyEnemies({"Shark","Fish Crew Member"}, 2000)
                if s then
                    plr.Character.Humanoid.Sit = false
                    BringEnemies(s)
                    TweenTo(s.HumanoidRootPart.CFrame * CFrame.new(0,30,5))
                end
            end
        end)
    end
end)

-- ==================== BOAT AUTO SAIL ====================
local function AutoSailBoat(targetPos)
    if plr.Character.Humanoid.Sit then
        local boat = nil
        for _,v in ipairs(WS.Boats:GetChildren()) do
            if v:FindFirstChild("VehicleSeat") and GetDist(v.VehicleSeat.Position) <= 50 then
                boat = v
                break
            end
        end
        if boat then
            -- NoClip
            for _,p in ipairs(boat:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide = false end
            end
            for _,p in ipairs(plr.Character:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide = false end
            end
            if not plr.Character.PrimaryPart:FindFirstChild("_bfBV") then
                local bv = Instance.new("BodyVelocity")
                bv.Name = "_bfBV"; bv.Parent = plr.Character.PrimaryPart
                bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                bv.Velocity = targetPos.Unit * 260
            end
            boat.VehicleSeat.CFrame = CFrame.new(boat.VehicleSeat.CFrame.X, 24, boat.VehicleSeat.CFrame.Z)
        end
    else
        local boat = GetLocalBoat()
        if not boat then
            if GetDist(Vector3.new(-16214.68,9.10,406.44)) > 50 then
                TweenTo(CFrame.new(-16214.68,9.10,406.44))
            else
                task.wait(0.5)
                FireRemotes("BuyBoat", Settings["Select Boat"])
            end
        else
            TweenTo(boat.VehicleSeat.CFrame * CFrame.new(0,2,0))
        end
    end
end

task.spawn(function()
    while task.wait(0.2) do
        pcall(function()
            if not IsAlive(plr.Character) then return end
            
            if Settings["Find Leviathan"] and Sea3 then
                local gate = WS.Map:FindFirstChild("LeviathanGate")
                if not gate then
                    AutoSailBoat(Vector3.new(-99999999.21, 37.187, 656.75))
                end
            end
            
            if Settings["Auto Sail Tiki"] and Sea3 then
                if plr.Character.Humanoid.Sit then
                    local boat = nil
                    for _,v in ipairs(WS.Boats:GetChildren()) do
                        if v:FindFirstChild("VehicleSeat") and GetDist(v.VehicleSeat.Position) <= 50 then
                            boat = v; break
                        end
                    end
                    if boat then
                        TweenTo(CFrame.new(-16145.25, 27.28, 439.28))
                    end
                end
            end
            
            if Settings["Auto Leviathan"] and Sea3 then
                local lev = GetLeviathan()
                if lev then
                    plr.Character.Humanoid.Sit = false
                    State.SpamSkill = true
                    State.AimTarget = lev.HumanoidRootPart.CFrame
                    State.AimActive = true
                    TweenTo(lev.HumanoidRootPart.CFrame * CFrame.new(0,80,0))
                else
                    State.SpamSkill = false
                    State.AimActive = false
                end
            end
        end)
    end
end)

-- ==================== AUTO STATS ====================
task.spawn(function()
    while task.wait(1) do
        pcall(function()
            if Settings["Auto Stats"] and Settings["Select Stat"] ~= "" then
                FireRemotes("AddPoint", Settings["Select Stat"], 999)
            end
        end)
    end
end)

-- ==================== WALKSPEED ====================
RunService.RenderStepped:Connect(function()
    pcall(function()
        if Settings["WalkSpeed On"] and IsAlive(plr.Character) then
            plr.Character.Humanoid.WalkSpeed = Settings["WalkSpeed"]
        end
    end)
end)

-- ==================== SKILL SPAM ====================
task.spawn(function()
    while task.wait(0.1) do
        pcall(function()
            if not State.SpamSkill then return end
            if not IsAlive(plr.Character) then return end
            
            local function TrySkill(weaponType, keysStr)
                if not keysStr or keysStr == "" then return false end
                local toolName = GetWeaponByType(weaponType)
                if toolName == "" then return false end
                EquipTool(toolName)
                task.wait(0.05)
                for _,key in ipairs(string.split(keysStr, " ")) do
                    VIM:SendKeyEvent(true, key, false, game)
                    task.wait(0.05)
                    VIM:SendKeyEvent(false, key, false, game)
                    task.wait(0.1)
                end
                return true
            end
            
            if Settings["Use Melee Skill"] then TrySkill("Melee", Settings["Melee Skills"]) end
            if Settings["Use Sword Skill"] then TrySkill("Sword", Settings["Sword Skills"]) end
            if Settings["Use Gun Skill"] then TrySkill("Gun", Settings["Gun Skills"]) end
            if Settings["Use Fruit Skill"] then TrySkill("Blox Fruit", Settings["Fruit Skills"]) end
        end)
    end
end)

-- ==================== AIM LOOP ====================
task.spawn(function()
    while task.wait() do
        pcall(function()
            if State.AimActive and State.AimTarget then
                local cam = WS.CurrentCamera
                local pos = cam.CFrame.Position
                local target = State.AimTarget.Position
                local look = (target - pos).Unit
                cam.CFrame = CFrame.lookAt(pos, pos + look)
            end
        end)
    end
end)

-- ==================== STATUS LOOP ====================
task.spawn(function()
    while task.wait(1) do
        pcall(function()
            if Settings["Auto Buso"] and IsAlive(plr.Character) then
                EnableBuso()
            end
        end)
    end
end)

-- ==================== ENTRY ====================
N("BF Auto 2026","Script đã load — chỉ dùng acc phụ!",8)
print("[BF Auto 2026] Loaded on Sea " .. World)