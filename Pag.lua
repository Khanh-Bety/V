local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local PlayersService = game:GetService("Players")
local RunService = game:GetService("RunService")

local LocalPlayer = PlayersService.LocalPlayer
local pG = LocalPlayer:WaitForChild("PlayerGui")

local function Create(ClassName, Props) -- GUI helper
	local object = Instance.new(ClassName)
	for key, value in pairs(Props or {}) do
		object[key] = value
	end
	return object
end

--//=========================
--// CONFIG
--//=========================
local FOLLOW_DISTANCE = 10
local VERTICAL_OFFSET = 0
local FOLLOW_SPEED = 18
local RETURN_TWEEN_TIME = 0.25
local RETURN_DISTANCE = 500
local HEALTH_LOW = 0.3
local HEALTH_RECOVER = 0.5
local SAFE_TELE_DIST = 500
local SAFE_PART_HEIGHT = 200
local SAFE_PART_SIZE = Vector3.new(50,1,50)
------------------------------------------------------------ //

--//=========================
--// GUI
--//=========================
local sG = Create("ScreenGui", {Name ="", ResetOnSpawn = false, Parent = pG})
local MainFrame = Create("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.9, 0),
	Size = UDim2.new(0, 300, 0, 50), Visible = false, Parent = sG
})
Create("UICorner", {CornerRadius = UDim.new(0, 8), Parent = MainFrame})
Create("UIStroke", {Color = Color3.fromRGB(255,255,255), ApplyStrokeMode = Enum.ApplyStrokeMode.Border, BorderOffset = UDim.new(0,2), Thickness = 1.5, Transparency = 0.5, Parent = MainFrame})
Create("UIGradient", {Parent = MainFrame,  Rotation = 90,
	Color = ColorSequence.new{
		ColorSequenceKeypoint.new(0, Color3.fromRGB(14, 0, 171)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 0, 70))
	},
	Transparency = NumberSequence.new{ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0)}
})

local InterfaceTP = Create("TextButton",
	{
		Text ="Teleport Player",
		Font = Enum.Font.Fantasy,
		TextScaled = true,
		Size = UDim2.new(1,0,1,0),
		TextColor3 = Color3.new(1, 1, 1),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		BackgroundTransparency = 1,
		Parent = MainFrame
	}
)
local toggleSound = Instance.new("Sound")
toggleSound.SoundId = "rbxassetid://77120543307812"
toggleSound.Volume = 0.3
toggleSound.Parent = InterfaceTP

InterfaceTP.MouseButton1Click:Connect(function()
	toggleSound:Play()
end)

local SelectionInterface = Create("Frame", {Size = UDim2.new(1,-100,5,0),  BackgroundColor3 = Color3.fromRGB(0,0,0), AnchorPoint = Vector2.new(0.5,0.5), Position = UDim2.new(0.67,0,-2.71), BackgroundTransparency = 0.8, Visible = false, Parent = InterfaceTP})
Create("UICorner", {CornerRadius = UDim.new(0, 3), Parent = SelectionInterface})
Create("UIStroke", {Color = Color3.fromRGB(255, 255, 255), ApplyStrokeMode = Enum.ApplyStrokeMode.Border, BorderOffset = UDim.new(0,2), Thickness = 1.5, Transparency = 0.5, Parent = SelectionInterface})

local Scrolling = Create("ScrollingFrame", {Size = UDim2.new(1, -2, 1, -3), ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), ScrollBarThickness = 3, BackgroundTransparency = 1, Parent = SelectionInterface})
local layout = Create("UIListLayout", {Padding = UDim.new(0, 5), HorizontalAlignment = Enum.HorizontalAlignment.Center, Parent = Scrolling})
layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	Scrolling.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 5)
end)

local Refresh = Create("ImageButton", {Image ="rbxassetid://4359854600", Transparency = 1, Size = UDim2.new(0, 50, 0, 50), Position = UDim2.new(1.06, 0, 0.8, 0), Parent = SelectionInterface})
local sound = Create("Sound", {SoundId ="rbxassetid://88442833509532", Volume = 3, Parent = Refresh})
local canClick = true

Refresh.MouseButton1Click:Connect(function()
	if canClick then
		canClick = false
		sound:Play()
		wait(0.5)  -- cooldown
		canClick = true
	end
end)


