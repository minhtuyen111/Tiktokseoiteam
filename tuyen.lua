--==================================================
-- PLAYER POWER SYSTEM
-- Invisible + Invincible + Anti Knockback
-- Tool đang cầm cũng tàng hình
--==================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local remote = ReplicatedStorage:FindFirstChild("PlayerPowerRemote")

if not remote then
	remote = Instance.new("RemoteEvent")
	remote.Name = "PlayerPowerRemote"
	remote.Parent = ReplicatedStorage
end

local states = {}

local function hideObject(object, hidden)
	if object:IsA("BasePart") then
		if hidden then
			if object:GetAttribute("OriginalTransparency") == nil then
				object:SetAttribute(
					"OriginalTransparency",
					object.Transparency
				)
			end

			object.Transparency = 1
		else
			local original = object:GetAttribute("OriginalTransparency")

			if original ~= nil then
				object.Transparency = original
			end
		end

	elseif object:IsA("Decal") or object:IsA("Texture") then
		if hidden then
			if object:GetAttribute("OriginalTransparency") == nil then
				object:SetAttribute(
					"OriginalTransparency",
					object.Transparency
				)
			end

			object.Transparency = 1
		else
			local original = object:GetAttribute("OriginalTransparency")

			if original ~= nil then
				object.Transparency = original
			end
		end
	end
end

local function setInvisible(character, enabled)
	for _, object in ipairs(character:GetDescendants()) do
		hideObject(object, enabled)
	end
end

local function setupCharacter(player, character)

	local humanoid = character:WaitForChild("Humanoid")
	local root = character:WaitForChild("HumanoidRootPart")

	task.wait(0.2)

	local state = states[player]

	if not state then
		return
	end

	-- Bất tử
	if state.Invincible then
		humanoid.MaxHealth = math.huge
		humanoid.Health = math.huge

		humanoid.HealthChanged:Connect(function()
			if state.Invincible and humanoid.Health < math.huge then
				humanoid.Health = math.huge
			end
		end)
	end

	-- Tàng hình
	if state.Invisible then
		setInvisible(character, true)
	end

	-- Kháng knockback
	if state.AntiKnockback then

		root:SetAttribute("AntiKnockback", true)

		-- Ngăn lực đẩy vật lý mạnh làm nhân vật văng
		root:GetPropertyChangedSignal("AssemblyLinearVelocity"):Connect(function()

			if not states[player]
				or not states[player].AntiKnockback then
				return
			end

			local velocity = root.AssemblyLinearVelocity

			-- Chỉ loại bỏ vận tốc ngang quá lớn.
			-- Vẫn giữ vận tốc Y để nhảy/rơi bình thường.
			local horizontal =
				Vector3.new(velocity.X, 0, velocity.Z)

			if horizontal.Magnitude > 60 then

				root.AssemblyLinearVelocity = Vector3.new(
					0,
					velocity.Y,
					0
				)

			end
		end)
	end

	-- Theo dõi Tool được cầm
	character.ChildAdded:Connect(function(child)

		if child:IsA("Tool") and states[player] then

			if states[player].Invisible then
				task.wait()
				setInvisible(child, true)
			end

		end

	end)
end

Players.PlayerAdded:Connect(function(player)

	states[player] = {
		Invisible = false,
		Invincible = false,
		AntiKnockback = false
	}

	player.CharacterAdded:Connect(function(character)
		setupCharacter(player, character)
	end)

end)

Players.PlayerRemoving:Connect(function(player)
	states[player] = nil
end)

--==================================================
-- REMOTE
--==================================================

remote.OnServerEvent:Connect(function(player, action, value)

	if not states[player] then
		return
	end

	if action == "Invisible" then

		states[player].Invisible = value == true

		if player.Character then
			setInvisible(
				player.Character,
				states[player].Invisible
			)
		end

	elseif action == "Invincible" then

		states[player].Invincible = value == true

		local character = player.Character

		if character then

			local humanoid =
				character:FindFirstChildOfClass("Humanoid")

			if humanoid and states[player].Invincible then

				humanoid.MaxHealth = math.huge
				humanoid.Health = math.huge

			end
		end

	elseif action == "AntiKnockback" then

		states[player].AntiKnockback = value == true

	end

end)