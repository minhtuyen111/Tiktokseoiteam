--==================================================
-- FAST RUN MENU - ROBLOX STUDIO
-- FULL SINGLE LOCALSCRIPT
--==================================================

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

--==================================================
-- SETTINGS
--==================================================

local MIN_SPEED = 16
local MAX_SPEED = 9999
local DEFAULT_SPEED = 100

local CurrentSpeed = DEFAULT_SPEED
local Enabled = true

local Humanoid

--==================================================
-- CHARACTER
--==================================================

local function SetupCharacter(Character)

	Humanoid = Character:WaitForChild("Humanoid")

	task.wait()

	if Enabled then
		Humanoid.WalkSpeed = CurrentSpeed
	else
		Humanoid.WalkSpeed = MIN_SPEED
	end
end

if Player.Character then
	task.spawn(SetupCharacter, Player.Character)
end

Player.CharacterAdded:Connect(SetupCharacter)

--==================================================
-- GUI
--==================================================

local Gui = Instance.new("ScreenGui")
Gui.Name = "FastRunGui"
Gui.ResetOnSpawn = false
Gui.IgnoreGuiInset = true
Gui.Parent = PlayerGui

--==================================================
-- LOGO
--==================================================

local Logo = Instance.new("TextButton")

Logo.Name = "Logo"
Logo.Size = UDim2.fromOffset(60, 60)
Logo.Position = UDim2.fromOffset(20, 250)

Logo.BackgroundColor3 = Color3.fromRGB(25, 25, 25)

Logo.Text = "⚡"
Logo.TextSize = 30
Logo.TextColor3 = Color3.fromRGB(255, 255, 255)

Logo.Font = Enum.Font.GothamBold

Logo.Parent = Gui

local LogoCorner = Instance.new("UICorner")
LogoCorner.CornerRadius = UDim.new(1, 0)
LogoCorner.Parent = Logo

local LogoStroke = Instance.new("UIStroke")
LogoStroke.Thickness = 2
LogoStroke.Color = Color3.fromRGB(255, 255, 255)
LogoStroke.Parent = Logo

--==================================================
-- MAIN MENU
--==================================================

local Menu = Instance.new("Frame")

Menu.Name = "Menu"
Menu.Size = UDim2.fromOffset(350, 250)
Menu.Position = UDim2.fromOffset(95, 180)

Menu.BackgroundColor3 = Color3.fromRGB(20, 20, 20)

Menu.Parent = Gui

local MenuCorner = Instance.new("UICorner")
MenuCorner.CornerRadius = UDim.new(0, 15)
MenuCorner.Parent = Menu

local MenuStroke = Instance.new("UIStroke")
MenuStroke.Thickness = 2
MenuStroke.Color = Color3.fromRGB(80, 80, 80)
MenuStroke.Parent = Menu

--==================================================
-- TITLE / DRAG AREA
--==================================================

local Title = Instance.new("TextButton")

Title.Name = "Title"
Title.Size = UDim2.new(1, 0, 0, 50)

Title.BackgroundTransparency = 1

Title.Text = "⚡ FAST RUN"
Title.TextSize = 23
Title.TextColor3 = Color3.fromRGB(255, 255, 255)

Title.Font = Enum.Font.GothamBold

Title.Parent = Menu

--==================================================
-- SPEED LABEL
--==================================================

local SpeedLabel = Instance.new("TextLabel")

SpeedLabel.Size = UDim2.new(1, -30, 0, 35)
SpeedLabel.Position = UDim2.fromOffset(15, 55)

SpeedLabel.BackgroundTransparency = 1

SpeedLabel.Text = "Tốc độ: " .. CurrentSpeed
SpeedLabel.TextSize = 19
SpeedLabel.TextColor3 = Color3.fromRGB(255, 255, 255)

SpeedLabel.Font = Enum.Font.GothamBold

SpeedLabel.Parent = Menu

--==================================================
-- SPEED INPUT
--==================================================

local SpeedBox = Instance.new("TextBox")

SpeedBox.Size = UDim2.new(1, -30, 0, 40)
SpeedBox.Position = UDim2.fromOffset(15, 95)

SpeedBox.BackgroundColor3 = Color3.fromRGB(35, 35, 35)

SpeedBox.Text = tostring(CurrentSpeed)
SpeedBox.PlaceholderText = "Nhập tốc độ 16 - 9999"

SpeedBox.TextColor3 = Color3.fromRGB(255, 255, 255)
SpeedBox.PlaceholderColor3 = Color3.fromRGB(150, 150, 150)

SpeedBox.TextSize = 17
SpeedBox.Font = Enum.Font.Gotham

SpeedBox.ClearTextOnFocus = false

SpeedBox.Parent = Menu