local SelectedLabel = Create("TextLabel", {Text ="Selected: None", TextScaled = true, TextColor3 = Color3.new(1,1,1), BackgroundColor3=Color3.fromRGB(50, 50, 50), Font = Enum.Font.Fantasy, Size = UDim2.new(0.47,-4,0,30), Position = UDim2.new(-0.51,0,0.88,0), Parent = SelectionInterface})
Create("UICorner", {CornerRadius = UDim.new(0,3), Parent = SelectedLabel})

local Lockplayer = Create("TextButton", {Text ="OFF LOCK", Font = Enum.Font.DenkOne, TextScaled = true, BackgroundColor3 = Color3.new(1, 0, 0.0156863), TextColor3 = Color3.new(1,1,1), Size = UDim2.new(0, 50, 0, 50), Position = UDim2.new(1.06, 0, 1.04, 0), Parent = SelectionInterface})
Create("UIStroke", {Color = Color3.fromRGB(255, 255, 255), ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Thickness = 1, Transparency = 0.3, Parent = Lockplayer})
local soundLock  = Create("Sound", {SoundId = "rbxassetid://9070807695", Volume = 0.3, Parent = Lockplayer})

local TeleportM = Create("TextButton", {Text ="TP", Size = UDim2.new(0,50,0,50), Font = Enum.Font.DenkOne, TextScaled = true, BackgroundColor3 = Color3.new(0, 0.0941176, 0.619608), TextColor3 = Color3.new(1,1,1),  Position = UDim2.new(1.31, 0, 1.04, 0), Parent = SelectionInterface})
Create("UIStroke", {Color = Color3.fromRGB(255, 255, 255), ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Thickness = 1, Transparency = 0.3, Parent = TeleportM})

--//=========================
--// STATE
--//=========================
local IsLocked = false
local IsRetreating = false
local PrevCFrame = nil
local SafePart = nil
local LockedPlayer = nil
local originalColor = Lockplayer.BackgroundColor3
local lockedColor = Color3.fromRGB(0,130,0)

--//=========================
--// HELPERS
--//=========================
local function safeDestroy(part)
	if part and part.Parent then
		pcall(function() part:Destroy() end)
	end
end

local function playerIsAlive(plr)
	if not plr then return false end
	if not plr.Character then return false end
	local hum = plr.Character:FindFirstChildOfClass("Humanoid")
	return hum and hum.Health > 0
end

-- ==========================
-- QUẢN LÝ KẾT NỐI TARGET
-- ==========================
local targetCharacterConn = nil
local targetHumanoidDiedConn = nil

local function clearTargetConnections()
	if targetCharacterConn then
		pcall(function() targetCharacterConn:Disconnect() end)
		targetCharacterConn = nil
	end
	if targetHumanoidDiedConn then
		pcall(function() targetHumanoidDiedConn:Disconnect() end)
		targetHumanoidDiedConn = nil
	end
end

-- Toggle lock
Lockplayer.MouseButton1Click:Connect(function()
	if not LockedPlayer then return end
	soundLock:Play()

	-- If target dead, do not enable lock; instead auto-off
	if not playerIsAlive(LockedPlayer) then
		IsLocked = false
		Lockplayer.Text = "LOCK : OFF"
		Lockplayer.BackgroundColor3 = originalColor
		safeDestroy(SafePart)
		SafePart = nil
		return
	end

	IsLocked = not IsLocked
	Lockplayer.Text = "LOCK : " .. (IsLocked and "ON" or "OFF")
	Lockplayer.BackgroundColor3 = IsLocked and lockedColor or originalColor

	-- apply PlatformStand to local player's humanoid
	local myChar = LocalPlayer.Character
	local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
	if myHum then
		-- When locked we want PlatformStand true so physics-based pushes don't move
		-- But when unlocking must restore PlatformStand = false
		myHum.PlatformStand = IsLocked
	end

	-- cleanup safe part when unlocking + reset velocity
	if not IsLocked and SafePart then
		safeDestroy(SafePart)
		SafePart = nil

		local myChar = LocalPlayer.Character
		local root = myChar and myChar:FindFirstChild("HumanoidRootPart")
		if root then
			root.AssemblyLinearVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero
		end
	end
end)

