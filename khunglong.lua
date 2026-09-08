--========================================================
-- CLIENT MENU - ROBLOX STUDIO
-- Speed / High Jump / ESP / HP / Distance / One Hit
--========================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer

--========================================================
-- SETTINGS
--========================================================

local SpeedEnabled = false
local JumpEnabled = false
local ESPEnabled = false
local HPEnabled = true
local DistanceEnabled = true
local OneHitEnabled = false

local SpeedValue = 16
local JumpValue = 50

local MAX_SPEED = 300
local MAX_JUMP = 300

--========================================================
-- GUI
--========================================================

local gui = Instance.new("ScreenGui")
gui.Name = "ClientControlMenu"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = LocalPlayer:WaitForChild("PlayerGui")

--========================================================
-- LOGO
--========================================================

local Logo = Instance.new("TextButton")
Logo.Name = "Logo"
Logo.Size = UDim2.fromOffset(55,55)
Logo.Position = UDim2.new(0,20,0.5,-27)
Logo.BackgroundColor3 = Color3.fromRGB(25,25,30)
Logo.Text = "⚡"
Logo.TextSize = 28
Logo.TextColor3 = Color3.fromRGB(255,255,255)
Logo.AutoButtonColor = false
Logo.Parent = gui

local LogoCorner = Instance.new("UICorner")
LogoCorner.CornerRadius = UDim.new(1,0)
LogoCorner.Parent = Logo

local LogoStroke = Instance.new("UIStroke")
LogoStroke.Thickness = 2
LogoStroke.Color = Color3.fromRGB(80,80,90)
LogoStroke.Parent = Logo

--========================================================
-- MENU
--========================================================

local Menu = Instance.new("Frame")
Menu.Name = "Menu"
Menu.Size = UDim2.fromOffset(430,240)
Menu.Position = UDim2.new(0.5,-215,0.5,-120)
Menu.BackgroundColor3 = Color3.fromRGB(20,20,25)
Menu.Visible = true
Menu.Parent = gui

local MenuCorner = Instance.new("UICorner")
MenuCorner.CornerRadius = UDim.new(0,12)
MenuCorner.Parent = Menu

local MenuStroke = Instance.new("UIStroke")
MenuStroke.Thickness = 2
MenuStroke.Color = Color3.fromRGB(65,65,75)
MenuStroke.Parent = Menu

--========================================================
-- TITLE
--========================================================

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1,-20,0,35)
Title.Position = UDim2.fromOffset(10,5)
Title.BackgroundTransparency = 1
Title.Text = "CLIENT CONTROL"
Title.TextColor3 = Color3.fromRGB(255,255,255)
Title.TextSize = 19
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Menu

--========================================================
-- DRAG FUNCTION
--========================================================

local function MakeDraggable(object, dragObject)

    local dragging = false
    local dragStart
    local startPos

    dragObject = dragObject or object

    dragObject.InputBegan:Connect(function(input)

        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

            dragging = true
            dragStart = input.Position
            startPos = object.Position

            input.Changed:Connect(function()

                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end

            end)

        end

    end)

    UserInputService.InputChanged:Connect(function(input)

        if not dragging then return end

        if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then

            local delta = input.Position - dragStart

            object.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )

        end

    end)

end

MakeDraggable(Menu, Title)
MakeDraggable(Logo)

--========================================================
-- OPEN / CLOSE
--========================================================

Logo.MouseButton1Click:Connect(function()
    Menu.Visible = not Menu.Visible
end)

--========================================================
-- TOGGLE CREATOR
--========================================================

local function CreateToggle(name, text, position, callback)

    local button = Instance.new("TextButton")

    button.Size = UDim2.fromOffset(190,32)
    button.Position = position

    button.BackgroundColor3 = Color3.fromRGB(38,38,45)

    button.TextColor3 = Color3.fromRGB(255,255,255)
    button.TextSize = 13
    button.Font = Enum.Font.GothamMedium

    button.Text = text .. ": OFF"

    button.Parent = Menu

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0,7)
    corner.Parent = button

    local enabled = false

    button.MouseButton1Click:Connect(function()

        enabled = not enabled

        if enabled then
            button.Text = text .. ": ON"
            button.BackgroundColor3 = Color3.fromRGB(45,130,70)
        else
            button.Text = text .. ": OFF"
            button.BackgroundColor3 = Color3.fromRGB(38,38,45)
        end

        callback(enabled)

    end)

    return button
end

--========================================================
-- SLIDER
--========================================================