local SpeedBoxCorner = Instance.new("UICorner")
SpeedBoxCorner.CornerRadius = UDim.new(0, 8)
SpeedBoxCorner.Parent = SpeedBox

--==================================================
-- APPLY BUTTON
--==================================================

local ApplyButton = Instance.new("TextButton")

ApplyButton.Size = UDim2.new(1, -30, 0, 40)
ApplyButton.Position = UDim2.fromOffset(15, 145)

ApplyButton.BackgroundColor3 = Color3.fromRGB(45, 45, 45)

ApplyButton.Text = "ÁP DỤNG TỐC ĐỘ"

ApplyButton.TextColor3 = Color3.fromRGB(255, 255, 255)
ApplyButton.TextSize = 17

ApplyButton.Font = Enum.Font.GothamBold

ApplyButton.Parent = Menu

local ApplyCorner = Instance.new("UICorner")
ApplyCorner.CornerRadius = UDim.new(0, 8)
ApplyCorner.Parent = ApplyButton

--==================================================
-- ON / OFF BUTTON
--==================================================

local ToggleButton = Instance.new("TextButton")

ToggleButton.Size = UDim2.new(1, -30, 0, 40)
ToggleButton.Position = UDim2.fromOffset(15, 195)

ToggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleButton.TextSize = 17

ToggleButton.Font = Enum.Font.GothamBold

ToggleButton.Parent = Menu

local ToggleCorner = Instance.new("UICorner")
ToggleCorner.CornerRadius = UDim.new(0, 8)
ToggleCorner.Parent = ToggleButton

local function UpdateToggle()

	if Enabled then

		ToggleButton.Text = "FAST RUN: ON"
		ToggleButton.BackgroundColor3 = Color3.fromRGB(0, 150, 80)

	else

		ToggleButton.Text = "FAST RUN: OFF"
		ToggleButton.BackgroundColor3 = Color3.fromRGB(60, 60, 60)

	end

end

UpdateToggle()

--==================================================
-- APPLY SPEED
--==================================================

local function ApplySpeed()

	local Value = tonumber(SpeedBox.Text)

	if not Value then

		SpeedBox.Text = tostring(CurrentSpeed)

		return

	end

	Value = math.floor(Value)

	Value = math.clamp(
		Value,
		MIN_SPEED,
		MAX_SPEED
	)

	CurrentSpeed = Value

	SpeedBox.Text = tostring(CurrentSpeed)

	SpeedLabel.Text = "Tốc độ: " .. CurrentSpeed

	if Humanoid and Humanoid.Parent then

		if Enabled then

			Humanoid.WalkSpeed = CurrentSpeed

		else

			Humanoid.WalkSpeed = MIN_SPEED

		end

	end

end

--==================================================
-- APPLY BUTTON
--==================================================

ApplyButton.MouseButton1Click:Connect(function()

	ApplySpeed()

end)

--==================================================
-- ENTER TO APPLY
--==================================================

SpeedBox.FocusLost:Connect(function(EnterPressed)

	if EnterPressed then

		ApplySpeed()

	end

end)

--==================================================
-- TOGGLE
--==================================================

ToggleButton.MouseButton1Click:Connect(function()

	Enabled = not Enabled

	UpdateToggle()

	if Humanoid and Humanoid.Parent then

		if Enabled then

			Humanoid.WalkSpeed = CurrentSpeed

		else

			Humanoid.WalkSpeed = MIN_SPEED

		end

	end

end)

--==================================================
-- OPEN / CLOSE MENU
--==================================================

Logo.MouseButton1Click:Connect(function()

	Menu.Visible = not Menu.Visible

end)

--==================================================
-- DRAG MENU
-- MOBILE + PC
--==================================================

local Dragging = false
local DragStart
local StartPosition

Title.InputBegan:Connect(function(Input)

	if Input.UserInputType == Enum.UserInputType.MouseButton1
		or Input.UserInputType == Enum.UserInputType.Touch then

		Dragging = true

		DragStart = Input.Position
		StartPosition = Menu.Position

	end

end)

Title.InputEnded:Connect(function(Input)

	if Input.UserInputType == Enum.UserInputType.MouseButton1
		or Input.UserInputType == Enum.UserInputType.Touch then

		Dragging = false

	end

end)

UserInputService.InputChanged:Connect(function(Input)

	if not Dragging then
		return
	end

	if Input.UserInputType == Enum.UserInputType.MouseMovement
		or Input.UserInputType == Enum.UserInputType.Touch then

		local Delta = Input.Position - DragStart

		Menu.Position = UDim2.new(

			StartPosition.X.Scale,
			StartPosition.X.Offset + Delta.X,

			StartPosition.Y.Scale,
			StartPosition.Y.Offset + Delta.Y

		)

	end

end)

--==================================================
-- DONE
--==================================================