-- When the local player respawns, re-apply PlatformStand if lock is still active.
LocalPlayer.CharacterAdded:Connect(function(char)
	-- small wait to ensure humanoid exists
	local hum = char:WaitForChild("Humanoid", 5)
	if not hum then return end
	if IsLocked and LockedPlayer and playerIsAlive(LockedPlayer) then
		task.delay(0.25, function()
			if hum and hum.Parent then
				hum.PlatformStand = true
			end
		end)
	else
		task.delay(0.1, function()
			if hum and hum.Parent then
				hum.PlatformStand = false
			end
		end)
	end
end)

PlayersService.PlayerRemoving:Connect(function(plr)
	if LockedPlayer == plr then
		IsLocked = false
		Lockplayer.Text = "LOCK : OFF"
		Lockplayer.BackgroundColor3 = originalColor
		safeDestroy(SafePart)
		SafePart = nil
	end
end)

-- ==========================
-- BIND TARGET CHARACTER
-- ==========================
local function bindTargetCharacter(plr)
	clearTargetConnections()
	if not plr then return end

	local function onCharacter(char)
		if targetHumanoidDiedConn then
			pcall(function() targetHumanoidDiedConn:Disconnect() end)
			targetHumanoidDiedConn = nil
		end

		local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 5)
		if not hum then return end

		targetHumanoidDiedConn = hum.Died:Connect(function()
			if IsLocked and LockedPlayer == plr then
				IsLocked = false
				Lockplayer.Text = "LOCK : OFF"
				Lockplayer.BackgroundColor3 = originalColor

				local myChar = LocalPlayer.Character
				local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
				if myHum then
					pcall(function()
						myHum.PlatformStand = false

						local root = myChar:FindFirstChild("HumanoidRootPart")
						if root then
							root.AssemblyLinearVelocity = Vector3.zero
							root.AssemblyAngularVelocity = Vector3.zero
						end
					end)
				end

				safeDestroy(SafePart)
				SafePart = nil
				LockedPlayer = nil
				SelectedLabel.Text = "Selected: None"
				clearTargetConnections()
			end
		end)
	end

	targetCharacterConn = plr.CharacterAdded:Connect(function(newChar)
		onCharacter(newChar)
	end)

	if plr.Character then
		onCharacter(plr.Character)
	end
end

-- compute behind
local function computeBehindPosition(rootPart)
	local rootCFrame = rootPart.CFrame
	local forwardDirection = rootCFrame.LookVector
	return Vector3.new(rootPart.Position.X, rootPart.Position.Y + VERTICAL_OFFSET, rootPart.Position.Z) - forwardDirection * FOLLOW_DISTANCE
end

-- Teleport Button
TeleportM.MouseButton1Click:Connect(function()
	if LockedPlayer and LockedPlayer.Character then
		local targetCharacter = LockedPlayer.Character
		local myCharacter = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
		local myHumanoidRootPart = myCharacter and myCharacter:FindFirstChild("HumanoidRootPart")

		if targetCharacter and myHumanoidRootPart then
			local targetHead = targetCharacter:FindFirstChild("Head")
			local teleportPosition = targetHead 
				and (targetHead.Position + Vector3.new(0, 2, 0)) 
				or (targetCharacter:FindFirstChild("HumanoidRootPart") and targetCharacter.HumanoidRootPart.Position + Vector3.new(0, 3.5, 0))

			if teleportPosition then
				myHumanoidRootPart.CFrame = CFrame.new(teleportPosition)
			end
		end
	end
end)

-- FOLLOW
RunService.RenderStepped:Connect(function(dt)
	if IsLocked and (not LockedPlayer or not playerIsAlive(LockedPlayer)) then
		IsLocked = false
		Lockplayer.Text = "LOCK : OFF"
		Lockplayer.BackgroundColor3 = originalColor
		safeDestroy(SafePart)
		SafePart = nil
		clearTargetConnections()
		LockedPlayer = nil
		SelectedLabel.Text = "Selected: None"
		return
	end

	if IsLocked and LockedPlayer and LockedPlayer.Character and not IsRetreating then
		local targetRoot = LockedPlayer.Character:FindFirstChild("HumanoidRootPart")
		local myChar = LocalPlayer.Character
		local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")

		if targetRoot and myRoot then
			local newPos = myRoot.Position:Lerp(
				computeBehindPosition(targetRoot),
				math.clamp(FOLLOW_SPEED * dt, 0, 1)
			)
			myRoot.CFrame = CFrame.lookAt(newPos, targetRoot.Position)
			myRoot.AssemblyLinearVelocity = Vector3.zero
			myRoot.AssemblyAngularVelocity = Vector3.zero
		end
	end
end)