local function CreateSlider(name, minValue, maxValue, defaultValue, y, callback)

    local label = Instance.new("TextLabel")

    label.Size = UDim2.fromOffset(190,20)
    label.Position = UDim2.fromOffset(220,y)

    label.BackgroundTransparency = 1

    label.TextColor3 = Color3.fromRGB(230,230,230)
    label.TextSize = 13
    label.Font = Enum.Font.GothamMedium

    label.Text = name .. ": " .. tostring(defaultValue)

    label.TextXAlignment = Enum.TextXAlignment.Left

    label.Parent = Menu

    local bar = Instance.new("Frame")

    bar.Size = UDim2.fromOffset(190,12)
    bar.Position = UDim2.fromOffset(220,y+23)

    bar.BackgroundColor3 = Color3.fromRGB(55,55,62)

    bar.Parent = Menu

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1,0)
    corner.Parent = bar

    local fill = Instance.new("Frame")

    fill.Size = UDim2.new(
        (defaultValue-minValue)/(maxValue-minValue),
        0,
        1,
        0
    )

    fill.BackgroundColor3 = Color3.fromRGB(80,150,255)

    fill.Parent = bar

    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(1,0)
    fillCorner.Parent = fill

    local dragging = false

    local function Update(inputX)

        local relative =
            math.clamp(
                (inputX - bar.AbsolutePosition.X)
                / bar.AbsoluteSize.X,
                0,
                1
            )

        local value =
            math.floor(
                minValue +
                (maxValue-minValue) * relative
            )

        fill.Size = UDim2.new(relative,0,1,0)

        label.Text = name .. ": " .. tostring(value)

        callback(value)

    end

    bar.InputBegan:Connect(function(input)

        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

            dragging = true
            Update(input.Position.X)

        end

    end)

    UserInputService.InputChanged:Connect(function(input)

        if not dragging then return end

        if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then

            Update(input.Position.X)

        end

    end)

    UserInputService.InputEnded:Connect(function(input)

        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

            dragging = false

        end

    end)

end

--========================================================
-- BUTTONS
--========================================================

CreateToggle(
    "Speed",
    "SPEED",
    UDim2.fromOffset(15,50),
    function(state)

        SpeedEnabled = state

    end
)

CreateToggle(
    "Jump",
    "HIGH JUMP",
    UDim2.fromOffset(15,88),
    function(state)

        JumpEnabled = state

    end
)

CreateToggle(
    "ESP",
    "ESP",
    UDim2.fromOffset(15,126),
    function(state)

        ESPEnabled = state

    end
)

CreateToggle(
    "HP",
    "HP",
    UDim2.fromOffset(15,164),
    function(state)

        HPEnabled = state

    end
)

CreateToggle(
    "Distance",
    "DISTANCE",
    UDim2.fromOffset(220,164),
    function(state)

        DistanceEnabled = state

    end
)

CreateToggle(
    "OneHit",
    "ONE HIT",
    UDim2.fromOffset(220,202),
    function(state)

        OneHitEnabled = state

    end
)

--========================================================
-- SPEED SLIDER
--========================================================

CreateSlider(
    "SPEED",
    0,
    MAX_SPEED,
    SpeedValue,
    50,
    function(value)

        SpeedValue = value

    end
)

--========================================================
-- JUMP SLIDER
--========================================================

CreateSlider(
    "JUMP",
    0,
    MAX_JUMP,
    JumpValue,
    100,
    function(value)

        JumpValue = value

    end
)

--========================================================
-- CHARACTER CONTROL
--========================================================

local function GetCharacter()

    return LocalPlayer.Character

end

local function GetHumanoid()

    local character = GetCharacter()

    if not character then
        return nil
    end

    return character:FindFirstChildOfClass("Humanoid")

end

--========================================================
-- ESP
--========================================================

local ESPObjects = {}

local function RemoveESP(player)

    if ESPObjects[player] then

        for _,obj in pairs(ESPObjects[player]) do

            if obj then
                obj:Destroy()
            end

        end

        ESPObjects[player] = nil

    end

end

local function CreateESP(player)

    if player == LocalPlayer then
        return
    end

    RemoveESP(player)

    local character = player.Character

    if not character then
        return
    end

    local head = character:FindFirstChild("Head")

    if not head then
        return
    end

    local objects = {}

    local highlight = Instance.new("Highlight")

    highlight.FillTransparency = 0.65
    highlight.OutlineTransparency = 0

    highlight.Adornee = character
    highlight.Parent = gui

    table.insert(objects, highlight)

    local billboard = Instance.new("BillboardGui")

    billboard.Size = UDim2.fromOffset(180,45)
    billboard.StudsOffset = Vector3.new(0,3,0)

    billboard.AlwaysOnTop = true
    billboard.Adornee = head
    billboard.Parent = gui

    local text = Instance.new("TextLabel")

    text.Size = UDim2.fromScale(1,1)

    text.BackgroundTransparency = 1

    text.TextColor3 = Color3.fromRGB(255,255,255)

    text.TextStrokeTransparency = 0

    text.TextSize = 12

    text.Font = Enum.Font.GothamBold

    text.Parent = billboard

    table.insert(objects, billboard)

    ESPObjects[player] = objects