RunService.Heartbeat:Connect(function()
	local MyChar = LocalPlayer.Character
	if not MyChar then return end
	local hum = MyChar:FindFirstChildOfClass("Humanoid")
	local root = MyChar:FindFirstChild("HumanoidRootPart")
	if not (hum and root) or not LockedPlayer or not LockedPlayer.Character then return end
	if not IsLocked then return end

	local HealthRatio = hum.Health / hum.MaxHealth
	local TargetRoot = LockedPlayer.Character:FindFirstChild("HumanoidRootPart")

	if HealthRatio <= HEALTH_LOW and not IsRetreating then
		IsRetreating = true
		PrevCFrame = root.CFrame
		local dir = (root.Position - TargetRoot.Position).Unit
		local SafePos = root.Position + dir * SAFE_TELE_DIST + Vector3.new(0, SAFE_PART_HEIGHT, 0)
		root.CFrame = CFrame.new(SafePos)

		if SafePart then SafePart:Destroy() end
		SafePart = Instance.new("Part")
		SafePart.Size = SAFE_PART_SIZE
		SafePart.Anchored = true
		SafePart.Position = SafePos - Vector3.new(0,0.5,0)
		SafePart.Parent = workspace

	elseif IsRetreating and HealthRatio >= HEALTH_RECOVER then
		IsRetreating = false
		if PrevCFrame then root.CFrame = PrevCFrame end
		if SafePart then SafePart:Destroy(); SafePart = nil end
	end
end)

-- ==========================
-- UPDATE PLAYER LIST
-- ==========================
local function UpdatePlayerList()
	for _, childObject in ipairs(Scrolling:GetChildren()) do
		if childObject:IsA("TextButton") then
			childObject:Destroy()
		end
	end
	local allPlayers = PlayersService:GetPlayers()
	if #allPlayers <= 1 then
		Create("TextButton", {
			Size = UDim2.new(1, -10, -0.06, 50),
			Text = "No other players online",
			TextScaled = true,
			TextColor3 = Color3.new(1,1,1),
			BackgroundTransparency = 1,
			Parent = Scrolling
		})
		return
	end
	for _, playerInstance in ipairs(allPlayers) do
		if playerInstance ~= LocalPlayer then
			local playerButton = Create("TextButton", {
				Size = UDim2.new(1, -10, 0, 30),
				BackgroundTransparency = 0.5,
				AnchorPoint = Vector2.new(0.5,1),
				Text = playerInstance.Name,
				TextScaled = true,
				TextColor3 = Color3.new(0.701961, 0.701961, 0.701961),
				Font = Enum.Font.Arcade,
				BackgroundColor3 = Color3.fromRGB(60, 60, 60),
				Parent = Scrolling
			})
			Create("UICorner", {CornerRadius = UDim.new(0, 6), Parent = playerButton})

			playerButton.MouseButton1Click:Connect(function()
				LockedPlayer = playerInstance
				SelectedLabel.Text = playerInstance.Name
				bindTargetCharacter(LockedPlayer)
			end)
		end
	end
end

Refresh.MouseButton1Click:Connect(UpdatePlayerList)
UpdatePlayerList()

-- Toggle teleport frame
InterfaceTP.MouseButton1Click:Connect(function()
	SelectionInterface.Visible = not SelectionInterface.Visible
	toggleSound:Play()
end)

local ToggleButton = Create("ImageButton", {Image ="rbxassetid://88401662973163", Transparency = 1, Size = UDim2.new(0,50,0,50), Position = UDim2.new(0.25, 0, 0.8, 0), AnchorPoint = Vector2.new(0.5, 0), Parent = sG})
local clickSound = Instance.new("Sound")
clickSound.SoundId = "rbxassetid://18998603679"
clickSound.Volume = 0.3
clickSound.Parent = ToggleButton

ToggleButton.MouseButton1Click:Connect(function()
	MainFrame.Visible = not MainFrame.Visible
	if MainFrame.Visible then
		clickSound:Play()
	end
end)

PlayersService.PlayerRemoving:Connect(function(plr)
	if plr == LocalPlayer and SafePart then
		safeDestroy(SafePart)
	end
end)