end

--========================================================
-- ESP UPDATE
--========================================================

local function UpdateESP()

    if not ESPEnabled then

        for player in pairs(ESPObjects) do
            RemoveESP(player)
        end

        return

    end

    local myCharacter = LocalPlayer.Character

    local myRoot =
        myCharacter
        and myCharacter:FindFirstChild("HumanoidRootPart")

    if not myRoot then
        return
    end

    for _,player in ipairs(Players:GetPlayers()) do

        if player ~= LocalPlayer then

            if not ESPObjects[player] then
                CreateESP(player)
            end

            local objects = ESPObjects[player]

            local character = player.Character

            local humanoid =
                character
                and character:FindFirstChildOfClass("Humanoid")

            local root =
                character
                and character:FindFirstChild("HumanoidRootPart")

            if humanoid and root and objects then

                local billboard = objects[2]

                local text =
                    billboard
                    and billboard:FindFirstChildOfClass("TextLabel")

                if text then

                    local parts = {}

                    if HPEnabled then
                        table.insert(
                            parts,
                            "HP: " ..
                            math.floor(humanoid.Health)
                        )
                    end

                    if DistanceEnabled then

                        local distance =
                            (myRoot.Position-root.Position).Magnitude

                        table.insert(
                            parts,
                            "DIST: " ..
                            math.floor(distance)
                        )

                    end

                    text.Text = table.concat(parts," | ")

                end

            end

        end

    end

end

--========================================================
-- PLAYER EVENTS
--========================================================

Players.PlayerRemoving:Connect(function(player)

    RemoveESP(player)

end)

Players.PlayerAdded:Connect(function(player)

    player.CharacterAdded:Connect(function()

        task.wait(0.5)

        if ESPEnabled then
            CreateESP(player)
        end

    end)

end)

--========================================================
-- ONE HIT
--========================================================

local function OneHitCheck()

    if not OneHitEnabled then
        return
    end

    local character = LocalPlayer.Character

    if not character then
        return
    end

    local tool = character:FindFirstChildOfClass("Tool")

    if not tool then
        return
    end

    -- Client-side detection only.
    -- Actual damage depends on the game's server logic.

    tool.Activated:Connect(function()

        if not OneHitEnabled then
            return
        end

        local handle = tool:FindFirstChild("Handle")

        if not handle then
            return
        end

        for _,player in ipairs(Players:GetPlayers()) do

            if player ~= LocalPlayer then

                local targetCharacter = player.Character

                local targetHumanoid =
                    targetCharacter
                    and targetCharacter:FindFirstChildOfClass("Humanoid")

                local targetRoot =
                    targetCharacter
                    and targetCharacter:FindFirstChild("HumanoidRootPart")

                local myRoot =
                    character:FindFirstChild("HumanoidRootPart")

                if targetHumanoid
                and targetRoot
                and myRoot
                and targetHumanoid.Health > 0 then

                    local distance =
                        (myRoot.Position-targetRoot.Position).Magnitude

                    if distance <= 10 then

                        -- Only works if the game allows
                        -- client-side health changes.

                        pcall(function()
                            targetHumanoid.Health = 0
                        end)

                    end

                end

            end

        end

    end)

end

--========================================================
-- MAIN LOOP
--========================================================

RunService.RenderStepped:Connect(function()

    local humanoid = GetHumanoid()

    if humanoid then

        if SpeedEnabled then
            humanoid.WalkSpeed = math.clamp(
                SpeedValue,
                0,
                MAX_SPEED
            )
        else
            humanoid.WalkSpeed = 16
        end

        if JumpEnabled then

            humanoid.UseJumpPower = true

            humanoid.JumpPower = math.clamp(
                JumpValue,
                0,
                MAX_JUMP
            )

        else

            humanoid.JumpPower = 50

        end

    end

    UpdateESP()

end)

--========================================================
-- RESPAWN
--========================================================

LocalPlayer.CharacterAdded:Connect(function(character)

    task.wait(0.5)

    local humanoid =
        character:FindFirstChildOfClass("Humanoid")

    if humanoid then

        if SpeedEnabled then
            humanoid.WalkSpeed = SpeedValue
        end

        if JumpEnabled then

            humanoid.UseJumpPower = true
            humanoid.JumpPower = JumpValue

        end

    end

end)

print("Client Control Menu Loaded")